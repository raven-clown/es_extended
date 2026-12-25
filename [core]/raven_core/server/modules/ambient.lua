local settings <const> = Config.AntiCheat or {}
local entities <const> = settings.Entities or {}
local ambient = entities.Ambient

if ambient == true then
    ambient = { Enabled = true }
end

if settings.Enabled == false or entities.Enabled == false or type(ambient) ~= "table" or ambient.Enabled ~= true then
    return
end

local PED <const>, VEHICLE <const> = 1, 2
local NAMES <const> = { [PED] = "ped", [VEHICLE] = "vehicle" }
local BURST <const> = math.max(1, tonumber(ambient.Burst) or 5)
local REFILL <const> = math.max(1, tonumber(ambient.Refill) or 10000)
local BLOCK <const> = ambient.Block == true

local function allZero(...)
    for i = 1, select("#", ...) do
        if tonumber((select(i, ...))) ~= 0 then
            return false
        end
    end

    return true
end

--@ The game only stops making them when the server or the density multipliers say so
local function turnedOff(kind)
    local population <const> = tostring(GetConvar("onesync_population", "true")):lower()

    if ambient.TurnedOff == true or population == "false" or population == "0" then
        return true
    end

    local m <const> = Config.Multipliers or {}

    if not (m.Usable or m.Usables) then
        return false
    end

    if kind == PED then
        return allZero(m.pedDensity, m.scenarioPedDensityInterior, m.scenarioPedDensityExterior)
    end

    return allZero(m.parkedVehicleDensity, m.randomVehicleDensity, m.vehicleDensity)
end

local active = {}

for kind, wanted in pairs({ [PED] = ambient.Peds ~= false, [VEHICLE] = ambient.Vehicles ~= false }) do
    if wanted and turnedOff(kind) then
        active[kind] = true
    elseif wanted then
        Console.warning("anticheat", "Entities.Ambient does not check %ss, the game still makes its own. Set onesync_population to false, or TurnedOff when a script of yours turns them off", NAMES[kind])
    end
end

if not next(active) then
    return
end

--@ The game makes its own until the client got the density settings, so nobody counts before that
local SETTLE <const> = 30000
local loadedAt = {}

AddEventHandler("esx:playerLoaded", function(playerId)
    if type(source) ~= "number" then
        loadedAt[tonumber(playerId)] = GetGameTimer()
    end
end)

AddEventHandler("esx:playerLogout", function(playerId)
    if tonumber(playerId) then
        loadedAt[tonumber(playerId)] = nil
    end
end)

AddEventHandler("playerDropped", function()
    loadedAt[source] = nil
end)

Core.Ambient = {}

---@param kind number entity type
function Core.Ambient.watches(kind)
    return active[kind] == true
end

---A ped or vehicle that says the game made it, on a server where the game makes none
---@param playerId number
---@param kind number entity type
---@param model number
---@param bucket number
---@return boolean refused
function Core.Ambient.refuses(playerId, kind, model, bucket)
    local since <const> = loadedAt[playerId]

    if not since or GetGameTimer() - since < SETTLE or (Core.PopulatedBuckets and Core.PopulatedBuckets[bucket])
        or Core.RateLimit(playerId, "ambient", BURST, REFILL)
        or (settings.ExemptAdmins ~= false and Core.IsPlayerAdmin(playerId)) then
        return false
    end

    Core.Report(playerId, "entityAmbient", ("%s %s, the game makes none here"):format(NAMES[kind], tostring(model)))

    return BLOCK
end
