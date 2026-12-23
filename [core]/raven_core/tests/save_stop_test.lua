local handlers, sent, threads = {}, {}, {}

local function player(id)
    return {
        source = id, playerId = id, identifier = "char1:" .. id, name = "P" .. id, spawned = false, lastPosition = "{}",
        job = { name = "unemployed", grade = 0 }, group = "user", metadata = {},
        getAccounts = function() return { money = id } end,
        getInventory = function() return {} end,
        getLoadout = function() return {} end,
        getPlayTime = function() return 5 end,
    }
end

local function load()
    handlers, sent, threads = {}, {}, {}
    Config = { Database = { QuickSave = { Enabled = false } } }
    Core, ESX = {}, { Players = {} }
    Console = setmetatable({}, { __index = function() return function() end end })
    json = { encode = function(value) return type(value) == "table" and tostring(value.money or "") or tostring(value) end }
    promise = { new = function() return { resolve = function() end } end }
    GetConvarInt = function() return 1 end
    GetGameTimer = function() return 0 end
    GetPlayerPed = function() return 0 end
    GetCurrentResourceName = function() return "raven_core" end
    SetTimeout = function() end
    Wait = function() end
    CreateThread = function(fn) threads[#threads + 1] = fn end
    Citizen = { CreateThreadNow = function(fn) coroutine.wrap(fn)() end, Await = function() end }
    AddEventHandler = function(name, fn) handlers[name] = fn end
    exports = function() end
    TriggerEvent = function() end
    MySQL = { prepare = { await = function(_, parameters) sent[#sent + 1] = parameters[9] coroutine.yield() return 1 end } }
    load_module("raven_core/server/modules/save.lua")
end

test("everyone_is_saved_when_the_core_stops_not_only_the_first_batch", function()
    load()
    for id = 1, 60 do
        ESX.Players[id] = player(id)
    end
    handlers.onResourceStop("raven_logs")
    eq(#sent, 0)
    handlers.onResourceStop("raven_core")
    eq(#sent, 60)
end)

test("a_save_that_is_still_running_does_not_keep_the_last_one_back", function()
    load()
    for id = 1, 30 do
        ESX.Players[id] = player(id)
    end
    Core.SavePlayers(nil, true)
    eq(#sent, 0)
    handlers.onResourceStop("raven_core")
    eq(#sent, 30)
end)
