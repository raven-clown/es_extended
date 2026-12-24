--@ name     garage id stored in owned_vehicles.parking (keep it short and unique)
--@ type     owned_vehicles.type this garage handles: car, boat, aircraft, heli ...
--@ jobs     job name -> lowest grade. nil lets everyone use it
--@ groups   gangs that may use it, by tag, type or id: { "HWK", "mc" }. true is every gang. nil lets everyone use it. Works
--@          in config/pounds and config/stores too
--@ options  true = free, a number = price, false or nil = hidden
--@          transfer lets players take out vehicles parked in another garage of the same type
--@ points   where players open the garage menu
--@ spawns   vector4 spawn spots, the first free one is used
--@ account  account the prices are paid from, nil uses Config.Account
--@ title    text floating over the points: { text = "Garage", distance = 15.0, offset = 0.85, scale = 0.35, font = 4,
--@          outline = true, idle = { 103, 177, 186 }, active = { 62, 199, 88 } }
--@ object   prop at the points: { model = "prop_parkingpay", heading = 0.0, offset = 0.0, ground = true, collision = true }
--@ ped      ped at the points: { model = "s_m_y_valet_01", heading = 0.0, offset = -1.0, collision = false,
--@          animation = { dict = "...", clip = "...", flag = 1 } } or animation = { scenario = "WORLD_HUMAN_CLIPBOARD" }
--@ marker   sprite, size, height, distance, offset, rotate, idle and active colours { r, g, b, a }. enable = false hides it
--@ blip     enable, name, sprite, color, scale

AddGarage({
    name = "main",
    label = "Legion garage",
    type = "car",
    options = { spawn = true, repair = 500, refuel = 200, trunk = true, rename = true, transfer = 1000 },
    points = {
        { coords = vector3(215.8, -810.06, 30.73), radius = 2.0 },
    },
    spawns = {
        vector4(229.7, -800.12, 30.57, 157.84),
        vector4(232.37, -793.89, 30.6, 159.43),
        vector4(234.96, -787.62, 30.62, 158.82),
    },
    marker = { sprite = 36, size = 1.0, distance = 15.0, offset = 0.0, rotate = true },
    blip = { enable = true, name = "Garage", sprite = 357, color = 3, scale = 0.7 },
})

AddGarage({
    name = "police",
    label = "Police garage",
    type = "car",
    jobs = { police = 0 },
    options = { spawn = true, repair = true, refuel = true },
    points = {
        { coords = vector3(458.86, -1017.18, 28.18), radius = 2.0 },
    },
    spawns = {
        vector4(438.4, -1018.3, 27.7, 90.0),
        vector4(441.0, -1024.2, 28.3, 90.0),
    },
    marker = { sprite = 36, size = 1.0, distance = 15.0, offset = 0.0, rotate = true },
})
