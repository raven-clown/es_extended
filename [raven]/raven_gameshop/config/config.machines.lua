--@ MACHINE
--@ name        the id of the machine, unique
--@ label       what players read
--@ sets        the sets in it. With several the window has tabs
--@ store       true opens the front of the shop here, see config.store.lua. Needs no sets
--@ points      { { coords = vector3(...), radius = 1.5, heading = 0.0 } }
--@ cost        what one costs at this machine, instead of the cost of the set. ways is a list of them to choose from
--@ full        "over", "wait" or "check" for its sets that do not say it themselves, see Config.WhenFull
--@ people      how many can use one point at the same time: 1, 2, ... The others wait in line, see Config.Queue. Left out it is
--@             everybody
--@ queue       { enable = true, turn = 15, open = false }, see Config.Queue. false has no line, the others just hear it is in use
--@ idle        seconds without a click, a key or a move of the mouse until the window closes by itself. A machine with people uses
--@             60 when it is left out, every other one what Config.Window says. false never closes it
--@ time        seconds until the window closes even when the player is busy with it: 120, or { seconds = 120, waiting = true } to
--@             count only while somebody waits
--@ window      any option of Config.Window for this machine. A set can say something else
--@ jobs, require, bucket, whileDead   like the tables of raven_crafting
--@ open        when it can be used, like in a set. hide = { closed = true } takes the points away while it is closed
--@ roam        { show = 1, minutes = 30 } only this many of the points are there, others take their place after the time.
--@             tell = true sends everyone a message when it moves
--@ marker      { sprite, size, height, distance, offset, rotate, idle, active }, colors as { r, g, b, a }
--@ blip        { enable = true, name = "Gachapon", sprite = 617, color = 5, scale = 0.7 }
--@ title       { text = "Gachapon", distance = 10.0, offset = 0.85, scale = 0.35 }, text in the world
--@ text        the text of the key at the point, left out it is "[E] label"
--@ object      { model = "prop_gumball_01", heading, offset, ground = true, collision = true }. effects can move it
--@ ped         { model = "s_m_y_dealer_01", heading, offset, animation = { scenario = "WORLD_HUMAN_STAND_IMPATIENT" } }
--@ act         what the player does meanwhile, a name of config.effects.lua or a table
--@ effects     { start, work, won, rare }, names of config.effects.lua, tables like the ones there, or a list of them
--@ nearby      false keeps the effects to the player who uses it
--@ color, look like in a set

AddMachine({
    name = "gachapon",
    label = "Gachapon",
    sets = { "gacha_street", "gacha_crown", "gacha_star", "point_shop" },
    points = {
        { coords = vector3(-1206.35, -1561.62, 4.61), radius = 1.5, heading = 35.0 },
    },
    people = 1,
    idle = 45,
    object = { model = "prop_gumball_01", ground = true },
    title = { text = "Gachapon", distance = 10.0 },
    blip = { enable = true, name = "Gachapon", sprite = 617, color = 5, scale = 0.7 },
    act = "turn",
    effects = { start = "coin", work = "rattle", won = "shine", rare = { "shine", "sparks" } },
})

AddMachine({
    name = "arcade",
    label = "Slot machine",
    sets = { "lucky_slots" },
    points = {
        { coords = vector3(1116.12, 229.31, -49.84), radius = 1.5 },
    },
    people = 1,
    time = { seconds = 180, waiting = true },
    act = "press",
    effects = { start = "coin", won = "shine", rare = "sparks" },
})

AddMachine({
    name = "fortune",
    label = "Fortune corner",
    sets = { "fortune_wheel", "fortune_sticks", "coin_toss", "ticket_board" },
    points = {
        { coords = vector3(-1036.42, -2735.78, 20.17), radius = 2.0, heading = 330.0 },
    },
    marker = { sprite = 27, size = 1.2, distance = 12.0 },
    blip = { enable = true, name = "Fortune corner", sprite = 681, color = 46, scale = 0.7 },
})

--@ Someone who sells for donate points, press the key next to them
AddMachine({
    name = "black_dealer",
    label = "Black market",
    sets = { "black_market" },
    points = {
        { coords = vector3(-1171.42, -1572.05, 4.66), radius = 1.8, heading = 125.0 },
    },
    open = { from = "18:00", to = "06:00" },
    hide = { closed = true },
    ped = { model = "s_m_y_dealer_01", animation = { scenario = "WORLD_HUMAN_SMOKING" } },
})

--@ The front of the shop, for a server that wants it at a counter
AddMachine({
    name = "shop_counter",
    label = "Game shop",
    store = true,
    points = {
        { coords = vector3(-1202.62, -1566.78, 4.61), radius = 2.0, heading = 35.0 },
    },
    ped = { model = "a_m_y_hipster_01", animation = { scenario = "WORLD_HUMAN_STAND_MOBILE" } },
    title = { text = "Game shop", distance = 10.0 },
    blip = { enable = true, name = "Game shop", sprite = 605, color = 5, scale = 0.7 },
})

--@ Only there for the holidays. The crates and keys of machines.lua open here and nowhere else
AddMachine({
    name = "holiday_stand",
    label = "Holiday stand",
    sets = { "holiday_crate", "holiday_keys" },
    points = {
        { coords = vector3(195.17, -933.77, 30.69), radius = 2.0, heading = 145.0 },
    },
    open = { after = "2026-12-24", before = "2027-01-03" },
    hide = { closed = true },
    ped = { model = "s_m_m_strpreach_01", animation = { scenario = "WORLD_HUMAN_CLIPBOARD" } },
    title = { text = "Holiday stand", distance = 12.0 },
    blip = { enable = true, name = "Holiday stand", sprite = 781, color = 1, scale = 0.7 },
})
