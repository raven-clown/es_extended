--@ The bag on the screen of one player follows the items they have, whoever tells it

local world

local function nothing() end

local function start(older)
    world = { handlers = {}, net = {}, late = {}, page = {}, nui = {}, commands = {}, bread = 1 }
    GetCurrentResourceName = function() return "raven_inventory" end
    GetConvar = function(_, value) return value end
    GetInvokingResource, GetResourceState, StartFindKvp = nothing, function() return "missing" end, nothing
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    TriggerServerEvent, TriggerEvent, AddStateBagChangeHandler, RegisterKeyMapping, CreateThread = nothing, nothing, nothing, nothing, nothing
    SetTimeout = function(_, fn) world.late[#world.late + 1] = fn end
    GetGameTimer, PlayerId, GetPlayerServerId = function() return 0 end, function() return 0 end, function() return 1 end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    SetNuiFocus, PlaySoundFrontend = nothing, nothing
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    GlobalState = {}
    exports = setmetatable({}, {
        __call = nothing,
        __index = function()
            return { getSharedObject = function()
                return {
                    IsPlayerLoaded = function() return true end,
                    GetWeaponLabel = nothing,
                    GetPlayerData = function() return { inventory = { { name = "food_bread", label = "Bread", count = world.bread, weight = 1 } }, maxWeight = 30 } end,
                }
            end }
        end,
    })
    Config = nil
    for path in __read("raven_inventory/fxmanifest.lua"):match("shared_scripts%s*(%b{})"):gmatch('"([^"]+)"') do
        load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_inventory/" .. path)
    end
    if older then
        Config.EventRoute.playerLogout = nil
    end
    for _, path in ipairs({ "raven_inventory/config/functions/config.framework.client.lua", "raven_inventory/config/functions/config.functions.client.lua", "raven_lib/shared/domain/storeview.lua", "raven_inventory/client/main.lua" }) do
        load_module(path)
    end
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

test("inventory client: leaving the character closes the bag, and a closed one is left alone", function()
    for _, older in ipairs({ false, true }) do
        start(older)
        server("esx:onPlayerLogout")
        eq(world.page, {})
        world.commands[Config.Open.command]()
        world.page = {}
        server("esx:onPlayerLogout")
        eq({ #world.page, world.page[1].action }, { 1, "close" })
        world.nui.close({}, nothing)
        eq(Inv.open, false)
    end
end)

test("inventory client: leaving the character stops a robbery and lets the player go", function()
    start()
    local sent, frozen = {}, nil
    PlayerPedId = function() return 1 end
    FreezeEntityPosition = function(_, on) frozen = on end
    TaskStartScenarioInPlace, ClearPedTasks, GetHashKey = nothing, nothing, function(name) return name end
    LocalPlayer = { state = {} }
    TriggerServerEvent = function(name) sent[#sent + 1] = name end
    Config.Hooks.Progress = nil
    load_module("raven_lib/shared/domain/robrules.lua")
    load_module("raven_inventory/client/rob.lua")
    server("raven_inventory:robProgress", 2, 7000)
    eq({ Inv.robbing, frozen }, { true, true })
    server("esx:onPlayerLogout")
    eq({ Inv.robbing, frozen, sent }, { false, false, { "raven_inventory:robCancel" } })
end)

test("inventory client: an open bag changes with the items, told by the game or by the server", function()
    for _, tell in ipairs({ game, server }) do
        for name, count in pairs({ ["esx:addInventoryItem"] = 3, ["esx:removeInventoryItem"] = 0 }) do
            start()
            world.commands[Config.Open.command]()
            eq(Inv.open, true)
            world.page, world.late, world.bread = {}, {}, count
            tell(name, "food_bread", count)
            tell(name, "food_bread", count)
            eq(#world.late, 1, name)
            world.late[1]()
            eq({ #world.page, world.page[1].action, world.page[1].list }, { 1, "patch", "items" }, name)
        end
    end
end)
