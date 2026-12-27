Config = Config or {}

--@ The menu. Players can change the key in the settings of the game
Config.Menu = {
    command = "policemenu",
    key = "F6",
    align = "top-left",
    --@ The jobs the key works for. A job with a menu of its own stays out, it still gets everything through getActions and act.
    --@ Who may do what is in config.jobs.lua
    jobs = { "police" },
}

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 8,
    refill = 300,
}

--@ Somebody who asks for something further away than this many meters is reported to the anti-cheat of the core as "police". 0 reports nobody
Config.Report = 40.0

--@ How big the cards and the window are, 0.7 to 1.5
Config.Scale = 1.0

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Police" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
    owner = { duration = 9000 },
    owner_group = { duration = 9000 },
    owner_warrant = { duration = 9000 },
    owner_watch = { duration = 9000 },
    you_cuffed = { duration = 7000 },
    you_jailed = { duration = 9000 },
    you_fined = { duration = 9000 },
    fine_cash = { duration = 9000 },
    jail_city = { duration = 9000 },
    curfew_inside = { duration = 9000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "police"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Handcuffs on"] = "blue",
    ["Handcuffs off"] = "blue",
    ["Identity card"] = "blue",
    ["Escort"] = "blue",
    ["Vehicle"] = "blue",
    ["Search"] = "blue",
    ["Vehicle owner"] = false,
    ["Impound"] = "yellow",
    ["Case opened"] = false,
    ["Case taken"] = "green",
    ["Case closed"] = "green",
    ["Charge"] = "red",
    ["Fine"] = "yellow",
    ["Release"] = "yellow",
    ["Wanted"] = "red",
    ["Curfew"] = "yellow",
    ["Chase"] = false,
}
