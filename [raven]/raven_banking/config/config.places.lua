--@ Where players use the bank

--@ name      letters, numbers and _, saved in the history
--@ channel   a name of Config.Channels
--@ label     what players read, for example the name of the branch. The channel has one too
--@ points    vector3(x, y, z), vector4 with a heading for its prop or ped, or a list of them
--@ radius    meters around a point, 1.5 when left out
--@ models    props of the map this place belongs to. /bankscan looks for them, and players use them when Config.Strict is false
--@ object    { model = "prop_fleeca_atm" } places a prop at every point, only while a player is close. offset moves it up or down
--@ ped       { model = "ig_bankman", offset = -1.0, animation = { scenario = "WORLD_HUMAN_CLIPBOARD" } } places somebody there
--@ marker    { sprite = 27, size = 1.0, distance = 10.0, idle = { 103, 177, 186, 150 } }
--@ blip      { sprite = 108, color = 2, scale = 0.8, name = "Bank" }, label is the name when there is none. enable = false hides it
--@ title     { text = "Bank", offset = 0.85 } floats over the point
--@ text      the text at the point, "[E] label" when left out
--@ jobs      { police = 0 } only for these jobs, { police = true } for everyone there
--@ require   what the player needs, see meetsRequirement of raven_core
--@ accounts  { "personal" } only these kinds of accounts
--@ hours     { from = "08:00", to = "20:00", days = { "mon", "tue" } } or a list of them, in the time of the server
--@ bucket    only in this dimension
--@ pays      "job:mechanic" or "110-2-34567-8", the account a sign is for. Only with a channel that has the screen "sign"
--@ amount    the only amount a sign takes, for example the price of an entry. Without it the player types one
--@ deposit, withdraw, transfer, history, open, close, settings, members, features   fields of the channel that are different here:
--@           withdraw = { most = 20000, fee = { flat = 50 } }

local BLIP <const> = { sprite = 108, color = 2, scale = 0.8 }
local MARKER <const> = { sprite = 27, size = 1.0, distance = 8.0 }

Config.Places = {
    --@ A sign to pay at. Take enable away and put it where your shop is
    {
        name = "mechanic_sign", enable = false, channel = "sign", label = "Mechanic", pays = "job:mechanic", points = vector3(-347.3, -133.3, 39.0), radius = 1.5, marker = MARKER,
        title = { text = "Pay here", offset = 0.85 },
    },

    { name = "atm", channel = "atm", radius = 1.6, points = Config.AtmPoints, models = { "prop_atm_01", "prop_atm_02", "prop_atm_03", "prop_fleeca_atm" } },

    { name = "legion", channel = "branch", label = "Fleeca, Legion Square", points = vector3(149.9, -1040.5, 29.37), blip = BLIP, marker = MARKER },
    { name = "hawick", channel = "branch", label = "Fleeca, Hawick", points = vector3(314.2, -278.9, 54.17), blip = BLIP, marker = MARKER },
    { name = "burton", channel = "branch", label = "Fleeca, Burton", points = vector3(-351.0, -49.6, 49.04), blip = BLIP, marker = MARKER },
    { name = "delperro", channel = "branch", label = "Fleeca, Del Perro", points = vector3(-1212.9, -330.8, 37.79), blip = BLIP, marker = MARKER },
    { name = "greatocean", channel = "branch", label = "Fleeca, Great Ocean Highway", points = vector3(-2962.6, 482.6, 15.70), blip = BLIP, marker = MARKER },
    { name = "route68", channel = "branch", label = "Fleeca, Route 68", points = vector3(1175.1, 2706.6, 38.09), blip = BLIP, marker = MARKER },
    { name = "pacific", channel = "branch", label = "Pacific Standard", points = { vector3(243.2, 224.7, 106.29), vector3(248.3, 222.9, 106.29) }, blip = BLIP, marker = MARKER },
    { name = "paleto", channel = "branch", label = "Blaine County Savings, Paleto Bay", points = vector3(-112.0, 6469.3, 31.63), blip = BLIP, marker = MARKER },
}
