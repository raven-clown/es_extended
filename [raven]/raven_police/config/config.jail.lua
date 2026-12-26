--@ Where prisoners are kept, and how their time is counted. The server counts it

Config.Jail = {
    least = 5,          --@ minutes, a shorter time is raised to this
    most = 120,         --@ minutes, also when somebody inside is charged again
    --@ While they are not in the game: "stop" and the time waits for them, "run" and it goes on
    offline = "stop",
    save = 60,          --@ seconds between two times it is written down, a server that crashes loses no more than this

    --@ The routing bucket prisoners are kept in. Whoever is let out comes back to 0, the one of everybody
    bucket = 0,

    --@ Seconds after which somebody who dies in jail gets up again inside, needs raven_ambulance. false leaves it to the medics
    revive = 15,
    --@ Letters a reason for letting somebody out or for a shorter time needs
    reason = 3,

    --@ What they wear over their own clothes, which are never changed. Keys of the skin of the core, false changes nothing
    clothes = {
        male = { mask_1 = 0, tshirt_1 = 15, tshirt_2 = 0, torso_1 = 146, torso_2 = 0, arms = 119, pants_1 = 3, pants_2 = 7, shoes_1 = 12, shoes_2 = 12, chain_1 = 0, bproof_1 = 0, helmet_1 = -1, bags_1 = 0 },
        female = { mask_1 = 0, tshirt_1 = 3, tshirt_2 = 0, torso_1 = 38, torso_2 = 3, arms = 2, pants_1 = 3, pants_2 = 15, shoes_1 = 66, shoes_2 = 5, chain_1 = 0, bproof_1 = 0, helmet_1 = -1, bags_1 = 0 },
    },
}

--@ The name is saved with every record, so do not give it to another place.
--@   order     its place in the window, the first one that fits is chosen
--@   inside    where they come to, with the heading
--@   out       where they are let go
--@   radius    meters around inside, or around center, that they can not leave
--@   most      minutes, whoever gets more goes to another place
--@   enable    false: nobody new comes here
Config.Prisons = {
    prison = {
        label = "Prison",
        order = 1,
        inside = vector4(1691.6, 2565.6, 45.56, 180.0),
        out = vector4(1848.6, 2585.8, 45.67, 270.0),
        center = vector3(1680.0, 2600.0, 45.56),
        radius = 165.0,
    },
    station = {
        label = "Cells of the station",
        order = 2,
        inside = vector4(459.6, -994.3, 24.91, 270.0),
        out = vector4(427.5, -981.0, 30.71, 90.0),
        radius = 25.0,
        most = 20,
    },
}
