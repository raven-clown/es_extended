joaat = function(s)
    local h = 0
    for i = 1, #s do h = (h * 31 + s:byte(i)) & 0xFFFFFFFF end
    return h
end

local Rent = load_module("[core]/raven_garage/server/rent_rules.lua")
local NOW = 1000000
local cfg = { enabled = true, fee = 15000, feePercent = 0, maxHours = 168, maxPrice = 1000000, blacklist = { "rhino" } }

local function row(extra)
    local r = { plate = "ABC 1234", owner = "char1:a", stored = true, parking = "main", props = { model = joaat("sultan") } }
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

test("quote_fixed_fee", function()
    eq(Rent.quote(50000, cfg), { price = 50000, fee = 15000, ownerGets = 50000 })
end)

test("quote_percent_fee", function()
    eq(Rent.quote(50000, { fee = 1000, feePercent = 10 }), { price = 50000, fee = 6000, ownerGets = 50000 })
end)

test("validate_ok", function()
    eq({ Rent.validate(row(), "char1:a", "main", 24, 5000, cfg, NOW) }, { true })
end)

test("validate_refuses_rented", function()
    eq({ Rent.validate(row({ renter = "char2:b", rentUntil = NOW + 10 }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "rented_out" })
end)

test("validate_refuses_expiring", function()
    eq({ Rent.validate(row({ expires = NOW + 999 }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "expiring_cannot" })
end)

test("validate_refuses_blacklisted_model", function()
    eq({ Rent.validate(row({ props = { model = joaat("rhino") } }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "rent_blacklisted" })
end)

test("validate_hours_and_price_bounds", function()
    eq({ Rent.validate(row(), "char1:a", "main", 0, 5000, cfg, NOW) }, { false, "rent_bad_hours" })
    eq({ Rent.validate(row(), "char1:a", "main", 169, 5000, cfg, NOW) }, { false, "rent_bad_hours" })
    eq({ Rent.validate(row(), "char1:a", "main", 1.5, 5000, cfg, NOW) }, { false, "rent_bad_hours" })
    eq({ Rent.validate(row(), "char1:a", "main", 24, 0, cfg, NOW) }, { false, "rent_bad_price" })
    eq({ Rent.validate(row(), "char1:a", "main", 24, 1000001, cfg, NOW) }, { false, "rent_bad_price" })
end)

test("validate_refuses_not_parked_here", function()
    eq({ Rent.validate(row({ parking = "airport" }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "not_here" })
    eq({ Rent.validate(row({ stored = false }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "not_here" })
    eq({ Rent.validate(row({ pound = "police" }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "not_here" })
end)

test("validate_refuses_not_owner_and_disabled", function()
    eq({ Rent.validate(row(), "char9:z", "main", 24, 5000, cfg, NOW) }, { false, "not_owner" })
    eq({ Rent.validate(row(), "char1:a", "main", 24, 5000, { enabled = false }, NOW) }, { false, "rent_disabled" })
end)

test("validate_any_garage_when_nil", function()
    eq({ Rent.validate(row({ parking = "airport" }), "char1:a", nil, 24, 5000, cfg, NOW) }, { true })
    eq({ Rent.validate(row({ stored = false }), "char1:a", nil, 24, 5000, cfg, NOW) }, { false, "not_here" })
end)

test("validate_refuses_rent_lock", function()
    eq({ Rent.validate(row({ locks = 2 }), "char1:a", "main", 24, 5000, cfg, NOW) }, { false, "rent_blocked" })
    eq({ Rent.validate(row({ locks = 1 }), "char1:a", "main", 24, 5000, cfg, NOW) }, { true })
end)

local gcfg = { enabled = true, blacklist = { "rhino" }, passRental = true }

test("give_owner_ok_and_blocks", function()
    eq({ Rent.canGive(row(), "char1:a", gcfg, NOW) }, { true, "owner" })
    eq({ Rent.canGive(row({ locks = 1 }), "char1:a", gcfg, NOW) }, { false, "give_blocked" })
    eq({ Rent.canGive(row({ props = { model = joaat("rhino") } }), "char1:a", gcfg, NOW) }, { false, "give_blocked" })
    eq({ Rent.canGive(row({ expires = NOW + 50 }), "char1:a", gcfg, NOW) }, { false, "expiring_cannot" })
    eq({ Rent.canGive(row({ pound = "police" }), "char1:a", gcfg, NOW) }, { false, "not_stored" })
    eq({ Rent.canGive(row(), "char1:a", { enabled = false }, NOW) }, { false, "give_disabled" })
end)

test("give_owner_refused_while_rented", function()
    eq({ Rent.canGive(row({ renter = "char2:b", rentUntil = NOW + 100 }), "char1:a", gcfg, NOW) }, { false, "rented_out" })
end)

test("give_renter_pass_rules", function()
    local r = row({ renter = "char2:b", rentUntil = NOW + 100 })
    eq({ Rent.canGive(r, "char2:b", { enabled = true }, NOW) }, { false, "renter_cannot" })
    eq({ Rent.canGive(row({ renter = "char2:b", rentUntil = NOW + 100, locks = 1 }), "char2:b", gcfg, NOW) }, { false, "give_blocked" })
    eq({ Rent.canGive(row({ renter = "char2:b", rentUntil = NOW + 100, props = { model = joaat("rhino") } }), "char2:b", gcfg, NOW) }, { false, "give_blocked" })
    eq({ Rent.canGive(row({ renter = "char2:b", rentUntil = NOW + 100, stored = false }), "char2:b", gcfg, NOW) }, { false, "not_stored" })
    eq({ Rent.passTarget(r, "char1:a"), Rent.passTarget(r, "char3:c"), Rent.passTarget(r, "char2:b") }, { false, true, false })
end)

test("give_renter_passes_rental", function()
    local r = row({ renter = "char2:b", rentUntil = NOW + 100 })
    eq({ Rent.canGive(r, "char2:b", gcfg, NOW) }, { true, "renter" })
    eq({ Rent.canGive(r, "char2:b", { enabled = true, passRental = false }, NOW) }, { false, "renter_cannot" })
    eq({ Rent.canGive(row({ renter = "char2:b", rentUntil = NOW - 1 }), "char2:b", gcfg, NOW) }, { false, "not_owner" })
    eq({ Rent.canGive(r, "char9:z", gcfg, NOW) }, { false, "not_owner" })
end)

test("end_time", function()
    eq(Rent.untilOf(24, NOW), NOW + 86400)
end)
