--@ garage         garage name the vehicle is stored into
--@ type           owned_vehicles.type this point accepts
--@ auto           store as soon as the driver enters the point, no key press
--@ deleteUnowned  also remove vehicles the driver does not own (they are not stored)
--@ link           link the stored vehicle's trunk to the player for raven_trunk (rules in its CanStore hook)
--@ jobs, groups   who may use it, like in config/garages
--@ price          fee to store a vehicle here, nil is free. account is where it is paid from
--@ title, marker and blip work like in config/garages
--@ exit           where the player is placed after storing. nil leaves them where the vehicle was

AddStore({
    garage = "main",
    type = "car",
    coords = vector3(223.39, -793.37, 30.71),
    radius = 4.0,
    auto = false,
    deleteUnowned = false,
    link = false,
    marker = { sprite = 1, size = 7.0, height = 0.6, distance = 30.0, offset = -1.0, idle = { 36, 205, 255, 120 }, active = { 205, 205, 255, 150 } },
})

AddStore({
    garage = "police",
    type = "car",
    jobs = { police = 0 },
    coords = vector3(452.27, -1021.98, 28.39),
    radius = 4.0,
    marker = { sprite = 1, size = 7.0, height = 0.6, distance = 30.0, offset = -1.0 },
})
