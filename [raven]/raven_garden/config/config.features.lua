--@ Every part on its own: true, false, or a table with its options. What is off is gone for the player, and the server refuses it

--@ open         planting on ordinary ground of Config.Ground. Without it only the fields of config.zones.lua are left
--@ zones        the places of config.zones.lua
--@ offline      plants grow while the server is off, and use up their water. false: the time stands still for them until it is back
--@ rain         rain waters every plant while it falls. Needs raven_weather, or your own answer in the hook IsRaining
--@              every      seconds between two looks at the weather
--@ fertiliser   the fertilisers of config.tools.lua
--@ natural      the can is filled in the sea, a lake or a river. Only the game of the player knows where that is, the server believes it.
--@              With false only the places of Config.WaterPlaces are left, which the server measures itself
--@ places       the places of Config.WaterPlaces
--@              hint       show the plate with the key there
--@ vip          Config.Vip and Config.Can.vip
--@ help         others water and fertilise your plants
--@ theft        others harvest your plants
--@              share      the part of the harvest they get, 0 to 1
--@              xp         they get the xp as well
--@ levels       Config.Levels
--@ games        a game of raven_minigames at the end of the work, for plant, water, feed, harvest and refill, each false or
--@              { game = "its name", options = { its values } }. Lost means nothing happened, and nothing is used up
--@ plate        the small plate at a plant
--@              others     also at the plants of somebody else
--@ effects      what is seen from a few steps away
--@              lean       degrees a dry plant hangs to the side, 0 for none
--@              marks      a small dot over plants that are grown (blue) or dry (red)
--@              distance   metres the dots are seen
--@              most       dots at once
--@ staff        the command of Config.Staff

Config.Features = {
    open = true,
    zones = true,
    offline = true,
    rain = { every = 5 },
    fertiliser = true,
    natural = true,
    places = { hint = true },
    vip = true,
    help = true,
    theft = false,
    -- theft = { share = 0.5, xp = false },
    levels = true,
    games = false,
    -- games = { harvest = { game = "circle", options = { rounds = 2 } } },
    plate = { others = true },
    effects = { lean = 16, marks = true, distance = 8.0, most = 12 },
    staff = true,
}
