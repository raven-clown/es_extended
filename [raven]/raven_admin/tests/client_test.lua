--@ The panel on the screen of a staff member, until they leave the character

local world

local function nothing() end

local function boot(change)
    world = { events = {}, net = {}, nui = {}, page = {}, asked = {}, stopped = 0, hooks = {} }
    GetCurrentResourceName = function() return "raven_admin" end
    GetConvar = function(_, value) return value end
    GetPlayerServerId, PlayerId = function() return 1 end, function() return 0 end
    CreateThread, RegisterCommand, RegisterKeyMapping = nothing, nothing, nothing
    AddEventHandler = function(name, fn) world.events[name] = fn end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message.action end
    SetNuiFocus = function(on) world.focus = on end
    AdminTools = { reset = nothing, waypoint = function() world.marker = world.stopped end }
    AdminControl = {
        leave = function() world.stopped = world.stopped + 1 end,
        spectating = function() return false end,
        spectate = function(id) world.watched = id end,
    }
    Config, Locale = nil, nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/row.lua", "raven_admin/config/config.general.lua",
        "raven_admin/config/config.locale.lua", "raven_admin/config/config.events.lua", "raven_admin/shared/clock.lua", "raven_admin/shared/perms.lua",
        "raven_admin/shared/wire.lua",
    }) do
        load_module(path)
    end
    if change then
        change()
    end
    Config.FrameworkAsk = function(_, answer, name)
        world.asked[#world.asked + 1] = answer
        world.last = name
    end
    Config.FrameworkKey = function(_, _, _, press) world.press = press end
    Config.Hooks = { Closed = function() world.hooks[#world.hooks + 1] = "Closed" end }
    load_module("raven_admin/client/view.lua")
    load_module("raven_admin/client/main.lua")
end

local ANSWER <const> = { ok = true, role = "owner", tools = {}, boxes = {}, world = {}, dimensions = {} }

local function logout()
    eq(world.net["esx:onPlayerLogout"], true, "the game only delivers it to a resource that registered it")
    world.events["esx:onPlayerLogout"]()
end

test("admin client: leaving the character closes the panel and ends watching somebody", function()
    for _, older in ipairs({ false, true }) do
        boot(older and function() Config.EventRoute.playerLogout = nil end)
        world.press()
        world.asked[1](ANSWER)
        eq({ world.page, world.focus }, { { "open" }, true })
        logout()
        eq({ world.page, world.focus, world.hooks, world.stopped, AdminClient.isOpen() }, { { "open", "close" }, false, { "Closed" }, 1, false })
    end
end)

test("admin client: the marker and the copied place count from the place of before", function()
    boot()
    world.press()
    world.asked[1](ANSWER)
    IsWaypointActive = function() return true end
    CreateThread = function(fn) fn() end
    PlayerPedId = function() return 1 end
    GetEntityCoords = function() return { x = 90.0, y = 90.0, z = 25.0 } end
    GetEntityHeading = function() return 0.0 end
    local text
    local function copy() world.nui.call({ name = "coords" }, function(res) text = res.text end) end
    AdminControl.home = function() return { x = 5.0, y = 6.0, z = 30.0, w = 180.0 } end
    AdminControl.spectating = function() return true end
    copy()
    eq(text, "vector4(5.00, 6.00, 30.00, 180.00)")
    world.nui.call({ name = "waypoint" }, nothing)
    world.asked[2]({ ok = true })
    eq({ world.stopped, world.marker }, { 1, 1 }, "back in the own body first")
    AdminControl.home, AdminControl.spectating = nothing, function() return false end
    copy()
    eq(text, "vector4(90.00, 90.00, 25.00, 0.00)")
    world.nui.call({ name = "waypoint" }, nothing)
    world.asked[3]({ ok = true })
    eq(world.stopped, 1)
end)

test("admin client: a closed panel has nothing to close", function()
    boot()
    logout()
    eq({ world.page, world.focus, world.hooks }, { {}, nil, {} })
end)

test("admin client: a new role or a stop of the resource ends watching somebody", function()
    boot()
    AdminControl.stop = function() world.ended = true end
    world.events["raven_admin:role"]()
    eq({ world.ended, world.stopped }, { true, 0 })
    world.events.onResourceStop("raven_hud")
    eq(world.stopped, 0)
    world.events.onResourceStop("raven_admin")
    eq(world.stopped, 1)
end)

test("admin client: the answer for the character from before does not open the panel", function()
    boot()
    world.press()
    logout()
    world.asked[1](ANSWER)
    eq({ world.page, world.focus }, { {} })
    world.press()
    world.asked[2](ANSWER)
    eq({ world.page, world.focus }, { { "open" }, true })
end)

test("admin client: a player is only watched by the character that asked for it", function()
    local seen
    local function ask()
        world.nui.call({ name = "spectate", payload = { license = "license:aa" } }, function(res) seen = res end)
        return world.asked[#world.asked]
    end
    boot()
    world.press()
    world.asked[1](ANSWER)
    ask()({ ok = true, id = 9, coords = {} })
    eq({ world.watched, seen.ok, world.last }, { 9, true, "spectate" })

    boot()
    world.press()
    world.asked[1](ANSWER)
    local answer = ask()
    logout()
    answer({ ok = true, id = 9, coords = {} })
    eq({ world.watched, seen, world.last }, { nil, { ok = false, error = "closed" }, "spectateEnd" })
end)
