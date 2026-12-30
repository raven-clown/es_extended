Config = Config or {}

--@ Opens the window. key = "" leaves the key free, players can set one in the game settings. false for no command, then scripts open it
--@ with exports.raven_rewards:open()
Config.Open = { command = "rewards", key = "" }

--@ Whose rewards they are: "account" counts for all characters of a player together, so another character gets nothing twice.
--@ "character" counts for each one. Changing it later starts everybody from the beginning
Config.Owner = "account"

--@ When a day begins
Config.Day = {
    --@ "+07:00", "-05:00" or "server" for the clock of the computer the server runs on
    zone = "server",

    --@ The hour a new day begins, "05:00" keeps a late evening in one day
    cut = "00:00",

    --@ Minutes somebody has to be online until a day counts for the calendar and for days in a row, 0 counts it as soon as they come
    least = 0,
}

--@ The round of the calendar. After it the calendar begins again
Config.Round = {
    --@ "month", "week" (from Monday) or a number of days from 1 to 92
    every = "month",

    --@ Only for a number of days: a day a round began on
    -- start = "2026-12-28",
}

--@ Who gets the premium rewards. One of these is enough
Config.Premium = {
    --@ An item they carry, for example "reward_pass". false for none
    item = false,

    --@ Groups of the framework, for example { "vip", "admin" }
    groups = {},

    --@ exports.raven_rewards:givePremium(playerId, 30) gives it for 30 days, that needs nothing here
}

--@ Things another script keeps for a player: { custom = "points", count = 50 } gives them. How they are given is in
--@ config/functions/config.custom.server.lua, the picture is an item picture with the name in image
Config.Customs = {
    points = { label = "Shop points", image = "points" },
}

--@ Vehicles need raven_garage. For another one change config/functions/config.garage.server.lua
Config.Garage = {
    resource = "raven_garage",

    --@ The garage new cars stand in, a name of config/garages in raven_garage. A reward can name another one with garage = "...".
    --@ Anything but a car has to name its own
    garage = "main",
}

--@ Item pictures, <name>.png. The replicated convar raven_item_images overrides it. A thing without a picture is drawn by its kind
--@   setr raven_item_images "nui://my_images/items"
Config.ImagePath = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ Pictures of vehicles, the same as in raven_garage
Config.VehicleImages = { path = GetConvar("raven_vehicle_images", "nui://raven_garage/html/img/vehicles/"), ext = ".png" }

--@ The sign before every amount of money
Config.Currency = "$"

--@ side is "left", "center" or "right", scale 0.8 to 1.3 makes everything smaller or larger, face = false leaves out the picture of the
--@ character
Config.Look = { side = "center", scale = 1.0, face = true }

Config.UseWhileDead = false

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = { burst = 6, refill = 400 }

Config.Save = {
    --@ Seconds between two times the time of everybody is written down. It is also written when somebody leaves or takes a reward, so
    --@ this only matters when the server crashes
    every = 300,

    --@ Seconds until a reward that could not be handed out completely is tried again
    again = 60,

    --@ Days old numbers stay in the tables, 100 at least
    keep = 200,
}

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Rewards" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "rewards"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Reward taken"] = "green",
    ["Premium changed"] = "yellow",
}
