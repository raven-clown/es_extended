Core = {}
Config = {}

local vehicles = {}
local plates = {}
local owned = {}
local dbDown = false

GetAllVehicles = function() return vehicles end
GetVehicleNumberPlateText = function(entity) return plates[entity] end
MySQL = {
    scalar = {
        await = function(_, params)
            if dbDown then
                error("db down")
            end
            return owned[params[1]] and 1 or nil
        end,
    },
}

local exported = {}
exports = function(name, fn) exported[name] = fn end

load_module("es_extended/server/modules/plates.lua")

local function seq(list)
    local i = 0
    return function()
        i = i + 1
        return list[(i - 1) % #list + 1]
    end
end

local never = function() return false end

local function shape(plate)
    return plate:match("^%u%u%u %d%d%d%d?$") ~= nil or plate:match("^%u%u%u%u %d%d%d$") ~= nil
end

test("letters_are_three_or_four_of_a_to_z", function()
    eq(Core.PlateLetters("stf"), "STF")
    eq(Core.PlateLetters("RAVN"), "RAVN")
    eq(Core.PlateLetters("ST"), nil)
    eq(Core.PlateLetters("STAFF"), nil)
    eq(Core.PlateLetters("ST1"), nil)
    eq(Core.PlateLetters(nil), nil)
end)

test("three_letters_take_three_or_four_digits_and_four_letters_take_three", function()
    eq(Core.MakePlate("STF", never, seq({ 3, 1, 2, 3 })), "STF 123")
    eq(Core.MakePlate("STF", never, seq({ 4, 1, 2, 3, 4 })), "STF 1234")
    eq(Core.MakePlate("RAVN", never, seq({ 7, 0, 7 })), "RAVN 707")
end)

test("random_letters_come_first_when_none_are_given", function()
    eq(Core.MakePlate(nil, never, seq({ 3, 1, 2, 3, 3, 9, 9, 9 })), "ABC 999")
    eq(Core.MakePlate("bad1", never, seq({ 4, 1, 2, 3, 4, 5, 5, 5 })), "ABCD 555")
end)

test("every_plate_fits_eight_characters", function()
    for _ = 1, 300 do
        local plate = Core.MakePlate(nil, never)
        eq(shape(plate), true, plate)
        eq(#plate <= 8, true, plate)
    end
end)

test("a_taken_plate_is_drawn_again_and_nil_when_all_are_taken", function()
    local asked = {}
    local taken = function(plate)
        asked[#asked + 1] = plate
        return plate == "STF 111"
    end
    eq(Core.MakePlate("STF", taken, seq({ 3, 1, 1, 1, 3, 2, 2, 2 })), "STF 222")
    eq(asked, { "STF 111", "STF 222" })
    eq(Core.MakePlate("STF", function() return true end, nil, 5), nil)
end)

test("the_export_skips_plates_on_owned_vehicles_in_the_world_and_handed_out", function()
    local plate = exported.generatePlate("STF")
    eq(shape(plate), true)
    eq(plate:sub(1, 4), "STF ")

    local seen = {}
    for _ = 1, 200 do
        local p = exported.generatePlate()
        eq(seen[p], nil, "handed out twice " .. tostring(p))
        seen[p] = true
    end
end)

test("plates_in_the_database_or_the_world_are_not_handed_out", function()
    owned["QQQ 100"] = true
    vehicles = { 11 }
    plates[11] = " QQQ 200 "
    local real = math.random
    local feed = seq({ 3, 1, 0, 0, 3, 2, 0, 0, 3, 3, 0, 0 })
    math.random = function(...) return select("#", ...) == 2 and feed() or real(...) end
    local ok, plate = pcall(exported.generatePlate, "QQQ")
    math.random = real
    eq(ok, true)
    eq(plate, "QQQ 300")
end)

test("a_database_error_never_hands_out_a_plate", function()
    dbDown = true
    eq(exported.generatePlate("ZZZ"), nil)
    dbDown = false
end)
