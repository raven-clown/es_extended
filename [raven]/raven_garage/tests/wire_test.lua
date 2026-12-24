load_module("raven_lib/shared/domain/row.lua")
local Wire = load_module("raven_garage/shared/domain/wire.lua")

local function same(kind, row)
    local packed = Wire[kind].pack(row)
    for key in pairs(packed) do
        eq(math.type(key), "integer", "no field names are sent")
    end
    eq(Wire[kind].unpack(packed), row)
end

test("a_vehicle_card_comes_back_whole", function()
    same("vehicle", {
        plate = "ABC 123", model = 970598228, state = "impounded", role = "renter", name = "Red", garage = "main",
        fuel = 40, engine = 100, body = 90, tyres = 2, trunk = true, free = true, shell = false, expires = 1700000000,
        rentUntil = 1700003600, other = "Somchai", noRent = true,
    })
    same("vehicle", { plate = "ABC 123", state = "here", role = "owner" })
    same("vehicle", { plate = "ABC 123", state = "out", role = "group", group = "HWK", with = "Somchai", lent = "Malee", no = "held" })
end)

test("a_key_and_a_rental_come_back_whole", function()
    same("key", { plate = "ABC 123", model = 1, state = "expired", role = "owner", give = false, giveWhy = "locked", rent = true })
    same("rental", { owner_name = "A", renter_name = "B", hours = 4, price = 100, fee = 0, started_at = 1, ends_at = 2, ended_at = 2, end_reason = "time" })
end)
