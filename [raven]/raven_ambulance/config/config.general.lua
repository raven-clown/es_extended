Config = Config or {}

--@ Who counts as a medic: the job and the lowest grade. Only on duty, jobs without duty are always on duty
Config.Medics = {
    jobs = { ambulance = 0 },
    --@ With this many medics on duty a player who is down waits for them longer, see Config.Wait
    need = 3,
}

--@ Where somebody comes to who gives up or is sent to a hospital. The nearest one is taken. coords = vec4(x, y, z, heading)
Config.Hospitals = {
    { name = "pillbox", coords = vec4(298.67, -584.61, 43.26, 70.0) },
    { name = "sandy", coords = vec4(1839.32, 3672.72, 34.28, 210.0) },
    { name = "paleto", coords = vec4(-247.46, 6330.93, 32.43, 225.0) },
}

--@ The sign before every amount
Config.Currency = "$"

--@ Money of the players and of the medics
Config.Money = {
    --@ The account of the framework that is cash
    cash = "money",
    --@ The agency of raven_billing that writes the bills, its account gets the money. The name of an agency in config.agencies.lua there
    agency = "ambulance",
    --@ Without raven_billing cash is taken, as much as the player has, and put into this account of raven_banking. false lets it vanish
    account = "job:ambulance",
    --@ Minutes until a bill is taken by itself. nil takes the time of raven_billing
    minutes = nil,
}

--@ Payments that could not be finished at once are looked at again
Config.Settle = {
    every = 60,         --@ seconds
    --@ days until a fee nobody could collect is given up. After a start the paid bills of this many days are compared with raven_billing too
    days = 7,
}

--@ Every case is written down, for the pages of the window and for other scripts
Config.Cases = {
    days = 90,          --@ days a case stays in the table. false keeps all of them
    --@ Minutes in which the same medic treating the same patient again is not counted for the medic
    again = 10,
}

--@ Meters further than a rule says the server still accepts, for lag
Config.DistanceSlack = 1.5

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 6,
    refill = 400,
}

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Medics" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
    call_medic = { duration = 9000 },
    call_gang = { duration = 9000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "ambulance"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Down"] = false,
    ["Revived"] = "green",
    ["Treated"] = "green",
    ["Medic called"] = "blue",
    ["Gave up"] = "yellow",
    ["Fee"] = "blue",
    ["Bodies gathered"] = "yellow",
    ["Blacklist"] = "yellow",
    ["Refused"] = "red",
}
