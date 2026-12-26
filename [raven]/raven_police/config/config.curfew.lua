--@ An area people have to leave for a while. Whoever has the right "curfew" opens one around themself

Config.Curfew = {
    --@ Meters from the middle to the edge, in the order of the menu
    sizes = { 20, 40, 60, 80, 100, 150 },
    usual = 60,             --@ which of them the menu starts with
    height = 80.0,          --@ meters above and below the middle that still belong to it
    most = 15,              --@ how many there can be at once in the whole city
    minutes = 30,           --@ it ends by itself after this
    pause = 10,             --@ seconds before the same officer can open another one

    warn = 15,              --@ seconds somebody has to leave before they read that they are in a curfew, 0 says it at once
    --@ Jobs nobody tells to leave
    exempt = { "police", "council", "ambulance" },

    --@ The circle on the map, for everybody. alpha from 0 to 255, sprite = false has no icon in the middle
    map = { color = 17, alpha = 90, sprite = 60, scale = 0.8 },
    --@ The edge in the world. It is only drawn for who is closer to it than near, in meters
    edge = { near = 40.0, height = 24.0, color = { 10, 175, 251, 70 } },
}

--@ Officers in a vehicle press the key of the handcuffs: everybody close by counts down together, then the vehicle has to stand
Config.Chase = {
    seconds = 10,
    distance = 20.0,        --@ meters around the officer
    pause = 30,             --@ seconds between two for the same vehicle and the same officer
}
