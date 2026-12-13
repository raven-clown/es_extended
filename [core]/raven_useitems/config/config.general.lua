Config = Config or {}

--@ Jobs that count as agency staff for items with require = Config.Agency
Config.Agency = { jobs = { police = true, ambulance = true, council = true } }

--@ A finish may arrive this much earlier than the use time, to cover network jitter (ms)
Config.Grace = 400

--@ A finish later than the use time plus this is refused and the item kept (ms)
Config.Late = 10000

--@ Minimum time between two uses by one player (ms)
Config.Gap = 500

--@ How far a player may drift from where a use started when the item blocks movement (metres)
Config.Drift = 2.5

--@ Extra metres the server allows on top of an item's distance, for lag
Config.Slack = 1.5

--@ Key that cancels a use (73 = X)
Config.CancelKey = 73

--@ Named areas an item can be limited to with area = "name". Set these to your own zones
Config.Areas = {
    council = {
        { coords = vector3(-544.9, -204.4, 38.2), radius = 80.0 },
    },
}

--@ raven_logs category for item uses. Empty turns logging off
Config.LogCategory = "useitems"
