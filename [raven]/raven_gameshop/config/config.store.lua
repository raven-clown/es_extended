--@ STORE
--@ The front of the shop: a window with every box, the packages and the top up. Boxes open from it without an item in the bag
Config.Store = {
    enable = true,

    --@ What players read at the top
    label = "Game shop",

    --@ The command and the key that open it from anywhere. key = nil has no key, players can set one in the game settings.
    --@ anywhere = false opens it only at a machine with store = true, see config.machines.lua
    command = "gameshop",
    key = "F6",
    anywhere = true,

    --@ Who gets in, like in a set: jobs = { police = 0 }, require = { groups = { vip = true } }
    jobs = nil,
    require = nil,

    --@ What a player has of these stands at the top, names of Config.Customs
    purse = { "donate", "points" },

    --@ The big pictures on the first page next to the promotions, names of sets
    featured = { "surprise_box", "black_market", "point_shop" },

    --@ The parts of the shop, each with its sets in this order. icon is a name of the icons in the README. A set can also say
    --@ store = "boxes" itself, that works for the sets of other scripts as well
    sections = {
        { name = "boxes", label = "Boxes", icon = "gift", sets = { "surprise_box", "gacha_crown", "gacha_star", "gacha_street" } },
        { name = "luck", label = "Luck", icon = "dice", sets = { "coin_toss", "fortune_wheel", "scratch_ticket" } },
        { name = "market", label = "Market", icon = "tag", sets = { "black_market", "point_shop" } },
    },
}

--@ The last openings and top ups of a player, they can look at them in the shop
Config.History = {
    enable = true,
    --@ Openings older than this many days go. Top ups always stay
    days = 30,
    --@ The most a player sees of each, 100 is the limit
    rows = 40,
}
