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
}
