--@ Replaces the old fish shop: fish and wood sold for cash. Field list in economy.lua

AddShop({
    id = "economy_fish",
    label = "ECONOMY | 2",
    description = "Fish and timber buyer",
    icon = "fish",
    account = "money",
    points = {
        { coords = vector3(-1544.92, 1385.47, 129.56), heading = 315.56, radius = 2.0 },
    },
    blip = { enable = true, sprite = 622, color = 0, scale = 1.0, name = "ECONOMY | 2" },
    object = { model = "dx_seacity_reception", ground = true },
    offers = {
        { sell = "work_fish_1", price = 200 },
        { sell = "work_fish_2", price = 50 },
        { sell = "work_fish_3", price = 240 },
        { sell = "work_tree", price = 3000 },
    },
})
