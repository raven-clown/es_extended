local Char = load_module("[core]/raven_admin/server/lib/char.lua")

local CATALOG = {
    items = { bread = true, water = true },
    weapons = { WEAPON_PISTOL = true, WEAPON_KNIFE = true },
    accounts = { money = true, bank = true },
}
local LIMITS = { items = 1000, money = 10000000, ammo = 250, maxAmmo = 9999, maxCount = 2147483647 }

local function have()
    return {
        items = { bread = 5 },
        accounts = { money = 300 },
        weapons = { WEAPON_PISTOL = { ammo = 12, components = {}, tintIndex = 0 } },
    }
end

local function change(op, kind, name, amount)
    return Char.change({ op = op, kind = kind, name = name, amount = amount }, have(), CATALOG, LIMITS)
end

test("items_and_money_are_put_in_taken_out_or_set", function()
    eq(change("add", "item", "bread", 3), { kind = "item", name = "bread", before = 5, after = 8 })
    eq(change("add", "item", "water", 2), { kind = "item", name = "water", before = 0, after = 2 })
    eq(change("remove", "item", "bread", 5), { kind = "item", name = "bread", before = 5, after = 0 })
    eq(change("set", "item", "bread", 1), { kind = "item", name = "bread", before = 5, after = 1 })
    eq(change("set", "money", "money", 0), { kind = "money", name = "money", before = 300, after = 0 })
    eq(change("add", "money", "bank", 5000), { kind = "money", name = "bank", before = 0, after = 5000 })
end)

test("weapons_are_given_taken_or_get_their_ammo_set", function()
    eq(change("add", "weapon", "weapon_knife", 0), { kind = "weapon", name = "WEAPON_KNIFE", after = 0 })
    eq(change("add", "weapon", "WEAPON_PISTOL", 20), { kind = "weapon", name = "WEAPON_PISTOL", before = 12, after = 32 })
    eq(change("remove", "weapon", "WEAPON_PISTOL"), { kind = "weapon", name = "WEAPON_PISTOL", before = 12 })
    eq(change("set", "weapon", "WEAPON_PISTOL", 100), { kind = "weapon", name = "WEAPON_PISTOL", before = 12, after = 100 })
end)

test("edits_that_cannot_happen_are_refused", function()
    eq(select(2, change("add", "item", "gold", 1)), "item")
    eq(select(2, change("add", "money", "crypto", 1)), "account")
    eq(select(2, change("add", "weapon", "WEAPON_RPG", 1)), "item")
    eq(select(2, change("add", "item", "bread", 0)), "count")
    eq(select(2, change("add", "item", "bread", 1001)), "count")
    eq(select(2, change("remove", "item", "bread", 6)), "count")
    eq(select(2, change("remove", "item", "water", 1)), "count")
    eq(select(2, change("set", "item", "bread", 5)), "same")
    eq(select(2, change("set", "item", "bread", 1006)), "count")
    eq(select(2, change("remove", "weapon", "WEAPON_KNIFE")), "missing")
    eq(select(2, change("set", "weapon", "WEAPON_KNIFE", 5)), "missing")
    eq(select(2, change("set", "weapon", "WEAPON_PISTOL", 12)), "same")
    eq(select(2, change("add", "weapon", "WEAPON_PISTOL", 251)), "count")
    eq(select(2, change("wipe", "item", "bread", 1)), "bad")
    eq(select(2, Char.change("x", have(), CATALOG, LIMITS)), "bad")
end)

test("a_balance_with_cents_is_read_as_it_is", function()
    local h = have()
    h.accounts.bank = 1500.5
    eq(Char.change({ op = "add", kind = "money", name = "bank", amount = 100 }, h, CATALOG, LIMITS), { kind = "money", name = "bank", before = 1500.5, after = 1600.5 })
    eq(Char.change({ op = "remove", kind = "money", name = "bank", amount = 1500 }, h, CATALOG, LIMITS), { kind = "money", name = "bank", before = 1500.5, after = 0.5 })
    h.accounts.bank = -200
    eq(select(2, Char.change({ op = "remove", kind = "money", name = "bank", amount = 1 }, h, CATALOG, LIMITS)), "count")
end)

test("nothing_goes_past_what_the_game_allows", function()
    local h = have()
    h.items.bread = 2147483000
    eq(select(2, Char.change({ op = "add", kind = "item", name = "bread", amount = 1000 }, h, CATALOG, LIMITS)), "count")
    eq(select(2, Char.change({ op = "set", kind = "item", name = "bread", amount = 2147483648 }, h, CATALOG, LIMITS)), "count")
    h.weapons.WEAPON_PISTOL.ammo = 9900
    eq(Char.change({ op = "add", kind = "weapon", name = "WEAPON_PISTOL", amount = 200 }, h, CATALOG, LIMITS), { kind = "weapon", name = "WEAPON_PISTOL", before = 9900, after = 9999 })
    h.weapons.WEAPON_PISTOL.ammo = 9999
    eq(select(2, Char.change({ op = "add", kind = "weapon", name = "WEAPON_PISTOL", amount = 5 }, h, CATALOG, LIMITS)), "same")
    local c = have()
    c.items.bread = 2147483600
    c.weapons.WEAPON_PISTOL.ammo = 9990
    Char.cart(c, { items = { { name = "bread", count = 1000 } }, weapons = { { name = "WEAPON_PISTOL", ammo = 250 } } }, LIMITS)
    eq(c.items.bread, 2147483647)
    eq(c.weapons.WEAPON_PISTOL.ammo, 9999)
end)

test("a_plan_is_written_into_the_saved_tables_with_history_rows", function()
    local h = have()
    eq(Char.apply(h, { kind = "item", name = "bread", before = 5, after = 0 }), { { kind = "item", name = "bread", delta = -5, after = 0 } })
    eq(h.items.bread, nil)
    eq(Char.apply(h, { kind = "money", name = "money", before = 300, after = 900 }), { { kind = "account", name = "money", delta = 600, after = 900 } })
    eq(h.accounts.money, 900)
    eq(Char.apply(h, { kind = "weapon", name = "WEAPON_KNIFE", after = 4 }), { { kind = "weapon", name = "WEAPON_KNIFE", delta = 1, after = 1 } })
    eq(h.weapons.WEAPON_KNIFE, { ammo = 4, components = {}, tintIndex = 0 })
    eq(Char.apply(h, { kind = "weapon", name = "WEAPON_PISTOL", before = 12, after = 50 }), {})
    eq(h.weapons.WEAPON_PISTOL.ammo, 50)
    eq(Char.apply(h, { kind = "weapon", name = "WEAPON_PISTOL", before = 50 }), { { kind = "weapon", name = "WEAPON_PISTOL", delta = -1, after = 0 } })
    eq(h.weapons.WEAPON_PISTOL, nil)
end)

test("a_whole_cart_lands_in_the_saved_tables", function()
    local h = have()
    local rows = Char.cart(h, {
        items = { { name = "bread", count = 2 }, { name = "water", count = 1 } },
        weapons = { { name = "WEAPON_PISTOL", ammo = 8 }, { name = "WEAPON_KNIFE", ammo = 0 } },
        money = { { name = "money", amount = 700 } },
    })
    eq(h.items, { bread = 7, water = 1 })
    eq(h.weapons.WEAPON_PISTOL.ammo, 20)
    eq(h.weapons.WEAPON_KNIFE.ammo, 0)
    eq(h.accounts.money, 1000)
    eq(#rows, 4)
end)

test("a_saved_spot_must_be_real_coordinates", function()
    eq(Char.place({ x = 100.123456, y = -200.5, z = 30.25, heading = 90 }), { x = 100.12, y = -200.5, z = 30.25, heading = 90.0 })
    eq(Char.place({ x = 1, y = 2, z = 3 }), { x = 1.0, y = 2.0, z = 3.0, heading = 0.0 })
    eq(Char.place({ x = 0 / 0, y = 2, z = 3 }), nil)
    eq(Char.place({ x = 1e9, y = 2, z = 3 }), nil)
    eq(Char.place({ x = 1, y = 2 }), nil)
    eq(Char.place(nil), nil)
end)
