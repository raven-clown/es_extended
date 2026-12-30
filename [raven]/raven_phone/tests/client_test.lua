--@ The game of one player with the phone in their bag: what closes it, and what is forgotten with the character

local world

local function nothing() end

local function start()
    world = { handlers = {}, net = {}, sent = {}, page = {}, nui = {}, out = {}, commands = {}, late = {}, bag = 1 }
    GetCurrentResourceName = function() return "raven_phone" end
    GetInvokingResource, GetResourceKvpString, GetVehiclePedIsIn, GetPedInVehicleSeat = nothing, nothing, nothing, nothing
    GetCurrentServerEndpoint = function() return "1.2.3.4:30120" end
    GetResourceState = function() return "missing" end
    GetControlInstructionalButton, GetConvarInt = nothing, function(_, value) return value end
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    TriggerServerEvent = function(name, ...) world.sent[#world.sent + 1] = { name, ... } end
    TriggerEvent, AddStateBagChangeHandler, RegisterKeyMapping = nothing, nothing, nothing
    SetTimeout = function(ms, fn) if ms == 0 then world.late[#world.late + 1] = fn end end
    CreateThread = function(fn) assert(coroutine.resume(coroutine.create(fn))) end
    Wait = function() coroutine.yield() end
    GetGameTimer, PlayerId, PlayerPedId = function() return 0 end, function() return 0 end, function() return 1 end
    GetPlayerServerId = function() return 1 end
    IsPauseMenuActive, IsEntityDead, IsPedSwimming, IsPedInAnyVehicle, IsDisabledControlPressed = nothing, nothing, nothing, nothing, nothing
    DisableControlAction, DisablePlayerFiring, SetNuiFocus, SetNuiFocusKeepInput = nothing, nothing, nothing, nothing
    GetClockHours, GetClockMinutes = function() return 12 end, function() return 0 end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    joaat = function() return 7 end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.out[name] = fn end,
        __index = function()
            return { getSharedObject = function()
                return {
                    IsPlayerLoaded = function() return true end,
                    GetPlayerData = function()
                        return { identifier = "char1:ann", job = { name = "none", grade = 0 }, inventory = { { name = Config.Models[1].item, count = world.bag } } }
                    end,
                }
            end }
        end,
    })
    Config = nil
    local manifest = __read("raven_phone/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_phone/" .. path)
            if path:find("config.functions.client", 1, true) then
                Config.Hooks.Weather, Config.Hooks.MinuteLength = function() return "CLEAR", false, 20 end, function() return 2000 end
            end
        end
        Config.Hold.enable = false
    end
    world.nui.ready({}, nothing)
end

--@ An event of the server: the game only delivers it to a resource that registered it
local function server(name, ...)
    if not world.net[name] then
        error(name .. " comes from the server and is not registered", 2)
    end
    for _, fn in ipairs(world.handlers[name]) do fn(...) end
end

local function game(name, ...)
    for _, fn in ipairs(world.handlers[name] or {}) do fn(...) end
end

local function later()
    local list = world.late
    world.late = {}
    for _, fn in ipairs(list) do fn() end
end

local function open()
    world.commands[Config.Open.command]()
    server("raven_phone:open", true, 1, {})
    eq(world.out.isOpen(), true)
    world.page, world.sent = {}, {}
end

local function told(action)
    for _, message in ipairs(world.page) do
        if message.action == action then return true end
    end
    return false
end

test("phone client: who leaves the character puts the phone away and the page forgets them", function()
    start()
    open()
    server("esx:onPlayerLogout")
    eq({ world.out.isOpen(), told("close"), told("logout") }, { false, true, true })
    eq({ world.sent[1][1], world.sent[1][2] }, { "raven_phone:open", false })
    world.sent = {}
    world.commands[Config.Open.command]()
    eq(world.sent[1][5], true, "the next character is asked for again")
end)

test("phone client: the last phone is gone, told by the game or by the server", function()
    for _, tell in ipairs({ game, server }) do
        start()
        open()
        tell("esx:removeInventoryItem", "bread", 0)
        later()
        eq(world.out.isOpen(), true)
        tell("esx:removeInventoryItem", Config.Models[1].item, 0)
        --@ The core can hear the same event after the phone
        world.bag = 0
        later()
        eq({ world.out.isOpen(), told("gone") }, { false, true })
    end
end)
