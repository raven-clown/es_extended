Config = Config or {}

--@ The key at a point that names none. Players can set another one in the game settings
Config.Interact = {
    command = "raven_travel",
    key = "E",
}

--@ The key that stops the countdown, the same way. "" for none
Config.Stop = {
    command = "raven_travel_stop",
    key = "X",
}

--@ Which accounts can pay a price, the first one with enough money in it pays. A destination can name its own with account = "bank"
Config.Pay = { "money", "bank" }

--@ The sign before every amount of money
Config.Currency = "$"

--@ Pictures of the destinations. image = "beach" in config.destinations.lua is <path>beach<ext>. Put them in the folder images of this
--@ resource, about 480 x 300, and restart it. Without a picture the destination is drawn, see scene there
Config.Images = { path = "nui://raven_travel/images/", ext = ".webp" }

--@ side is "left", "center" or "right", scale 0.8 to 1.3 makes everything smaller or larger
Config.Look = { side = "center", scale = 1.0 }

--@ How near somebody has to be to a landing place to have arrived, in meters, and how many seconds that may take. Whoever is not there by
--@ then gets the price back
Config.Arrive = { meters = 60.0, seconds = 9 }

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = { burst = 5, refill = 600 }

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Travel" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "travel"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Travelled"] = "blue",
    ["Price returned"] = "yellow",
}
