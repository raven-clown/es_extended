--@ The key at a place that names none (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_market",
    key = "E",
}

--@ Places on the map

--@ name      letters, numbers and _, for the exports. Every place needs its own
--@ enable    false takes it away
--@ popup     "shop" for money, "gangshop" for tickets, "welfare" or "rewards" of a gang
--@ goods     what is sold there, a name out of config/goods. Only for "shop" and "gangshop"
--@ label     the name over the popup and of the blip. The label of the shop when left out
--@ points    vector3(x, y, z), vector4 with a heading for its prop or ped, or a list of them
--@ radius    meters around a point, 1.5 when left out
--@ key       another key only for this place
--@ text      the text at the point, "[E] Shop" when left out
--@
--@ Who may use it. Without any of these everybody may. For everybody else it is not on the map, and the server refuses it
--@ jobs      { police = 0 } from this grade up, { police = { 2, 4 } } only these grades, { police = true } everyone there
--@ duty      true: only on duty
--@ gangs     { "LSV", 12 } only these gangs, by their tag or number
--@ types     { "gang", "family" } only gangs of these types. With gangs and types one of them is enough
--@ Players can win something without a gang. They need a place with popup = "rewards" that everybody may use. Without one the window of
--@ raven_gangsystem keeps its page for rewards
--@
--@ Only for popup = "shop"
--@ pay       { "cash" }, { "bank" } or both
--@ tax       percent on top of a payment from the bank, only here
--@
--@ marker    { sprite = 27, size = 1.0, distance = 10.0, idle = { 103, 177, 186, 150 } }
--@ blip      { sprite = 52, color = 2, scale = 0.7, name = "Shop" }, false for none
--@ title     { text = "Shop", offset = 0.85 } floats over the point
--@ ped       { model = "mp_m_shopkeep_01", offset = -1.0, animation = { scenario = "WORLD_HUMAN_CLIPBOARD" } } places somebody there
--@ object    { model = "prop_vend_soda_01" } places a prop

local MARKER <const> = { sprite = 27, size = 1.0, distance = 8.0 }
local SHOP <const> = { sprite = 52, color = 2, scale = 0.7 }

Config.Places = {
    {
        name = "general",
        popup = "shop",
        goods = "general",
        points = {
            vector3(25.74, -1346.58, 29.5),
            vector3(-47.42, -1758.67, 29.42),
            vector3(1163.71, -323.92, 69.21),
            vector3(-707.5, -914.26, 19.22),
            vector3(373.87, 325.89, 103.57),
            vector3(1960.13, 3740.0, 32.34),
            vector3(1729.21, 6414.13, 35.04),
        },
        blip = SHOP,
        marker = MARKER,
    },

    {
        name = "police",
        popup = "shop",
        goods = "police",
        points = vector3(452.6, -980.0, 30.69),
        jobs = { police = 0 },
        duty = true,
        pay = { "bank" },
        tax = 0,
        blip = false,
        marker = MARKER,
    },

    --@ These three need raven_gangsystem, and its window leaves out what has a place here. Without a gang only the rewards are there
    {
        name = "gang_shop",
        popup = "gangshop",
        goods = "gang",
        points = vector3(707.23, -966.88, 30.41),
        types = { "gang", "family" },
        blip = { sprite = 378, color = 1, scale = 0.7 },
        marker = MARKER,
    },
    {
        name = "gang_welfare",
        popup = "welfare",
        label = "Gang welfare",
        points = vector3(712.61, -962.75, 30.4),
        types = { "gang", "family" },
        blip = false,
        marker = MARKER,
    },
    {
        name = "gang_rewards",
        popup = "rewards",
        label = "Rewards",
        points = vector3(716.95, -959.62, 30.4),
        blip = false,
        marker = MARKER,
    },
}
