Config = Config or {}

--@ The key at a shop that names none (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_skin",
    key = "E",
}

--@ What players pay with, accounts of the framework
Config.Pay = {
    cash = "money",
    bank = "bank",
}

--@ The sign before every amount, it also replaces the $ of every $%s in config.locale.lua
Config.Currency = "$"

--@ Where the panel is. side is "left" or "right", scale 0.8 to 1.3 makes everything smaller or larger
Config.Look = {
    side = "right",
    scale = 1.0,
}

--@ Pictures of pieces instead of their numbers: a folder with <male or female>/<part>/<number>.png, false shows the numbers.
--@ A piece without a picture shows its number
--@   Config.Pictures = { path = "nui://my_clothes/", ext = ".png" }
Config.Pictures = false

--@ Seconds a shop, a wardrobe or the staff menu stays open at most. Without a click for idle seconds it closes earlier, false turns that
--@ off. The character creator has its own time, then it opens again
Config.Time = 900
Config.IdleSeconds = 300
Config.Creation = {
    time = 3600,

    --@ Only these parts and in this order, names are in config.shops.lua. Left out shows every part
    -- parts = { "sex", "parents", "eyes", "nose", "hair", "torso", "pants", "shoes" },
}

--@ How the character is shown
Config.View = {
    --@ Meters from the character: near and far end of the zoom for each part of the body, and where it starts
    zoom = {
        full = { 1.6, 3.4, 2.6 },
        head = { 0.55, 1.4, 0.85 },
        face = { 0.4, 1.1, 0.6 },
        body = { 0.9, 2.2, 1.4 },
        legs = { 0.9, 2.2, 1.4 },
        feet = { 0.6, 1.6, 0.9 },
    },
    --@ Degrees the character turns while the mouse moves over the whole screen
    turn = 360,
    --@ Brightness of the light from 0 to 10, and how strong 10 is
    light = 3,
    lightMost = 12.0,
    --@ Hide other players within this many meters, and whether that is on when the panel opens
    hideWithin = 12.0,
    hide = true,
}

--@ Meters further than the radius of a shop the server still accepts, for lag
Config.DistanceSlack = 2.0

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 6,
    refill = 400,
}

--@ Paid clothes that could not be written to the database at once are tried again every so many seconds
Config.SettleSeconds = 60

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Shop" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "clothes"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Clothes bought"] = "green",
    ["Wardrobe slot bought"] = "green",
    ["Outfit sent"] = "blue",
    ["Character created"] = false,
    ["Locked"] = "yellow",
    ["Unlocked"] = "yellow",
    ["Outfit copied"] = "blue",
    ["Outfit put on"] = "blue",
    ["Outfit given"] = "blue",
    ["Outfit taken back"] = "blue",
    ["Outfit stored"] = "blue",
    ["Outfit as text"] = false,
}
