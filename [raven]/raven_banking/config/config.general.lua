Config = Config or {}

--@ Key that uses the ATM or the counter you stand at (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_banking",
    key = "E",
}

--@ Accounts of the framework. main is the main account of every player: pay, fines and other scripts work with it as before
Config.Money = {
    cash = "money",
    main = "bank",
}

--@ The sign before every amount, it also replaces the $ of every $%s in config.locale.lua
Config.Currency = "$"

--@ How an account number is shown, every # is a digit. A number always has 10 digits, the last one is a check digit
Config.NumberFormat = "###-#-#####-#"

--@ Letters in the name of an account and in the note of a transfer
Config.NameMost = 24
Config.NoteMost = 60

--@ The most that can be moved at once, whatever the channel says. The limits of ATM and branch are in config.channels.lua
Config.AmountMost = 1000000000

--@ How a player finds who gets a transfer. The number of the account always works
Config.Recipients = {
    nearby = 8.0,       --@ meters to other players who show up in the list, false leaves them out
    recent = 6,         --@ how many of the last recipients show up, false leaves them out
    fullName = false,   --@ false shows "Sara B." instead of the whole name
}

--@ Who types this many numbers that do not exist has to wait before the next try, so nobody can go through them for names
Config.WrongNumbers = {
    most = 10,
    minutes = 5,
}

Config.History = {
    page = 30,          --@ rows that load at once
    others = true,      --@ what other scripts add to and take from the main account shows too
    merge = 60,         --@ seconds in which the same change of the main account is added to one row
    days = 180,         --@ older rows are deleted, false keeps everything
    graph = 30,         --@ days of the graph in a branch, 90 at most, false takes the graph away. The main account has none without others
    batch = 1000,       --@ rows deleted at once
    at = "05:15",       --@ when that happens, in the time of the server
}

--@ Once a day, after the old rows are deleted, every balance is compared with its history. A difference is an error in the console
--@ and in the logs. false turns it off
Config.CheckBalances = true

--@ Seconds without a click until the window closes. false never closes it
Config.IdleSeconds = 180

Config.UseWhileDead = false

--@ true lets players use only the ATMs in config.atms.lua and the ones staff added with /bankscan, and only from close by.
--@ false accepts every ATM prop the game shows. A cheater can then open an ATM where there is none, but never someone else's account
Config.Strict = true

--@ Walk to the ATMs of an added map and use this command: every ATM prop around you that is not known yet is saved.
--@ For whoever has the ace command.bankscan. false turns it off
Config.ScanCommand = "bankscan"

--@ Places an ATM in the game, everybody sees it at once and it is there after a restart. /bankplace shows the prop where you look,
--@ /bankplace remove takes the closest one away, also one from /bankscan. With a name after it, /bankplace atm, it is for that place of
--@ config.places.lua. For whoever has the ace command.bankplace. false turns it off
Config.PlaceCommand = "bankplace"
Config.Placing = {
    reach = 8.0,            --@ meters from you the ATM can be placed
    minutes = 5,            --@ how long you have to place it
    turn = 2.0,             --@ degrees of one step while turning
    lift = 0.01,            --@ meters of one step up or down
    snap = true,            --@ stands on the ground, false leaves it at the height you look at
    remove = 4.0,           --@ meters around you /bankplace remove looks for one
    --@ Controls of the game: https://docs.fivem.net/docs/game-references/controls
    keys = { place = 38, cancel = 177, left = 174, right = 175, up = 172, down = 173, model = 47 },
}

--@ The window of staff: finds any account by its number, its owner or its job, shows what is in it and who did what, and freezes it.
--@ It works from everywhere, once Config.Features.admin is on. For whoever has the ace command.bankadmin, and that is enough to freeze
--@ accounts there as well. Another name here is another ace: "bank" needs command.bank. false takes the command away, then only the
--@ export openAdmin opens it, with the ace command.bankadmin
Config.AdminCommand = "bankadmin"

--@ Meters from the ATM or the counter the server still accepts, for lag
Config.DistanceSlack = 1.5
--@ Further away than this many meters counts as cheating, see CheatTimes
Config.CheatDistance = 15.0
--@ How many times within ten minutes before the anti-cheat of the core is told. The bank refuses every one of them. Keep it above 1:
--@ whoever staff teleports away while the bank is open is far away once as well
Config.CheatTimes = 3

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

--@ How each message looks, by its key in config.locale.lua: { duration = 6000, title = "Bank" }. false does not show it
Config.Notify = {
    default = { duration = 5000 },
}

--@ Category for raven_logs or the Discord logs of the core, "" turns logs off
Config.LogCategory = "banking"
--@ Each kind of log on its own: false leaves it out, a color name is used by the logs of the core
Config.Logs = {
    ["Deposit"] = "green",
    ["Withdrawal"] = "yellow",
    ["Transfer"] = "blue",
    ["Account opened"] = "blue",
    ["Account closed"] = "yellow",
    ["Envelope"] = "blue",
    ["Members"] = "blue",
    ["Account frozen"] = "red",
    ["Account looked at"] = "blue",
    ["Approval"] = "yellow",
    ["Payroll"] = "blue",
    ["Script"] = false,
    ["Balance is wrong"] = "red",
}
