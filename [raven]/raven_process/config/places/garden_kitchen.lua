--@ What players grow with raven_garden, made into something that sells for more. Harvests are items like any other, so a recipe only
--@ names them. Every option is explained in rice_mill.lua
AddPlace({
    name = "garden_kitchen",
    label = "Garden kitchen",
    way = "steady",
    points = {
        { coords = vector3(1706.85, 4938.12, 42.08), radius = 2.0 },
    },
    blip = { sprite = 478, color = 25, scale = 0.7, label = "Garden kitchen" },
    act = "bench",
    effects = { work = "splash" },
    recipes = {
        {
            name = "cornmeal",
            rates = {
                { takes = { { item = "farm_corn", count = 3 } }, gives = { { item = "food_cornmeal", count = 1 } }, duration = 4000, most = 50 },
                { takes = { { item = "farm_corn", count = 25 } }, gives = { { item = "food_cornmeal", count = { 9, 11 } } }, duration = 25000, most = 10 },
            },
        },
        {
            name = "pickles",
            takes = { { item = "farm_cabbage", count = 2 }, { item = "food_water", count = 1 } },
            gives = { { item = "food_pickles", count = 1 } },
            duration = 6000,
        },
        {
            name = "soup",
            takes = { { item = "farm_pumpkin", count = 1 }, { item = "food_water", count = 1 } },
            gives = { { item = "food_pumpkinsoup", count = { 1, 2 } } },
            duration = 6000,
            --@ Now and then a seed is left to plant again
            bonus = { { item = "farm_seed_pumpkin", count = 1, chance = 10 } },
        },
    },
})
