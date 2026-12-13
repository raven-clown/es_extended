local Rules = load_module("[core]/raven_fashions/shared/rules.lua")

local function v3(x, y, z)
    return { x = x, y = y, z = z }
end

local ITEMS = {
    fas_ring = { Model = "ring_a", Bone = 4137, Pos = v3(0.1, 0.2, 0.3), Rot = v3(0, 90, 0), SoftPin = true, RotOrder = 0, FixRot = true },
    fas_wing = {
        { Model = "wing_l", Bone = 24818, Pos = v3(0, 0, 0), Rot = v3(0, 0, 0) },
        { Model = "wing_r", Bone = 24818, Pos = v3(0, 0, 0), Rot = v3(0, 0, 0), SoftPin = false, FixRot = false },
        Slot = "back",
    },
    fas_bag = { Model = "bag_a", Bone = 24818, Slot = "back" },
    fas_badge = { Model = "badge_pd", Bone = 24818, Jobs = { police = 2 } },
    fas_medic = { Model = "badge_med", Bone = 24818, Jobs = { ambulance = { 3, 4 } } },
    fas_council = { Model = "badge_cc", Bone = 24818, Jobs = { "council", "mayor" } },
    fas_shared = { Model = "ring_a", Bone = 0 },
    fas_broken = { Bone = 1 },
    fas_empty = {},
}

local C = Rules.catalog(ITEMS)

local function ctx(t)
    t = t or {}
    return { has = t.has ~= false, job = t.job or "unemployed", grade = t.grade or 0, cap = t.cap or 3 }
end

local function owns(list)
    local set = {}
    for _, name in ipairs(list) do
        set[name] = true
    end
    return function(name)
        return set[name] == true
    end
end

test("catalog_sorted_indexes", function()
    eq(C.names, { "fas_badge", "fas_bag", "fas_council", "fas_medic", "fas_ring", "fas_shared", "fas_wing" })
    eq(C.index.fas_badge, 1)
    eq(C.index.fas_wing, 7)
    eq(C.defs.fas_ring.index, 5)
end)

test("catalog_skips_entries_without_model", function()
    eq(C.skipped, { "fas_broken", "fas_empty" })
    eq(C.defs.fas_broken, nil)
end)

test("catalog_reads_old_single_prop_format", function()
    local p = C.defs.fas_ring.props[1]
    eq(#C.defs.fas_ring.props, 1)
    eq(p.model, "ring_a")
    eq(p.bone, 4137)
    eq(p.pos, { 0.1, 0.2, 0.3 })
    eq(p.rot, { 0.0, 90.0, 0.0 })
    eq(p.soft, true)
    eq(p.fix, true)
    eq(p.order, 0)
end)

test("catalog_reads_old_list_format_with_options", function()
    local d = C.defs.fas_wing
    eq(#d.props, 2)
    eq(d.slot, "back")
    eq(d.props[2].soft, false)
    eq(d.props[2].fix, false)
end)

test("catalog_defaults_slot_to_item_name", function()
    eq(C.defs.fas_ring.slot, "fas_ring")
    eq(C.defs.fas_ring.jobs, nil)
end)

test("catalog_missing_vectors_are_zero", function()
    eq(C.defs.fas_bag.props[1].pos, { 0.0, 0.0, 0.0 })
    eq(C.defs.fas_bag.props[1].rot, { 0.0, 0.0, 0.0 })
end)

test("catalog_accepts_nil", function()
    eq(Rules.catalog(nil).names, {})
end)

test("allowed_without_jobs_is_open", function()
    eq(Rules.allowed(C.defs.fas_ring, "unemployed", 0), true)
end)

test("allowed_min_grade", function()
    eq(Rules.allowed(C.defs.fas_badge, "police", 1), false)
    eq(Rules.allowed(C.defs.fas_badge, "police", 2), true)
    eq(Rules.allowed(C.defs.fas_badge, "police", 5), true)
    eq(Rules.allowed(C.defs.fas_badge, "ambulance", 5), false)
end)

test("allowed_grade_set", function()
    eq(Rules.allowed(C.defs.fas_medic, "ambulance", 2), false)
    eq(Rules.allowed(C.defs.fas_medic, "ambulance", 3), true)
    eq(Rules.allowed(C.defs.fas_medic, "ambulance", 4), true)
    eq(Rules.allowed(C.defs.fas_medic, "ambulance", 5), false)
end)

test("allowed_job_list_any_grade", function()
    eq(Rules.allowed(C.defs.fas_council, "council", 0), true)
    eq(Rules.allowed(C.defs.fas_council, "mayor", 9), true)
    eq(Rules.allowed(C.defs.fas_council, "police", 9), false)
end)

test("allowed_bad_grade_counts_as_zero", function()
    eq(Rules.allowed(C.defs.fas_badge, "police", nil), false)
    eq(Rules.allowed(C.defs.fas_council, "council", "x"), true)
    eq(Rules.allowed(nil, "police", 9), false)
end)

test("wear_puts_on", function()
    local r = Rules.wear(C, {}, "fas_ring", ctx())
    eq(r, { ok = true, action = "on", worn = { "fas_ring" }, removed = {} })
end)

test("wear_again_takes_off", function()
    local r = Rules.wear(C, { "fas_bag", "fas_ring" }, "fas_ring", ctx())
    eq(r, { ok = true, action = "off", worn = { "fas_bag" }, removed = { "fas_ring" } })
end)

test("wear_take_off_needs_no_item_or_job", function()
    local r = Rules.wear(C, { "fas_badge" }, "fas_badge", ctx({ has = false, job = "unemployed" }))
    eq(r.ok, true)
    eq(r.worn, {})
end)

test("wear_unknown_item", function()
    eq(Rules.wear(C, {}, "fas_nope", ctx()), { ok = false, reason = "unknown" })
end)

test("wear_without_item", function()
    eq(Rules.wear(C, {}, "fas_ring", ctx({ has = false })), { ok = false, reason = "missing" })
end)

test("wear_wrong_job_or_grade", function()
    eq(Rules.wear(C, {}, "fas_badge", ctx({ job = "police", grade = 1 })), { ok = false, reason = "job" })
    eq(Rules.wear(C, {}, "fas_badge", ctx({ job = "police", grade = 2 })).ok, true)
end)

test("wear_same_slot_swaps", function()
    local r = Rules.wear(C, { "fas_ring", "fas_bag" }, "fas_wing", ctx())
    eq(r, { ok = true, action = "swap", worn = { "fas_ring", "fas_wing" }, removed = { "fas_bag" } })
end)

test("wear_cap", function()
    local worn = { "fas_ring", "fas_bag", "fas_shared" }
    eq(Rules.wear(C, worn, "fas_council", ctx({ job = "council" })), { ok = false, reason = "cap" })
end)

test("wear_swap_at_cap_is_allowed", function()
    local r = Rules.wear(C, { "fas_ring", "fas_bag", "fas_shared" }, "fas_wing", ctx())
    eq(r.ok, true)
    eq(r.worn, { "fas_ring", "fas_shared", "fas_wing" })
end)

test("wear_does_not_change_input", function()
    local worn = { "fas_bag" }
    Rules.wear(C, worn, "fas_wing", ctx())
    eq(worn, { "fas_bag" })
end)

test("prune_keeps_valid", function()
    local kept, removed = Rules.prune(C, { "fas_ring", "fas_bag" }, { has = owns({ "fas_ring", "fas_bag" }), job = "x", grade = 0, cap = 3 })
    eq(kept, { "fas_ring", "fas_bag" })
    eq(removed, {})
end)

test("prune_drops_lost_items", function()
    local kept, removed = Rules.prune(C, { "fas_ring", "fas_bag" }, { has = owns({ "fas_bag" }), job = "x", grade = 0, cap = 3 })
    eq(kept, { "fas_bag" })
    eq(removed, { "fas_ring" })
end)

test("prune_on_job_change", function()
    local all = owns({ "fas_ring", "fas_badge" })
    local kept, removed = Rules.prune(C, { "fas_ring", "fas_badge" }, { has = all, job = "ambulance", grade = 4, cap = 3 })
    eq(kept, { "fas_ring" })
    eq(removed, { "fas_badge" })
end)

test("prune_on_grade_drop", function()
    local all = owns({ "fas_badge" })
    eq(select(1, Rules.prune(C, { "fas_badge" }, { has = all, job = "police", grade = 3, cap = 3 })), { "fas_badge" })
    eq(select(1, Rules.prune(C, { "fas_badge" }, { has = all, job = "police", grade = 1, cap = 3 })), {})
end)

test("prune_one_per_slot_first_wins", function()
    local kept, removed = Rules.prune(C, { "fas_wing", "fas_bag" }, { has = owns({ "fas_wing", "fas_bag" }), job = "x", grade = 0, cap = 3 })
    eq(kept, { "fas_wing" })
    eq(removed, { "fas_bag" })
end)

test("prune_cap_and_duplicates_and_unknown", function()
    local worn = { "fas_ring", "fas_ring", "fas_gone", 7, "fas_bag", "fas_shared", "fas_council" }
    local kept, removed = Rules.prune(C, worn, { has = function() return true end, job = "council", grade = 0, cap = 3 })
    eq(kept, { "fas_ring", "fas_bag", "fas_shared" })
    eq(removed, { "fas_gone", "fas_council" })
end)

test("without_removes_name", function()
    eq(Rules.without({ "a", "b", "a" }, "a"), { "b" })
    eq(Rules.wearing({ "a" }, "a"), true)
    eq(Rules.wearing({ "a" }, "b"), false)
end)

test("encode_sorted_indexes", function()
    eq(Rules.encode(C, { "fas_wing", "fas_badge", "fas_gone" }), { 1, 7 })
    eq(Rules.encode(C, {}), {})
end)

test("signature_matches_only_clean_lists", function()
    eq(Rules.signature({ 1, 7 }), "1,7")
    eq(Rules.signature({}), "")
    eq(Rules.signature(nil), nil)
    eq(Rules.signature("1,7"), nil)
    eq(Rules.signature({ 1, 7.5 }), nil)
    eq(Rules.signature({ 1.0 }), nil)
    eq(Rules.signature({ 1, "7" }), nil)
    eq(Rules.signature({ 1, 7, x = 1 }), nil)
    eq(Rules.signature({ [1] = 1, [3] = 3 }), nil)
end)

test("sanitize_client_input", function()
    eq(Rules.sanitize(C, { 1, 1, 99, 0, -1, "2", 2.5, 3 }, 10), { 1, 3 })
    eq(Rules.sanitize(C, "junk", 10), {})
    eq(Rules.sanitize(C, nil, 10), {})
    eq(Rules.sanitize(C, { 1, 2, 3, 4 }, 2), { 1, 2 })
end)

test("meta_round_trip", function()
    local meta = Rules.toMeta({ "fas_ring", "fas_bag" }, true)
    eq(meta, { worn = { "fas_ring", "fas_bag" }, hidden = true })
    local worn, hidden = Rules.fromMeta(meta)
    eq(worn, { "fas_ring", "fas_bag" })
    eq(hidden, true)
end)

test("meta_tolerates_bad_data", function()
    eq({ Rules.fromMeta(nil) }, { {}, false })
    eq({ Rules.fromMeta("x") }, { {}, false })
    eq({ Rules.fromMeta({ worn = { "a", 5, false, "b" } }) }, { { "a", "b" }, false })
    eq({ Rules.fromMeta({ "a", "b" }) }, { { "a", "b" }, false })
end)

test("diff_adds_and_removes", function()
    local add, remove = Rules.diff({ [1] = {}, [4] = {}, [7] = {} }, { 1, 2, 7 })
    eq(add, { 2 })
    eq(remove, { 4 })
end)

test("diff_empty_want_removes_all", function()
    local add, remove = Rules.diff({ [3] = {}, [1] = {} }, {})
    eq(add, {})
    eq(remove, { 1, 3 })
end)

test("models_unique_across_items", function()
    eq(Rules.models(C, { C.index.fas_ring, C.index.fas_shared, C.index.fas_wing, 99 }), { "ring_a", "wing_l", "wing_r" })
end)
