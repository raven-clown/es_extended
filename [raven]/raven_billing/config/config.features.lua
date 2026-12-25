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
--@            others     somebody else can pay a bill through another script, for example the phone. It goes back to them when the bill is cancelled
--@ hold       money of a bill waits before the agency gets it, so there is always something to give back. Off: it goes there at once
--@            hours      counted from when the player saw the bill
--@ guard      a player who owes something can not hide money as long as less than the debt would stay with them
--@            vault      in a vault
--@            trunk      in the trunk of a vehicle
--@            bank       away from the bank to somebody else, when the bank asks for it
--@            hand       to somebody else by hand, or on the ground. Needs raven_core 3.11.0
--@            given      whoever gave cash to somebody anyway loses the time they had left. It is logged too
--@            others     into the bills of somebody else, their own come first
--@ dispute    a player can say once that a bill is wrong. A leader of the agency decides, never the one who wrote it: the bill stays,
--@            costs less or is gone, and what was paid too much goes back. The money is still taken meanwhile, the agency gets it after
--@            hours      how long after the player saw the bill
--@            staff      after that many hours without an answer only staff decides, see Config.Admin.judge
--@            kinds      which bills: "fine", "invoice", "admin", "script". Without an agency staff decides at once
--@ plan       paying a large debt in instalments, the first one at once. One that can not be paid ends it, and everything is due
--@            least      only when more than this is owed
--@            most       how many instalments at most
--@            hours      from one to the next
--@ office     a window for the leaders of an agency, see office in config.agencies.lua
--@            income     what came in, day by day
--@            writers    who writes how many bills, and how many of them were wrong
--@
--@ The next ones start after days with a bill whose time is over. Only days the player was in the game count. amount is what they have
--@ to owe at least. Nothing of it happens to somebody who pays their instalments
--@ debtors    the leaders of an agency see who does not pay
--@ garage     no vehicle out of raven_garage
--@            duty       true: still possible on duty in one of the agencies
--@ shops      no trade in the shops of raven_economy
--@            only       the ids of the shops, {} is all of them
--@ arrive     everybody on duty of the agency hears that the player came to the server
--@            grade      from this grade up
--@ late       every day costs more
--@            percent    of the bill, for each day
--@            most       percent of the bill all days together can cost
--@
--@ summary    the slip in the corner after money was taken. Off: a message instead
--@ history    bills that are over, in the window
--@ points     places on the map that open a window, see config.places.lua
--@ items      items that open a window, see Config.Items
--@ channels   what players can do through a phone or another script, see config.channels.lua
--@ staff      a window for staff with the bills of anybody, also of people who are away, see Config.Admin.window. Every change needs a
--@            reason and is kept with the name of whoever made it
--@            write      new bills, only with admin above
--@            edit       another amount. What was paid too much goes back
--@            cancel     cancelling a bill, everything that was paid goes back
--@            clear      nothing of what somebody owes has to be paid any more, what was paid stays paid
--@            writers    who writes how many bills in all agencies, and how many of them were wrong

Config.Features = {
    fine = true,
    invoice = true,
    admin = true,
    script = true,

    collect = { join = true, due = true, income = true, sweep = true },
    accounts = { self = true, auto = true },
    pay = { part = true, all = true, choose = true, others = true },
    hold = { hours = 48 },
    guard = { vault = true, trunk = true, bank = true, hand = true, given = true, others = true },

    dispute = { hours = 48, staff = 72, kinds = { "fine", "invoice" } },
    plan = { least = 50000, most = 5, hours = 24 },
    office = { income = true, writers = true },

    debtors = { days = 1, amount = 0 },
    garage = false,             --@ { days = 3, amount = 0, duty = true }
    shops = false,              --@ { days = 3, amount = 0, only = {} }
    arrive = false,             --@ { days = 7, amount = 0, grade = 0 }
    late = false,               --@ { percent = 5, most = 50 }

    summary = true,
    history = true,
    points = true,
    items = true,
    channels = true,
    staff = { write = true, edit = true, cancel = true, clear = true, writers = true },
}
