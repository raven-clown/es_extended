--@ Where the window opens on the map

--@ name      letters, numbers and _, every point needs its own
--@ enable    false takes it away
--@ points    vector3(x, y, z), vector4 with a heading for its prop or ped, or a list of them
--@ zones     { "city", "coast" } only these zones of config.destinations.lua, all of them without it
--@ radius    meters around a point, 1.8 when left out. For players in a vehicle make it wider
--@ key       another key only for this point
--@ text      the text at the point, "[E] Travel" when left out
--@ marker    { sprite = 27, size = 1.0, distance = 10.0, idle = { 103, 177, 186, 150 } }
--@ blip      { sprite = 280, color = 3, scale = 0.7, name = "Travel" }, false for none
--@ title     { text = "Travel", offset = 0.85 } floats over the point
--@ ped       { model = "s_m_m_gentransport", offset = -1.0, animation = { scenario = "WORLD_HUMAN_CLIPBOARD" } } places somebody there
--@ object    { model = "prop_busstop_05" } places a prop

local MARKER <const> = { sprite = 27, size = 1.2, distance = 10.0 }
local STOP <const> = { sprite = 280, color = 3, scale = 0.7 }

Config.Points = {
    {
        name = "stations",
        points = {
            vector3(207.6, -940.4, 30.7),
            vector3(-1030.8, -2731.5, 20.2),
            vector3(-1228.4, -1485.7, 4.4),
            vector3(1855.3, 3679.4, 33.9),
            vector3(-433.6, 6022.7, 31.5),
        },
        marker = MARKER,
        blip = STOP,
    },
}
