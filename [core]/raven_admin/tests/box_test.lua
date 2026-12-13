local Box = load_module("[core]/raven_admin/server/lib/box.lua")

local CATALOG = {
    items = { bread = true },
    weapons = { WEAPON_PISTOL = true },
    accounts = { money = true, black_money = true },
}
local LIMITS = { items = 1000, money = 10000000 }

test("an_edit_line_maps_to_the_storage_kinds", function()
    eq(Box.line({ kind = "item", name = "bread", amount = 3 }, CATALOG, LIMITS), { kind = "items", name = "bread", amount = 3 })
    eq(Box.line({ kind = "weapon", name = "weapon_pistol", amount = 1 }, CATALOG, LIMITS), { kind = "weapon", name = "WEAPON_PISTOL", amount = 1 })
    eq(Box.line({ kind = "money", name = "black_money", amount = 5000 }, CATALOG, LIMITS), { kind = "accounts", name = "black_money", amount = 5000 })
end)

test("unknown_names_and_bad_amounts_are_refused", function()
    eq(select(2, Box.line({ kind = "item", name = "gold", amount = 1 }, CATALOG, LIMITS)), "item")
    eq(select(2, Box.line({ kind = "money", name = "bank2", amount = 1 }, CATALOG, LIMITS)), "account")
    eq(select(2, Box.line({ kind = "item", name = "bread", amount = 0 }, CATALOG, LIMITS)), "count")
    eq(select(2, Box.line({ kind = "item", name = "bread", amount = 1001 }, CATALOG, LIMITS)), "count")
    eq(select(2, Box.line({ kind = "weapon", name = "WEAPON_PISTOL", amount = 11 }, CATALOG, LIMITS)), "count")
    eq(select(2, Box.line({ kind = "money", name = "money", amount = 10000001 }, CATALOG, LIMITS)), "count")
    eq(select(2, Box.line({ kind = "car", name = "bread", amount = 1 }, CATALOG, LIMITS)), "bad")
    eq(select(2, Box.line("x", CATALOG, LIMITS)), "bad")
end)

test("stored_contents_become_sorted_rows_for_the_panel", function()
    local rows = Box.rows({
        items = { water = 2, bread = 5 },
        accounts = { money = 300 },
        weapons = { WEAPON_PISTOL = { { ammo = 12 }, { ammo = 0 } } },
    }, { bread = "Bread", water = "Water" }, { money = "Cash" }, function(n) return n == "WEAPON_PISTOL" and "Pistol" or n end)
    eq(rows.items, { { name = "bread", label = "Bread", count = 5 }, { name = "water", label = "Water", count = 2 } })
    eq(rows.accounts, { { name = "money", label = "Cash", money = 300 } })
    eq(rows.weapons, { { name = "WEAPON_PISTOL", label = "Pistol", count = 2, ammo = 12 } })
end)

test("the_amount_already_inside_is_read_per_kind", function()
    local data = { items = { bread = 7 }, accounts = { money = 300 }, weapons = { WEAPON_PISTOL = { {}, {}, {} } } }
    eq(Box.amount(data, "items", "bread"), 7)
    eq(Box.amount(data, "accounts", "money"), 300)
    eq(Box.amount(data, "weapon", "WEAPON_PISTOL"), 3)
    eq(Box.amount(data, "items", "water"), 0)
    eq(Box.amount(nil, "items", "bread"), 0)
end)

test("add_and_take_out_become_one_change", function()
    eq(Box.change({ op = "add", kind = "item", name = "bread", amount = 4 }, CATALOG, LIMITS, 10), { op = "add", kind = "items", name = "bread", amount = 4 })
    eq(Box.change({ op = "remove", kind = "item", name = "bread", amount = 4 }, CATALOG, LIMITS, 10), { op = "remove", kind = "items", name = "bread", amount = 4 })
    eq(select(2, Box.change({ op = "remove", kind = "item", name = "bread", amount = 11 }, CATALOG, LIMITS, 10)), "count")
    eq(select(2, Box.change({ op = "move", kind = "item", name = "bread", amount = 1 }, CATALOG, LIMITS, 10)), "bad")
end)

test("taking_out_everything_is_not_held_back_by_the_per_action_limit", function()
    eq(Box.change({ op = "remove", kind = "item", name = "bread", amount = 5000 }, CATALOG, LIMITS, 5000), { op = "remove", kind = "items", name = "bread", amount = 5000 })
end)

test("set_to_adds_or_takes_out_the_difference", function()
    eq(Box.change({ op = "set", kind = "item", name = "bread", amount = 25 }, CATALOG, LIMITS, 10), { op = "add", kind = "items", name = "bread", amount = 15 })
    eq(Box.change({ op = "set", kind = "item", name = "bread", amount = 0 }, CATALOG, LIMITS, 5000), { op = "remove", kind = "items", name = "bread", amount = 5000 })
    eq(Box.change({ op = "set", kind = "money", name = "money", amount = 100 }, CATALOG, LIMITS, 300), { op = "remove", kind = "accounts", name = "money", amount = 200 })
    eq(select(2, Box.change({ op = "set", kind = "item", name = "bread", amount = 10 }, CATALOG, LIMITS, 10)), "same")
    eq(select(2, Box.change({ op = "set", kind = "item", name = "bread", amount = 2000 }, CATALOG, LIMITS, 10)), "count")
    eq(select(2, Box.change({ op = "set", kind = "item", name = "bread", amount = -1 }, CATALOG, LIMITS, 10)), "count")
    eq(select(2, Box.change({ op = "set", kind = "item", name = "gold", amount = 1 }, CATALOG, LIMITS, 0)), "item")
end)

test("empty_or_missing_contents_give_empty_rows", function()
    eq(Box.rows(nil, {}, {}, tostring), { items = {}, accounts = {}, weapons = {} })
end)
