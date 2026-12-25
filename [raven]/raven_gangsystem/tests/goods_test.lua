load_module("raven_gangsystem/shared/domain/goods.lua")
load_module("raven_gangsystem/shared/domain/welfare.lua")
load_module("raven_gangsystem/shared/domain/ranking.lua")
load_module("raven_gangsystem/shared/domain/fields.lua")
load_module("raven_gangsystem/shared/domain/kinds.lua")
load_module("raven_gangsystem/shared/domain/deeds.lua")

local Goods, Welfare, Kinds, Deeds = GangGoods, GangWelfare, GangKinds, GangDeeds

local function told()
    local said = {}
    return said, function(text, ...)
        said[#said + 1] = text:format(...)
    end
end

local function build(change)
    Config = nil
    for _, name in ipairs({ "config.general", "config.shop", "config.welfare", "config.types", "types/gang", "types/family" }) do
        load_module("raven_gangsystem/config/" .. name .. ".lua")
    end
    if change then change(Config) end
    return Kinds.build(Config)
end

test("a shop reads what it sells", function()
    local said, say = told()
    local list = Goods.shop({
        { item = "bread", count = 5, price = 2, label = "Lunch" },
        { account = "money", count = 1000, price = 3, level = 1 },
        { weapon = "weapon_bat", price = 4 },
        { vehicle = "Sultan", price = 5, to = "both" },
        { vehicle = "dinghy", price = 5, type = "boat", garage = "harbour" },
    }, say, "shop", "main")
    eq(said, {})
    eq({ list[5].type, list[5].garage }, { "boat", "harbour" })
    eq(list[1], { kind = 1, name = "bread", count = 5, label = "Lunch", price = 2, level = 0 })
    eq(list[2], { kind = 2, name = "money", count = 1000, price = 3, level = 1 })
    eq(list[3], { kind = 3, name = "WEAPON_BAT", count = 1, ammo = 0, price = 4, level = 0 })
    eq(list[4], { kind = 4, name = "sultan", count = 1, price = 5, level = 0, type = "car", to = "both", garage = "main" })
end)

test("a vehicle without a garage it can stand in is told and not sold", function()
    local said, say = told()
    eq(Goods.shop({ { vehicle = "sultan", price = 5 }, { vehicle = "sultan", price = 5, garage = "" } }, say, "shop"), {})
    eq(Goods.shop({ { vehicle = "dinghy", price = 5, type = "boat" }, { vehicle = "sultan", price = 5, garage = 4 } }, say, "shop", "main"), {})
    eq(#said, 4)
end)

test("a type of vehicle raven_garage does not come with is sold, but told", function()
    local said, say = told()
    local list = Goods.shop({
        { vehicle = "dodo", price = 5, type = "plane", garage = "main" }, { vehicle = "dodo", price = 5, type = "aircraft", garage = "field" },
        { vehicle = "maverick", price = 5, type = "heli", garage = "roof" },
    }, say, "shop", "main")
    eq({ #list, #said, said[1]:find("\"plane\"", 1, true) ~= nil }, { 3, 1, true })
end)

test("a shop without tickets says why it is off", function()
    local kinds, problems = build(function(config) config.Features.shop = true end)
    eq({ kinds.features.shop, #problems }, { false, 1 })
end)

test("a wrong entry of the shop is told and not sold", function()
    for _, given in ipairs({
        5, {}, { price = 1 }, { item = 3, price = 1 }, { item = "", price = 1 }, { item = "bread" }, { item = "bread", price = 0 }, { item = "bread", price = -4 }, { item = "bread", price = 1.5 },
        { item = "bread", price = 0 / 0 }, { item = "bread", price = 1, count = 0 }, { item = "bread", price = 1, count = "9" }, { item = "bread", price = 1, level = "all" },
        { item = "bread", weapon = "WEAPON_BAT", price = 1 }, { weapon = "WEAPON_BAT", count = 2, price = 1 }, { vehicle = "sultan", count = 2, price = 1 },
    }) do
        local said, say = told()
        eq({ #Goods.shop({ given }, say, "shop"), #said }, { 0, 1 })
    end
    local said, say = told()
    eq({ Goods.shop("bread", say, "shop"), said }, { {}, { "shop has to be a list" } })
end)

test("a vehicle with a wrong place goes to the gang, a weapon with wrong ammo has none", function()
    local said, say = told()
    local list = Goods.shop({ { vehicle = "sultan", price = 5, to = "me" }, { weapon = "WEAPON_PISTOL", price = 5, ammo = -1 } }, say, "shop", "main")
    eq({ list[1].to, list[2].ammo, #said }, { "gang", 0, 2 })
end)

test("no vehicle goes into the welfare store", function()
    local said, say = told()
    eq({ #Goods.store({ { vehicle = "sultan" } }, say, "level"), #said }, { 0, 1 })
end)

test("a trade needs an item and tickets", function()
    local said, say = told()
    eq(Goods.trades({ { item = "gold", tickets = 2 }, { item = "scrap", count = 50, tickets = 3 } }, say, "trade"), { { kind = 1, name = "gold", count = 1, tickets = 2 }, { kind = 1, name = "scrap", count = 50, tickets = 3 } })
    eq(said, {})
    eq(Goods.trades({ { item = "gold" }, { tickets = 1 }, { item = "gold", tickets = 0 }, { item = "gold", count = 0, tickets = 1 }, "gold" }, say, "trade"), {})
    eq(#said, 5)
end)

test("the history keeps what it was and how many", function()
    eq(Goods.unpack(Goods.pack(1, "bread", 5)), { kind = 1, name = "bread", count = 5 })
    eq(Goods.unpack(Goods.pack(4, "sultan", "ABC 123")), { kind = 4, name = "sultan", count = 1, plate = "ABC 123" })
    eq({ Goods.unpack("bread"), Goods.unpack(nil), Goods.unpack("9:bread:1") }, {})
end)

test("only a whole number of times from 1 to the most goes in one go", function()
    eq({ Goods.times(1), Goods.times(100), Goods.times(0), Goods.times(101), Goods.times(1.5), Goods.times("2"), Goods.times(-1), Goods.times(nil) }, { true, true, false, false, false, false, false, false })
end)

test("levels go up, a wrong one takes the ones after it along", function()
    local said, say = told()
    local plan = Welfare.read({ round = "week", levels = { { signs = 10, goods = { { item = "bread" } } }, { signs = 8, goods = {} }, { signs = 30, goods = {} } } }, nil, say, "welfare")
    eq({ #plan.levels, plan.levels[1].signs, plan.days, #said }, { 1, 10, 0, 1 })
end)

test("wrong rounds and days never give more often or sooner", function()
    local said, say = told()
    local plan = Welfare.read({ round = "day", days = "3", levels = { { signs = 1, goods = {} } } }, nil, say, "welfare")
    eq({ plan.round, plan.days > 1000, #said }, { "once", true, 2 })
    eq(Welfare.read("all", nil, say, "welfare"), nil)
    eq(Welfare.read({ round = "week", levels = "all" }, nil, say, "welfare"), nil)
end)

test("a type takes from the welfare of all what it leaves out", function()
    local kinds, problems = build(function(c)
        c.Types[2].def.welfare = { round = "month", days = 3 }
        c.Types[2].def.shop = { { item = "bread", price = 1 } }
    end)
    local gang, family = kinds.of.gang, kinds.of.family
    eq(problems, {})
    eq({ gang.welfare.round, family.welfare.round, family.welfare.days, #family.welfare.levels == #gang.welfare.levels }, { "week", "month", 3, true })
    eq({ #family.shop, #gang.shop > 1 }, { 1, true })
end)

test("a mistake in the shop of all types is told once", function()
    local _, problems = build(function(c)
        c.Shop.goods = { { item = "bread" } }
        c.Welfare.round = "day"
    end)
    eq(#problems, 2)
end)

test("an old config without the new files has no shop and no welfare", function()
    local kinds, problems = build(function(c)
        c.Shop, c.Welfare, c.Tickets = nil, nil, nil
        c.Features.shop, c.Features.tickets, c.Features.welfare = nil, nil, nil
        for i = #c.Rights, 1, -1 do
            if c.Rights[i].group == "goods" then table.remove(c.Rights, i) end
        end
        for i = 2, 3 do
            c.Defaults.ranks[i].rights, c.Types[2].def.ranks[i].rights = {}, {}
        end
        for _, tier in ipairs(c.Defaults.tiers) do tier.shop, tier.welfare = nil, nil end
    end)
    eq({ problems, kinds.of.gang.shop, kinds.of.gang.welfare, kinds.of.gang.tiers[1].shop, kinds.of.gang.tiers[1].welfare }, { {}, {}, nil, 0, 0 })
end)

test("a tier with a wrong level reaches nothing", function()
    local kinds, problems = build(function(c)
        c.Defaults.tiers[1].shop, c.Defaults.tiers[1].welfare = "all", -1
    end)
    eq({ kinds.of.gang.tiers[1].shop, kinds.of.gang.tiers[1].welfare, #problems }, { 0, 0, 2 })
end)

test("the shop goes off with the tickets", function()
    local kinds = build(function(c) c.Features.shop, c.Features.tickets = true, false end)
    eq(kinds.features.shop, false)
end)

test("a week starts on monday, a month on the first", function()
    local thursday = os.time({ year = 2026, month = 12, day = 31, hour = 15 })
    local round, till = Welfare.round("week", thursday)
    eq({ round, os.date("%Y-%m-%d %H", till) }, { 20261228, "2027-01-04 00" })
    eq((Welfare.round("week", till - 1)), round)
    eq((Welfare.round("week", till)), 20270104)
    round, till = Welfare.round("month", thursday)
    eq({ round, os.date("%Y-%m-%d %H", till) }, { 202612, "2027-01-01 00" })
    eq({ Welfare.round("once", thursday) }, { 1, 0 })
end)

test("a vehicle that is picked goes to the garage of its type", function()
    eq({ Goods.typeOf(6), Goods.typeOf(14), Goods.typeOf(15), Goods.typeOf(16) }, { "car", "boat", "heli", "aircraft" })
    eq({ Goods.typeOf(21) or false, Goods.typeOf(nil) or false }, { false, false })
    eq({ Goods.garageFor("main", "car"), Goods.garageFor("main", "boat") or false, Goods.garageFor(nil, "car") or false }, { "main", false, false })
    local said, say = told()
    local by = { car = "main", boat = "harbour" }
    local list = Goods.prizes({ { vehicle = "sultan" }, { vehicle = "dinghy", type = "boat" }, { vehicle = "buzzard2", type = "heli" }, { vehicle = "blista", garage = "south" } }, say, "prizes", by)
    local out = {}
    for i, good in ipairs(list) do out[i] = { good.name, good.garage } end
    eq(out, { { "sultan", "main" }, { "dinghy", "harbour" }, { "blista", "south" } })
    eq(#said, 1)
end)

test("nobody signs twice in a round, also not in a gang of another type", function()
    local now = 1000
    eq(Welfare.signed(nil, nil, 5, now), false)
    eq(Welfare.signed({ { type = "gang", round = 5, till = 2000 } }, nil, 5, now), true)
    eq(Welfare.signed({ { type = "gang", round = 5, till = 2000 } }, nil, 77, now), true)
    eq(Welfare.signed({ { type = "gang", round = 5, till = 900 } }, nil, 6, now), false)
    eq(Welfare.signed({ { type = "gang", round = 5, till = 2000 } }, "family", 5, now), false)
    eq(Welfare.signed({ { type = "gang", round = 1, till = 0 } }, nil, 1, now), true)
end)

test("levels open in order up to the one of the tier, each only once", function()
    local plan = { levels = { { signs = 2 }, { signs = 4 }, { signs = 6 } } }
    eq(Welfare.opens(plan, 1, 0, 3), {})
    eq(Welfare.opens(plan, 2, 0, 3), { 1 })
    eq(Welfare.opens(plan, 6, 1, 2), { 2 })
    eq(Welfare.opens(plan, 6, 0, 9), { 1, 2, 3 })
    eq(Welfare.opens(plan, 6, 3, 3), {})
end)

test("the history of the shop is there only with its switches", function()
    local function names(features)
        local out = {}
        for i, id in ipairs(Deeds.of("goods", features)) do out[i] = Deeds.name(id) end
        return out
    end
    eq(names({}), {})
    eq(names({ tickets = true }), { "ticket_trade", "ticket_in", "ticket_out", "ticket_back" })
    eq(names({ tickets = true, shop = true, welfare = true }), { "ticket_trade", "ticket_in", "ticket_out", "bought", "welfare_open", "welfare_take", "ticket_back" })
end)
