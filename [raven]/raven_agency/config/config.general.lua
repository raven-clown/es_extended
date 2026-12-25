Config = Config or {}

--@ Opens the window of the own agency. Players can change the key in the settings of the game
Config.Command = "agency"
Config.Key = "F4"

--@ The sign before every amount
Config.Currency = "$"

--@ The job somebody has after they left or were kicked. An agency can have its own, see leave in config.agencies.lua
Config.Home = { job = "unemployed", grade = 0 }

--@ The day a week begins with: 1 is Monday, 7 is Sunday
Config.Week = 1

--@ The hours people work, config.duty.lua says when they count
Config.Shifts = {
    --@ Seconds between two times the running shifts are written down, 10 to 300. A server that crashes loses at most this much of them
    save = 60,
    --@ Days a shift stays in the table. false keeps all of them, the time of a member since they joined is counted out of them
    days = false,
}

--@ Who invited, promoted and kicked whom, and who came on duty and left it
Config.History = {
    days = 90,          --@ days it can be seen, nothing in it can be deleted in the game
    page = 40,          --@ lines loaded at once, 20 to 100
}

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 8,
    refill = 300,
}

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Agency" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
    was_kicked = { duration = 9000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "agency"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Joined"] = "green",
    ["Rank"] = "blue",
    ["Kicked"] = "red",
    ["Left"] = "yellow",
    ["Duty"] = false,
    ["Pay"] = "green",
    ["Bonus"] = "yellow",
    ["Rules"] = "blue",
}
