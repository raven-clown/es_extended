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

HoldPeople = {}

local People = HoldPeople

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

--@ Someone who is carried is where their carrier is, their own place can be an old one
function People.at(playerId)
    local hold = Setup.book.held(playerId)
    local ped = hold and People.ped(hold.carrier) or People.ped(playerId)
    return ped and GetEntityCoords(ped) or nil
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
