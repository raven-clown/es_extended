--@ Draws for a player who uses an item. The fields are explained in boxes.lua

AddSet({
    name = "street_case",
    label = "Street case",
    description = "A legendary prize after 40 at the latest",
    kind = "random",
    style = "reel",
    guarantee = { after = 40, rarity = "legendary", soft = { from = 30, add = 4 } },
    announce = "legendary",
    prizes = {
        { item = "bread", count = 3, weight = 40 },
        { item = "bandage", count = 2, weight = 30 },
        { item = "fixkit", weight = 18, rarity = "rare" },
        { account = "money", count = { 3000, 8000 }, weight = 9, rarity = "epic" },
        { weapon = "WEAPON_PISTOL", ammo = 50, weight = 2, rarity = "legendary", instead = { account = "money", count = 15000 } },
        { vehicle = "sultan", weight = 1, rarity = "legendary" },
    },
})

AddSet({
    name = "supply_box",
    label = "Supply box",
    description = "Four things in every box, what you have already turns into points",
    kind = "random",
    style = "lootbox",
    rolls = 4,
    guarantee = { after = 30, rarity = "legendary" },
    prizes = {
        { item = "bread", count = 5, weight = 38 },
        { item = "water", count = 5, weight = 30 },
        { account = "money", count = 5000, weight = 18, rarity = "rare" },
        { item = "medikit", weight = 6, rarity = "epic" },
        --@ One per player. The next one is points for the point_shop in machines.lua
        { weapon = "WEAPON_BAT", weight = 5, rarity = "epic", once = true },
        { weapon = "WEAPON_PISTOL", ammo = 50, weight = 3, rarity = "legendary", once = true },
    },
})

AddSet({
    name = "gate_key",
    label = "The old gate",
    description = "Whatever is behind it is yours",
    kind = "random",
    style = "gate",
    guarantee = { after = 50, rarity = "legendary" },
    announce = "legendary",
    prizes = {
        { item = "bandage", count = 5, weight = 40 },
        { item = "fixkit", count = 2, weight = 26 },
        { account = "money", count = 10000, weight = 20, rarity = "rare" },
        { item = "medikit", count = 3, weight = 9, rarity = "epic" },
        { vehicle = "sanchez", type = "bike", weight = 5, rarity = "legendary" },
    },
})

AddSet({
    name = "scratch_ticket",
    label = "Scratch ticket",
    description = "Scratch the silver off",
    kind = "random",
    style = "scratch",
    prizes = {
        { nothing = "No luck", weight = 60 },
        { account = "money", count = 500, weight = 28 },
        { account = "money", count = 2500, weight = 10, rarity = "rare" },
        { account = "money", count = 50000, weight = 1.9, rarity = "epic", announce = true },
        { account = "money", count = 500000, weight = 0.1, rarity = "mythic", announce = true },
    },
})

AddSet({
    name = "tarot_deck",
    label = "Tarot deck",
    description = "Three cards, never the same twice",
    kind = "random",
    style = "cards",
    rolls = 3,
    unique = true,
    prizes = {
        { item = "bread", count = 5, weight = 30 },
        { item = "water", count = 5, weight = 30 },
        { item = "bandage", count = 5, weight = 20 },
        { list = "tools", weight = 14, rarity = "rare" },
        { account = "money", count = 10000, weight = 6, rarity = "epic" },
    },
})
