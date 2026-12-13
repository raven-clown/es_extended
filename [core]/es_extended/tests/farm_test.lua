local now = 1000
local flags = {}
local exported = {}
local handlers = {}
local positions = {}
local buckets = {}
local invoking = nil

Core = {
    Flag = function(playerId, reason, detail)
        flags[#flags + 1] = { id = playerId, reason = reason, detail = detail }
    end,
}
GetGameTimer = function() return now end
GetPlayerPed = function(playerId) return positions[playerId] and playerId or 0 end
GetEntityCoords = function(playerId) return positions[playerId] end
GetPlayerRoutingBucket = function(playerId) return buckets[playerId] or 0 end
GetInvokingResource = function() return invoking end
local states = {}
GetResourceState = function(name) return states[name] or "missing" end
exports = function(name, fn) exported[name] = fn end
AddEventHandler = function(name, fn) handlers[name] = fn end

local function at(playerId, x, y, z)
    positions[playerId] = { x = x, y = y or 0.0, z = z or 0.0 }
end

local function boot(farmSettings, enabled)
    flags, exported, handlers = {}, {}, {}
    Config = { AntiCheat = { Enabled = enabled, Farm = farmSettings } }
    load_module("[core]/es_extended/server/modules/farm.lua")
end

boot()

exported.registerFarm("wood", { duration = 5000, points = { { x = 0.0, y = 0.0, z = 0.0 }, { x = 100.0, y = 0.0, z = 0.0 } }, radius = 3.0 })

test("a_round_claimed_on_time_at_the_spot_pays_once", function()
    flags = {}
    at(1, 1.0)
    eq(exported.startFarm(1, "wood"), true)
    now = now + 5000
    eq(exported.claimFarm(1, "wood"), true)
    local ok, reason = exported.claimFarm(1, "wood")
    eq({ ok, reason }, { false, "none" })
    eq(#flags, 0, "a repeat right after a claim is not flagged")
end)

test("claims_without_a_start_are_flagged_only_after_the_boot_grace", function()
    flags = {}
    eq({ exported.claimFarm(3, "wood") }, { false, "none" })
    eq(#flags, 0, "rounds lost to a restart")
    now = now + 120001
    eq({ exported.claimFarm(3, "wood") }, { false, "none" })
    eq(flags[1].reason, "farmUnstarted")
end)

test("a_repeat_claim_is_flagged_once_the_window_is_over", function()
    flags = {}
    at(1, 1.0)
    exported.startFarm(1, "wood")
    now = now + 5000
    eq(exported.claimFarm(1, "wood"), true)
    now = now + 9000
    exported.claimFarm(1, "wood")
    eq(#flags, 0)
    now = now + 2000
    exported.claimFarm(1, "wood")
    eq(flags[1].reason, "farmUnstarted")
end)

test("an_early_claim_is_refused_and_logged_and_the_round_keeps_running", function()
    flags = {}
    at(1, 1.0)
    exported.startFarm(1, "wood")
    now = now + 1000
    local ok, reason, remaining = exported.claimFarm(1, "wood")
    eq({ ok, reason, remaining }, { false, "early", 4000 })
    eq(flags[1].reason, "farmEarly")
    eq(flags[1].detail, "wood after 1000 ms of 5000 ms")
    eq(exported.getFarmRemaining(1, "wood"), 4000)
    now = now + 3800
    eq(exported.claimFarm(1, "wood"), true, "inside the slack")
end)

test("start_and_claim_away_from_the_spot_are_refused", function()
    flags = {}
    at(1, 50.0)
    local ok, reason = exported.startFarm(1, "wood")
    eq({ ok, reason }, { false, "far" })
    eq(flags[1].reason, "farmFar")
    eq(flags[1].detail, "wood start, 50.0 m from the spot")
    at(1, 99.0)
    eq(exported.startFarm(1, "wood"), true, "the second spot")
    now = now + 5000
    at(1, 1.0)
    ok, reason = exported.claimFarm(1, "wood")
    eq({ ok, reason }, { false, "far" }, "claimed at the other spot")
    eq(flags[2].detail, "wood claim, 99.0 m from the spot")
    eq(exported.claimFarm(1, "wood"), false, "the round is gone")
end)

test("a_round_left_too_long_runs_out", function()
    at(1, 0.0)
    exported.startFarm(1, "wood")
    now = now + 5000 + 60001
    local ok, reason = exported.claimFarm(1, "wood")
    eq({ ok, reason }, { false, "expired" })
end)

test("changing_dimension_or_leaving_voids_the_round", function()
    at(1, 0.0)
    exported.startFarm(1, "wood")
    buckets[1] = 5
    now = now + 5000
    local ok, reason = exported.claimFarm(1, "wood")
    eq({ ok, reason }, { false, "bucket" })
    buckets[1] = nil
    exported.startFarm(1, "wood")
    source = 1
    handlers.playerDropped()
    now = now + 5000
    eq({ exported.claimFarm(1, "wood") }, { false, "none" })
end)

test("starting_a_round_cancels_the_other_rounds", function()
    exported.registerFarm("stone", { duration = 1000, coords = { x = 0.0, y = 0.0, z = 0.0 } })
    at(1, 0.0)
    exported.startFarm(1, "wood")
    exported.startFarm(1, "stone")
    now = now + 5000
    eq({ exported.claimFarm(1, "wood") }, { false, "none" })
    eq(exported.claimFarm(1, "stone"), true)
end)

test("restarting_does_not_shorten_the_round", function()
    at(1, 0.0)
    exported.startFarm(1, "wood")
    now = now + 4000
    exported.startFarm(1, "wood")
    now = now + 1000
    eq({ exported.claimFarm(1, "wood") }, { false, "early", 4000 })
end)

test("one_off_rounds_and_rounds_without_a_spot", function()
    at(2, 500.0)
    eq(exported.startFarm(2, "craft", { duration = 2000 }), true)
    now = now + 2000
    eq(exported.claimFarm(2, "craft"), true)
    eq({ exported.startFarm(2, "craft", { duration = 2000, coords = { x = 0.0, y = 0.0, z = 0.0 } }) }, { false, "far" })
    eq({ exported.startFarm(2, "nothing") }, { false, "unknown" })
end)

test("bad_input_is_refused", function()
    eq(exported.registerFarm("", { duration = 1 }), false)
    eq(exported.registerFarm("x", { duration = -1 }), false)
    eq(exported.registerFarm("x", { duration = 1, points = {} }), false)
    eq(exported.registerFarm("x", { duration = 1, points = { { x = 1.0 } } }), false)
    eq(exported.registerFarm("x", "fast"), false)
    eq({ exported.startFarm(nil, "wood") }, { false, "bad" })
    eq({ exported.startFarm(1, "wood", { duration = "x" }) }, { false, "bad" })
    eq({ exported.startFarm(9, "craft", { duration = 1 }) }, { false, "offline" })
    eq({ exported.claimFarm(1, 5) }, { false, "bad" })
    eq(exported.getFarmRemaining(nil, "wood"), nil)
end)

test("farms_of_a_stopped_resource_are_removed", function()
    invoking = "lumber"
    exported.registerFarm("lumber:oak", { duration = 1000 })
    invoking = nil
    at(1, 0.0)
    handlers.onResourceStop("other")
    eq(exported.startFarm(1, "lumber:oak"), true)
    handlers.onResourceStop("lumber")
    eq({ exported.startFarm(1, "lumber:oak") }, { false, "unknown" })
end)

test("a_resource_only_replaces_and_cancels_its_own_rounds", function()
    invoking = "lumber"
    exported.registerFarm("lumber:pine", { duration = 1000 })
    invoking = "mining"
    exported.registerFarm("mining:rock", { duration = 1000 })
    at(4, 0.0)
    invoking = "lumber"
    exported.startFarm(4, "lumber:pine")
    invoking = "mining"
    exported.startFarm(4, "mining:rock")
    exported.cancelFarm(4)
    invoking = "lumber"
    now = now + 1000
    eq(exported.claimFarm(4, "lumber:pine"), true)
    eq({ exported.claimFarm(4, "mining:rock") }, { false, "none" })
    invoking = nil
end)

test("a_name_owned_by_a_running_resource_cannot_be_taken", function()
    states.lumber = "started"
    invoking = "lumber"
    eq(exported.registerFarm("shared", { duration = 1000 }), true)
    eq(exported.registerFarm("shared", { duration = 2000 }), true, "the owner may update it")
    invoking = "thief"
    eq(exported.registerFarm("shared", { duration = 1 }), false)
    states.lumber = "stopped"
    eq(exported.registerFarm("shared", { duration = 1 }), true)
    invoking = nil
    states.lumber = nil
end)

test("a_stopped_resource_leaves_no_rounds_behind", function()
    invoking = "quarry"
    exported.registerFarm("quarry:a", { duration = 1000 })
    at(5, 0.0)
    exported.startFarm(5, "quarry:a")
    handlers.onResourceStop("quarry")
    invoking = nil
    eq(exported.getFarmRemaining(5, "quarry:a"), nil)
end)

test("anti_cheat_off_refuses_without_flags", function()
    boot(nil, false)
    exported.registerFarm("wood", { duration = 5000, coords = { x = 0.0, y = 0.0, z = 0.0 } })
    at(1, 50.0)
    eq({ exported.startFarm(1, "wood") }, { false, "far" })
    eq(#flags, 0)
end)

test("log_switches_silence_refusals_but_still_refuse", function()
    boot({ Log = { farmEarly = false, farmUnstarted = false } })
    exported.registerFarm("wood", { duration = 5000, coords = { x = 0.0, y = 0.0, z = 0.0 } })
    at(1, 0.0)
    exported.startFarm(1, "wood")
    eq({ exported.claimFarm(1, "wood") }, { false, "early", 5000 })
    exported.cancelFarm(1, "wood")
    eq({ exported.claimFarm(1, "wood") }, { false, "none" })
    eq(#flags, 0)
end)
