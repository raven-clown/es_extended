load_module("raven_lib/shared/domain/storeview.lua")

test("a_full_payload_replaces_the_state_with_a_copy", function()
    local payload = { i = { bread = 2 }, a = { money = 5 }, w = { WEAPON_PISTOL = { 23 } } }
    local state = StoreView.apply({ i = { water = 1 }, a = {}, w = {} }, payload)
    eq(state, payload)
    state.i.bread = 9
    eq(payload.i.bread, 2)
end)

test("a_change_merges_counts_and_drops_zeros", function()
    local state = StoreView.apply(nil, { i = { bread = 2, water = 1 }, a = { money = 5 }, w = {} })
    StoreView.apply(state, { d = true, i = { bread = 0, fish = 4 }, w = { WEAPON_PISTOL = { 23, 40 } } })
    eq(state, { i = { water = 1, fish = 4 }, a = { money = 5 }, w = { WEAPON_PISTOL = { 23, 40 } } })
    StoreView.apply(state, { d = true, w = { WEAPON_PISTOL = {} } })
    eq(state.w, {})
end)

test("source_gives_one_loadout_entry_per_stored_weapon", function()
    local state = { i = { bread = 2 }, a = { money = 5 }, w = { WEAPON_PISTOL = { 23, 40 } } }
    local src = StoreView.source(state, function(n) return n == "bread" and "Bread" or nil end, function() return "Cash" end)
    eq(src, {
        accounts = { { name = "money", label = "Cash", money = 5 } },
        inventory = { { name = "bread", label = "Bread", count = 2 } },
        loadout = { { name = "WEAPON_PISTOL", ammo = 23, slot = 1 }, { name = "WEAPON_PISTOL", ammo = 40, slot = 2 } },
    })
end)

test("stored_weapons_of_one_kind_get_their_own_keys", function()
    local a = StoreView.keyOf({ name = "WEAPON_PISTOL", type = "weapon", slot = 1 })
    local b = StoreView.keyOf({ name = "WEAPON_PISTOL", type = "weapon", slot = 2 })
    eq({ a, b }, { "weapon::weapon_pistol#1", "weapon::weapon_pistol#2" })
    eq(StoreView.keyOf({ name = "WEAPON_PISTOL", type = "weapon" }), "weapon::weapon_pistol")
end)

test("diff_sends_only_changed_and_removed_entries", function()
    local first = {
        { name = "bread", label = "Bread", count = 2, type = "items", category = "food" },
        { name = "WEAPON_PISTOL", label = "Pistol", count = 1, type = "weapon", category = "combat" },
    }
    local sent = StoreView.index(first)
    local now, set, del = StoreView.diff(sent, {
        { name = "bread", label = "Bread", count = 3, type = "items", category = "food" },
        { name = "water", label = "Water", count = 1, type = "items", category = "food" },
    })
    eq(#set, 2)
    eq(set[1].count, 3)
    eq(set[2].name, "water")
    eq(del, { "weapon::weapon_pistol" })
    local _, set2, del2 = StoreView.diff(now, {
        { name = "bread", label = "Bread", count = 3, type = "items", category = "food" },
        { name = "water", label = "Water", count = 1, type = "items", category = "food" },
    })
    eq(#set2, 0)
    eq(#del2, 0)
end)
