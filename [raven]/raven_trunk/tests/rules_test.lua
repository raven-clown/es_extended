load_module("raven_trunk/shared/domain/trunk.lua")

local function hash(name)
    return name == "sandking" and 77 or 5
end

local caps = TrunkRules.caps({ default = 50, types = { bike = 5 }, models = { sandking = 500, [-1] = 9 }, plates = { [" vip 1 "] = 900 } }, hash)

test("a_plate_is_trimmed_upper_case_and_at_most_twelve", function()
    eq(TrunkRules.plate("  abc 12 "), "ABC 12")
    eq(TrunkRules.plate("   "), nil)
    eq(TrunkRules.plate("1234567890123"), nil)
    eq(TrunkRules.plate(12), nil)
end)

test("the_plate_beats_the_model_which_beats_the_type", function()
    eq(TrunkRules.capacityOf(caps, "VIP 1", "sandking", "bike"), 900)
    eq(TrunkRules.capacityOf(caps, "ABC", 77, "bike"), 500)
    eq(TrunkRules.capacityOf(caps, "ABC", 0xFFFFFFFF, nil), 9)
    eq(TrunkRules.capacityOf(caps, "ABC", 1, "bike"), 5)
    eq(TrunkRules.capacityOf(caps, "ABC", nil, "boat"), 50)
end)

local access = { owner = true, admin = true, unowned = false, unlocked = false, jobs = { police = "locked", taxi = "unlocked" } }

local function who(job, admin)
    return { identifier = "me", job = job, admin = function() return admin == true end }
end

local function lock(value)
    return function() return value end
end

test("who_may_open_and_by_what_right", function()
    eq(TrunkRules.via(access, who("unemployed"), "me", lock(true)), "owner")
    eq(TrunkRules.via(access, who("unemployed", true), "you", lock(true)), "admin")
    eq(TrunkRules.via(access, who("police"), "you", lock(true)), "job")
    eq(TrunkRules.via(access, who("taxi"), "you", lock(false)), "unlocked")
    eq(TrunkRules.via(access, who("taxi"), "you", lock(true)), nil)
    eq(TrunkRules.via(access, who("unemployed"), "you", lock(false)), nil)
    eq(TrunkRules.via(access, who("police"), nil, lock(false)), nil)
end)

test("a_right_is_checked_again_while_the_trunk_is_open", function()
    eq(TrunkRules.still(access, who("unemployed"), "owner", lock(true)), true)
    eq(TrunkRules.still(access, who("unemployed"), "remote", lock(true)), true)
    eq(TrunkRules.still(access, who("unemployed"), "admin", lock(true)), false)
    eq(TrunkRules.still(access, who("police"), "job", lock(true)), true)
    eq(TrunkRules.still(access, who("unemployed"), "job", lock(true)), false)
    eq(TrunkRules.still(access, who("taxi"), "unlocked", lock(false)), true)
    eq(TrunkRules.still(access, who("taxi"), "unlocked", lock(true)), false)
end)

test("room_is_counted_by_pieces_or_by_weight", function()
    eq(TrunkRules.room(8, 5, 1), 5)
    eq(TrunkRules.room(8, 5, 2), 2)
    eq(TrunkRules.room(8, 0.3, 0.1), 3)
    eq(TrunkRules.room(8, -1, 1), 0)
    eq(TrunkRules.room(8, 0, 0), 8)
end)

test("a_player_takes_what_weight_and_limit_allow", function()
    local function free() return 30 end
    local function owned() return 4 end
    eq(TrunkRules.fits(8, { weight = 10 }, free, owned), 3)
    eq(TrunkRules.fits(8, { weight = 0, limit = 6 }, free, owned), 2)
    eq(TrunkRules.fits(8, { weight = 1, limit = -1 }, free, owned), 8)
    eq(TrunkRules.fits(8, { limit = 2 }, free, owned), 0)
    eq(TrunkRules.fits(8, nil, free, owned), 0)
end)

test("a_plate_written_as_a_number_still_has_its_capacity", function()
    local numbered = TrunkRules.caps({ default = 50, plates = { [12345678] = 100 } }, hash)
    eq(TrunkRules.capacityOf(numbered, "12345678"), 100)
end)
