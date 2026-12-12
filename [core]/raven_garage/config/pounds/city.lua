--@ price     fee to collect a vehicle that is out or impounded
--@ discount  cheaper fee while the player carries the item
--@ spawns    vector4 spawn spots, the first free one is used

AddPound({
    name = "city_pound",
    label = "Impound lot",
    type = "car",
    price = 3000,
    discount = { item = "card_vip", price = 2000 },
    points = {
        { coords = vector3(409.25, -1623.08, 29.29), radius = 2.0 },
    },
    spawns = {
        vector4(401.78, -1631.44, 29.29, 140.0),
        vector4(399.38, -1634.06, 29.29, 140.0),
    },
    marker = { sprite = 36, size = 1.0, distance = 15.0, offset = 0.0, rotate = true },
    blip = { enable = true, name = "Impound", sprite = 326, color = 47, scale = 0.7 },
})
