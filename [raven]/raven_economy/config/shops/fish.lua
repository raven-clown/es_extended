--@ Replaces the old fish shop: fish and wood sold for cash. Field list in economy.lua

AddShop({
    id = "buyer_fish",
    label = "Fish buyer",
    description = "Buys fish and timber",
    icon = "fish",
    account = "money",
    points = {
        { coords = vector3(-1544.92, 1385.47, 129.56), heading = 315.56, radius = 2.0 },
    },
    blip = { enable = true, sprite = 622, color = 0, scale = 1.0, name = "Fish buyer" },
    object = { model = "dx_seacity_reception", ground = true },
    offers = {
        { sell = "sea_mackerel", price = 200 },
        { sell = "sea_sardine", price = 50 },
        { sell = "sea_bass", price = 240 },
        { sell = "mat_wood", price = 3000 },
    },
})
