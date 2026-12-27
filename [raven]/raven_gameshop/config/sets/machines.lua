--@ Sets without an item, for the machines of config.machines.lua. The fields are explained in boxes.lua
--@ What a machine gives back on average should stay below what it costs, or it makes money out of nothing: count times weight of
--@ every prize, divided by all weights

AddSet({
    name = "gacha_street",
    label = "Street series",
    item = false,
    cost = { account = "money", count = 1000 },
    kind = "random",
    style = "capsule",
    --@ The player locks the one they want. Luck does not start it over, so it comes every 60th for sure
    guarantee = { after = 60, rarity = "legendary", choose = true, reset = false },
    announce = "legendary",
    prizes = {
        { item = "food_bread", count = 2, weight = 35 },
        { item = "food_water", count = 2, weight = 35 },
        { item = "med_bandage", weight = 20, rarity = "rare" },
        { item = "med_kit", weight = 8, rarity = "epic" },
        { vehicle = "bmx", type = "bike", weight = 1, rarity = "legendary", once = true },
        { vehicle = "sanchez", type = "bike", weight = 1, rarity = "legendary", once = true },
    },
})

AddSet({
    name = "gacha_crown",
    label = "Crown series",
    item = false,
    --@ The player chooses what they pay with
    ways = { 5000, { donate = 25 }, { points = 60 } },
    kind = "random",
    style = "capsule",
    prizes = {
        { item = "med_bandage", count = 3, weight = 60 },
        { item = "tool_fixkit", count = 2, weight = 35, rarity = "rare" },
        { account = "money", count = 25000, weight = 4.9, rarity = "epic" },
        --@ There is only one of it on the whole server
        { vehicle = "adder", weight = 0.1, rarity = "mythic", stock = 1, announce = true },
    },
})

--@ A draw for donate points
AddSet({
    name = "gacha_star",
    label = "Star series",
    item = false,
    cost = { donate = 50 },
    kind = "random",
    style = "capsule",
    most = 10,
    guarantee = { after = 50, rarity = "legendary" },
    prizes = {
        { item = "med_kit", count = { 1, 3 }, weight = 50, rarity = "rare" },
        { item = "tool_fixkit", count = { 1, 3 }, weight = 35, rarity = "rare" },
        { account = "money", count = 30000, weight = 11, rarity = "epic" },
        { vehicle = "sultan", weight = 3, rarity = "legendary", once = 500 },
        { vehicle = "adder", weight = 1, rarity = "mythic", once = 1500, announce = true },
    },
})

--@ Players find the crate, but it only opens at stand_holiday in config.machines.lua and needs a key, or donate points instead
AddSet({
    name = "box_holiday",
    label = "Holiday box",
    description = "Opens at the holiday stand",
    icon = "gift",
    kind = "random",
    style = "lootbox",
    item = "box_holiday",
    atMachine = true,
    ways = {
        { { item = "box_holiday" }, { item = "key_holiday" } },
        { { item = "box_holiday" }, { donate = 40 } },
    },
    prizes = {
        { item = "food_bread", count = 10, weight = 40 },
        { item = "med_bandage", count = 5, weight = 30 },
        { account = "money", count = 8000, weight = 20, rarity = "rare" },
        { item = "med_kit", count = 5, weight = 8, rarity = "epic" },
        { vehicle = "sanchez", type = "bike", weight = 2, rarity = "legendary", once = true },
    },
})

--@ Keys for the crate, for money or for donate points
AddSet({
    name = "shop_keys",
    label = "Holiday keys",
    icon = "key",
    item = false,
    kind = "pick",
    style = "panel",
    most = 20,
    prizes = {
        { item = "key_holiday", ways = { 5000, { donate = 30 }, { points = 50 } } },
        { item = "key_holiday", key = "daily", count = 3, cost = 9000, rarity = "rare", limit = { count = 1, every = "day" }, description = "Once a day" },
    },
})

--@ Where points go. Every prize has a price of its own, and once = 0 is sold to a player only one time.
--@ Three of the prizes change every Monday, those with fixed are always there, and the one with open only for the holidays
AddSet({
    name = "shop_points",
    label = "Point exchange",
    description = "Trade the points of what you had already",
    icon = "gem",
    item = false,
    kind = "pick",
    style = "shop",
    most = 10,
    rotate = { show = 3, every = "week", on = "mon", at = "06:00" },
    prizes = {
        { item = "med_bandage", count = 3, cost = { points = 20 }, fixed = true },
        { item = "tool_fixkit", cost = { points = 40 }, rarity = "rare", fixed = true },
        { item = "med_kit", count = 2, ways = { { points = 60 }, { donate = 15 } }, rarity = "rare" },
        { account = "money", count = 10000, cost = { points = 100 }, rarity = "epic", limit = { count = 3, every = "week" } },
        { weapon = "WEAPON_BAT", cost = { points = 150 }, rarity = "epic", once = 0 },
        { vehicle = "bmx", type = "bike", cost = { points = 400 }, rarity = "epic", once = 0 },
        { vehicle = "sanchez", type = "bike", cost = { points = 900 }, rarity = "legendary", once = 0 },
        { vehicle = "sultan", cost = { points = 2500 }, rarity = "legendary", once = 0 },
        { item = "med_kit", key = "holiday", label = "Holiday kit", count = 10, cost = { points = 120 }, rarity = "mythic", limit = { count = 1, ever = true },
            open = { after = "2026-12-24", before = "2027-01-03" } },
    },
})

--@ The market takes donate points and not the points of the exchange. Six cards face down, other ones for every player, each with something off and to buy once. New ones every week.
--@ With open = { after = "2026-12-24", before = "2027-01-02" } the market is only there for some days
AddSet({
    name = "shop_black",
    label = "Black market",
    description = "Six offers only you can see",
    icon = "question",
    item = false,
    kind = "pick",
    style = "market",
    rotate = { show = 6, every = "week", on = "fri", at = "18:00", personal = true, off = { 10, 60 }, buy = 1 },
    prizes = {
        { item = "med_bandage", count = 10, cost = { donate = 60 }, weight = 5 },
        { item = "med_kit", count = 5, cost = { donate = 140 }, weight = 5, rarity = "rare" },
        { item = "tool_fixkit", count = 5, cost = { donate = 180 }, weight = 5, rarity = "rare" },
        { item = "tool_lockpick", count = 10, cost = { donate = 160 }, weight = 5, rarity = "rare" },
        { account = "money", count = 25000, cost = { donate = 260 }, weight = 4, rarity = "epic" },
        { weapon = "WEAPON_KNIFE", cost = { donate = 220 }, weight = 3, rarity = "epic", once = 0 },
        { weapon = "WEAPON_PISTOL", ammo = 100, cost = { donate = 800 }, weight = 2, rarity = "legendary", once = 0 },
        { vehicle = "sanchez", type = "bike", cost = { donate = 900 }, weight = 2, rarity = "legendary", once = 0 },
        { vehicle = "sultan", cost = { donate = 2500 }, weight = 1, rarity = "legendary", once = 0 },
        { vehicle = "adder", cost = { donate = 9000 }, weight = 0.3, rarity = "mythic", once = 0 },
    },
})

AddSet({
    name = "game_slots",
    label = "Lucky slots",
    item = false,
    cost = { account = "money", count = 500 },
    kind = "random",
    style = "slot",
    slot = { reels = 3, rows = 3 },
    prizes = {
        { nothing = true, weight = 78.9 },
        { account = "money", count = 1000, weight = 15 },
        { account = "money", count = 2500, weight = 5, rarity = "rare" },
        { account = "money", count = 10000, weight = 1, rarity = "epic" },
        { account = "money", count = 100000, weight = 0.1, rarity = "mythic", announce = true },
    },
})

AddSet({
    name = "game_wheel",
    label = "Wheel of fortune",
    item = false,
    kind = "random",
    style = "wheel",
    limit = { count = 1, every = "day", at = "06:00" },
    most = 1,
    prizes = {
        { nothing = "Not today", weight = 25 },
        { account = "money", count = 500, weight = 25 },
        { item = "food_bread", count = 10, weight = 20 },
        { account = "money", count = 2000, weight = 15, rarity = "rare" },
        { item = "med_kit", count = 2, weight = 10, rarity = "rare" },
        { account = "money", count = 20000, weight = 4, rarity = "epic" },
        { vehicle = "sultan", weight = 1, rarity = "legendary", announce = true },
    },
})

AddSet({
    name = "game_sticks",
    label = "Fortune sticks",
    description = "Shake the cup and read what falls out",
    item = false,
    cost = { account = "money", count = 200 },
    kind = "random",
    style = "sticks",
    prizes = {
        { nothing = "Wait for a better day", weight = 45 },
        { item = "food_water", count = 3, weight = 40, label = "A calm day" },
        { account = "money", count = 800, weight = 14, rarity = "rare", label = "Money finds you" },
        { account = "money", count = 7777, weight = 1, rarity = "epic", label = "Great fortune" },
    },
})

--@ The side the player calls is only for the picture, the weights decide. A blank lands on the other side
AddSet({
    name = "game_coin",
    label = "Heads or tails",
    description = "Call the side before it lands",
    item = false,
    cost = { account = "money", count = 1000 },
    kind = "random",
    style = "coin",
    prizes = {
        { nothing = "The other side", weight = 55 },
        { account = "money", count = 2000, weight = 42 },
        { account = "money", count = 5000, weight = 3, rarity = "epic" },
    },
})

--@ One hundred tickets for the whole server. Who draws the last one gets something extra, then it is filled up again
AddSet({
    name = "game_board",
    label = "Ticket board",
    description = "Every ticket is there only once",
    item = false,
    cost = { account = "money", count = 1500 },
    kind = "random",
    style = "board",
    pool = { refill = true, last = { account = "money", count = 25000, rarity = "legendary" } },
    prizes = {
        { item = "food_bread", count = 5, stock = 60 },
        { item = "med_bandage", count = 5, stock = 25, rarity = "rare" },
        { account = "money", count = 10000, stock = 12, rarity = "epic" },
        { vehicle = "sultan", stock = 3, rarity = "legendary", announce = true },
    },
})
