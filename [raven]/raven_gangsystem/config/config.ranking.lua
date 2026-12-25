--@ Points of the gangs, with a board for every type, and one for the citizens who are in no gang. ranking = true in Config.Features turns
--@ it on, rankPeople the board of the citizens, rankLog lets everybody read who got how many and why. Scripts give points with
--@ exports.raven_gangsystem:addPoints(gangId, 10, "zone", "Zone held", "zone-512") and addCitizenPoints(playerId, 5, "event", "Race won"),
--@ the council and admins on the page of the council. Who joins a gang is off the board of the citizens, their points wait for them
Config.Ranking = {
    --@ What points are for. The board shows each of them and all together. name never changes once points were given, label is what
    --@ players read
    groups = {
        { name = "zone", label = "Zones" },
        { name = "story", label = "Stories" },
        { name = "event", label = "Events" },
    },

    --@ "month" starts the board at zero on the first of every month, "never" counts on until somebody resets it. The points of every
    --@ month and all of them together are kept either way
    reset = "month",

    --@ The most points in one change, by hand and by a script
    most = 100000,

    --@ Lines of the log on one page, and the days they are kept, 0 is for ever. A script that sends the same points again after that
    --@ gets them counted again
    page = 20,
    days = 365,
}

--@ What the best of a month win. prizes = true in Config.Features turns it on. The points of the month decide, also with
--@ reset = "never". When the month is over the places and what they won are fixed, and a member with the right reward_take takes it
Config.Prizes = {
    --@ For every type that has no prizes = { ... } of its own in config/types. place is one place or two like { 3, 5 }, goods are item,
    --@ account, weapon or vehicle as in config.shop.lua, without a price. A vehicle goes to the garage of the gang, the rest to who takes
    --@ it. What is set in the game for a type counts instead of this
    places = {
        { place = 1, goods = { { account = "money", count = 100000 }, { vehicle = "sultan" } } },
        { place = 2, goods = { { account = "money", count = 50000 } } },
        { place = { 3, 5 }, goods = { { account = "money", count = 20000 } } },
    },

    --@ The same for the board of the citizens. A vehicle goes into their own garage
    people = {
        { place = 1, goods = { { account = "money", count = 25000 } } },
        { place = { 2, 3 }, goods = { { account = "money", count = 10000 } } },
    },

    --@ Days to take it, 0 is no end
    days = 30,

    --@ The garage new vehicles stand in, by type: a name of config/garages in raven_garage. In the game only vehicles of a type that is
    --@ named here can be picked: garage = { car = "main", boat = "harbour", heli = "helipad", aircraft = "airport" }
    garage = { car = "main" },

    --@ false: only admins set prizes and give one apart from the places. With a table a council member with the right prize does as well,
    --@ up to these numbers for one place, and for one gang or citizen in a month. What is left out is none:
    --@ council = { account = 100000, item = 50, weapon = 1, vehicle = 0 }
    council = false,
}
