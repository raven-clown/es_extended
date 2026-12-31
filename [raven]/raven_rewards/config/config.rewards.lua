--@ What there is to get. give is one thing or a list of them:
--@   { item = "food_bread", count = 2 }
--@   { account = "money", count = 500 }         "money", "bank" or "black_money"
--@   { weapon = "WEAPON_PISTOL", ammo = 24 }
--@   { vehicle = "sultan", days = 7 }           without days it stays theirs. type = "boat", "heli" or "aircraft", garage = "..."
--@   { custom = "points", count = 50 }          a thing of another script, see Config.Customs
--@
--@ label is a name of your own, image a picture of your own (a link or nui://...).
--@ A reward is known by its hours or days. Changing what it gives is safe at any time, whoever took it already has taken it

--@ For the time online today, begins again every day. hours and minutes together, premium = true only for whoever has premium
Config.Today = {
    { hours = 1, give = { item = "food_bread", count = 5 } },
    { hours = 2, give = { account = "money", count = 1000 } },
    { hours = 3, give = { item = "food_water", count = 10 } },
    { hours = 4, give = { account = "money", count = 2500 } },
    { hours = 5, give = { { account = "bank", count = 5000 }, { item = "food_bread", count = 10 } } },
}

--@ One cell for each entry, in this order. days = 3 is the third day somebody was there in this round, no matter which one. hours = 20
--@ is that many hours in the round. An entry without either takes its place in the list as days
Config.Calendar = {
    normal = {
        { give = { item = "food_bread", count = 5 } },
        { give = { item = "food_water", count = 5 } },
        { give = { account = "money", count = 500 } },
        { give = { item = "food_bread", count = 5 } },
        { give = { account = "money", count = 750 } },
        { hours = 5, give = { account = "bank", count = 1500 } },

        { days = 6, give = { item = "food_water", count = 5 } },
        { days = 7, give = { account = "bank", count = 2500 } },
        { days = 8, give = { item = "food_bread", count = 8 } },
        { days = 9, give = { account = "money", count = 1000 } },
        { days = 10, give = { item = "food_water", count = 8 } },
        { hours = 15, give = { account = "bank", count = 3000 } },

        { days = 11, give = { item = "food_bread", count = 8 } },
        { days = 12, give = { account = "money", count = 1250 } },
        { days = 13, give = { item = "food_water", count = 8 } },
        { days = 14, give = { account = "bank", count = 5000 } },
        { days = 15, give = { item = "food_bread", count = 10 } },
        { hours = 30, give = { account = "bank", count = 6000 } },

        { days = 16, give = { item = "food_water", count = 10 } },
        { days = 17, give = { account = "money", count = 1500 } },
        { days = 18, give = { item = "food_bread", count = 10 } },
        { days = 19, give = { account = "money", count = 1750 } },
        { days = 20, give = { item = "food_water", count = 10 } },
        { hours = 45, give = { account = "bank", count = 8000 } },

        { days = 21, give = { account = "bank", count = 7500 } },
        { days = 22, give = { item = "food_bread", count = 12 } },
        { days = 23, give = { account = "money", count = 2000 } },
        { days = 24, give = { item = "food_water", count = 12 } },
        { days = 25, give = { account = "bank", count = 10000 } },
        { hours = 60, give = { account = "bank", count = 15000 } },
    },

    premium = {
        { days = 1, give = { account = "bank", count = 2000 } },
        { days = 3, give = { item = "food_bread", count = 20 } },
        { days = 5, give = { account = "bank", count = 4000 } },
        { days = 7, give = { vehicle = "sultan", days = 3 } },
        { days = 10, give = { account = "bank", count = 6000 } },
        { hours = 15, give = { item = "food_water", count = 20 } },

        { days = 12, give = { account = "money", count = 5000 } },
        { days = 14, give = { weapon = "WEAPON_FLASHLIGHT" } },
        { days = 16, give = { account = "bank", count = 8000 } },
        { days = 18, give = { item = "food_bread", count = 30 } },
        { days = 20, give = { account = "bank", count = 10000 } },
        { hours = 45, give = { vehicle = "sanchez", days = 7 } },
    },
}

--@ For days in a row
Config.Streak = {
    steps = {
        { days = 3, give = { account = "money", count = 1500 } },
        { days = 7, give = { account = "bank", count = 5000 } },
        { days = 14, give = { account = "bank", count = 12000 } },
        { days = 30, give = { { account = "bank", count = 30000 }, { vehicle = "blista", days = 14 } } },
    },

    --@ Days in a row somebody may miss without starting over, 0 to 30
    forgive = 0,

    --@ After the last step the steps begin again. false: there is nothing more until the days start over
    again = true,
}
