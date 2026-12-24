--@ price     fee to collect a vehicle that is out or impounded
--@ repair    extra fee for "pound + repair". true = free, nil hides that choice
--@ discount  cheaper collect fee while the player carries the item (not the repair)
--@ send      pay to have the vehicle parked in one of these garages instead of spawning it here.
--@           costs the collect fee plus send.price. Only garages of the same type are offered
--@ spawns    vector4 spawn spots, the first free one is used
--@ condition lowest state a vehicle leaves in, in percent: { engine = 50, body = 50, fuel = 30 }. nil leaves it as it is
--@ jobs, groups, account, title, object, ped, marker and blip work like in config/garages

AddPound({
    name = "city_pound",
    label = "Impound lot",
    type = "car",
    price = 3000,
    repair = 1000,
    discount = { item = "card_vip", price = 2000 },
    send = { price = 1500, garages = { "main" } },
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
