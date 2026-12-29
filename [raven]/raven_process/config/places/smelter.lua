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
            takes = { { item = "mat_scrap", count = 2 } },
            gives = { { item = "mat_iron", count = 1 } },
            duration = 20000,
            most = 50,
            fuel = { item = "mat_wood", count = 1, every = 5 },
        },
        {
            name = "glass",
            takes = { { item = "mat_stone", count = 3 } },
            gives = { { item = "mat_glass", count = { 1, 2 } } },
            duration = 30000,
            most = 40,
            fuel = { item = "mat_wood", count = 1, every = 4 },
        },
    },
})
