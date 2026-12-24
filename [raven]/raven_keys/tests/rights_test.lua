local Rights = load_module("raven_keys/shared/domain/rights.lua")
local NOW = 1000000

test("plate_is_trimmed_and_upper_cased", function()
    eq(Rights.plate("  ab 123  "), "AB 123")
    eq(Rights.plate("   "), nil)
    eq(Rights.plate(42), nil)
    eq(Rights.plate("1234567890123"), nil)
end)

test("owner_has_the_key", function()
    eq(Rights.role({ role = "owner", owner = "a" }, NOW), "owner")
end)

test("owner_loses_the_key_while_rented_out", function()
    local key = { role = "owner", owner = "a", renter = "b", rentUntil = NOW + 60 }
    eq({ Rights.role(key, NOW) }, { nil, "rented_out" })
    key.rentUntil = NOW - 1
    eq(Rights.role(key, NOW), "owner")
end)

test("renter_has_the_key_until_the_rental_ends", function()
    local key = { role = "renter", owner = "a", renter = "b", rentUntil = NOW + 60 }
    eq(Rights.role(key, NOW), "renter")
    key.rentUntil = NOW
    eq({ Rights.role(key, NOW) }, { nil, "rent_over" })
end)

test("who_took_a_vehicle_of_a_group_out_last_has_its_key", function()
    eq(Rights.role({ role = "holder", owner = "gang:1" }, NOW), "holder")
    eq({ Rights.role({ role = "holder", owner = "a", expires = NOW }, NOW) }, { nil, "expired" })
end)

test("expired_vehicle_opens_for_nobody", function()
    eq({ Rights.role({ role = "owner", owner = "a", expires = NOW }, NOW) }, { nil, "expired" })
    eq(Rights.role({ role = "owner", owner = "a", expires = NOW + 1 }, NOW), "owner")
end)

test("no_key_means_not_owner", function()
    eq({ Rights.role(nil, NOW) }, { nil, "not_owner" })
    eq({ Rights.role({ role = "thief" }, NOW) }, { nil, "not_owner" })
end)

test("granted_keys_expire_and_clean_up", function()
    local store = {}
    Rights.grant(store, "a", "AB1", NOW + 10)
    Rights.grant(store, "a", "AB2")
    eq(Rights.granted(store, "a", "AB1", NOW), true)
    eq(Rights.granted(store, "a", "AB2", NOW + 99999), true)
    eq(Rights.granted(store, "a", "AB1", NOW + 10), false)
    eq(store.a.AB1, nil)
    eq(Rights.granted(store, "b", "AB2", NOW), false)
    Rights.revoke(store, "a", "AB2")
    eq(store.a, nil)
end)

test("revoke_without_plate_drops_every_key", function()
    local store = {}
    Rights.grant(store, "a", "X1")
    Rights.grant(store, "a", "X2")
    Rights.revoke(store, "a")
    eq(store, {})
end)

test("sweep_removes_only_expired", function()
    local store = {}
    Rights.grant(store, "a", "OLD", NOW - 1)
    Rights.grant(store, "a", "NEW", NOW + 100)
    Rights.grant(store, "b", "GONE", NOW)
    Rights.sweep(store, NOW)
    eq(store, { a = { NEW = NOW + 100 } })
end)

test("candidates_accept_positive_integers_only", function()
    eq(Rights.candidates({ 5, 7, 5 }, 6), { 5, 7 })
    eq(Rights.candidates({ 1, 2, 3, 4 }, 2), { 1, 2 })
    eq(Rights.candidates({ 1, "x" }, 6), nil)
    eq(Rights.candidates({ 1.5 }, 6), nil)
    eq(Rights.candidates({ 0 }, 6), nil)
    eq(Rights.candidates({}, 6), nil)
    eq(Rights.candidates("1", 6), nil)
end)

test("limit_blocks_presses_inside_the_window", function()
    local store = {}
    eq(Rights.limited(store, 1, 1000, 1000), false)
    eq(Rights.limited(store, 1, 1500, 1000), true)
    eq(Rights.limited(store, 1, 2000, 1000), false)
    eq(Rights.limited(store, 2, 1500, 1000), false)
end)

test("models_match_across_signed_and_unsigned_hashes", function()
    eq(Rights.sameModel(3078201489, -1216765807), true)
    eq(Rights.sameModel(-1216765807, -1216765807), true)
    eq(Rights.sameModel(1, 2), false)
    eq(Rights.sameModel(nil, 2), false)
    eq(Rights.sameModel("adder", 2), false)
end)
