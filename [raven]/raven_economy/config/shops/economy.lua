--@ Replaces the old seafood shop: seafood sold for cash, and a full set of all five sold together for more.
--@ The old resource paid a 400% bonus on complete sets: 5 x 25 = 125, plus 400% = 625 for one of each.
--@ Here that bonus is an exchange offer, so the server never trusts a bonus number from the client.
--@
--@ Shop fields
--@ enabled      false leaves the shop out. Default | true
--@ id           unique name, also the key for limits stored in SQL. Do not rename a live shop
--@ label        title in the UI and on the blip
--@ description  line under the title
--@ icon         UI icon: cart, fish, swap, mission, dirty, box
--@ account      account used by sell and buy shorthand offers. "black_money" pays dirty money. Default | "money"
--@ points       { { coords = vector3(...), heading = 0.0, radius = 2.0 } }, one or more places with the same offers. coords also takes vector4, its w is the heading when the point has none
--@ blip         { enable = true, sprite, color, scale, name }, on the first point only
--@ marker       { sprite, size, height, distance, offset, idle = { r, g, b, a }, active = { r, g, b, a } }
--@ object       { model, heading, offset, ground = true, collision = true }, a prop on every point
--@ ped          { model, heading, offset = -1.0, collision, scenario } or animation = { dict, clip, flag } instead of scenario,
--@              a ped on every point
--@ title        text floating over the points: { text = "Shop", distance = 15.0, offset = 0.85, scale = 0.35, font = 4,
--@              outline = true, idle = { 103, 177, 186 }, active = { 62, 199, 88 } }
--@ require      who may open it, core format: { jobs = { police = 0 }, ranks = { vip = 1 }, items = { vip_card = 1 } }
--@ hidden       true keeps the shop out of the price guide
--@ rotation     { pick = 2, reset = "daily", resetAt = "06:00" }, offers with rotate = true take turns, pick at a time
--@
--@ Offer fields
--@ sell = "item", price = 25           sell one item for price in the shop account (count = 5 sells packs of 5)
--@ buy = "item", price = 10            buy one item for price in the shop account
--@ give = { ... }, get = { ... }       anything else: lists of { item = "name", count = 3 } or { account = "money", count = 100 }
--@                                     get can also hold { tickets = 3 }: tickets for the gang of the player, see Config.GangTickets
--@ account     account for this sell or buy, overrides the shop account
--@ id          key for limits in SQL. Set it on every offer with limit or stock, the default changes when the offer changes
--@ label       name in the UI. Default is the first item it gives (sell, or only tickets back) or gets
--@ description small text on the card
--@ max         most times one trade runs the offer. Default | Config.MaxTimes
--@ limit       times per player per reset ("each person their own")
--@ stock       times for everyone together per reset ("shared")
--@ reset       "daily", "weekly" or "never". Default | "daily"
--@ resetAt     "HH:MM" for this offer. Default | Config.Reset.at
--@ mission     true shows it under Missions. Without limit it can be done once per reset
--@ require     who may use it, same format as the shop require
--@ level       lowest level, read through Config.Hooks.GetLevel
--@ hideLocked  true hides the offer from players who cannot use it
--@ rotate      true puts it in the shop rotation

AddShop({
    id = "economy",
    label = "ECONOMY",
    description = "Seafood buyer. Bring a full set of all five for the set price",
    icon = "fish",
    account = "money",
    points = {
        { coords = vector3(-3022.29, 82.58, 11.62), heading = 141.32, radius = 2.0 },
    },
    blip = { enable = true, sprite = 622, color = 0, scale = 1.0, name = "ECONOMY" },
    object = { model = "dx_seacity_reception", ground = true },
    offers = {
        { sell = "work_shellfish", price = 25 },
        { sell = "work_shrimp", price = 25 },
        { sell = "work_seaweed", price = 25 },
        { sell = "work_crab", price = 25 },
        { sell = "work_squid", price = 25 },
        {
            id = "seafood_set",
            label = "Seafood set",
            description = "One of each, 400% set bonus",
            give = {
                { item = "work_shellfish", count = 1 },
                { item = "work_shrimp", count = 1 },
                { item = "work_seaweed", count = 1 },
                { item = "work_crab", count = 1 },
                { item = "work_squid", count = 1 },
            },
            get = {
                { account = "money", count = 625 },
            },
        },
    },
})
