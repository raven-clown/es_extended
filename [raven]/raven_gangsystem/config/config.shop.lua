--@ Tickets of a gang, and the shop that takes them. tickets = true and shop = true in Config.Features turn them on. Tickets belong to
--@ the gang, not to a player, and stay with it when members come and go
Config.Tickets = {
    --@ What a gang has to begin with, also one that was there before. With create = true every new gang a player founds gets them
    start = 0,

    --@ The most a gang can have
    most = 1000000,

    --@ What members with the right ticket_trade hand in: count of the item for so many tickets. Other scripts give tickets with
    --@ exports.raven_gangsystem:addTickets(gangId, 5, "Zone held")
    trade = {
        -- { item = "gang_token", count = 1, tickets = 1 },
        -- { item = "mat_scrap", count = 50, tickets = 3 },
    },
}

Config.Shop = {
    --@ What every type sells that has no shop = { ... } of its own in config/types. Each entry is one of these:
    --@   item = "food_bread"            with count, how many of it are sold together
    --@   account = "money"         with count, money, bank or black_money
    --@   weapon = "WEAPON_BAT"     with ammo
    --@   vehicle = "sultan"        with to: "gang" puts it into the garage of the gang, "buyer" gives it to who buys it, "both" lets them
    --@                             choose. It needs raven_garage. Anything but a car also needs its type ("boat", "aircraft", "heli") and
    --@                             the garage it stands in: type = "boat", garage = "harbour"
    --@ price is in tickets. level is the `shop` a tier needs to buy it, without it every tier can. label replaces the name of the game
    goods = {
        -- { item = "med_bandage", count = 10, price = 5 },
        { account = "money", count = 10000, price = 10 },
        { weapon = "WEAPON_BAT", price = 5 },
        { weapon = "WEAPON_KNIFE", price = 15, level = 1 },
        { weapon = "WEAPON_PISTOL", ammo = 50, price = 60, level = 2 },
        { vehicle = "burrito3", price = 200, level = 2, to = "gang" },
        { vehicle = "baller2", price = 400, level = 3, to = "both" },
    },

    --@ The garage new cars stand in, a name of config/garages in raven_garage. It can not be checked here, and a car in a garage that
    --@ does not exist has to be moved before it can be taken out
    garage = "main",
}
