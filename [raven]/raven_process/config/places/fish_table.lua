--@ By hand: one press is one fish. Every option is explained in rice_mill.lua
AddPlace({
    name = "fish_table",
    label = "Fish table",
    way = "hand",
    points = {
        { coords = vector3(-1849.36, -1191.12, 14.31), radius = 1.5 },
        { coords = vector3(-1845.92, -1194.05, 14.31), radius = 1.5 },
    },
    blip = { sprite = 68, color = 3, scale = 0.7, label = "Fish table" },
    act = "bench",
    effects = { lucky = "shine" },
    recipes = {
        {
            name = "salmon",
            takes = { { item = "sea_salmon", count = 1 } },
            gives = { { item = "food_fillet", count = 2 } },
            duration = 3000,
            --@ Won raises the chance for one more, lost still gives the fillets
            game = { name = "ring", difficulty = "easy" },
            extra = 15,
        },
        {
            name = "mackerel",
            takes = { { item = "sea_mackerel", count = 1 } },
            gives = { { item = "food_fillet", count = 1 } },
            duration = 2000,
        },
    },
})
