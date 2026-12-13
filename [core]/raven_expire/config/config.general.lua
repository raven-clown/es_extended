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

--@ Garage that box vehicles are parked in when an entry sets no garage
Config.DefaultGarage = "main"

--@ Log to the es_extended Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Expire"
