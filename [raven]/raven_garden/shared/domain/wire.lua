GardenWire = {}

--@ A plant on its way to a player: 29 bytes. Names of kinds and fertilisers are their place in the config, metres are centimetres,
--@ and the owner is a number that only counts until the resource stops

local Wire = GardenWire
local PLANT <const> = "<I4BBi3i3i3BI3I4I4I2"
local MOST <const> = 8388607

Wire.SIZE = string.packsize(PLANT)

--@ What a client asks for and the server answers with
Wire.PLANT, Wire.WATER, Wire.FEED, Wire.HARVEST, Wire.REFILL = 1, 2, 3, 4, 5
Wire.NAMES = { "plant", "water", "feed", "harvest", "refill" }

---@return integer|nil centimetres, nil outside of what fits
function Wire.centimetres(value)
    if type(value) ~= "number" or value ~= value or value > MOST / 100 or value < -MOST / 100 then
        return nil
    end
    return math.floor(value * 100 + 0.5)
end

---@param plant table { id, kind, food, x, y, z, heading, number } with whole kinds and foods, 0 for no fertiliser
---@return string
function Wire.pack(plant, grown, at, water)
    return PLANT:pack(plant.id, plant.kind, plant.food, Wire.centimetres(plant.x), Wire.centimetres(plant.y), Wire.centimetres(plant.z),
        plant.heading, plant.number, grown, at, water)
end

---@param data string As many plants as there are
---@param run fun(plant: table)
function Wire.read(data, run)
    for from = 1, #data - Wire.SIZE + 1, Wire.SIZE do
        local id, kind, food, x, y, z, heading, number, grown, at, water = PLANT:unpack(data, from)
        run({ id = id, kind = kind, food = food, x = x / 100, y = y / 100, z = z / 100, heading = heading, number = number, grown = grown, at = at, water = water })
    end
end

return Wire
