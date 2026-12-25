Config = Config or {}

--@ How the windows open. key is a key of the keyboard, "" leaves it to the player to choose one in the game settings.
--@ command = false takes the command and the key away, scripts on the client can still open it. pad = false: only at a place of
--@ config.places.lua, with an item, or with the export of the server
Config.Open = {
    bills = { command = "bills", key = "" },        --@ what you owe and what you paid
    pad = { command = "writebill", key = "" },      --@ writing a bill, only for the jobs of config.agencies.lua
    office = { command = "billoffice", key = "" },  --@ disputes, debtors and income, only from the grade office of an agency
}

--@ Items that open a window when they are used: { pad = { "ticket_book" }, bills = {} }. They have to be in the items of the
--@ framework. They stay in the bag
Config.Items = {
    pad = {},
    bills = {},
}

--@ true: the pad only opens while the player carries one of Config.Items.pad
Config.NeedsItem = false

--@ Accounts of the framework. Dirty money is never taken
Config.Money = {
    cash = "money",
    main = "bank",
}

--@ The sign before every amount, it also replaces the $ of every $%s in config.locale.lua
Config.Currency = "$"

--@ The most one bill can be, whatever a grade may write
Config.AmountMost = 100000000

--@ Letters in a note, in a reason of its own, and how many reasons one bill can have, 12 at most
Config.NoteMost = 120
Config.ReasonMost = 60
Config.LinesMost = 6

--@ Letters a player can write to dispute a bill, and a judge to answer. 250 at most
Config.DisputeMost = 200

--@ false shows "Sara B." instead of the whole name of a player close by in the pad
Config.FullName = true

--@ Bills that are over in the window: how many load at once, and after how many days they are deleted, false keeps them
Config.History = {
    page = 20,
    days = 180,
    batch = 1000,       --@ rows deleted at once
    at = "05:30",       --@ when that happens, in the time of the server
}

--@ Bills by command, for whoever has the ace command.<name>. false turns one off
--@   /adminbill <player id or identifier> <amount> <reason>
--@   /cancelbill <number of the bill> <reason>      also for the grade cancel of an agency, for bills of that agency
--@   /judgebill                                     disputes that wait for staff
--@   /judgebill <number of the bill> <keep, cancel or the new amount> <reason>
--@   /billadmin                                     the window of staff, see staff in config.features.lua. With false only the export
--@                                                  openStaff opens it, for whoever has the ace command.billadmin
Config.Admin = {
    create = "adminbill",
    cancel = "cancelbill",
    judge = "judgebill",
    window = "billadmin",
}

--@ Where the windows and the slip are. side is "left", "center" or "right", scale 0.8 to 1.3 makes everything smaller or larger
Config.Look = {
    scale = 1.0,
    bills = "center",
    pad = "center",
    office = "center",
    admin = "center",
    slip = "right",         --@ the corner of the slip after money was taken: "left" or "right"
    slipTop = false,        --@ true puts it at the top
    slipSeconds = 9,        --@ how long it stays
}

--@ Seconds without a click until a window closes. false never closes it
Config.IdleSeconds = 180

Config.UseWhileDead = false

--@ Meters further than the distance of an agency the server still accepts, for lag
Config.DistanceSlack = 2.0
--@ Further away than this many meters it is written to the console as a cheat
Config.CheatDistance = 60.0

--@ Requests of one player: burst at once, then one every refill ms
Config.RateLimit = {
    burst = 8,
    refill = 350,
}

--@ Money on its way that could not be finished at once, because the database was gone or a player left, is tried again
Config.Settle = {
    every = 60,         --@ seconds
    giveUp = 900,       --@ seconds until a payment of somebody who left before it was saved is taken back
}

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Bills" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
    new_bill = { duration = 9000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "billing"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Bill written"] = "blue",
    ["Bill paid"] = false,
    ["Bill paid for somebody"] = "green",
    ["Money taken"] = "yellow",
    ["Bill cancelled"] = "red",
    ["Bill changed"] = "yellow",
    ["Money given away"] = "red",
    ["Paid to agency"] = "green",
    ["Bill disputed"] = "yellow",
    ["Dispute decided"] = "blue",
    ["Instalments"] = "blue",
}
