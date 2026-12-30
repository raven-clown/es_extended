--@ Furnaces: fill them and walk away. They go on while the player or the server is offline. Every option is explained in rice_mill.lua
AddPlace({
    name = "smelter",
    label = "Smelter",
    way = "furnace",
    furnaces = 3,
    points = {
        { coords = vector3(1109.03, -2007.61, 30.94), radius = 2.5 },
    },
    blip = { sprite = 436, color = 17, scale = 0.7, label = "Smelter" },
    recipes = {
        {
            name = "iron",
            --@ 3 for 1 is quick, 25 for 10 takes longer and gives more
            rates = {
                { takes = { { item = "mat_scrap", count = 3 } }, gives = { { item = "mat_iron", count = 1 } }, duration = 20000, most = 50 },
                { takes = { { item = "mat_scrap", count = 25 } }, gives = { { item = "mat_iron", count = 10 } }, duration = 180000, most = 5 },
            },
            fuel = { item = "mat_wood", count = 1, every = 5 },
        },
        {
            name = "glass",
            takes = { { item = "mat_stone", count = 5 } },
            gives = { { item = "mat_glass", count = 1 } },
            duration = 30000,
            most = 40,
            fuel = { item = "mat_wood", count = 1, every = 4 },
        },
        {
            --@ Nobody knows what comes out: one of these, the bigger the weight the more often
            name = "mixed",
            label = "Mixed scrap",
            takes = { { item = "mat_scrap", count = 5 } },
            gives = {
                { oneOf = {
                    { item = "mat_iron", count = { 1, 3 }, weight = 60 },
                    { item = "mat_copper", count = { 1, 2 }, weight = 30 },
                    { item = "mat_parts", count = 1, weight = 10 },
                } },
            },
            duration = 30000,
            most = 40,
            fuel = { item = "mat_wood", count = 1, every = 4 },
        },
    },
})
