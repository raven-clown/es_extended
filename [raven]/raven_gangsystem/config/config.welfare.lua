--@ Things a gang gets when enough members sign for them. welfare = true in Config.Features turns it on. Each member signs once in a
--@ round, every level that has enough signatures goes into the welfare store of the gang, and members with the right welfare_take hand
--@ it out from there. A type can have welfare = { ... } of its own in config/types, what it leaves out comes from here
Config.Welfare = {
    --@ How often: "week" starts on Monday, "month" on the first, "once" is only one time for each character.
    --@ Who changed the gang can not sign again in the same round
    round = "week",

    --@ Days somebody has to be in the gang before they can sign
    days = 0,

    --@ From the lowest to the highest. welfare = 2 in a tier of config/types lets its gangs reach the first two.
    --@ goods are item, account or weapon as in config.shop.lua. No level should need more signatures than fit into the gang
    levels = {
        { signs = 10, goods = { { account = "money", count = 25000 }, { weapon = "WEAPON_BAT", count = 2 } } },
        { signs = 15, goods = { { account = "money", count = 50000 }, { weapon = "WEAPON_KNIFE", count = 3 } } },
        { signs = 20, goods = { { account = "money", count = 100000 }, { weapon = "WEAPON_PISTOL", count = 2, ammo = 50 } } },
    },
}
