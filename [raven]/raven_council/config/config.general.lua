Config = Config or {}

--@ The menu of the council. Players can change the keys in the settings of the game, false leaves the command out
Config.Menu = {
    command = "council",
    key = "F6",
    --@ Straight to community service, also for the jobs of Config.Police. Without a key at first
    service = { command = "service", key = "" },
    --@ "top-left", "top-right", "bottom-left", "bottom-right", "center" or "top"
    align = "top-right",
    --@ What is in it, from the top. Leave a line out and it is gone:
    --@   card, search, escort, curfew    abilities of raven_police. Which of them the council may use is Config.Jobs over there
    --@   others                          everything else raven_police allows the council
    --@   service                         community service
    --@   bill                            writing a bill, raven_billing
    --@   gangs                           the council page of raven_gangsystem
    --@   agency                          the window of raven_agency
    entries = { "card", "search", "escort", "service", "curfew", "others", "bill", "gangs", "agency" },
    --@ People in the list of who has community service, 5 to 200. Whoever is here comes first
    most = 60,
}

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 8,
    refill = 300,
}

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Council" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
    you_got = { duration = 12000 },
    you_done = { duration = 8000 },
}

--@ The history: who ordered what for whom
Config.History = {
    days = 90,          --@ days a line and a service that is over stay in the tables, false keeps all of them
    page = 40,          --@ lines loaded at once, 10 to 100
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "council"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Service given"] = "yellow",
    ["Service changed"] = "blue",
    ["Service cancelled"] = "red",
    ["Service done"] = "green",
}
