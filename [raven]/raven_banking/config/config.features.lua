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

Config.Features = {
    number = true,
    nearby = true,
    recent = true,
    playerId = { distance = false, name = "short" },
    share = true,
    agency = true,
    freeze = true,
    notice = true,
}
