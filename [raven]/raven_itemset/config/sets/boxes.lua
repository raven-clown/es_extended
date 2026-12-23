--@ Boxes a player opens as an item. Copy one for a set of your own, every .lua file in this folder is loaded.
--@
--@ SET
--@ name         the id of the set, unique
--@ label, description, icon, image   what players read and see. icon is a name of the icons in the README or the address of a picture
--@ kind         "all" gives everything in it, "pick" lets the player choose, "random" draws by weight
--@ style        how it looks. all: box, lootbox, gate, cards, scratch. pick: choose. random: reel, slot, capsule, wheel, cards,
--@              scratch, sticks, board (needs pool), box, lootbox, gate, coin (goes with a prize that is nothing)
--@ item         the item that opens it. Left out it is the name of the set, false is none, then it needs a machine or a script
--@ cost         what one costs: { item = "coin", count = 3 }, { account = "money", count = 500 }, { custom = "exp", count = 50 } or a
--@              list of them. Left out it is the item that opens it. With a cost the item stays, like a card that lets you play
--@ free         true when it costs nothing and has no limit on purpose
--@ prizes       see below
--@ list         takes the prizes of a list of config.lists.lua as well
--@ always       prizes that come on top every time
--@ pick         how many the player chooses, 1 when left out
--@ rolls        how many are drawn out of one, 1 when left out. unique = true never draws the same twice in one
--@ most         the most in one go, see Config.Most
--@ guarantee    { after = 50, rarity = "legendary" }: the 50th gives one of these at the latest. prizes = { "adder" } names them
--@              choose = true lets the player lock the one they want
--@              reset = true (when left out) starts over when one comes by luck. false counts on, it comes every 50th for sure
--@              soft = { from = 40, add = 5 } adds 5 percent with every one from the 40th on
--@              name = "banner" shares the count with other sets, hide = true does not tell the player
--@ pool         true when the prizes are a fixed amount for the whole server, everyone has a stock. Every ticket can only be drawn
--@              once. { refill = true, last = { item = "trophy" } } fills it up again, and gives something to who takes the last one
--@ full         "over", "wait" or "check": what happens when a prize does not fit in the bag, see Config.WhenFull
--@ limit        how often: { count = 1, every = "day", at = "06:00" }, { count = 5, hours = 24 }, { count = 1, ever = true }, with
--@              per = "player" (when left out), "job" or "server". A list has several
--@ open         when: { from = "20:00", to = "23:00", days = { "fri", "sat" } }, or { after = "2026-12-24", before = "2027-01-02" }
--@ jobs, require   who: { police = 2 }, { groups = { vip = true } }
--@ announce     true tells everybody about every prize, "legendary" from that rarity on. A prize can have announce = true
--@ slot         { reels = 3, rows = 1 } for the style slot, 3 to 5 reels and 1 or 3 rows
--@ hideChances, hidePrizes   true does not show the chances, or what is inside
--@ skip         false does not let the player skip the picture
--@ color, look, theme   color = "#ffb340", look = { scale = 1.1, colors = { ... } }, theme is a class in html/custom.css
--@ window       any option of Config.Window for this set
--@ idle, time   seconds until its window closes, see Config.Window
--@ sound        sounds of its own, see Config.Sounds
--@ log          false writes no logs
--@
--@ PRIZE
--@ item, weapon, account, custom   like a cost. count = 5, or count = { 1, 5 } for something between
--@ vehicle      "sultan", with type = "car", garage = "main", plate = "WIN", days = 7 (raven_garage takes it back after them),
--@              props = { modEngine = 3 }
--@ list         a draw of its own out of a list of config.lists.lua
--@ nothing      true, or a text: a blank
--@ weight       how likely, next to the others. 1 when left out, 0 only comes with the guarantee
--@ chance       percent, only for the kind all and in always
--@ rarity       a name of Config.Rarities
--@ stock        how many the whole server can win. stock = 1 is the only one there is, 0 takes it out
--@ key          a name for the stock, when the same thing is there twice
--@ instead      for a weapon: what a player gets who has it already. Without it the weapon is left out for them
--@ label, description, image

AddSet({
    name = "starter_box",
    label = "Starter box",
    description = "Everything a new citizen needs",
    kind = "all",
    style = "box",
    prizes = {
        { item = "bread", count = 5 },
        { item = "water", count = 5 },
        { account = "money", count = 2500 },
        { item = "bandage", count = 3, rarity = "rare" },
        { item = "medikit", chance = 25, rarity = "epic" },
    },
})

AddSet({
    name = "supply_cards",
    label = "Supply cards",
    description = "Five cards, all of them are yours",
    kind = "all",
    style = "cards",
    prizes = {
        { item = "bread", count = { 2, 6 } },
        { item = "water", count = { 2, 6 } },
        { item = "bandage", count = { 1, 3 }, rarity = "rare" },
        { item = "fixkit", rarity = "rare" },
        { account = "money", count = { 200, 2000 }, rarity = "epic" },
    },
})

AddSet({
    name = "weapon_crate",
    label = "Weapon crate",
    description = "Take one of these",
    kind = "pick",
    pick = 1,
    icon = "shield",
    prizes = {
        { weapon = "WEAPON_BAT", rarity = "common" },
        { weapon = "WEAPON_KNIFE", rarity = "rare" },
        { weapon = "WEAPON_PISTOL", ammo = 24, rarity = "legendary" },
    },
})
