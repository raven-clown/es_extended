Core = {}
Config = {}

local states = {}
GetResourceState = function(name) return states[name] or "missing" end

local locked = {}
local calls = 0
local resources = {
    raven_inventory = {
        isLocked = function(_, playerId)
            calls = calls + 1
            return locked[playerId] == true
        end,
    },
    broken_guard = {
        isLocked = function()
            calls = calls + 1
            error("boom")
        end,
    },
    other_guard = {
        busy = function(_, playerId)
            calls = calls + 1
            return playerId == 9
        end,
    },
}
local registered = {}
exports = setmetatable({}, {
    __index = function(_, name) return resources[name] or {} end,
    __call = function(_, name, fn) registered[name] = fn end,
})

load_module("es_extended/server/modules/itemguards.lua")

local function reset(guards)
    Config.ItemGuards = guards
    states = {}
    locked = {}
    calls = 0
end

test("locked_player_is_refused_when_guard_started", function()
    reset({ { resource = "raven_inventory", export = "isLocked" } })
    states.raven_inventory = "started"
    locked[1] = true
    eq(Core.ItemGuarded(1), true)
    eq(Core.ItemGuarded(2), false)
end)

test("stopped_guard_is_not_asked", function()
    reset({ { resource = "raven_inventory", export = "isLocked" } })
    states.raven_inventory = "stopped"
    locked[1] = true
    eq(Core.ItemGuarded(1), false)
    eq(calls, 0)
end)

test("missing_guard_is_not_asked", function()
    reset({ { resource = "raven_inventory", export = "isLocked" } })
    locked[1] = true
    eq(Core.ItemGuarded(1), false)
    eq(calls, 0)
end)

test("false_answer_allows", function()
    reset({ { resource = "raven_inventory", export = "isLocked" } })
    states.raven_inventory = "started"
    eq(Core.ItemGuarded(5), false)
    eq(calls, 1)
end)

test("erroring_guard_does_not_block", function()
    reset({ { resource = "broken_guard", export = "isLocked" } })
    states.broken_guard = "started"
    eq(Core.ItemGuarded(1), false)
    eq(calls, 1)
end)

test("missing_export_does_not_block", function()
    reset({ { resource = "raven_inventory", export = "nope" } })
    states.raven_inventory = "started"
    eq(Core.ItemGuarded(1), false)
end)

test("erroring_guard_does_not_hide_a_later_lock", function()
    reset({
        { resource = "broken_guard", export = "isLocked" },
        { resource = "other_guard", export = "busy" },
    })
    states.broken_guard = "started"
    states.other_guard = "started"
    eq(Core.ItemGuarded(9), true)
    eq(Core.ItemGuarded(3), false)
end)

test("only_true_counts_as_locked", function()
    resources.truthy = { isLocked = function() return "yes" end }
    reset({ { resource = "truthy", export = "isLocked" } })
    states.truthy = "started"
    eq(Core.ItemGuarded(1), false)
end)

test("empty_or_bad_config_allows", function()
    reset(nil)
    eq(Core.ItemGuarded(1), false)
    reset({})
    eq(Core.ItemGuarded(1), false)
    reset({ "raven_inventory", { resource = 5, export = "isLocked" }, { resource = "raven_inventory" } })
    states.raven_inventory = "started"
    locked[1] = true
    eq(Core.ItemGuarded(1), false)
    eq(calls, 0)
end)

test("is_item_guarded_export_returns_a_boolean", function()
    reset({ { resource = "raven_inventory", export = "isLocked" } })
    states.raven_inventory = "started"
    locked[1] = true
    local fn = registered.isItemGuarded
    eq(type(fn), "function")
    eq(fn(1), true)
    eq(fn("1"), true)
    eq(fn(2), false)
    eq(fn(nil), false)
    eq(fn("x"), false)
    reset(nil)
    eq(fn(1), false)
end)
