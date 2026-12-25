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
--@ ms the anti-cheat still leaves the movement alone after a look. It ends by itself, also when this resource stops
Setup.exempt = Setup.limits.check + 2000
--@ The same for who is teleported to their carrier, whose game can have a lot to load
Setup.brought = math.max(Setup.exempt, 5000)
Setup.book = HoldBook.new()
Setup.forbidden = HoldForbid.new()
--@ Only the clients use these two, the mistakes are told here
HoldCheck.keys(Config.Keys, say("Config.Keys"))
HoldCheck.controls(Config.Blocked, say("Config.Blocked"))

HoldPeople = {}

local People = HoldPeople

--@ How long the server can still have the old place of somebody who was put down
local LANDED <const> = 5000
--@ Where players were put down: { at, own = where the server had them, body = a body that stays there, till }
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
---@param body boolean Nobody else moves them, they stay there
function People.land(playerId, at, body)
    local ped = People.ped(playerId)
    landed[playerId] = { at = at, own = ped and GetEntityCoords(ped) or at, body = body, till = GetGameTimer() + LANDED }
end

local function placeOf(playerId)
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

local function placeNow(playerId, side)
    local hold = Setup.book.held(playerId)
    return GetEntityCoords(hold and People.ped(hold.carrier) or side.ped)
end

--@ Metres from at to a player. Someone who is carried is where their carrier is. A body that was just put down is where that was,
--@ until the server has a new place of it
---@param side table What People.look returned for this player
function People.gap(at, playerId, side)
    local now = placeNow(playerId, side)
    local gap = #(at - now)
    local place = side.dead and not Setup.book.held(playerId) and placeOf(playerId)
    if place and place.body and (#(now - place.own) < 1.0 or GetEntityAttachedTo(side.ped) ~= 0) then
        gap = math.min(gap, #(at - place.at))
    end
    return gap
end

--@ The least two players can be apart, with the places where they were put down a moment ago. Only for what is reported
function People.least(playerId, me, targetId, other)
    local mine, theirs = placeOf(playerId), placeOf(targetId)
    local a, b = GetEntityCoords(me.ped), placeNow(targetId, other)
    local least = #(a - b)
    if mine then
        least = math.min(least, #(mine.at - b))
    end
    if theirs then
        least = math.min(least, #(a - theirs.at), mine and #(mine.at - theirs.at) or math.huge)
    end
    return least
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
