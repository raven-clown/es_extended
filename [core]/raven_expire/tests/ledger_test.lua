local Ledger = load_module("[core]/raven_expire/server/ledger.lua")
local NOW = 1000000

test("grant_pass_new", function()
    local b, added = Ledger.grant({}, "pass", 1, 3600, NOW)
    eq(added, 1)
    eq(b, { { count = 1, expires = NOW + 3600 } })
end)

test("grant_pass_count_is_always_one", function()
    local b, added = Ledger.grant({}, "pass", 5, 60, NOW)
    eq(added, 1)
    eq(b[1].count, 1)
end)

test("grant_pass_extends_when_held_elsewhere", function()
    local b, added = Ledger.grant({ { id = 7, count = 1, expires = NOW + 100 } }, "pass", 1, 3600, NOW)
    eq(added, 0)
    eq(b, { { id = 7, count = 1, expires = NOW + 3700 } })
end)

test("grant_pass_after_expiry_counts_from_now", function()
    local b, added = Ledger.grant({ { id = 3, count = 1, expires = NOW - 50 } }, "pass", 1, 600, NOW)
    eq(added, 0)
    eq(b[1].expires, NOW + 600)
end)

test("grant_stack_appends_sorted", function()
    local b, added = Ledger.grant({ { id = 1, count = 2, expires = NOW + 9000 } }, "stack", 3, 60, NOW)
    eq(added, 3)
    eq(b, { { count = 3, expires = NOW + 60 }, { id = 1, count = 2, expires = NOW + 9000 } })
end)

test("trim_keeps_everything_when_count_unknown", function()
    local input = { { id = 1, count = 2, expires = 100 }, { id = 2, count = 3, expires = 200 } }
    local b, changed = Ledger.trim(input, nil)
    eq(b, input)
    eq(changed, false)
end)

test("tracked_only_configured_names", function()
    local items, weapons = { card_vip = { mode = "pass" } }, { WEAPON_BOTTLE_LV1 = true }
    eq(Ledger.tracked(items, weapons, "item", "card_vip"), true)
    eq(Ledger.tracked(items, weapons, "item", "card_old"), false)
    eq(Ledger.tracked(items, weapons, "weapon", "WEAPON_BOTTLE_LV1"), true)
    eq(Ledger.tracked(items, weapons, "weapon", "WEAPON_GONE"), false)
end)

test("trim_soonest_first", function()
    local b, changed = Ledger.trim({ { count = 2, expires = 100 }, { count = 3, expires = 200 } }, 4)
    eq(changed, true)
    eq(b, { { count = 1, expires = 100 }, { count = 3, expires = 200 } })
end)

test("trim_drops_empty_batches", function()
    local b = Ledger.trim({ { id = 1, count = 2, expires = 100 }, { id = 2, count = 3, expires = 200 } }, 1)
    eq(b, { { id = 2, count = 1, expires = 200 } })
end)

test("trim_noop_when_have_enough", function()
    local input = { { count = 2, expires = 100 } }
    local b, changed = Ledger.trim(input, 5)
    eq(changed, false)
    eq(b, input)
end)

test("due_splits_expired", function()
    local n, keep = Ledger.due({ { count = 2, expires = NOW - 1 }, { count = 1, expires = NOW }, { count = 4, expires = NOW + 1 } }, NOW)
    eq(n, 3)
    eq(keep, { { count = 4, expires = NOW + 1 } })
end)

test("total_and_soonest", function()
    local b = { { count = 2, expires = 500 }, { count = 3, expires = 300 } }
    eq(Ledger.total(b), 5)
    eq(Ledger.soonest(b), 300)
    eq(Ledger.soonest({}), nil)
end)
