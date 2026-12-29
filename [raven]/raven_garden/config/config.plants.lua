--@ What grows. Keep a name once somebody planted it, the database remembers plants by it

--@   label      what the plate says
--@   seed       the item that is planted. Each plant needs its own
--@   minutes    how long it grows, counted only while it has water
--@   water      minutes one watering lasts for this plant, Config.Water.minutes when it is left out
--@   stages     how it looks, from at = 0 (just planted) to 1 (grown):
--@                model    any object of the game, or of a resource of your own
--@                up       how much of the model stands out of the ground, 0.02 to 1. So a plant grows with a single model
--@                lift     metres higher, below zero lower, for a model that hovers or sinks
--@   harvest    what a grown plant gives:
--@                item, count = 2 or count = { least, most }, chance in percent
--@                fixed = true: fertiliser, levels and Config.Features.theft do not change how many
--@   xp         for the track of Config.Levels
--@   level      the least level there to plant it
--@   zones      { "the name of a field", ... } of config.zones.lua, it grows only there
--@   marks      metres over the ground for the dot of features.effects, when the height of the model is wrong for it

Config.Plants = {
    cabbage = {
        label = "Cabbage",
        seed = "farm_seed_cabbage",
        minutes = 60,
        stages = {
            { at = 0.0, model = "prop_veg_crop_03_cab", up = 0.25 },
            { at = 0.35, model = "prop_veg_crop_03_cab", up = 0.5 },
            { at = 0.7, model = "prop_veg_crop_03_cab", up = 0.75 },
            { at = 1.0, model = "prop_veg_crop_03_cab" },
        },
        harvest = {
            { item = "farm_cabbage", count = { 2, 4 } },
            { item = "farm_seed_cabbage", count = 1, chance = 35, fixed = true },
        },
        xp = 10,
    },
    corn = {
        label = "Corn",
        seed = "farm_seed_corn",
        minutes = 80,
        stages = {
            { at = 0.0, model = "prop_veg_corn_01", up = 0.12 },
            { at = 0.25, model = "prop_veg_corn_01", up = 0.35 },
            { at = 0.5, model = "prop_veg_corn_01", up = 0.6 },
            { at = 0.8, model = "prop_veg_corn_01", up = 0.8 },
            { at = 1.0, model = "prop_veg_corn_01" },
        },
        harvest = {
            { item = "farm_corn", count = { 3, 5 } },
            { item = "farm_seed_corn", count = 1, chance = 35, fixed = true },
        },
        xp = 14,
    },
    pumpkin = {
        label = "Pumpkin",
        seed = "farm_seed_pumpkin",
        minutes = 105,
        stages = {
            { at = 0.0, model = "prop_veg_crop_03_pump", up = 0.2 },
            { at = 0.3, model = "prop_veg_crop_03_pump", up = 0.45 },
            { at = 0.65, model = "prop_veg_crop_03_pump", up = 0.7 },
            { at = 1.0, model = "prop_veg_crop_03_pump" },
        },
        harvest = {
            { item = "farm_pumpkin", count = { 2, 3 } },
            { item = "farm_seed_pumpkin", count = 1, chance = 30, fixed = true },
        },
        xp = 20,
    },
}
