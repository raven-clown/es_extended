--@ Every part on its own: true, false, or a table with its options. What is off has no button, and the server refuses it.
--@ A channel and a place can have a features table too, for what is different there: features = { playerId = false }

--@ number     typing the number of an account
--@ nearby     players close by to choose from, how far is in Config.Recipients
--@ recent     the last recipients to choose from
--@ playerId   typing the server id of a player. The money goes to the number that was found, never to the id
--@            distance   only players within this many meters, false for the whole server
--@            name       what is shown before the money leaves: "full", "short" or false for only the number. Whoever types that
--@                       number later still reads the name, number = false stops that
--@ share      accounts with members. Off: only the owner gets at the account, nothing in it is lost
--@ agency     accounts of a job. Off: nobody gets at them, nothing in them is lost
--@ freeze     freezing accounts. Off: accounts that are frozen can be used again
--@ notice     a message when a large amount left a shared account
--@ slip       a receipt for every row of the history, in the window and for a phone to send. Never with a balance on it
--@ signs      signs with a code in front of a shop, see pays in config.places.lua. Players pay there with the key or with their phone
--@            reach      meters from which a phone can scan one
--@            tell       everybody of the job this close to the sign hears that somebody paid, false tells nobody
--@ envelope   money in an envelope that several people open, first come first served. A phone or a script of yours shows them.
--@            Off: nobody makes a new one. The ones that are out can still be opened, and what is left comes back
--@            most       money in one of them
--@            shares     people one is for, 200 at most
--@            day        how many one player makes a day
--@            hours      until what nobody took goes back to who sent it, 720 at most
--@            random     true lets the sender choose parts of different size, false has only even ones
--@            own        true lets the sender open one of their own parts
--@            dates      { from = "12-24", to = "01-05" } only in this season, false is the whole year

--@ The next seven are off until you turn them on, and with them off a player can do everything as before. true takes the defaults

--@ admin      the window of staff, see Config.AdminCommand in config.general.lua. Players never see it. Whoever has the ace sees every
--@            balance, and a group with the ace "command" for everything has it too. It is for the whole server, a channel or a place
--@            can not change it
--@            freeze     false only lets staff look
--@            looks      writes down in the logs who looked into which account
--@            most       accounts one search shows, 5 to 50
--@ card       an ATM opens only for a player who carries one of these items. A card is not tied to an account, any one will do.
--@            Sell it in a shop of yours, the bank does not hand it out
--@            items      name of an item or a list of them, for example { "bank_card", "gold_card" }
--@ pin        ATMs ask for the PIN of an account before they show what is in it. It is set at a branch, by whoever may change the
--@            settings of the account. Members of a shared account use the same one
--@            digits     4 to 8. Keep it the same at every place. After a change everybody sets a new PIN at a branch
--@            tries      wrong ones in a row until every ATM is closed for that account. A new PIN at a branch opens it again
--@            minutes    how long it stays closed
--@            must       true: an account without a PIN can not be used at an ATM. false: it works there as before
--@ approve    a large withdrawal or transfer from the account of a job waits until a second person says yes
--@            from       this much or more
--@            split      true counts what the same person took out today, so several small ones are one large one
--@            hours      how long it waits, 720 at most
--@            shared     true: also for accounts players share, as long as somebody else there could say yes
--@            bosses     true: only who manages the members can say yes. false: everybody who could take that much out alone
--@            open       how many one person can have waiting for one account
--@ payAll     whoever manages an account of a job can pay everybody of that job at once, in a branch
--@            most       for each person
--@            people     how many at once, 1000 at most
--@            who        how far it can go: "duty" who is on duty, "online" who is on the server, "all" also who is not here
--@            self       false leaves out the one who pays
--@ schedule   transfers that repeat, in a branch and for a phone
--@            daily, weekly, monthly   which of them there are
--@            perPlayer  how many one player can have
--@            least      the smallest amount
--@            misses     dates in a row without a payment until it stops, for example because there is no money
--@ salary     salaries of jobs that have an account come out of that account and are not made from nothing any more. How much and how
--@            often stays in config/server/paycheck.lua of raven_core. Jobs without an account are paid as before. It is for the whole
--@            server, a channel or a place can not change it
--@            short      when the account has too little money or is frozen:
--@                       "core"  the player gets everything as before, not from the account. Also while the bank is stopped
--@                       "part"  the player gets what is there. Nothing from a frozen account or while the bank is stopped
--@                       "none"  the player gets nothing for that time. Also while the bank is stopped
--@            jobs       only these, for example { "police" }. false is every job with an account

Config.Features = {
    number = true,
    nearby = true,
    recent = true,
    playerId = { distance = false, name = "short" },
    share = true,
    agency = true,
    freeze = true,
    notice = true,
    slip = true,
    signs = { reach = 10.0, tell = 25.0 },
    envelope = { most = 100000, shares = 20, day = 10, hours = 24, random = true, own = false, dates = false },

    admin = false,      --@ { freeze = true, looks = true, most = 25 }
    card = false,       --@ { items = { "bank_card" } }
    pin = false,        --@ { digits = 4, tries = 3, minutes = 15, must = false }
    approve = false,    --@ { from = 50000, split = true, hours = 24, shared = false, bosses = false, open = 5 }
    payAll = false,     --@ { most = 50000, people = 100, who = "all", self = true }
    schedule = false,   --@ { daily = true, weekly = true, monthly = true, perPlayer = 5, least = 1, misses = 3 }
    salary = false,     --@ { short = "core", jobs = false }
}
