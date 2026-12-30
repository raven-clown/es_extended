--@ The garage and an offer to rent on the screen of one player, until they leave the character

local world

local function nothing() end

local function start(change)
    world = { handlers = {}, net = {}, page = {}, nui = {}, sent = {}, points = {}, closed = 0 }
    GetCurrentResourceName = function() return "raven_garage" end
    GetConvar = function(_, value) return value end
    vector3 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    vector4 = vector3
    json = { encode = function() return "[]" end, decode = function() return {} end }
    GetResourceKvpString = nothing
    GetHashKey = function(name) return #name end
    GetDisplayNameFromVehicleModel = function() return "CAR" end
    GetLabelText = function() return "NULL" end
    IsModelInCdimage = function() return false end
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    CreateThread, RegisterCommand, RegisterKeyMapping, TriggerEvent = nothing, nothing, nothing, nothing
    GetResourceState = function() return "missing" end
    TriggerServerEvent = function(name) world.sent[#world.sent + 1] = name:gsub("raven_garage:", "") end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message.action end
    SetNuiFocus = function(on) world.focus = on end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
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
                }
            end }
        end,
    })
    Config = nil
    local manifest = __read("raven_garage/fxmanifest.lua")
    for path in manifest:match("shared_scripts%s*(%b{})"):gmatch('"([^"]+)"') do
        if not path:find("*", 1, true) then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_garage/" .. path)
        end
    end
    local at = { { coords = vector3(0.0, 0.0, 0.0) } }
    AddGarage({ name = "city", label = "City", type = "car", points = at })
    AddGarage({ name = "crew", label = "Crew", type = "car", points = at, groups = { "gang" } })
    if change then
        change()
    end
    load_module("raven_garage/config/functions/config.framework.client.lua")
    load_module("raven_garage/config/functions/config.functions.client.lua")
    Config.Hooks.Closed = function() world.closed = world.closed + 1 end
    load_module("raven_garage/client/main.lua")
    for _, fn in ipairs(world.handlers.onClientResourceStart) do fn("raven_garage") end
end

--@ An event of the server: the game only delivers it to a resource that registered it
local function server(name, ...)
    if not world.net[name] then
        error(name .. " comes from the server and is not registered", 2)
    end
    for _, fn in ipairs(world.handlers[name]) do fn(...) end
end

test("garage client: leaving the character closes the garage and tells the server", function()
    start()
    server("raven_garage:opened", "garage", 1, {}, {}, 1)
    eq({ world.page, world.focus }, { { "open" }, true })
    server("esx:onPlayerLogout")
    eq({ world.page, world.focus, world.sent, world.closed, #world.points }, { { "open", "close" }, false, { "close" }, 1, 0 })
end)

test("garage client: an offer to rent does not stay on the screen of the next character", function()
    start()
    server("raven_garage:rentOffered", { id = 4, model = 7 })
    eq({ world.page, world.focus }, { { "offer" }, true })
    server("esx:onPlayerLogout")
    eq({ world.page, world.focus }, { { "offer", "offerClosed" }, false })
    world.nui.rentAnswer({ id = 4, accept = true }, nothing)
    eq(world.sent, {}, "nobody is there to accept it")
end)

test("garage client: both at once give the mouse back", function()
    start()
    server("raven_garage:opened", "garage", 1, {}, {}, 1)
    server("raven_garage:rentOffered", { id = 4, model = 7 })
    server("esx:onPlayerLogout")
    eq({ world.focus, world.sent }, { false, { "close" } })
end)

test("garage client: the next character does not see the garages of the groups of the one before", function()
    start()
    server("raven_garage:groups", { { id = "gang:1", type = "gang" } })
    local seen = world.points[2].canSee()
    server("esx:onPlayerLogout")
    server("esx:playerLoaded", { job = { name = "unemployed", grade = 0 } })
    eq({ seen, #world.points, world.points[1].canSee(), world.points[2].canSee() }, { true, 2, true, false })
end)

test("garage client: a config from before the event was in it works the same", function()
    start(function() Config.EventRoute.playerLogout = nil end)
    server("raven_garage:opened", "garage", 1, {}, {}, 1)
    server("esx:onPlayerLogout")
    eq(world.focus, false)
end)
