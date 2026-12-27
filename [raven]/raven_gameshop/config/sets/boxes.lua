--@ Boxes a player opens as an item. Copy one for a set of your own, every .lua file in this folder is loaded.
--@
--@ SET
--@ name         the id of the set, unique
--@ label, description, icon, image   what players read and see. icon is a name of the icons in the README or the address of a picture
--@ kind         "all" gives everything in it, "pick" lets the player choose, "random" draws by weight
--@ style        how it looks. all: panel, box, lootbox, gate, cards. pick: panel, choose, shop, market
--@              (needs rotate). random: panel, box, lootbox, gate, cards
--@              for one or several things, and reel, slot, capsule, wheel, scratch, sticks, board (needs pool), coin (goes with a prize
--@              that is nothing) which always give one thing. How many of that thing is the count of the prize
--@ item         the item that opens it. Left out it is the name of the set, false is none, then it needs a machine or a script
--@ cost         what one costs: { item = "coin", count = 3 }, { account = "money", count = 500 }, { custom = "exp", count = 50 } or a
--@              list of them. Left out it is the item that opens it. With a cost the item stays, like a card that lets you play
--@ free         true when it costs nothing and has no limit on purpose
--@ prizes       see below
--@ list         takes the prizes of a list of config.lists.lua as well
--@ ways         in place of cost: several of them, and the player chooses one in the window. The first one is chosen at the start:
--@              ways = { 1000, { donate = 50 }, { points = 120 } }. One of them can be several things: { { item = "key" }, { donate = 5 } }
--@ atMachine    true: the item says where to go, the box only opens at a machine of config.machines.lua that has this set
--@ always       prizes that come on top every time. Not in a look that gives one thing
--@ pick         how many the player chooses, 1 when left out
--@ rolls        how many are drawn out of one, 1 when left out and 4 in a lootbox, which has 4 stands. unique = true never draws the
--@              same twice in one. Not in a look that gives one thing
--@ most         the most a player opens and pays for in one go, see Config.Most
--@ guarantee    { after = 50, rarity = "legendary" }: the 50th gives one of these at the latest. prizes = { "adder" } names them
--@              choose = true lets the player lock the one they want
--@              reset = true (when left out) starts over when one comes by luck. false counts on, it comes every 50th for sure
--@              soft = { from = 40, add = 5 } adds 5 percent with every one from the 40th on
--@              name = "banner" shares the count with other sets, hide = true does not tell the player
--@ rotate       the prizes change: { show = 4, every = "week", on = "mon", at = "06:00" } offers 4 of them each week, the same for
--@              everybody. every is "hour", "day", "week" or "month", or days = 3, hours = 12. A prize with fixed = true is always
--@              there, one with open has its own time. weight says how often a prize is one of them. Not for the kind all
--@              personal = true gives every player their own, off = 20 or { 10, 50 } takes percent off the cost of the prize, and
--@              buy = 1 sells each of them that often to a player until the next change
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
--@ points       50 is short for custom = "points", count = 50. The same goes for every name in Config.Customs: donate = 50
--@ once         true: a player wins it once, and not when they carry one already. The next time they get points instead, see
--@              Config.Duplicates. 80 is a number of its own, 0 takes it out of the draw for who has it. { points = 80, held = true }
--@              only looks at what the player carries now, so who sold it can win it again. The same thing counts together in every
--@              set, key = "..." counts it on its own
--@ cost, ways   only for the kind pick: what this one costs, on top of the cost of the set. { points = 200 }
--@ vehicle      "sultan", with type = "car", garage = "main", plate = "WIN", days = 7 (raven_garage takes it back after them),
--@              props = { modEngine = 3 }
--@ list         a draw of its own out of a list of config.lists.lua
--@ nothing      true, or a text: a blank
--@ weight       how likely, next to the others. 1 when left out, 0 only comes with the guarantee
--@ chance       percent, only for the kind all and in always
--@ rarity       a name of Config.Rarities
--@ open         when it can be won or bought, like the open of a set: { after = "2026-12-24", before = "2027-01-02" } for an event
--@ limit        how often: { count = 2, every = "week" }, with per = "server" for everybody together. The same thing twice in a set
--@              needs a key for each, or one name = "..." in both limits to count them together
--@ fixed        true: rotate never takes it away
--@ stock        how many the whole server can win. stock = 1 is the only one there is, 0 takes it out
--@ key          a name for the stock, when the same thing is there twice
--@ instead      for a weapon: what a player gets who has it already. Without it the weapon is left out for them
--@ label, description, image

AddSet({
    name = "box_starter",
    label = "Starter box",
    description = "Everything a new citizen needs",
    kind = "all",
    style = "box",
    prizes = {
        { item = "food_bread", count = 5 },
        { item = "food_water", count = 5 },
        { account = "money", count = 2500 },
        { item = "med_bandage", count = 3, rarity = "rare" },
        { item = "med_kit", chance = 25, rarity = "epic" },
    },
})

--@ The three plain ones: everything, one to choose, one by chance. They have no style, so they use panel, see Config.Styles
AddSet({
    name = "box_newcomer",
    label = "Newcomer box",
    description = "All of it is yours",
    kind = "all",
    prizes = {
        { item = "food_bread", count = 5 },
        { item = "food_water", count = 5 },
        { account = "money", count = { 1000, 3000 }, rarity = "rare" },
        { vehicle = "bmx", type = "bike", rarity = "epic", once = true },
    },
})

AddSet({
    name = "box_tools",
    label = "Tool box",
    description = "Take the one you need",
    kind = "pick",
    prizes = {
        { item = "tool_fixkit", count = 2 },
        { item = "tool_lockpick", count = 3 },
        { item = "med_kit", rarity = "rare" },
        { account = "money", count = { 1000, 2000 } },
    },
})

AddSet({
    name = "box_surprise",
    label = "Surprise box",
    description = "One thing, one to three of it",
    kind = "random",
    prizes = {
        { item = "food_bread", count = { 1, 3 }, weight = 40 },
        { item = "food_water", count = { 1, 3 }, weight = 40 },
        { item = "med_bandage", count = { 1, 3 }, weight = 15, rarity = "rare" },
        { item = "med_kit", count = { 1, 3 }, weight = 5, rarity = "epic" },
    },
})

AddSet({
    name = "box_cards",
    label = "Supply cards",
    description = "Five cards, all of them are yours",
    kind = "all",
    style = "cards",
    prizes = {
        { item = "food_bread", count = { 2, 6 } },
        { item = "food_water", count = { 2, 6 } },
        { item = "med_bandage", count = { 1, 3 }, rarity = "rare" },
        { item = "tool_fixkit", rarity = "rare" },
        { account = "money", count = { 200, 2000 }, rarity = "epic" },
    },
})

AddSet({
    name = "box_weapon",
    label = "Weapon box",
    description = "Take one of these",
    kind = "pick",
    style = "choose",
    pick = 1,
    icon = "shield",
    prizes = {
        { weapon = "WEAPON_BAT", rarity = "common" },
        { weapon = "WEAPON_KNIFE", rarity = "rare" },
        { weapon = "WEAPON_PISTOL", ammo = 24, rarity = "legendary" },
    },
})

--@ This one is no item. A player buys it in the shop, finds it in a package or wins it, and it lies there until they open it.
--@ { box = "lucky", count = 3 } gives three of them, in a prize, in a price or in a package
AddSet({
    name = "lucky",
    label = "Lucky box",
    description = "Kept in the shop, not in your bag",
    kind = "random",
    style = "lootbox",
    token = true,
    rolls = 4,
    ways = { { donate = 30 }, { points = 80 } },
    guarantee = { after = 20, rarity = "legendary" },
    announce = "legendary",
    prizes = {
        { item = "med_bandage", count = { 2, 5 }, weight = 34 },
        { item = "tool_fixkit", weight = 26 },
        { account = "money", count = { 2000, 6000 }, weight = 22, rarity = "rare" },
        { item = "med_kit", count = 2, weight = 10, rarity = "epic" },
        { weapon = "WEAPON_BAT", weight = 5, rarity = "epic", once = true },
        { vehicle = "bmx", type = "bike", weight = 3, rarity = "legendary", once = true },
    },
})
