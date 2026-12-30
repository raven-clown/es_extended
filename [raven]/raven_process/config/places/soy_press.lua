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
            name = "soy",
            takes = { { item = "farm_soy", count = 2 }, { item = "food_water", count = 1 } },
            --@ The same goods, and the player says what becomes of them
            choices = {
                { name = "milk", gives = { { item = "food_soymilk", count = 1 } } },
                { name = "tofu", gives = { { item = "food_tofu", count = 1 } } },
            },
            duration = 3000,
            most = 20,
            --@ Three steps, only the best one in the bag counts
            boosts = { { item = "card_booster", faster = 15 }, { item = "card_premium", faster = 25 }, { item = "card_vip", faster = 35 } },
        },
    },
})
