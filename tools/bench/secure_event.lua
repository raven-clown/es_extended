local PLAYERS <const> = 2000
local CALLS <const> = 400000
local ROUNDS <const> = 5

local now = 0
local netHandlers = {}
local positions = {}

Config = {
    Accounts = {},
    RateLimits = {},
    Functions = { Server = {} },
    AntiCheat = { SecureEvents = {}, Movement = { DeadHealth = 0 } },
}
Core = {}
ESX = { Players = {} }
GetGameTimer = function() return now end
SetTimeout = function() end
AddEventHandler = function() end
RegisterNetEvent = function(name, fn)
    local handle = { name = name, fn = fn }
    netHandlers[name] = handle
    return handle
end
RemoveEventHandler = function() end
AddStateBagChangeHandler = function() end
GetPlayerFromStateBagName = function() return 0 end
GetInvokingResource = function() return "bench" end
GetCurrentResourceName = function() return "raven_core" end
GetPlayerName = function(id) return "p" .. id end
GetPlayerPed = function(id) return id end
GetEntityHealth = function() return 200 end
GetEntityCoords = function(entity) return positions[entity] end
DoesEntityExist = function() return true end
NetworkGetEntityFromNetworkId = function(netId) return netId end
TriggerClientEvent = function() end
TriggerEvent = function() end
exports = setmetatable({}, { __call = function() end })

load_module("raven_core/server/modules/guard.lua")
local flags = 0
Core.Flag = function() flags = flags + 1 end
load_module("raven_core/server/modules/secure.lua")

for id = 1, PLAYERS do
    ESX.Players[id] = { source = id, job = { name = id % 2 == 0 and "police" or "mechanic", grade = 2 }, group = "user", inventory = {}, metadata = {} }
    positions[id] = { x = (id % 50) * 1.0, y = 0.0, z = 0.0 }
end

local handled = 0
local function handler()
    handled = handled + 1
end

RegisterNetEvent("bench:plain", function(...)
    local playerId = source
    return handler(playerId, ...)
end)

Core.SecureEvent("bench:default", {}, handler, "bench")
Core.SecureEvent("bench:require", { require = { jobs = { police = 1, mechanic = 1 } } }, handler, "bench")
Core.SecureEvent("bench:distance", { distance = { coords = { x = 25.0, y = 0.0, z = 0.0 }, max = 30.0 } }, handler, "bench")
Core.SecureEvent("bench:everything", {
    require = { jobs = { police = 1, mechanic = 1 } },
    distance = { coords = { x = 25.0, y = 0.0, z = 0.0 }, max = 30.0 },
}, handler, "bench")
Core.SecureEvent("bench:spam", { rate = { burst = 1, refill = 1000000 } }, handler, "bench")

local function run(name, spread, ...)
    local fn = netHandlers[name].fn
    local best = math.huge

    for _ = 1, ROUNDS do
        handled = 0
        local start = os.clock()

        for i = 1, CALLS do
            now = now + 1
            source = spread and (i % PLAYERS) + 1 or 1
            fn(...)
        end

        local took = os.clock() - start

        if took < best then
            best = took
        end
    end

    return best * 1e9 / CALLS, handled
end

local small = { "bread", 2, 1 }
local tbl = { { item = "bread", count = 2, slot = 4 }, { item = "water", count = 1, slot = 5 }, "note" }

local cases = {
    { "plain RegisterNetEvent, 3 small arguments", "bench:plain", true, small },
    { "secured, defaults, 3 small arguments", "bench:default", true, small },
    { "secured, defaults, 2 tables of 3 fields and a string", "bench:default", true, tbl },
    { "secured, job requirement", "bench:require", true, small },
    { "secured, distance to a point", "bench:distance", true, small },
    { "secured, requirement and distance", "bench:everything", true, small },
    { "secured, refused by the rate limit (one player spamming)", "bench:spam", false, small },
}

print("")
print(("== secured net events, %d players, %d calls per case, best of %d rounds =="):format(PLAYERS, CALLS, ROUNDS))
print("| Case | ns per call | Extra over plain ns | Handler ran |")
print("| --- | --- | --- | --- |")

local plain

for _, case in ipairs(cases) do
    local ns, ran = run(case[2], case[3], table.unpack(case[4]))
    plain = plain or ns
    print(("| %s | %.0f | %.0f | %d |"):format(case[1], ns, ns - plain, ran))
end

print("")
print("wasmoon runs Lua compiled to WebAssembly, so compare the cases with each other rather than reading them as server times.")
print("The natives are plain Lua stubs here. A secured call makes 3 native calls (GetGameTimer, GetPlayerPed, GetEntityHealth) with the default options, 4 with a distance to a point.")
print("A handler registered from another resource is called across resources like an export, which this bench does not measure.")
print("")
