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

--@ Most downed players one revive_near use may reach. The client names them, the server checks each
Config.ReviveMax = 8

--@ Ammo cap when an ammo item sets no max, keep it equal to Config.MaxAmmo in raven_core
Config.MaxAmmo = 9999

--@ Health at or below which a player counts as down, as Config.AntiCheat.Movement.DeadHealth in raven_core.
--@ Raise it if your ambulance script keeps downed players alive at low health
Config.DeadHealth = 0

--@ Key that cancels a use (73 = X)
Config.CancelKey = 73

--@ Colour of the arrow over downed players an item will reach: red, green, blue, alpha
Config.TargetColor = { 10, 175, 251, 160 }

--@ Named areas an item can be limited to with area = "name". Set these to your own zones
Config.Areas = {
    council = {
        { coords = vector3(-544.9, -204.4, 38.2), radius = 80.0 },
    },
}

--@ raven_logs category for item uses. Empty turns logging off
Config.LogCategory = "useitems"

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- cancelled = false,
}
