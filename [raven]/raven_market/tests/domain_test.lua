for _, file in ipairs({ "row", "things" }) do
    load_module(("raven_lib/shared/domain/%s.lua"):format(file))
end
for _, file in ipairs({ "features", "price", "goods", "cart", "places", "wire", "book", "order" }) do
    load_module(("raven_market/shared/domain/%s.lua"):format(file))
end

local Features, Price, Goods, Places, Order = MarketFeatures, MarketPrice, MarketGoods, MarketPlaces, MarketOrder

local function listener()
    local said = {}
    return function(text, ...)
        said[#said + 1] = select("#", ...) > 0 and text:format(...) or text
    end, said
end

local BASE <const> = { pay = { cash = true, bank = true }, tax = 5, amount = true }

test("features: nothing said means everything, false means off", function()
    local say, said = listener()
    local out = Features.read(nil, say)
    eq(out.shop, { search = true, cart = true, amount = true, cash = true, bank = true })
    eq(Features.read({ rewards = false }, say).rewards, false)
    eq(Features.read({ shop = { bank = false } }, say).shop.bank, false)
    eq(said, {})
end)

test("features: a mistake is told and turns off", function()
    local say, said = listener()
    local out = Features.read({ shop = { bank = "yes" }, welfare = 3, nope = true }, say)
    eq({ out.shop.bank, out.welfare }, { false, false })
    eq(#said, 3)
    say, said = listener()
    eq(Features.read("all", say), { shop = false, gangshop = false, welfare = false, rewards = false })
    eq(Features.read({ shop = { cash = false, bank = false } }, say).shop, false)
    eq(#said, 2)
end)

test("price: tax is rounded up and never on cash", function()
    eq({ Price.total(100, Price.BANK, 5) }, { 105, 5 })
    eq({ Price.total(101, Price.BANK, 5) }, { 107, 6 })
    eq({ Price.total(101, Price.CASH, 5) }, { 101, 0 })
    eq({ Price.total(3, Price.BANK, 0) }, { 3, 0 })
    eq({ Price.total(1000, Price.BANK, 7.1) }, { 1071, 71 })
    eq(math.type((Price.total(231, Price.BANK, 2.5))), "integer")
end)

test("cart: only goods of the shop, each once, and not without end", function()
    local goods = {}
    for i = 1, MarketCart.MOST + 1 do
        goods[i] = { item = "thing" .. i, price = 1 }
    end
    local shop = Goods.shop("a", { goods = goods }, BASE, listener())
    local lines = MarketCart.read(MarketCart.pack({ { n = 2, times = 3 }, { n = 1, times = 1 } }), shop)
    eq({ lines[1].good.name, lines[1].times, lines[2].good.name, #lines }, { "thing2", 3, "thing1", 2 })
    local long = {}
    for i = 1, MarketCart.MOST + 1 do
        long[i] = { n = i, times = 1 }
    end
    for _, raw in ipairs({ "x", {}, { 1 }, { 1, 2, 3 }, { 1, 1, 1, 1 }, { 99, 1 }, { 1.5, 1 }, { "1", 1 }, { {}, 1 }, MarketCart.pack(long) }) do
        eq(MarketCart.read(raw, shop), nil)
    end
    eq(MarketCart.read(nil, shop), nil)
    long[#long] = nil
    eq(#MarketCart.read(MarketCart.pack(long), shop), MarketCart.MOST)
end)

test("price: what is missing counts whole money", function()
    eq(Price.missing(99.9, 100), 1)
    eq(Price.missing(100.2, 100), 0)
    eq(Price.missing(0, 5), 5)
end)

test("goods: a good entry", function()
    local say, said = listener()
    local shop = Goods.shop("a", { label = "A", categories = { { name = "food" } }, goods = { { item = "bread", price = 5, category = "food" }, { weapon = "weapon_bat", price = 9 } } }, BASE, say)
    eq(said, {})
    eq({ shop.byN[1].count, shop.byN[1].max, shop.byN[1].category }, { 1, 100, "food" })
    eq({ shop.byN[2].name, shop.byN[2].max, shop.byN[2].ammo }, { "WEAPON_BAT", 1, 0 })
end)

test("goods: a mistake leaves the entry out, and the others keep their number", function()
    local say, said = listener()
    local bad = {
        { item = "a", price = 0 }, { item = "a", price = -5 }, { item = "a", price = 1.5 }, { item = "a", price = "5" }, { item = "a" }, { item = "a", price = 5, count = 0 },
        { item = "a", weapon = "b", price = 5 }, { account = "money", price = 5 }, { vehicle = "sultan", price = 5 }, { weapon = "b", count = 2, price = 5 }, { price = 5 }, "bread",
        { item = "good", price = 5 },
    }
    local shop = Goods.shop("a", { goods = bad }, BASE, say)
    eq(#shop.goods, 1)
    eq(shop.byN[13].name, "good")
    --@ account and vehicle are told twice, as fields a shop for money does not know
    eq(#said, 14)
end)

test("goods: wrong jobs let nobody in", function()
    local say, said = listener()
    eq(Goods.jobs("police", say), {})
    eq(Goods.jobs({ "police" }, say), {})
    eq(Goods.jobs({ police = "boss" }, say), {})
    eq(Goods.jobs({ police = 0, mechanic = { 1, 2 }, ambulance = true }, say), { police = 0, mechanic = { 1, 2 }, ambulance = true })
    eq(#said, 3)
end)

test("goods: a wrong tax turns the bank off, never the tax", function()
    for _, tax in ipairs({ -1, 101, "5", 0 / 0 }) do
        local say, said = listener()
        local shop = Goods.shop("a", { tax = tax, goods = {} }, BASE, say)
        eq({ shop.pay.bank, shop.pay.cash, #said }, { false, true, 1 })
    end
end)

test("goods: a shop never takes a way to pay that is off", function()
    local say = listener()
    local shop = Goods.shop("a", { pay = { "cash", "bank" }, goods = {} }, { pay = { cash = true, bank = false }, tax = 5, amount = true }, say)
    eq(shop.pay, { cash = true, bank = false })
end)

test("goods: the gang shop", function()
    local say, said = listener()
    local on = { amount = true, items = true, money = true, weapons = true, vehicles = true }
    local shop = Goods.gangShop("g", { goods = {
        { account = "money", count = 500, price = 2, level = 1 },
        { vehicle = "Sultan", price = 5 },
        { vehicle = "dinghy", type = "boat", price = 5 },
        { vehicle = "dinghy", type = "boat", garage = "harbour", price = 5, to = "both" },
        { item = "x", price = 5, level = "high" },
        { vehicle = "sultan", price = 5, to = "me" },
    } }, on, "main", say)
    eq({ shop.byN[1].level, shop.byN[1].kind }, { 1, Goods.MONEY })
    eq({ shop.byN[2].name, shop.byN[2].garage, shop.byN[2].to, shop.byN[2].level }, { "sultan", "main", "gang", 0 })
    eq(shop.byN[3], nil)
    eq(shop.byN[4].garage, "harbour")
    eq(shop.byN[5], nil)
    eq(shop.byN[6].to, "gang")
    eq(#said, 3)
    on.vehicles = false
    eq(#Goods.gangShop("g", { goods = { { vehicle = "sultan", price = 5 } } }, on, "main", say).goods, 0)
end)

test("goods: who gets a vehicle is never guessed", function()
    local here = { gang = true, buyer = true }
    eq(Goods.to({ to = "both" }, here, nil), nil)
    eq(Goods.to({ to = "both" }, here, Goods.BUYER), Goods.BUYER)
    eq(Goods.to({ to = "gang" }, here, nil), Goods.GANG)
    eq(Goods.to({ to = "gang" }, here, Goods.BUYER), nil)
    eq(Goods.to({ to = "buyer" }, here, nil), Goods.BUYER)
    eq(Goods.to({ to = "both" }, here, 3), nil)
end)

local function bookOf(change)
    local config = {
        Pay = { cash = "money", bank = "bank", tax = 5 }, Garage = { garage = "main" }, Interact = { key = "e" },
        Shops = { a = { label = "Shop A", goods = { { item = "bread", price = 5 } } } }, GangShops = { g = { goods = { { item = "bread", price = 5 } } } },
        Places = { { name = "one", popup = "shop", goods = "a", points = { x = 1, y = 2, z = 3 } } },
    }
    if change then
        change(config)
    end
    local said = {}
    return MarketBook.new(config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end), said
end

test("places: defaults come from the shop and the config", function()
    local book, said = bookOf()
    local place = book.places[1]
    eq(said, {})
    eq({ place.label, place.key, place.radius, place.tax, place.pay, #place.points }, { "Shop A", "E", 1.5, 5, { cash = true, bank = true }, 1 })
    eq(book.gangs(), true)
end)

test("places: a mistake leaves one place out, and the others keep their number", function()
    local book, said = bookOf(function(config)
        local one = config.Places[1]
        config.Places = {
            { popup = "store", points = one.points }, { popup = "shop", goods = "b", points = one.points }, { popup = "shop", goods = "a" }, { popup = "shop", goods = "a", points = one.points, pay = {} },
            one, one, { enable = false },
        }
    end)
    eq(#book.list, 1)
    eq(book.places[5].name, "one")
    eq(#said, 5)
end)

test("places: a feature that is off takes its places away without a word", function()
    local book, said = bookOf(function(config)
        config.Features = { shop = false, gangshop = false, welfare = false, rewards = false }
    end)
    eq({ #book.list, #said, book.gangs() }, { 0, 0, false })
end)

test("places: wrong gangs or types let nobody in", function()
    local book, said = bookOf(function(config)
        config.Places[1].gangs = { true, 1.5 }
    end)
    eq(#said, 3)
    eq(Places.refuses(book.places[1], { gangs = { { id = 1, type = "gang", tag = "A" } } }), "not_your_gang")
end)

test("places: a mistake in duty never lets more people in, and it is said", function()
    for _, value in ipairs({ "police", 1, {} }) do
        local book, said = bookOf(function(config)
            config.Places[1].duty = value
        end)
        eq({ book.places[1].duty, #said }, { true, 1 })
    end
    local book, said = bookOf(function(config)
        config.Places[1].duty = false
    end)
    eq({ Places.refuses(book.places[1], {}), #said }, { nil, 0 })
end)

test("places: points that are no coordinates are left out and said", function()
    local good = { x = 1.0, y = 2.0, z = 3.0 }
    for _, case in ipairs({
        { { 25.7, -1346.5, 29.5 }, 0 }, { { good, 5, { x = 1.0, y = 2.0 }, "here" }, 1 }, { { x = 1.0 }, 0 }, { 7, 0 }, { { good, good }, 2, 0 },
    }) do
        local book, said = bookOf(function(config)
            config.Places[1].points = case[1]
        end)
        eq(book.places[1] and #book.places[1].points or 0, case[2])
        eq(#said > 0, case[3] ~= 0)
    end
end)

test("wrong values in Config.Pay and Config.Settle are said", function()
    local _, said = bookOf(function(config)
        config.Pay = { cash = 5, bank = {}, tax = 5 }
    end)
    eq(#said, 2)
    said = {}
    local function say(text, ...)
        said[#said + 1] = text:format(...)
    end
    eq(Order.settle({ every = 60, giveUp = 900, days = 30 }, say), { every = 60, giveUp = 900, days = 30 })
    eq(Order.settle(nil, say), { every = 60, giveUp = 900, days = 30 })
    eq(said, {})
    eq(Order.settle({ every = "60 seconds", giveUp = 30, days = 7 }, say), { every = 60, giveUp = 900, days = 7 })
    eq(said, { "every has to be a whole number from 10 to 3600, 60 is used", "giveUp has to be a whole number from 60 to 86400, 900 is used" })
end)

test("places: who may use one", function()
    local place = { gangs = { [12] = true, LSV = true }, types = { family = true } }
    local function may(gang)
        return Places.refuses(place, { gangs = { gang } }) == nil
    end
    eq({ may({ id = 12, type = "gang" }), may({ id = 1, tag = "LSV", type = "gang" }), may({ id = 1, type = "family" }), may({ id = 1, tag = "X", type = "gang" }) }, { true, true, true, false })
    eq(Places.refuses(place, {}), "not_your_gang")
    eq(Places.refuses({ jobs = { police = 2 } }, { job = "police", grade = 1 }), "not_your_job")
    eq(Places.refuses({ shop = { jobs = { police = 2 } } }, { job = "taxi", grade = 5 }), "not_your_job")
    eq(Places.refuses({ jobs = { police = 2 }, duty = true }, { job = "police", grade = 2 }), "off_duty")
    eq(Places.refuses({ jobs = { police = 2 }, duty = true }, { job = "police", grade = 2, duty = true }), nil)
end)

test("order: what happens to one nobody works on", function()
    eq(Order.next(true, false, 0, 900), "close")
    eq(Order.next(nil, true, 5000, 900), "wait")
    eq(Order.next(false, true, 29, 900), "wait")
    eq(Order.next(false, true, 60, 900), "back")
    eq(Order.next(false, false, 899, 900), "wait")
    eq(Order.next(false, false, 900, 900), "back")
end)
