--@ Shops that take the tickets of a gang, for places with popup = "gangshop". They need raven_gangsystem 1.7.0. Who may spend tickets is
--@ the right of a rank there, and it keeps the history

--@ label         the name over the popup
--@ garage        where new cars of this shop stand, instead of the one in Config.Garage
--@
--@ goods, each entry is one of these:
--@   item        "med_bandage", with count, how many of it are sold together
--@   account     "money", with count. money, bank or black_money
--@   weapon      "WEAPON_BAT", with ammo
--@   vehicle     "sultan", with to: "gang" puts it into the garage of the gang, "buyer" gives it to who buys it, "both" lets them choose.
--@               Anything but a car also needs its type ("boat", "aircraft", "heli") and the garage it stands in
--@   price       in tickets, a whole number from 1
--@   level       the `shop` the tier of the gang needs in raven_gangsystem. Without it every tier can buy it
--@   label       replaces the name of the game
--@   max         how often it can be bought at once, 100 when left out

AddGangShop("gang", {
    label = "Back room",
    goods = {
        { item = "med_bandage", count = 10, price = 5 },
        { account = "money", count = 10000, price = 10 },
        { weapon = "WEAPON_BAT", price = 5 },
        { weapon = "WEAPON_KNIFE", price = 15, level = 1 },
        { weapon = "WEAPON_PISTOL", ammo = 50, price = 60, level = 2 },
        { vehicle = "burrito3", price = 200, level = 2, to = "gang" },
        { vehicle = "baller2", price = 400, level = 3, to = "both" },
    },
})
