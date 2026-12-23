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
        { item = "bread", count = 2, weight = 35 },
        { item = "water", count = 2, weight = 35 },
        { item = "bandage", weight = 20, rarity = "rare" },
        { item = "medikit", weight = 8, rarity = "epic" },
        { vehicle = "bmx", type = "bike", weight = 1, rarity = "legendary" },
        { vehicle = "sanchez", type = "bike", weight = 1, rarity = "legendary" },
    },
})

AddSet({
    name = "gacha_crown",
    label = "Crown series",
    item = false,
    cost = { account = "money", count = 5000 },
    kind = "random",
    style = "capsule",
    prizes = {
        { item = "bandage", count = 3, weight = 60 },
        { item = "fixkit", count = 2, weight = 35, rarity = "rare" },
        { account = "money", count = 25000, weight = 4.9, rarity = "epic" },
        --@ There is only one of it on the whole server
        { vehicle = "adder", weight = 0.1, rarity = "mythic", stock = 1, announce = true },
    },
})

AddSet({
    name = "lucky_slots",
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
    name = "fortune_wheel",
    label = "Wheel of fortune",
    item = false,
    kind = "random",
    style = "wheel",
    limit = { count = 1, every = "day", at = "06:00" },
    most = 1,
    prizes = {
        { nothing = "Not today", weight = 25 },
        { account = "money", count = 500, weight = 25 },
        { item = "bread", count = 10, weight = 20 },
        { account = "money", count = 2000, weight = 15, rarity = "rare" },
        { item = "medikit", count = 2, weight = 10, rarity = "rare" },
        { account = "money", count = 20000, weight = 4, rarity = "epic" },
        { vehicle = "sultan", weight = 1, rarity = "legendary", announce = true },
    },
})

AddSet({
    name = "fortune_sticks",
    label = "Fortune sticks",
    description = "Shake the cup and read what falls out",
    item = false,
    cost = { account = "money", count = 200 },
    kind = "random",
    style = "sticks",
    prizes = {
        { nothing = "Wait for a better day", weight = 45 },
        { item = "water", count = 3, weight = 40, label = "A calm day" },
        { account = "money", count = 800, weight = 14, rarity = "rare", label = "Money finds you" },
        { account = "money", count = 7777, weight = 1, rarity = "epic", label = "Great fortune" },
    },
})

--@ The side the player calls is only for the picture, the weights decide. A blank lands on the other side
AddSet({
    name = "coin_toss",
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
    name = "ticket_board",
    label = "Ticket board",
    description = "Every ticket is there only once",
    item = false,
    cost = { account = "money", count = 1500 },
    kind = "random",
    style = "board",
    pool = { refill = true, last = { account = "money", count = 25000, rarity = "legendary" } },
    prizes = {
        { item = "bread", count = 5, stock = 60 },
        { item = "bandage", count = 5, stock = 25, rarity = "rare" },
        { account = "money", count = 10000, stock = 12, rarity = "epic" },
        { vehicle = "sultan", stock = 3, rarity = "legendary", announce = true },
    },
})
