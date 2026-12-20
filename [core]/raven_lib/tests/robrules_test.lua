load_module("raven_lib/shared/domain/robrules.lua")

local function hash(name)
    return "h:" .. string.upper(name)
end

local function ctx(over)
    local c = {
        enabled = true,
        job = "unemployed",
        jobs = RobRules.set({ "unemployed", "offpolice" }),
        weapon = hash("WEAPON_KNIFE"),
        weapons = RobRules.hashes({ "weapon_knife", "WEAPON_BAT" }, hash),
        robberDown = false,
        robberInVehicle = false,
        targetInVehicle = false,
        distance = 1.0,
        maxDistance = 1.5,
        targetHelpless = true,
        targetBusy = false,
        inZone = false,
        cooling = false,
    }
    for k, v in pairs(over or {}) do
        c[k] = v
    end
    return c
end

local function reason(over)
    local ok, why = RobRules.canStart(ctx(over))
    return ok and "ok" or why
end

test("a_robber_with_an_allowed_job_and_weapon_next_to_a_helpless_target_may_rob", function()
    eq(reason(), "ok")
end)

test("each_rule_refuses_with_its_own_reason", function()
    eq(reason({ enabled = false }), "rob_off")
    eq(reason({ robberDown = true }), "rob_refused")
    eq(reason({ job = "police" }), "rob_job")
    eq(reason({ weapon = hash("WEAPON_PISTOL") }), "rob_weapon")
    eq(reason({ weapon = 0 }), "rob_weapon")
    eq(reason({ inZone = true }), "rob_zone")
    eq(reason({ robberInVehicle = true }), "rob_vehicle")
    eq(reason({ targetInVehicle = true }), "rob_vehicle")
    eq(reason({ distance = 1.6 }), "no_player_near")
    eq(reason({ targetHelpless = false }), "rob_not_helpless")
    eq(reason({ targetBusy = true }), "search_busy")
    eq(reason({ cooling = true }), "rob_cooldown")
end)

test("a_target_robbed_moments_ago_is_refused_before_their_hands_are_checked", function()
    eq(reason({ cooling = true, targetHelpless = false }), "rob_cooldown")
end)

test("cooldown_runs_for_the_configured_seconds_after_a_robbery_ends", function()
    eq(RobRules.cooling(10000, 10000, 60), true)
    eq(RobRules.cooling(10000, 69999, 60), true)
    eq(RobRules.cooling(10000, 70000, 60), false)
    eq(RobRules.cooling(nil, 10000, 60), false)
    eq(RobRules.cooling(10000, 10001, 0), false)
    eq(RobRules.cooling(10000, 10001, nil), false)
end)

test("jobs_false_lets_any_job_rob", function()
    eq(reason({ jobs = false, job = "police" }), "ok")
end)

test("weapon_names_match_in_any_case", function()
    eq(reason({ weapon = hash("WEAPON_BAT") }), "ok")
    eq(RobRules.hashes(nil, hash), {})
end)

test("zones_cover_points_inside_their_radius", function()
    local zones = { { coords = { x = 0, y = 0, z = 0 }, radius = 10.0 } }
    eq(RobRules.inZone(zones, { x = 3, y = 4, z = 0 }), true)
    eq(RobRules.inZone(zones, { x = 30, y = 0, z = 0 }), false)
    eq(RobRules.inZone(nil, { x = 0, y = 0, z = 0 }), false)
end)

test("finishing_needs_the_full_duration_with_a_little_slack", function()
    eq(RobRules.finished(1000, 7700, 7000), true)
    eq(RobRules.finished(1000, 5000, 7000), false)
end)

test("a_hook_that_answers_is_passed_through", function()
    eq(RobRules.call(function(a, b) return a + b end, false, 2, 3), 5)
    eq(RobRules.call(function() return nil end, false), nil)
    eq(RobRules.call(function() return true end, false), true)
end)

test("a_hook_that_throws_or_is_missing_gives_the_fallback_and_the_error", function()
    local value, err = RobRules.call(function() error("boom", 0) end, false)
    eq(value, false)
    eq(err, "boom")
    value, err = RobRules.call(nil, false)
    eq(value, false)
    eq(err ~= nil, true)
end)

test("a_failing_entry_does_not_stop_the_sweep", function()
    local seen, failed = {}, {}
    RobRules.sweep({ a = 1, b = 2, c = 3 }, function(k)
        if k == "b" then
            error("bad", 0)
        end
        seen[k] = true
    end, function(k, v, err)
        failed[k] = { v, err }
    end)
    eq(seen, { a = true, c = true })
    eq(failed, { b = { 2, "bad" } })
end)

test("a_sweep_survives_a_failing_error_handler_and_entries_removed_on_the_way", function()
    local list, seen = { a = 1, b = 2, c = 3 }, 0
    RobRules.sweep(list, function(k)
        list[k] = nil
        seen = seen + 1
        error("bad", 0)
    end, function()
        error("worse", 0)
    end)
    eq(seen, 3)
    eq(list, {})
    RobRules.sweep({ a = 1 }, function() error("bad", 0) end)
end)

test("hands_up_or_a_police_or_rob_search_locks_but_an_admin_search_does_not", function()
    eq(RobRules.locked(false, nil, nil, 5), false)
    eq(RobRules.locked(true, nil, nil, 5), true)
    eq(RobRules.locked(false, 9, { target = 5, mode = "job" }, 5), true)
    eq(RobRules.locked(false, 9, { target = 5, mode = "rob" }, 5), true)
    eq(RobRules.locked(false, 9, nil, 5), true)
    eq(RobRules.locked(false, 9, { target = 5, mode = "admin", admin = true }, 5), false)
    eq(RobRules.locked(true, 9, { target = 5, mode = "admin", admin = true }, 5), true)
    eq(RobRules.locked(false, 9, { target = 6, mode = "admin", admin = true }, 5), true)
end)
