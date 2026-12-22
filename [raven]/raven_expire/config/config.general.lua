Config = Config or {}

--@ Seconds before expiry when the inventory and garage show the time in red
Config.Warn = 86400

--@ How often online players are checked for expired items and weapons (ms)
Config.Sweep = 30000

--@ Admin commands. Leave empty to disable
--@ expiregive <id> <item|weapon> <name> <count> <time: 30m, 3h, 7d>
--@ expirelist <id>
Config.Commands = {
    give = "expiregive",
    list = "expirelist",
}

--@ The lowest group that can use them
Config.AdminGroup = "admin"

--@ Garage that box vehicles are parked in when an entry sets no garage
Config.DefaultGarage = "main"

--@ Log to the raven_core Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Expire"

--@ Turn one kind of log off with false, or give it a colour for Discord: "red", "green", "orange", ...
Config.Logs = {
    -- ["Admin give"] = false,
    -- ["Granted"] = false,
    -- ["Expired"] = false,
    -- ["Box"] = false,
    -- ["Vehicle"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- expired_item = false,
}
