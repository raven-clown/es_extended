--@ The items are in sql/items.sql

--@ The watering can. The core has no data on a single item, so every use that is left is an item of its own: %d is the number.
--@ The water stays with the can when it is traded, dropped or put into a trunk, and two cans never mix
Config.Can = {
    empty = "tool_wateringcan",
    filled = "tool_wateringcan_%d",
    --@ How often a full can waters. With more than 10 add the items for it
    uses = 5,
    --@ The same for who carries Config.Vip.item while they fill it
    vip = 10,
}

Config.Water = {
    --@ How long one watering lasts. A plant in config.plants.lua can have its own
    minutes = 15,
    --@ A plant with more than this part of its water left does not take any, 0.05 to 1
    again = 0.9,
}

--@ Places to fill the can, for example a well or a tap. radius is in metres, label is what the plate says there
Config.WaterPlaces = {
    -- { coords = vector3(2029.5, 4980.5, 42.1), radius = 2.0, label = "Well" },
}

--@ One for each plant. The name is the item.
--@   speed   how much faster it grows from then on
--@   yield   the harvest times this
Config.Fertilisers = {
    farm_fert = { label = "Fertiliser", speed = 1.5 },
    farm_fert_fast = { label = "Fast fertiliser", speed = 2.0 },
    farm_fert_rich = { label = "Rich fertiliser", speed = 1.0, yield = 1.5 },
}
