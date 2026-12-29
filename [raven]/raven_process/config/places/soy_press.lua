--@ All at once: everything comes at the end, and who stops earlier gets what is done. Every option is explained in rice_mill.lua
AddPlace({
    name = "soy_press",
    label = "Soy press",
    way = "batch",
    points = {
        { coords = vector3(2433.67, 4969.42, 42.35), radius = 2.0 },
    },
    blip = { sprite = 478, color = 2, scale = 0.7, label = "Soy press" },
    act = "watch",
    effects = { work = "splash", stop = "done" },
    recipes = {
        {
            name = "soymilk",
            takes = { { item = "farm_soy", count = 2 }, { item = "food_water", count = 1 } },
            gives = { { item = "food_soymilk", count = 1 } },
            duration = 3000,
            most = 20,
            boosts = { { item = "card_booster", faster = 25 } },
        },
    },
})
