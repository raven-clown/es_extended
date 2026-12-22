local world

local function load()
    world = { time = 100000, handlers = {}, sent = {}, taken = 0 }
    GetGameTimer = function() return world.time end
    GetPlayerName = function() return "Player1" end
    GetResourceState = function() return "missing" end
    CreateThread = function() end
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    RegisterNetEvent = AddEventHandler
    TriggerClientEvent = function(name, _, token, reason) world.sent[#world.sent + 1] = { name:match(":(.+)"), token, reason } end
    exports = setmetatable({}, { __call = function() end })
    Config = {
        Items = { bandage = { duration = 5000 } },
        Hooks = {},
        FrameworkMessage = function(reason) return reason end,
        FrameworkUsable = function() end,
        FrameworkPlayer = function()
            return { removeItem = function() world.taken = world.taken + 1 return true end }
        end,
    }
    load_module("raven_lib/adapters/hooks.lua")
    load_module("raven_useitems/server/session.lua")
    UseEffects = { check = function() return nil, { src = 1 } end, apply = function() return true end }
    load_module("raven_useitems/server/main.lua")
end

local function fire(name, ...)
    source = 1
    world.handlers["raven_useitems:" .. name](...)
end

test("the_time_a_hook_takes_is_part_of_the_use", function()
    load()
    Config.Hooks.WillUse = function() world.time = world.time + 1000 end
    fire("begin", "bandage", 1)
    world.time = world.time + 4000
    fire("finish", 1)
    eq({ world.sent, world.taken }, { { { "done", 1 } }, 1 })
end)

test("a_use_that_ended_while_the_hook_waited_leaves_nothing_open", function()
    for _, how in ipairs({ "finish", "cancel" }) do
        load()
        Config.Hooks.WillUse = function()
            world.time = world.time + 6000
            fire(how, 1)
        end
        fire("begin", "bandage", 1)
        eq(world.taken, 0)
        world.sent = {}
        Config.Hooks.WillUse = nil
        world.time = world.time + 1000
        fire("begin", "bandage", 2)
        world.time = world.time + 5000
        fire("finish", 2)
        eq({ world.sent, world.taken }, { { { "done", 2 } }, 1 })
    end
end)
