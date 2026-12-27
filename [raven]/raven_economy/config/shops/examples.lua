--@ Examples of every kind of shop point. They start disabled: change the items and places to your own, then set
--@ enabled = true or delete what you do not need. Field list in economy.lua

--@ An ordinary shop: buy for cash, sell some things back
AddShop({
    enabled = false,
    id = "shop_corner",
    label = "Corner Store",
    description = "Food, drinks and basics",
    icon = "cart",
    points = {
        { coords = vector3(25.74, -1347.30, 29.50), heading = 270.0, radius = 2.0 },
        { coords = vector3(-47.52, -1756.85, 29.42), heading = 50.0, radius = 2.0 },
    },
    blip = { enable = true, sprite = 52, color = 2, scale = 0.7, name = "Corner Store" },
    ped = { model = "mp_m_shopkeep_01", scenario = "WORLD_HUMAN_STAND_IMPATIENT" },
    offers = {
        { buy = "food_bread", price = 15 },
        { buy = "food_water", price = 10 },
        { buy = "food_water", price = 45, count = 5, id = "pack_water", label = "Water x5" },
        { sell = "food_bread", price = 5 },
    },
})

--@ An exchange point: several items become one item.
--@ Each player may craft 10 a day, and the whole server 300 a day
AddShop({
    enabled = false,
    id = "swap_workshop",
    label = "Workshop Exchange",
    description = "Turn raw materials into parts",
    icon = "swap",
    points = {
        { coords = vector3(2487.77, 3113.55, 48.22), heading = 90.0, radius = 2.0 },
    },
    blip = { enable = true, sprite = 566, color = 5, scale = 0.8, name = "Workshop Exchange" },
    marker = { sprite = 27, size = 2.0, height = 1.0, distance = 20.0, offset = -0.95 },
    offers = {
        {
            id = "make_parts",
            label = "Steel parts",
            give = {
                { item = "mat_stone", count = 3 },
                { item = "mat_scrap", count = 2 },
                { account = "money", count = 150 },
            },
            get = {
                { item = "mat_parts", count = 1 },
            },
            limit = 10,
            stock = 300,
            resetAt = "06:00",
        },
        --@ Scrap for tickets of the gang. It needs raven_gangsystem with tickets on there
        -- {
        --     id = "gang_scrap",
        --     label = "Scrap for the gang",
        --     give = { { item = "mat_scrap", count = 50 } },
        --     get = { { tickets = 3 } },
        --     limit = 20,
        -- },
    },
})

--@ Daily missions: two of the three deliveries are on offer each day, each once per player per day.
--@ The VIP delivery needs the vip rank or a vip card item and pays more
AddShop({
    enabled = false,
    id = "daily_harbor",
    label = "Harbor Contracts",
    description = "Daily deliveries, new contracts every morning",
    icon = "mission",
    points = {
        { coords = vector3(1240.25, -3322.45, 6.03), heading = 90.0, radius = 2.0 },
    },
    blip = { enable = true, sprite = 478, color = 3, scale = 0.8, name = "Harbor Contracts" },
    ped = { model = "s_m_m_dockwork_01", scenario = "WORLD_HUMAN_CLIPBOARD" },
    rotation = { pick = 2, reset = "daily", resetAt = "06:00" },
    offers = {
        {
            id = "deliver_fish",
            label = "Fresh catch",
            mission = true,
            rotate = true,
            resetAt = "06:00",
            give = { { item = "sea_mackerel", count = 20 }, { item = "sea_bass", count = 10 } },
            get = { { account = "money", count = 9000 }, { item = "food_bread", count = 5 } },
        },
        {
            id = "deliver_seafood",
            label = "Seafood order",
            mission = true,
            rotate = true,
            resetAt = "06:00",
            give = { { item = "sea_crab", count = 8 }, { item = "sea_squid", count = 8 }, { item = "sea_shrimp", count = 8 } },
            get = { { account = "money", count = 1400 } },
        },
        {
            id = "deliver_timber",
            label = "Timber run",
            mission = true,
            rotate = true,
            resetAt = "06:00",
            give = { { item = "mat_wood", count = 5 } },
            get = { { account = "money", count = 17500 } },
        },
        {
            id = "deliver_vip",
            label = "Premium contract",
            description = "VIP only",
            mission = true,
            resetAt = "06:00",
            require = { any = { { ranks = { vip = 1 } }, { items = { card_vip = 1 } } } },
            give = { { item = "sea_salmon", count = 10 } },
            get = { { account = "money", count = 12000 } },
        },
    },
})

--@ A fence: pays dirty money, a shared weekly stock, only unemployed players and mechanics, hidden from the price guide
AddShop({
    enabled = false,
    id = "buyer_fence",
    label = "Fence",
    description = "No questions asked",
    icon = "dirty",
    account = "black_money",
    hidden = true,
    points = {
        { coords = vector3(1272.17, -1712.31, 54.77), heading = 30.0, radius = 1.5 },
    },
    ped = { model = "g_m_y_mexgoon_01", scenario = "WORLD_HUMAN_SMOKING" },
    require = { any = { { jobs = { unemployed = 0 } }, { jobs = { mechanic = 0 } } } },
    offers = {
        { id = "fence_phone", sell = "tool_phone", price = 400, stock = 200, reset = "weekly" },
        { id = "fence_steel", sell = "mat_parts", price = 900, limit = 20, level = 5 },
    },
})
