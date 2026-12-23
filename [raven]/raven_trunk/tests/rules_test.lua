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

test("the_first_special_rule_that_matches_is_used", function()
    local function hash(name)
        return ({ stockade = 11, sultan = 12 })[name]
    end
    local specials = TrunkRules.specials({
        { models = { "stockade" } },
        { types = { "boat" }, plates = { " cop 001 " } },
        {},
    }, hash)
    eq(TrunkRules.specialOf(specials, "X", hash("stockade"), "boat"), 1)
    eq(TrunkRules.specialOf(specials, "X", hash("sultan"), "boat"), 2)
    eq(TrunkRules.specialOf(specials, "COP 001"), 2)
    eq(TrunkRules.specialOf(specials, "X", hash("sultan"), "automobile"), nil)
    eq(TrunkRules.specialOf(TrunkRules.specials(nil, hash), "X"), nil)
end)

test("the_state_of_a_vehicle_is_asked_only_for_the_rules_that_are_on", function()
    local asked = {}
    local function state(engine, occupied, speed)
        return {
            engine = function() asked[#asked + 1] = "engine" return engine end,
            occupied = function() asked[#asked + 1] = "occupied" return occupied end,
            speed = function() asked[#asked + 1] = "speed" return speed end,
        }
    end
    eq(TrunkRules.unusable({ wrecked = true, occupied = true }, state(-1, true, 90)), nil)
    eq(TrunkRules.unusable(nil, state(-1, true, 90)), nil)
    eq(asked, {})
    local strict = { wrecked = false, occupied = false, maxSpeed = 2.0 }
    eq(TrunkRules.unusable(strict, state(0, false, 0)), "wrecked")
    eq(TrunkRules.unusable(strict, state(900, true, 0)), "occupied")
    eq(TrunkRules.unusable(strict, state(900, false, 2.5)), "moving")
    eq(TrunkRules.unusable(strict, state(900, false, 2.0)), nil)
end)

test("slots_are_one_number_or_a_table_like_the_capacity", function()
    local function hash(name) return #name end
    local same = TrunkRules.slotCaps(12, hash)
    eq({ TrunkRules.slotsOf(same, "ABC", 5, "bike"), TrunkRules.slotsOf(same, "ABC") }, { 12, 12 })
    eq(TrunkRules.slotsOf(TrunkRules.slotCaps(nil, hash), "ABC", 5, "bike"), nil)
    local caps = TrunkRules.slotCaps({ default = 20, types = { bike = 3, boat = 0 }, models = { sandking = 40 }, plates = { ["vip 1"] = 99 } }, hash)
    eq(TrunkRules.slotsOf(caps, "VIP 1", 8, "bike"), 99)
    eq(TrunkRules.slotsOf(caps, "ABC", 8, "bike"), 40)
    eq(TrunkRules.slotsOf(caps, "ABC", 5, "bike"), 3)
    eq(TrunkRules.slotsOf(caps, "ABC", 5, "boat"), nil)
    eq(TrunkRules.slotsOf(caps, "ABC", 5, "automobile"), 20)
end)
