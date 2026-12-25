--@ The config as the server uses it, and what the server itself sees of a player

HoldSetup = {}

local Setup = HoldSetup

local function say(name)
    return function(text, ...)
        Console.warning("config", ("%s %s"):format(name, text), ...)
    end
end

Setup.features = HoldFeatures.read(Config.Features, say("Config.Features"))
Setup.poses = HoldPoses.read(Config.Poses, Setup.features, say("Config.Poses"))
Setup.zones = Setup.features.zones and HoldRules.zones(Config.Zones, say("Config.Zones")) or {}
Setup.jobs = HoldCheck.jobs(Config.Jobs, say("Config.Jobs"))
Setup.limits = HoldCheck.numbers(Config.Limits, {
    room = { 1.5, 0, 20 },
    gap = { 8.0, 1, 100 },
    check = { 1000, 200, 10000 },
    report = { 40.0, 0, 100000 },
}, say("Config.Limits"))
Setup.book = HoldBook.new()
Setup.forbidden = HoldForbid.new()
--@ Only the clients use these two, the mistakes are told here
HoldCheck.keys(Config.Keys, say("Config.Keys"))
HoldCheck.controls(Config.Blocked, say("Config.Blocked"))

HoldPeople = {}

local People = HoldPeople

--@ How long the server can still have the old place of somebody who was put down
local LANDED <const> = 5000
--@ Where players were put down: { at, dead, till }
local landed = {}

---@return integer|nil ped nil while the server has none for this player
function People.ped(playerId)
    local ped = GetPlayerPed(playerId)
    return ped and ped ~= 0 and ped or nil
end

---@return table|nil side { ped, dead, vehicle, cuffed, bucket }, nil for who is not here
function People.look(playerId)
    local ped = People.ped(playerId)
    if not ped then
        return nil
    end
    return {
        ped = ped,
        dead = RavenHooks.blocks("IsDead", playerId),
        cuffed = RavenHooks.blocks("IsCuffed", playerId),
        vehicle = GetVehiclePedIsIn(ped, false) ~= 0,
        bucket = GetPlayerRoutingBucket(playerId),
    }
end

--@ Somebody is put down at this place
---@return table place
function People.land(playerId, at, dead)
    local place = { at = at, dead = dead, till = GetGameTimer() + LANDED }
    landed[playerId] = place
    return place
end

---@return table|nil place Where they were put down a moment ago
function People.landed(playerId)
    local place = landed[playerId]
    if place and GetGameTimer() > place.till then
        landed[playerId] = nil
        return nil
    end
    return place
end

function People.forget(playerId)
    landed[playerId] = nil
end

--@ Metres from at to a player. Someone who is carried is where their carrier is, and a body that was just put down can be where that
--@ was, their own place can be an old one
---@param side table What People.look returned for this player
function People.gap(at, playerId, side)
    local hold = Setup.book.held(playerId)
    local ped = hold and People.ped(hold.carrier) or side.ped
    local gap = #(at - GetEntityCoords(ped))
    local place = not hold and side.dead and People.landed(playerId)
    if place and place.dead then
        gap = math.min(gap, #(at - place.at))
    end
    return gap
end

--@ One of Config.Jobs, on duty when it has to be
---@param person table|nil What Config.FrameworkPerson returned
---@return boolean
function People.official(person)
    return person ~= nil and HoldRules.inJobs(Setup.jobs, person, Config.JobsOnDuty ~= false)
end

---@return boolean
function People.inZone(playerId, at)
    if #Setup.zones == 0 then
        return false
    end
    --@ The job is only read for who stands in one
    return HoldRules.inZone(Setup.zones, at) and HoldRules.inZone(Setup.zones, at, Config.FrameworkPerson(playerId), Config.JobsOnDuty ~= false)
end
