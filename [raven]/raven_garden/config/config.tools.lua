--@ The items are in sql/items.sql

--@ The watering can. The water stays with it when it is traded, dropped or put into a trunk, and two cans never mix
Config.Can = {
    --@ The can with a bar in the bag: raven_core 3.22.0 or newer with this item turned on in its config/itemuses.lua.
    --@ How much fits is uses there. false = only the names below
    item = "tool_can",
    --@ The can without it, where every use that is left is an item of its own: %d is the number. Whoever has one of these keeps it,
    --@ was in config/itemuses.lua turns them into the item above
    empty = "tool_wateringcan",
    filled = "tool_wateringcan_%d",
    --@ How often a full can waters, never more than fits. With more than 10 of the old names add the items for it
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
