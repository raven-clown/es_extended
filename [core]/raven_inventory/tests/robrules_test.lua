load_module("raven_inventory/lib/robrules.lua")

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
