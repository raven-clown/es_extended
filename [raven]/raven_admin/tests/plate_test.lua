local Plate = load_module("raven_admin/server/lib/plate.lua")

local function seq(list)
    local i = 0
    return function()
        i = i + 1
        return list[(i - 1) % #list + 1]
    end
end

local never = function() return false end

test("prefix_is_upper_case_letters_and_digits_and_leaves_three_random_characters", function()
    eq(Plate.prefix("staff"), "STAFF")
    eq(Plate.prefix("st aff-9"), "STAFF")
    eq(Plate.prefix("ADMINCAR"), "ADMIN")
    eq(Plate.prefix(nil), "")
    eq(Plate.prefix(""), "")
end)

test("plates_are_eight_characters_from_the_prefix_and_random_characters", function()
    local plate = Plate.make("STAFF", never, seq({ 1, 2, 3 }))
    eq(plate, "STAFFABC")
    eq(#Plate.make("", never), 8)
    eq(#Plate.make("ST", never), 8)
    eq(Plate.make("ST", never):sub(1, 2), "ST")
    eq(Plate.make("STAFF", never):match("^STAFF[A-Z0-9][A-Z0-9][A-Z0-9]$") ~= nil, true)
end)

test("a_taken_plate_is_drawn_again", function()
    local asked = {}
    local taken = function(plate)
        asked[#asked + 1] = plate
        return plate == "STAFFAAA"
    end
    eq(Plate.make("STAFF", taken, seq({ 1, 1, 1, 2, 2, 2 })), "STAFFBBB")
    eq(asked, { "STAFFAAA", "STAFFBBB" })
end)

test("no_plate_when_every_draw_is_taken", function()
    local tries = 0
    local always = function()
        tries = tries + 1
        return true
    end
    eq(Plate.make("STAFF", always, nil, 5), nil)
    eq(tries, 5)
end)

test("two_spawns_get_different_plates", function()
    local issued = {}
    local taken = function(plate) return issued[plate] == true end
    local rand = seq({ 4, 4, 4, 4, 4, 4, 5, 5, 5 })
    local a = Plate.make("STAFF", taken, rand)
    issued[a] = true
    local b = Plate.make("STAFF", taken, rand)
    eq(a, "STAFFDDD")
    eq(b, "STAFFEEE")
end)
