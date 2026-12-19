load_module("raven_lib/shared/domain/storage.lua")

local R = RavenStorageRules

test("the_domain_loads_without_any_game_or_framework_global", function()
    eq(type(R), "table")
    eq(RavenStorage, nil)
    eq(RavenStorageAdapter, nil)
end)

test("amounts_are_whole_positive_and_bounded", function()
    eq(R.toAmount(5), 5)
    eq(R.toAmount("7"), 7)
    eq(R.toAmount(0), nil)
    eq(R.toAmount(1.5), nil)
    eq(R.toAmount(0 / 0), nil)
    eq(R.toAmount(2147483648), nil)
    eq(R.toAmount("x"), nil)
end)

test("names_are_short_non_empty_strings", function()
    eq(R.validName("bread"), true)
    eq(R.validName(""), false)
    eq(R.validName(("a"):rep(65)), false)
    eq(R.validName(5), false)
end)

test("rules_default_to_blacklists_and_cash_accounts", function()
    local rules = R.rules({ items = { type = "whitelist", list = { "Bread" } } })
    eq(R.allowed(rules, "items", "bread"), true)
    eq(R.allowed(rules, "items", "water"), false)
    eq(R.allowed(rules, "weapon", "WEAPON_PISTOL"), true)
    eq(R.allowed(rules, "accounts", "money"), true)
    eq(R.allowed(rules, "accounts", "bank"), false)
    eq(R.allowed(rules, "other", "x"), false)
    eq(R.block(rules).items, { type = "whitelist", list = { "Bread" } })
end)

test("stored_rows_are_normalized", function()
    local data = R.fromRows({ bread = 2.7, water = 0, [1] = 3 }, { money = "50" }, {
        weapon_pistol = { ammo = 12, tintIndex = 2, components = { "clip" } },
        WEAPON_BAT = { { ammo = 0 }, "bad" },
        WEAPON_EMPTY = {},
    })
    eq(data.items, { bread = 2 })
    eq(data.accounts, { money = 50 })
    eq(data.weapons.WEAPON_PISTOL, { { ammo = 12, tint = 2, components = { "clip" } } })
    eq(data.weapons.WEAPON_BAT, { { ammo = 0, tint = 0, components = {} } })
    eq(data.weapons.WEAPON_EMPTY, nil)
end)

test("weapon_components_accept_lists_and_sets", function()
    local data = R.fromRows({}, {}, { WEAPON_PISTOL = { components = { flashlight = true, grip = false } } })
    eq(data.weapons.WEAPON_PISTOL[1].components, { "flashlight" })
end)

local function weight(name)
    return ({ bread = 0.5, rock = 3 })[name] or 0
end

test("used_space_counts_items_and_weapons_or_weighs_items", function()
    local data = { items = { bread = 4, rock = 1 }, accounts = { money = 9 }, weapons = { WEAPON_BAT = { {}, {} } } }
    eq(R.used(data, "count", weight), 7)
    eq(R.used(data, "weight", weight), 5)
    eq(R.slotsUsed(data), 3)
end)

test("fits_checks_capacity_and_slots", function()
    local data = { items = { bread = 4 }, accounts = {}, weapons = {} }
    eq(R.fits(data, { capacity = 5, mode = "count" }, "bread", 1, weight), true)
    eq(R.fits(data, { capacity = 5, mode = "count" }, "bread", 2, weight), false)
    eq(R.fits(data, { capacity = 3, mode = "weight" }, "rock", 1, weight), false)
    eq(R.fits(data, { slots = 1 }, "bread", 9, weight), true)
    eq(R.fits(data, { slots = 1 }, "rock", 1, weight), false)
    eq(R.fits(data, {}, "rock", 1000, weight), true)
end)

test("held_counts_items_accounts_and_weapon_copies", function()
    local data = { items = { bread = 2 }, accounts = { money = 7 }, weapons = { WEAPON_BAT = { {}, {} } } }
    eq(R.held(data, "items", "bread"), 2)
    eq(R.held(data, "accounts", "money"), 7)
    eq(R.held(data, "weapon", "WEAPON_BAT"), 2)
    eq(R.held(data, "items", "none"), 0)
end)

test("compact_and_delta_send_only_ammo_for_weapons", function()
    local data = { items = { bread = 2 }, accounts = { money = 7 }, weapons = { WEAPON_BAT = { { ammo = 3 }, { ammo = 0 } } } }
    eq(R.compact(data), { i = { bread = 2 }, a = { money = 7 }, w = { WEAPON_BAT = { 3, 0 } } })
    local change = { items = { bread = true, water = true }, accounts = {}, weapons = { WEAPON_BAT = true } }
    eq(R.delta(data, change), { d = true, i = { bread = 2, water = 0 }, w = { WEAPON_BAT = { 3, 0 } } })
end)

test("the_rate_limit_spends_tokens_and_refills_over_time", function()
    local b, limited = R.spend(nil, 0, 2, 100)
    eq(limited, false)
    b, limited = R.spend(b, 0, 2, 100)
    eq(limited, false)
    b, limited = R.spend(b, 0, 2, 100)
    eq(limited, true)
    b, limited = R.spend(b, 100, 2, 100)
    eq(limited, false)
end)

test("a_move_request_is_checked_and_normalized", function()
    eq({ R.parseMove("put", "items", "bread", "3") }, { "bread", 3 })
    eq({ R.parseMove("take", "weapon", "weapon_bat", { slot = 2, ammo = "5" }) }, { "WEAPON_BAT", 1, { slot = 2, ammo = 5 } })
    eq({ R.parseMove("take", "weapon", "weapon_bat", 9) }, { "WEAPON_BAT", 1 })
    eq(R.parseMove("give", "items", "bread", 1), nil)
    eq(R.parseMove("put", "cars", "bread", 1), nil)
    eq(R.parseMove("put", "items", "", 1), nil)
    eq(R.parseMove("put", "items", "bread", 0), nil)
end)

test("a_weapon_pick_finds_the_slot_or_the_ammo", function()
    local list = { { ammo = 23 }, { ammo = 40 } }
    eq(R.pickWeapon(list, nil), 2)
    eq(R.pickWeapon(list, { slot = 1, ammo = 23 }), 1)
    eq(R.pickWeapon(list, { slot = 1, ammo = 40 }), 2)
    eq(R.pickWeapon(list, { slot = 2, ammo = 99 }), nil)
    eq(R.pickWeapon(list, { slot = 1 }), 1)
end)

test("purge_names_are_safe_and_weapons_upper_case", function()
    eq(R.purgeName("items", "gold_bar"), "gold_bar")
    eq(R.purgeName("weapon", "weapon_pistol"), "WEAPON_PISTOL")
    eq(R.purgeName("accounts", "money"), nil)
    eq(R.purgeName("items", 'bread"%'), nil)
    eq(R.purgeName("items", ""), nil)
end)

test("capacity_text_shows_counts_or_weight", function()
    eq(R.capacityText(3, { capacity = 10, mode = "count" }), "3 / 10")
    eq(R.capacityText(2.26, { capacity = 10, mode = "weight" }), "2.3 / 10.0")
    eq(R.capacityText(1, { capacity = 0 }), nil)
end)

test("a_snapshot_lists_labels_and_falls_back_to_names", function()
    local data = { items = { bread = 2 }, accounts = { money = 7 }, weapons = { WEAPON_BAT = { {}, {} } } }
    local snap = R.snapshot(data, function(n) return n == "bread" and "Bread" or nil end, function() return nil end, function() return nil end)
    eq(snap, {
        accounts = { { name = "money", label = "money", money = 7 } },
        inventory = { { name = "bread", label = "Bread", count = 2 } },
        loadout = { { name = "WEAPON_BAT", label = "WEAPON_BAT", ammo = 2 } },
    })
end)
