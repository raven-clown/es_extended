--@ The shop and the price guide on the screen of one player, until they leave the character

local world

local function nothing() end

local function start(change)
    world = { handlers = {}, net = {}, page = {}, nui = {}, late = {}, asked = {}, points = {}, commands = {}, notes = {} }
    GetCurrentResourceName = function() return "raven_economy" end
    GetConvar = function(_, value) return value end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    vector4 = vector3
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    CreateThread, RegisterKeyMapping = nothing, nothing
    TriggerEvent = function(name, text) world.notes[#world.notes + 1] = text end
    IsPauseMenuActive = function() return false end
    GetResourceState = function() return "missing" end
    GetGameTimer = function() return 0 end
    SetTimeout = function(_, fn) world.late[#world.late + 1] = fn end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message.action end
    SetNuiFocus = function(on) world.focus = on end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    RavenPoints = {
        add = function(point) world.points[#world.points + 1] = point end,
        clear = function() world.points = {} end,
        refreshBlips = nothing,
        input = function(_, _, _, fn) world.press = fn end,
    }
    exports = setmetatable({}, {
        __call = nothing,
        __index = function()
            return { getSharedObject = function()
                return {
                    IsPlayerLoaded = function() return true end,
                    GetPlayerData = function() return { job = { name = "police", grade = 0 } } end,
                    TriggerServerCallback = function(name, answer) world.asked[#world.asked + 1] = { name, answer } end,
                }
            end }
        end,
    })
    Config = nil
    local manifest = __read("raven_economy/fxmanifest.lua")
    for path in manifest:match("shared_scripts%s*(%b{})"):gmatch('"([^"]+)"') do
        if path == "config/shops/*.lua" then
            AddShop({ id = "fish", label = "Fish", points = { { coords = vector3(0.0, 0.0, 0.0) } }, offers = { { sell = "sea_crab", price = 25 } } })
        else
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_economy/" .. path)
        end
    end
    if change then
        change()
    end
    load_module("raven_economy/config/functions/config.framework.client.lua")
    load_module("raven_economy/config/functions/config.functions.client.lua")
    load_module("raven_economy/client/main.lua")
    for _, fn in ipairs(world.handlers.onClientResourceStart) do fn("raven_economy") end
    world.page = {}
end

--@ An event of the server: the game only delivers it to a resource that registered it
local function server(name, ...)
    if not world.net[name] then
        error(name .. " comes from the server and is not registered", 2)
    end
    for _, fn in ipairs(world.handlers[name]) do fn(...) end
end

test("economy client: leaving the character closes the shop, and the next one can open it at once", function()
    start()
    world.press(world.points[1])
    eq({ world.page, world.focus, #world.asked }, { { "setup", "open" }, true, 1 })
    world.page = {}
    server("esx:onPlayerLogout")
    eq({ world.page, world.focus, #world.points }, { { "close" }, false, 0 })
    --@ The answer to the question of the character from before
    world.asked[1][2]({ ok = false, reason = 1 })
    world.late[1]()
    eq({ world.page, world.notes }, { { "close" }, {} })
    server("esx:playerLoaded")
    world.page = {}
    world.press(world.points[1])
    eq({ world.page, world.focus, #world.asked }, { { "setup", "open" }, true, 2 })
end)

test("economy client: a shop that was closed before the answer came does not hold back the next character", function()
    start()
    world.press(world.points[1])
    world.nui.close({}, nothing)
    server("esx:onPlayerLogout")
    server("esx:playerLoaded")
    world.page = {}
    world.press(world.points[1])
    eq({ world.page, #world.asked }, { { "setup", "open" }, 2 })
end)

test("economy client: leaving the character closes the price guide", function()
    start(function() Config.Guide.enabled = true end)
    world.commands[Config.Guide.command]()
    eq({ world.page, world.focus }, { { "setup", "guide" }, true })
    world.page = {}
    server("esx:onPlayerLogout")
    eq({ world.page, world.focus }, { { "close" }, false })
end)

test("economy client: a config from before the event was in it works the same", function()
    start(function() Config.EventRoute.playerLogout = nil end)
    world.press(world.points[1])
    server("esx:onPlayerLogout")
    eq(world.focus, false)
end)
