local Logic = load_module("[raven]/raven_alljob/shared/logic.lua")

local curve = { max = 30, base = 100, growth = 1.5 }

local function fixed(values)
    local i = 0
    return function(lo, hi)
        i = i + 1
        local v = values[i]
        if v == nil then
            return lo
        end
        return math.max(lo, math.min(hi, v))
    end
end

test("need_grows_with_level_and_is_zero_at_max", function()
    eq(Logic.need(1, curve), 100)
    eq(Logic.need(4, curve), 800)
    eq(Logic.need(9, curve), 2700)
    eq(Logic.need(30, curve), 0)
    eq(Logic.need(31, curve), 0)
end)

test("total_for_sums_every_step_below", function()
    eq(Logic.totalFor(1, curve), 0)
    eq(Logic.totalFor(2, curve), 100)
    eq(Logic.totalFor(3, curve), 100 + 283)
    eq(Logic.totalFor(99, curve), Logic.totalFor(30, curve))
end)

test("level_of_returns_level_progress_and_need", function()
    eq({ Logic.levelOf(0, curve) }, { 1, 0, 100 })
    eq({ Logic.levelOf(99, curve) }, { 1, 99, 100 })
    eq({ Logic.levelOf(100, curve) }, { 2, 0, 283 })
    eq({ Logic.levelOf(450, curve) }, { 3, 67, 520 })
    eq({ Logic.levelOf(-5, curve) }, { 1, 0, 100 })
    eq({ Logic.levelOf("x", curve) }, { 1, 0, 100 })
end)

test("levels_switched_off_keep_everyone_at_level_one", function()
    local off = { enabled = false, max = 30, base = 100, growth = 1.5 }
    eq(Logic.levelsOn(curve), true)
    eq(Logic.levelsOn(off), false)
    eq({ Logic.levelOf(0, off) }, { 1, 0, 0 })
    eq({ Logic.levelOf(99999, off) }, { 1, 0, 0 })
    eq({ Logic.addXp(40, 50, off) }, { 40, 1, 1, 0 })
    local job = { vip = true, requires = { sea = 10 } }
    eq({ Logic.gate(job, { vip = true, levels = false }) }, { true, {} })
    eq({ Logic.gate(job, { vip = false, levels = false }) }, { false, { { kind = "vip" } } })
end)

test("gate_asks_for_every_needed_item", function()
    local job = { needs = { "rod", "bait" } }
    local held = function(set)
        return function(name)
            return set[name] == true
        end
    end
    eq({ Logic.gate(job, { has = held({ rod = true, bait = true }) }) }, { true, {} })
    eq({ Logic.gate(job, { has = held({ rod = true }) }) }, { false, { { kind = "item", item = "bait" } } })
    eq({ Logic.gate(job, {}) }, { false, { { kind = "item", item = "rod" }, { kind = "item", item = "bait" } } })
    eq({ Logic.gate({ needs = {} }, {}) }, { true, {} })
    eq({ Logic.gate({ needs = { { item = "torch", breaks = 5 } } }, { has = held({ torch = true }) }) }, { true, {} })
end)

test("need_list_reads_names_and_break_chances", function()
    eq(Logic.needList({ "rod", { item = "torch", breaks = 5 }, { item = "saw", breaks = 250 }, { breaks = 3 }, 7 }), {
        { item = "rod", breaks = 0 },
        { item = "torch", breaks = 5 },
        { item = "saw", breaks = 100 },
    })
    eq(Logic.needList(nil), {})
end)

test("wear_breaks_items_by_their_chance", function()
    local needs = { "rod", { item = "torch", breaks = 5 }, { item = "saw", breaks = 50 } }
    eq(Logic.wear(needs, fixed({ 5, 51 })), { "torch" })
    eq(Logic.wear(needs, fixed({ 6, 50 })), { "saw" })
    eq(Logic.wear(needs, fixed({ 100, 100 })), {})
    eq(Logic.wear({ "rod" }, fixed({})), {})
end)

test("level_of_stops_at_max", function()
    local top = Logic.totalFor(30, curve)
    eq({ Logic.levelOf(top, curve) }, { 30, 0, 0 })
    eq({ Logic.levelOf(top * 5, curve) }, { 30, 0, 0 })
end)

test("level_of_and_total_for_agree_on_every_level", function()
    for level = 1, 30 do
        eq((Logic.levelOf(Logic.totalFor(level, curve), curve)), level, "level " .. level)
        if level > 1 then
            eq((Logic.levelOf(Logic.totalFor(level, curve) - 1, curve)), level - 1, "below " .. level)
        end
    end
end)

test("add_xp_reports_levels_and_caps_at_max", function()
    eq({ Logic.addXp(90, 10, curve) }, { 100, 1, 2, 10 })
    eq({ Logic.addXp(0, 50, curve) }, { 50, 1, 1, 50 })
    local top = Logic.totalFor(30, curve)
    eq({ Logic.addXp(top - 5, 50, curve) }, { top, 29, 30, 5 })
    eq({ Logic.addXp(top, 50, curve) }, { top, 30, 30, 0 })
    eq({ Logic.addXp(10, -50, curve) }, { 10, 1, 1, 0 })
end)

test("perks_stack_from_lower_levels", function()
    local list = {
        { level = 10, speed = 0.85, chance = 10 },
        { level = 1, speed = 1.0, yield = 0, chance = 0 },
        { level = 5, speed = 0.9 },
        { level = 20, yield = 1 },
    }
    local function pick(p)
        return { speed = p.speed, yield = p.yield, chance = p.chance }
    end
    eq(pick(Logic.perks(list, 1)), { speed = 1.0, yield = 0, chance = 0 })
    eq(pick(Logic.perks(list, 7)), { speed = 0.9, yield = 0, chance = 0 })
    eq(pick(Logic.perks(list, 12)), { speed = 0.85, yield = 0, chance = 10 })
    eq(pick(Logic.perks(list, 25)), { speed = 0.85, yield = 1, chance = 10 })
    eq(Logic.perks(nil, 25), { speed = 1.0, yield = 0, chance = 0, chanceCount = 1, limit = 0, move = 1.0, sprint = 1.0 })
end)

test("perks_carry_custom_keys_for_other_scripts", function()
    local list = { { level = 1, sell = 1.0 }, { level = 10, sell = 1.1 }, { level = 20, sell = 1.25, limit = 5 } }
    eq(Logic.perks(list, 9).sell, 1.0)
    eq(Logic.perks(list, 10).sell, 1.1)
    eq(Logic.perks(list, 20).sell, 1.25)
    eq(Logic.perks(list, 20).limit, 5)
    eq(Logic.perks(list, 20).level, nil)
end)

test("perk_movement_is_clamped_to_safe_values", function()
    local p = Logic.perks({ { level = 1, move = 3.0, sprint = 9.0 } }, 1)
    eq(p.move, 1.15)
    eq(p.sprint, 1.49)
    p = Logic.perks({ { level = 1, move = 0.2, sprint = "x" } }, 1)
    eq(p.move, 1.0)
    eq(p.sprint, 1.0)
end)

test("limit_perk_raises_a_limited_item_only", function()
    eq(Logic.limitWith({ weight = 1, limit = 40 }, { limit = 5 }).limit, 45)
    eq(Logic.limitWith({ weight = 1, limit = -1 }, { limit = 5 }).limit, -1)
    eq(Logic.limitWith({ weight = 1 }, { limit = 5 }).limit, nil)
    eq(Logic.limitWith({ weight = 1, limit = 40 }, { limit = 0 }).limit, 40)
    eq(Logic.limitWith(nil, { limit = 5 }), nil)
    eq(Logic.fit(10, Logic.limitWith({ weight = 0, limit = 40 }, { limit = 5 }), 40, 0, 24), 5)
end)

test("jobs_share_a_level_through_their_track", function()
    eq(Logic.trackOf({ id = "crab", track = "sea" }), "sea")
    eq(Logic.trackOf({ id = "mine" }), "mine")
end)

test("chance_can_give_more_than_one_extra", function()
    local job = { amount = 1 }
    eq(Logic.amount(job, nil, { yield = 0, chance = 20, chanceCount = 3 }, 1, function(lo) return lo end), 4)
end)

test("duration_applies_speed_with_a_floor", function()
    eq(Logic.duration(2000, { speed = 0.85 }, 800), 1700)
    eq(Logic.duration(2000, { speed = 0.1 }, 800), 800)
    eq(Logic.duration(nil, nil, 0), 2000)
end)

test("gate_needs_vip_card_when_job_asks_for_it", function()
    local job = { vip = true }
    eq({ Logic.gate(job, { vip = true, levels = {} }) }, { true, {} })
    eq({ Logic.gate(job, { vip = false, levels = {} }) }, { false, { { kind = "vip" } } })
    eq((Logic.gate({ vip = false }, { vip = false })), true)
end)

test("gate_needs_levels_in_other_jobs", function()
    local job = { vip = true, requires = { shrimp = 10, mine = 5 } }
    local ok, reasons = Logic.gate(job, { vip = true, levels = { shrimp = 10, mine = 3 } })
    eq(ok, false)
    eq(reasons, { { kind = "level", job = "mine", level = 5, have = 3 } })
    eq((Logic.gate(job, { vip = true, levels = { shrimp = 12, mine = 5 } })), true)
end)

test("gate_lists_every_missing_requirement_in_a_stable_order", function()
    local job = { vip = true, requires = { shrimp = 10, crab = 2 } }
    local ok, reasons = Logic.gate(job, { vip = false, levels = {} })
    eq(ok, false)
    eq(reasons, {
        { kind = "vip" },
        { kind = "level", job = "crab", level = 2, have = 1 },
        { kind = "level", job = "shrimp", level = 10, have = 1 },
    })
end)

test("points_open_by_level", function()
    eq(Logic.unlockedPoint({ level = 1 }, 1), true)
    eq(Logic.unlockedPoint({ level = 10 }, 9), false)
    eq(Logic.unlockedPoint({ level = 10 }, 10), true)
    eq(Logic.unlockedPoint(nil, 30), false)
end)

test("point_cooldown_blocks_until_respawn", function()
    local cool = {}
    eq(Logic.ready(cool, 3, 1000), true)
    eq(Logic.use(cool, 3, 1000, 15000), 16000)
    eq(Logic.ready(cool, 3, 15999), false)
    eq(Logic.ready(cool, 3, 16000), true)
    eq(Logic.ready(cool, 4, 1000), true)
end)

test("gap_limits_rapid_requests", function()
    local store = {}
    eq(Logic.limited(store, 1, 1000, 300), false)
    eq(Logic.limited(store, 1, 1200, 300), true)
    eq(Logic.limited(store, 1, 1300, 300), false)
    eq(Logic.limited(store, 2, 1300, 300), false)
end)

test("one_gather_at_a_time", function()
    local pending = {}
    local p = Logic.begin(pending, 1, { token = 1, duration = 2000 }, 0, 8000)
    eq(p.at, 0)
    eq({ Logic.begin(pending, 1, { token = 2, duration = 2000 }, 500, 8000) }, { nil, "busy" })
    eq(Logic.begin(pending, 1, { token = 3, duration = 2000 }, 10001, 8000).token, 3)
end)

test("finish_before_the_time_is_refused", function()
    local pending = {}
    Logic.begin(pending, 1, { token = 7, duration = 2000 }, 1000, 8000)
    local p, why = Logic.finish(pending, 1, 7, 2500, 300, 8000)
    eq(p, nil)
    eq(why, "early")
    eq(pending[1], nil)
end)

test("finish_inside_grace_is_accepted", function()
    local pending = {}
    Logic.begin(pending, 1, { token = 7, duration = 2000, point = 4 }, 1000, 8000)
    eq(Logic.finish(pending, 1, 7, 2750, 300, 8000).point, 4)
end)

test("finish_too_late_or_with_a_wrong_token_is_refused", function()
    local pending = {}
    Logic.begin(pending, 1, { token = 7, duration = 2000 }, 0, 8000)
    eq({ Logic.finish(pending, 1, 8, 2000, 300, 8000) }, { nil, "none" })
    eq(pending[1].token, 7)
    eq(select(2, Logic.finish(pending, 1, 7, 10001, 300, 8000)), "late")
end)

test("roll_accepts_ranges_numbers_and_bad_input", function()
    eq(Logic.roll(3, fixed({})), 3)
    eq(Logic.roll({ 1, 2 }, fixed({ 2 })), 2)
    eq(Logic.roll({ min = 2, max = 4 }, fixed({ 9 })), 4)
    eq(Logic.roll({ 5, 1 }, fixed({ 0 })), 1)
    eq(Logic.roll(nil, fixed({})), 1)
end)

test("amount_adds_perk_and_spot_yield_then_boost", function()
    local job = { amount = { 1, 2 } }
    eq(Logic.amount(job, { yield = 0 }, { yield = 0, chance = 0 }, 1, fixed({ 1 })), 1)
    eq(Logic.amount(job, { yield = 1 }, { yield = 1, chance = 0 }, 1, fixed({ 2 })), 4)
    eq(Logic.amount(job, { yield = 0 }, { yield = 0, chance = 25 }, 1, fixed({ 1, 25 })), 2)
    eq(Logic.amount(job, { yield = 0 }, { yield = 0, chance = 25 }, 1, fixed({ 1, 26 })), 1)
    eq(Logic.amount(job, nil, { yield = 0, chance = 0 }, 2, fixed({ 2 })), 4)
    eq(Logic.amount({ amount = 0 }, nil, { yield = 1, chance = 0 }, 2, fixed({})), 0)
end)

test("boost_takes_the_highest_held_multiplier", function()
    local boosters = { { item = "card_x2", multiplier = 2 }, { item = "card_x3", multiplier = 3 } }
    eq(Logic.boost(boosters, function() return false end), 1)
    eq(Logic.boost(boosters, function(name) return name == "card_x2" end), 2)
    eq(Logic.boost(boosters, function() return true end), 3)
    eq(Logic.boost(nil, function() return true end), 1)
end)

test("bonus_rolls_each_entry_by_chance", function()
    local list = { { item = "coin_exp", amount = 1, chance = 50 }, { item = "gem", amount = { 1, 3 }, chance = 10 } }
    eq(Logic.bonus(list, fixed({ 50, 11 })), { { item = "coin_exp", count = 1 } })
    eq(Logic.bonus(list, fixed({ 51, 10, 3 })), { { item = "gem", count = 3 } })
    eq(Logic.bonus(nil, fixed({})), {})
end)

test("fit_respects_weight_and_limit", function()
    eq(Logic.fit(5, { weight = 1 }, 0, 20, 24), 4)
    eq(Logic.fit(5, { weight = 0 }, 0, 99, 24), 5)
    eq(Logic.fit(5, { weight = 0, limit = 10 }, 8, 0, 24), 2)
    eq(Logic.fit(5, { weight = 2, limit = -1 }, 0, 24, 24), 0)
    eq(Logic.fit(5, nil, 0, 0, 24), 0)
end)

test("trunk_room_by_count_and_by_weight", function()
    eq(Logic.trunkRoom({ used = 48, capacity = 50, mode = "count" }, { weight = 3 }), 2)
    eq(Logic.trunkRoom({ used = 40, capacity = 50, mode = "weight" }, { weight = 3 }), 3)
    eq(Logic.trunkRoom({ used = 40, capacity = 50, mode = "weight" }, { weight = 0 }), math.huge)
    eq(Logic.trunkRoom({ used = 50, capacity = 50, mode = "count" }, { weight = 1 }), 0)
    eq(Logic.trunkRoom({ used = 0, capacity = 0, mode = "count" }, { weight = 1 }), 0)
    eq(Logic.trunkRoom(nil, { weight = 1 }), 0)
end)

test("split_fills_the_trunk_first", function()
    eq(Logic.split(3, 10, 10), { trunk = 3, player = 0, lost = 0 })
end)

test("split_falls_back_to_the_player_when_the_trunk_is_full", function()
    eq(Logic.split(3, 0, 10), { trunk = 0, player = 3, lost = 0 })
    eq(Logic.split(3, 1, 10), { trunk = 1, player = 2, lost = 0 })
end)

test("split_reports_what_fits_nowhere", function()
    eq(Logic.split(3, 1, 1), { trunk = 1, player = 1, lost = 1 })
    eq(Logic.split(3, 0, 0), { trunk = 0, player = 0, lost = 3 })
    eq(Logic.split(4, math.huge, 0), { trunk = 4, player = 0, lost = 0 })
end)

test("trunk_status_shows_fill_or_full", function()
    eq(Logic.trunkStatus("linked", { used = 20, capacity = 50, mode = "count" }, "ABC 123"),
        { state = "linked", plate = "ABC 123", used = 20, capacity = 50, mode = "count", full = false })
    eq(Logic.trunkStatus("linked", { used = 60, capacity = 50, mode = "weight" }, "X").full, true)
    eq(Logic.trunkStatus("linked", { used = 60, capacity = 50, mode = "weight" }, "X").used, 50)
    eq(Logic.trunkStatus("none"), { state = "none" })
    eq(Logic.trunkStatus("off", { used = 1, capacity = 5 }), { state = "off" })
end)

test("trunk_condition_hook_must_return_true", function()
    eq(Logic.canTrunk(function() return true end), true)
    eq(Logic.canTrunk(function() return 1 end), false)
    eq(Logic.canTrunk(function() return false end), false)
    eq(Logic.canTrunk(function() error("broken hook") end), false)
    eq(Logic.canTrunk(nil), false)
end)

test("trunk_condition_hook_gets_its_arguments", function()
    local seen
    Logic.canTrunk(function(a, b, c) seen = { a, b, c } return true end, "x", "mine", { vip = true })
    eq(seen, { "x", "mine", { vip = true } })
end)

test("within2d_ignores_height", function()
    eq(Logic.within2d({ x = 0, y = 0, z = 0 }, { x = 3, y = 4, z = 90 }, 5), true)
    eq(Logic.within2d({ x = 0, y = 0 }, { x = 3, y = 4.1 }, 5), false)
end)

local function hash(name)
    return "h:" .. string.lower(name)
end

test("trunk_setup_modes", function()
    eq(Logic.trunkSetup({}, { mode = "nearby" }), { mode = "nearby", nearby = true, garage = false, rules = {} })
    eq(Logic.trunkSetup({}, { mode = "garage" }).garage, true)
    eq(Logic.trunkSetup({}, { mode = "garage" }).nearby, false)
    local both = Logic.trunkSetup({}, { mode = "both" })
    eq(both.nearby and both.garage, true)
    eq(Logic.trunkSetup({}, {}).mode, "nearby")
    eq(Logic.trunkSetup({}, { mode = false }), nil)
    eq(Logic.trunkSetup({}, { mode = "nope" }), nil)
    eq(Logic.trunkSetup({ trunk = false }, { mode = "both" }), nil)
end)

test("trunk_setup_job_overrides_mode_and_rules", function()
    local cfg = { mode = "nearby", rules = { vip = true, car = true } }
    local s = Logic.trunkSetup({ trunk = { mode = "garage", rules = { car = false, boat = true } } }, cfg)
    eq(s.mode, "garage")
    eq(s.rules, { vip = true, boat = true })
    eq(Logic.trunkSetup({ trunk = { mode = false } }, cfg), nil)
    eq(Logic.trunkSetup({ trunk = { rules = { level = 5 } } }, cfg).rules, { vip = true, car = true, level = 5 })
    eq(cfg.rules, { vip = true, car = true })
end)

test("check_vehicle_runs_every_rule", function()
    local seen = {}
    local fns = {
        boat = function(v) return v.type == "boat" end,
        level = function(_, min, ctx)
            seen.arg = min
            return ctx.level >= min
        end,
    }
    local boat = { type = "boat" }
    eq(Logic.checkVehicle({ boat = true, level = 5 }, fns, boat, { level = 6 }), true)
    eq(seen.arg, 5)
    eq(select(2, Logic.checkVehicle({ boat = true, level = 5 }, fns, boat, { level = 2 })), "level")
    eq(select(2, Logic.checkVehicle({ boat = true }, fns, { type = "automobile" }, {})), "boat")
    eq(Logic.checkVehicle({}, fns, boat, {}), true)
    eq(select(2, Logic.checkVehicle({}, fns, nil, {})), "none")
end)

test("check_vehicle_reasons_and_errors", function()
    local fns = {
        own = function() return false, "custom" end,
        broken = function() error("boom") end,
        yes = function() return 1 end,
    }
    eq(select(2, Logic.checkVehicle({ own = true }, fns, {}, {})), "custom")
    eq(select(2, Logic.checkVehicle({ broken = true }, fns, {}, {})), "broken")
    eq(select(2, Logic.checkVehicle({ yes = true }, fns, {}, {})), "yes")
    eq(select(2, Logic.checkVehicle({ missing = true }, fns, {}, {})), "missing")
end)

test("model_in_hashes_names_once", function()
    local calls = 0
    local function counted(name)
        calls = calls + 1
        return hash(name)
    end
    local list = { "Rebel", "bison", 77 }
    eq(Logic.modelIn(list, "h:rebel", counted), true)
    eq(Logic.modelIn(list, 77, counted), true)
    eq(Logic.modelIn(list, "h:adder", counted), false)
    eq(calls, 2)
    eq(Logic.modelIn("adder", "h:adder", hash), true)
    eq(Logic.modelIn(nil, "h:adder", hash), false)
end)

test("list_has_and_stored_type", function()
    eq(Logic.listHas({ "a", "b" }, "b"), true)
    eq(Logic.listHas("a", "a"), true)
    eq(Logic.listHas({ "a" }, nil), false)
    eq(Logic.storedType("boat", nil), "boat")
    eq(Logic.storedType("aircraft", nil), "plane")
    eq(Logic.storedType("car", nil), "automobile")
    eq(Logic.storedType("car", "bike"), "bike")
    eq(Logic.storedType(nil, nil), "automobile")
end)

test("status_speed_takes_the_slowest_matching_rule", function()
    local list = {
        hunger = { effects = { { below = 20, notify = "x" }, { below = 1, noSprint = true } } },
        sick = { effects = { { above = 30, speed = 0.85 }, { above = 70, speed = 0.7 } } },
        cold = { effects = { { below = 10, speed = 0.9 } } },
    }
    eq(Logic.statusSpeed(list, { hunger = 50, sick = 0, cold = 50 }), nil)
    eq(Logic.statusSpeed(list, { hunger = 0, sick = 40, cold = 50 }), 0.85)
    eq(Logic.statusSpeed(list, { hunger = 0, sick = 80, cold = 5 }), 0.7)
    eq(Logic.statusSpeed(list, { sick = 30 }), nil)
    eq(Logic.statusSpeed(nil, { sick = 80 }), nil)
    eq(Logic.statusSpeed(list, nil), nil)
end)

test("vehicle_send_skips_a_final_off", function()
    eq(Logic.vehicleSend({ state = "off", final = true }, { 3, 1 }, nil, 0, 100000, 15000), nil)
end)

test("vehicle_send_resends_on_change_or_after_the_interval", function()
    local linked = { state = "linked" }
    eq(Logic.vehicleSend(linked, { 3, 1 }, nil, 0, 1000, 15000), "3,1")
    eq(Logic.vehicleSend(linked, { 3, 1 }, "3,1", 1000, 4000, 15000), nil)
    eq(Logic.vehicleSend(linked, { 1, 3 }, "3,1", 1000, 4000, 15000), "1,3")
    eq(Logic.vehicleSend(linked, { 3, 1 }, "3,1", 1000, 16000, 15000), "3,1")
end)

test("vehicle_send_while_off_ignores_a_new_order", function()
    local off = { state = "off" }
    eq(Logic.vehicleSend(off, { 3, 1 }, nil, 0, 1000, 15000), "1,3")
    eq(Logic.vehicleSend(off, { 1, 3 }, "1,3", 1000, 4000, 15000), nil)
    eq(Logic.vehicleSend(off, { 3, 1, 2 }, "1,3", 1000, 4000, 15000), "1,2,3")
    eq(Logic.vehicleSend(off, { 3, 1 }, "1,3", 1000, 16000, 15000), "1,3")
end)

test("move_rate_multiplies_the_perk_with_a_status_slow_down", function()
    eq(Logic.moveRate(1.1, nil), 1.1)
    eq(Logic.moveRate(1.1, 0.5), 0.55)
    eq(Logic.moveRate(nil, 0.7), 0.7)
    eq(Logic.moveRate(1.0, nil), 1.0)
end)
