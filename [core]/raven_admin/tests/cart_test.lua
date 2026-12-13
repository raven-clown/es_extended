local Cart = load_module("[core]/raven_admin/server/lib/cart.lua")

local CATALOG = {
    items = { bread = true, water = true },
    weapons = { WEAPON_PISTOL = true },
    accounts = { money = true, bank = true },
}
local LIMITS = { items = 1000, money = 10000000, ammo = 250 }

test("a_cart_keeps_items_weapons_and_money_in_order", function()
    local cart = Cart.parse({
        { kind = "item", name = "bread", count = 5 },
        { kind = "money", name = "bank", amount = 2500 },
        { kind = "weapon", name = "weapon_pistol", ammo = 48 },
    }, CATALOG, LIMITS)
    eq(cart.items, { { name = "bread", count = 5 } })
    eq(cart.weapons, { { name = "WEAPON_PISTOL", ammo = 48 } })
    eq(cart.money, { { name = "bank", amount = 2500 } })
end)

test("the_same_item_twice_is_merged_and_the_total_still_respects_the_limit", function()
    local cart = Cart.parse({
        { kind = "item", name = "bread", count = 400 },
        { kind = "item", name = "bread", count = 500 },
    }, CATALOG, LIMITS)
    eq(cart.items, { { name = "bread", count = 900 } })
    local none, err = Cart.parse({
        { kind = "item", name = "bread", count = 600 },
        { kind = "item", name = "bread", count = 600 },
    }, CATALOG, LIMITS)
    eq(none, nil)
    eq(err, "count")
end)

test("unknown_names_bad_counts_and_empty_carts_are_refused", function()
    eq(select(2, Cart.parse({}, CATALOG, LIMITS)), "empty")
    eq(select(2, Cart.parse("x", CATALOG, LIMITS)), "empty")
    eq(select(2, Cart.parse({ { kind = "item", name = "gold", count = 1 } }, CATALOG, LIMITS)), "item")
    eq(select(2, Cart.parse({ { kind = "item", name = "bread", count = 0 } }, CATALOG, LIMITS)), "count")
    eq(select(2, Cart.parse({ { kind = "item", name = "bread", count = 1.5 } }, CATALOG, LIMITS)), "count")
    eq(select(2, Cart.parse({ { kind = "money", name = "crypto", amount = 5 } }, CATALOG, LIMITS)), "account")
    eq(select(2, Cart.parse({ { kind = "money", name = "bank", amount = 10000001 } }, CATALOG, LIMITS)), "count")
    eq(select(2, Cart.parse({ { kind = "weapon", name = "WEAPON_PISTOL", ammo = 251 } }, CATALOG, LIMITS)), "count")
    eq(select(2, Cart.parse({ { kind = "car", name = "adder" } }, CATALOG, LIMITS)), "bad")
end)

test("a_cart_has_at_most_twenty_five_lines", function()
    local lines = {}
    for i = 1, 26 do
        lines[i] = { kind = "item", name = i % 2 == 0 and "bread" or "water", count = 1 }
    end
    eq(select(2, Cart.parse(lines, CATALOG, LIMITS)), "too_many")
end)

test("each_kind_of_line_needs_its_own_permission", function()
    local cart = Cart.parse({
        { kind = "item", name = "bread", count = 1 },
        { kind = "money", name = "bank", amount = 1 },
    }, CATALOG, LIMITS)
    eq(Cart.perms(cart), { "items.give", "money.edit" })
end)

test("targets_are_one_license_a_short_list_of_ids_or_everyone", function()
    eq(Cart.targets({ target = "one", license = "license:ab" }, 64), { mode = "one", license = "license:ab" })
    eq(Cart.targets({ target = "list", ids = { 4, 9, 4, "12" } }, 64), { mode = "list", ids = { 4, 9, 12 } })
    eq(Cart.targets({ target = "all" }, 64), { mode = "all" })
    eq(select(2, Cart.targets({ target = "list", ids = {} }, 64)), "bad")
    eq(select(2, Cart.targets({ target = "list", ids = { 1, 2, 3 } }, 2)), "too_many")
    eq(select(2, Cart.targets({ target = "list", ids = { 0.5 } }, 64)), "bad")
    eq(select(2, Cart.targets({ target = "nobody" }, 64)), "bad")
end)

test("players_who_are_not_online_are_picked_by_license", function()
    eq(Cart.targets({ target = "one", license = "license:ab", identifier = "char2:ab" }, 64), { mode = "one", license = "license:ab", identifier = "char2:ab" })
    eq(Cart.targets({ target = "list", ids = { 4 }, licenses = { "license:ab", "license:ab", "license:cd" } }, 64),
        { mode = "list", ids = { 4 }, licenses = { "license:ab", "license:cd" } })
    eq(Cart.targets({ target = "list", licenses = { "license:ab" } }, 64), { mode = "list", ids = {}, licenses = { "license:ab" } })
    eq(select(2, Cart.targets({ target = "list", ids = { 1 }, licenses = { "license:ab" } }, 1)), "too_many")
    eq(select(2, Cart.targets({ target = "list", licenses = { 5 } }, 64)), "bad")
    eq(select(2, Cart.targets({ target = "list", licenses = { ("x"):rep(81) } }, 64)), "bad")
    eq(select(2, Cart.targets({ target = "one", license = "license:ab", identifier = 3 }, 64)), "bad")
end)

local VLIMITS = { items = 1000, money = 10000000, ammo = 250, vehicles = 5, days = 365 }

test("vehicle_lines_keep_model_days_count_and_type", function()
    local cart = Cart.parse({
        { kind = "vehicle", name = "Adder", days = 7, count = 2, vtype = "car" },
        { kind = "vehicle", name = "seashark", days = 0, count = 1, vtype = "boat" },
    }, CATALOG, VLIMITS)
    eq(cart.vehicles, {
        { name = "adder", days = 7, count = 2, vtype = "car" },
        { name = "seashark", days = 0, count = 1, vtype = "boat" },
    })
    eq(Cart.perms(cart), { "vehicle.give" })
end)

test("the_same_vehicle_and_length_is_merged_but_a_different_length_is_its_own_line", function()
    local cart = Cart.parse({
        { kind = "vehicle", name = "adder", days = 7, count = 2 },
        { kind = "vehicle", name = "adder", days = 7, count = 1 },
        { kind = "vehicle", name = "adder", days = 0, count = 1 },
    }, CATALOG, VLIMITS)
    eq(cart.vehicles, {
        { name = "adder", days = 7, count = 3, vtype = "car" },
        { name = "adder", days = 0, count = 1, vtype = "car" },
    })
    eq(select(2, Cart.parse({
        { kind = "vehicle", name = "adder", days = 7, count = 3 },
        { kind = "vehicle", name = "adder", days = 7, count = 3 },
    }, CATALOG, VLIMITS)), "count")
end)

test("bad_vehicle_lines_are_refused", function()
    eq(select(2, Cart.parse({ { kind = "vehicle", name = "add er", days = 0, count = 1 } }, CATALOG, VLIMITS)), "model")
    eq(select(2, Cart.parse({ { kind = "vehicle", name = string.rep("a", 33), days = 0, count = 1 } }, CATALOG, VLIMITS)), "model")
    eq(select(2, Cart.parse({ { kind = "vehicle", name = "adder", days = 366, count = 1 } }, CATALOG, VLIMITS)), "count")
    eq(select(2, Cart.parse({ { kind = "vehicle", name = "adder", days = -1, count = 1 } }, CATALOG, VLIMITS)), "count")
    eq(select(2, Cart.parse({ { kind = "vehicle", name = "adder", days = 1, count = 6 } }, CATALOG, VLIMITS)), "count")
    eq(Cart.parse({ { kind = "vehicle", name = "adder", count = 1, vtype = "rocket" } }, CATALOG, VLIMITS).vehicles[1].vtype, "car")
end)

test("a_radius_target_is_a_whole_number_of_metres_under_the_cap", function()
    eq(Cart.targets({ target = "near", radius = 30 }, 64, 250), { mode = "near", radius = 30 })
    eq(select(2, Cart.targets({ target = "near", radius = 0 }, 64, 250)), "bad")
    eq(select(2, Cart.targets({ target = "near", radius = 251 }, 64, 250)), "bad")
    eq(select(2, Cart.targets({ target = "near", radius = 30 }, 64)), "bad")
end)

test("the_summary_reads_like_a_receipt", function()
    local cart = Cart.parse({
        { kind = "item", name = "bread", count = 5 },
        { kind = "weapon", name = "WEAPON_PISTOL", ammo = 0 },
        { kind = "money", name = "bank", amount = 2500 },
    }, CATALOG, LIMITS)
    eq(Cart.summary(cart), "bread x5\nWEAPON_PISTOL (0 ammo)\nbank 2500")
end)
