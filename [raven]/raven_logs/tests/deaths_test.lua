local handlers, written, later, health, clock

local function load()
    handlers, written, later, health, clock = {}, {}, {}, 0, 0
    Config = { Deaths = true, DeadHealth = 0, Labels = { died = "%s", killedBy = "%s %s %s" }, EventRoute = { playerDeath = "died" }, FrameworkWeapons = function() return {} end }
    GetGameTimer = function() return clock end
    SetTimeout = function(_, fn) later[#later + 1] = fn end
    GetPlayerPed = function() return 9 end
    GetEntityHealth = function() return health end
    GetPedSourceOfDeath = function() return 0 end
    GetPedCauseOfDeath = function() return 0 end
    GetEntityCoords = function() return { x = 0, y = 0, z = 0 } end
    GetPlayerName = function() return "A" end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    RegisterNetEvent = AddEventHandler
    LogExternal = { builtin = function(_, entry) return entry end }
    Logs = { write = function(entry) written[#written + 1] = entry end }
    load_module("raven_logs/server/deaths.lua")
end

local function wait()
    local now = later
    later = {}
    for _, fn in ipairs(now) do
        fn()
    end
end

local function die()
    clock = clock + 6000
    source = 4
    handlers.died()
    wait()
end

test("one_death_is_one_line_until_they_live_again", function()
    load()
    die()
    die()
    eq(#written, 1)
    health = 200
    wait()
    health = 0
    die()
    eq(#written, 2)
end)

test("nobody_is_watched_after_they_left", function()
    load()
    die()
    source = 4
    handlers.playerDropped()
    wait()
    eq(#later, 0)
end)
