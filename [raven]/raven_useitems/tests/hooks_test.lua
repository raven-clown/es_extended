Config = {}

local answer
local resources = {
    raven_core = {
        isItemGuarded = function(_, playerId)
            return answer(playerId)
        end,
    },
}
exports = setmetatable({}, { __index = function(_, name) return resources[name] end })

load_module("raven_useitems/config/functions/config.functions.server.lua")

test("a_revive_goes_to_raven_ambulance_when_it_runs", function()
    local sent, asked, started, worked = {}, {}, false, true
    Config.EventRoute = { revive = "other:revive" }
    GetResourceState = function(name) return started and name == "raven_ambulance" and "started" or "missing" end
    TriggerClientEvent = function(...) sent[#sent + 1] = { ... } end
    resources.raven_ambulance = { revive = function(_, playerId, options)
        asked[#asked + 1] = { playerId, options }
        return worked, "busy"
    end }
    eq(Config.Hooks.Revive(7, 1), nil)
    eq({ sent, #asked }, { { { "other:revive", 7 } }, 0 })
    started = true
    eq(Config.Hooks.Revive(7, 1), true)
    eq({ #sent, asked[1] }, { 1, { 7, { by = 1, how = "item" } } })
    worked = false
    eq(Config.Hooks.Revive(7, 1), false)
end)

test("guarded_player_is_refused", function()
    answer = function(playerId) return playerId == 4 end
    eq(Config.Hooks.ItemGuarded(4), true)
    eq(Config.Hooks.ItemGuarded(5), false)
end)

test("only_true_counts_as_guarded", function()
    answer = function() return "yes" end
    eq(Config.Hooks.ItemGuarded(1), false)
end)

test("erroring_core_does_not_block", function()
    answer = function() error("boom") end
    eq(Config.Hooks.ItemGuarded(1), false)
end)

test("missing_core_does_not_block", function()
    local saved = resources.raven_core
    resources.raven_core = nil
    eq(Config.Hooks.ItemGuarded(1), false)
    resources.raven_core = {}
    eq(Config.Hooks.ItemGuarded(1), false)
    resources.raven_core = saved
end)
