--@ Every part on its own: true, false, or a table with its options. What is off has no button, no loop, and the server refuses it.
--@ Bills that were written before a part was turned off can still be paid

--@ fine       bills nobody can refuse, for example from the police
--@ invoice    bills the player accepts first, for example from a mechanic
--@ admin      bills by command, see Config.Admin
--@ script     bills other scripts write with the export create
--@ collect    taking the money by itself when the time of a bill is over. Off: a bill waits until somebody pays it
--@            join       after the player came to the server
--@            due        the moment the time is over
--@            income     shortly after the player got money, from wherever
--@            sweep      now and then, for money that came without an event
--@ accounts   other accounts of a player in the bank, see Config.Collect.accounts
--@            self       to choose from when the player pays
--@            auto       after cash and main account when the money is taken by itself
--@ pay        paying in the window. Off: the window only shows the bills
--@            part       true lets the player pay a part of a bill
--@            all        a button that pays everything at once
--@            choose     the player chooses where the money comes from, false takes it in the order of Config.Collect
--@ hold       money of a bill waits before the agency gets it, so there is always something to give back. Off: it goes there at once
--@            hours      counted from when the player saw the bill
--@ guard      a player who owes something can not hide money as long as less than the debt would stay with them
--@            vault      in a vault
--@            trunk      in the trunk of a vehicle
--@            bank       away from the bank to somebody else, when the bank asks for it
--@            given      whoever gives cash to somebody while they owe something loses the time they had left. It is logged too
--@ summary    the slip in the corner after money was taken. Off: a message instead
--@ history    bills that are over, in the window
--@ points     places on the map that open a window, see config.places.lua
--@ items      items that open a window, see Config.Items

Config.Features = {
    fine = true,
    invoice = true,
    admin = true,
    script = true,

    collect = { join = true, due = true, income = true, sweep = true },
    accounts = { self = true, auto = true },
    pay = { part = true, all = true, choose = true },
    hold = { hours = 48 },
    guard = { vault = true, trunk = true, bank = true, given = true },

    summary = true,
    history = true,
    points = true,
    items = true,
}
