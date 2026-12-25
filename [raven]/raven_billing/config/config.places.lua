--@ Key at a point (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_billing",
    key = "E",
}

--@ Places on the map that open a window

--@ name      letters, numbers and _
--@ enable    false takes it away
--@ window    "bills" what the player owes, "pad" writing a bill, or "office" for the leaders of an agency
--@ label     the name of the blip
--@ points    vector3(x, y, z), vector4 with a heading for its prop or ped, or a list of them
--@ radius    meters around a point, 1.5 when left out
--@ marker    { sprite = 27, size = 1.0, distance = 10.0, idle = { 103, 177, 186, 150 } }
--@ blip      { sprite = 525, color = 3, scale = 0.7, name = "Pay bills" }, false for none
--@ title     { text = "Pay bills", offset = 0.85 } floats over the point
--@ text      the text at the point, "[E] Bills" when left out
--@ ped       { model = "s_f_y_cop_01", offset = -1.0, animation = { scenario = "WORLD_HUMAN_CLIPBOARD" } } places somebody there
--@ object    { model = "prop_till_01" } places a prop
--@ jobs      { police = 0 } only for these jobs, { police = true } for everyone there

local MARKER <const> = { sprite = 27, size = 1.0, distance = 8.0 }

Config.Points = {
    --@ The counter of the police station at Mission Row
    { name = "mission_row", window = "bills", label = "Pay bills", points = vector3(441.0, -981.0, 30.69), blip = false, marker = MARKER },
}
