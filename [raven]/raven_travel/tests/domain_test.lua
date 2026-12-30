--@ The rules on their own, and what the book makes of a config with mistakes

for _, file in ipairs({ "raven_lib/shared/domain/things", "raven_travel/shared/domain/features", "raven_travel/shared/domain/book", "raven_travel/shared/domain/rules", "raven_travel/shared/domain/wire" }) do
    load_module(file .. ".lua")
end

local Rules = TravelRules
local AT <const> = { x = 1.0, y = 2.0, z = 3.0, w = 90.0 }

local function read(place, more)
    local said = {}
    local config = { Zones = { { name = "z", list = { place } } } }
    for key, value in pairs(more or {}) do
        config[key] = value
    end
    local book = TravelBook.new(config, function(what, text) said[#said + 1] = what .. ": " .. text end)
    return book.list[1], said, book
end

local function who(more)
    local out = { job = "police", grade = 2, duty = true, again = 0, items = {}, wallet = {}, levels = {}, list = {} }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    out.gangs = function() return out.list end
    out.level = function(name) return out.levels[name] end
    out.item = function(name) return out.items[name] or 0 end
    out.money = function(name) return out.wallet[name] end
    return out
end

local function place(more)
    local raw = { name = "a", to = AT }
    for key, value in pairs(more or {}) do
        raw[key] = value
    end
    local out, said = read(raw)
    eq(said, {})
    return out
end

test("who may go: jobs with grades, duty, gangs, types, levels and items", function()
    eq(Rules.admits(place(), who()), nil)
    eq(Rules.admits(place({ jobs = { police = 2 } }), who()), nil)
    eq(Rules.admits(place({ jobs = { police = 3 } }), who()), "not_your_job")
    eq(Rules.admits(place({ jobs = { police = { 1, 3 } } }), who()), "not_your_job")
    eq(Rules.admits(place({ jobs = { police = true }, duty = true }), who({ duty = false })), "off_duty")
    local gang = who({ list = { { id = 12, tag = "LSV", type = "gang" } } })
    eq(Rules.admits(place({ gangs = { "LSV" } }), who()), "not_your_gang")
    eq(Rules.admits(place({ gangs = { "LSV" } }), gang), nil)
    eq(Rules.admits(place({ gangs = { 12 } }), gang), nil)
    eq(Rules.admits(place({ gangs = { 13 }, types = { "family" } }), gang), "not_your_gang")
    eq(Rules.admits(place({ gangs = { 13 }, types = { "gang" } }), gang), nil)
    eq(Rules.admits(place({ level = { mining = 5 } }), who({ levels = { mining = 4 } })), "level")
    eq(Rules.admits(place({ level = { mining = 5 } }), who({ levels = { mining = 5 } })), nil)
    eq(Rules.admits(place({ item = "ticket" }), who()), "no_item")
    eq(Rules.admits(place({ item = "ticket" }), who(), true), nil)
    eq(Rules.admits(place({ item = { name = "ticket", count = 2 } }), who({ items = { ticket = 2 } })), nil)
end)

test("a mistake in a rule keeps everybody out instead of letting everybody in", function()
    for _, raw in ipairs({ { jobs = "police" }, { jobs = { "police" } }, { gangs = {} }, { gangs = { -1 } }, { types = { 5 } }, { level = "mining" }, { level = { mining = "5" } }, { level = { mining = "5", fishing = 1 } }, { item = 5 }, { item = { name = "x", count = 0 } } }) do
        raw.name, raw.to = "a", AT
        local one, said = read(raw)
        assert(#said > 0)
        assert(Rules.admits(one, who({ items = { x = 9 }, levels = { mining = 99, fishing = 99 } })) ~= nil, said[1])
    end
end)

test("a destination that can not be right is left out and said", function()
    for _, raw in ipairs({
        "x", { to = AT }, { name = "a b", to = AT }, { name = "a" }, { name = "a", to = "here" }, { name = "a", to = { x = 1, y = 2 } }, { name = "a", to = { x = 0 / 0, y = 2, z = 3 } },
        { name = "a", to = AT, price = -5 }, { name = "a", to = AT, price = 1.5 }, { name = "a", to = AT, account = 5 }, { name = "a", to = AT, open = { from = "25:00" } }, { name = "a", to = AT, dimension = {} },
    }) do
        local one, said = read(raw)
        eq(one, nil)
        assert(#said > 0)
    end
    local one, said = read({ name = "a", to = AT, enable = false })
    eq({ one, said }, { nil, {} })
end)

test("a small mistake takes the usual value and is said", function()
    local one, said = read({ name = "a", to = { AT, "x" }, scene = "moon", wait = "soon", countdown = 900, vehicle = "yes", room = "own", colour = 1 })
    eq({ #said, #one.to, one.scene, one.wait, one.countdown, one.vehicle }, { 7, 1, "city", 0, 5, nil })
end)

test("two of one name, zones without a list, points without a place", function()
    local said = {}
    local book = TravelBook.new({
        Zones = { { name = "z", list = { { name = "a", to = AT }, { name = "a", to = AT } } }, { name = "z", list = {} }, { name = "y" }, { name = "x", enable = false, list = {} } },
        Points = { { name = "p", points = AT, zones = { "z", "q" }, radius = -1 }, { name = "p", points = AT }, { name = "o" }, "x", { name = "n", enable = false } },
    }, function(what, text) said[#said + 1] = what .. ": " .. text end)
    eq({ #book.list, #book.zones, #book.points, #said }, { 1, 1, 1, 8 })
    eq({ book.points[1].radius, book.points[1].key, book.offers(book.points[1], book.list[1]), book.offers(nil, book.list[1]) }, { 1.8, "E", true, true })
end)

test("switches change what a destination asks for", function()
    local raw = { name = "a", to = AT, price = 100, wait = 60, open = { from = "10:00", to = "11:00" }, vehicle = "with", countdown = 9 }
    local one = read(raw, { Features = { prices = false, waits = false, hours = false, vehicles = false, countdown = false } })
    eq({ one.price, one.wait, one.open, one.vehicle, one.countdown }, { 0, 0, nil, nil, 0 })
    one = read(raw)
    eq({ one.price, one.wait, one.vehicle, one.countdown }, { 100, 60, "with", 9 })
    one = read({ name = "a", to = AT }, { Features = { countdown = { seconds = 3 } } })
    eq(one.countdown, 3)
    local _, said, book = read(raw, { Features = "all" })
    eq({ #said, book.features.points, book.features.anywhere }, { 1, false, false })
    _, said, book = read(raw, { Features = { dead = "yes", countdown = { seconds = -1, speed = 2 }, flying = true } })
    eq({ #said, book.features.dead, book.features.countdown.seconds }, { 4, {}, 5 })
end)

test("the reasons come in one order, with the seconds of the ones that end", function()
    local one = place({ price = 100, open = { from = "10:00", to = "11:00" } })
    local noon = os.time({ year = 2026, month = 12, day = 28, hour = 9, min = 59, sec = 0 })
    eq({ Rules.refuses(one, who(), { "money" }, noon) }, { "closed", 60 })
    eq({ Rules.refuses(one, who({ again = 5 }), { "money" }, noon + 120) }, { "wait", 5 })
    eq({ Rules.refuses(one, who(), { "money" }, noon + 120) }, { "no_money" })
    eq({ Rules.refuses(one, who({ wallet = { money = 100 }, car = true }), { "money" }, noon + 120) }, { "get_out" })
    eq({ Rules.refuses(one, who({ wallet = { money = 100 } }), { "money" }, noon + 120) }, {})
end)

test("the account that pays is the first with enough, or the only one named", function()
    local wallet = { money = 50, bank = 500, chips = 9000 }
    local function money(name) return wallet[name] end
    eq(Rules.payer({ price = 100 }, { "money", "bank" }, money), "bank")
    eq(Rules.payer({ price = 100, account = "chips" }, { "money", "bank" }, money), "chips")
    eq(Rules.payer({ price = 100, account = "gold" }, { "money", "bank" }, money), nil)
    eq(Rules.payer({ price = 0 }, {}, money), false)
end)

test("whoever began close by has to come much nearer to have arrived", function()
    local to = { x = 0.0, y = 0.0, z = 0.0 }
    local function at(x) return { x = x, y = 0.0, z = 0.0 } end
    eq(Rules.arrived(at(5000.0), at(59.0), to, 60.0), true)
    eq(Rules.arrived(at(5000.0), at(61.0), to, 60.0), false)
    eq(Rules.arrived(at(40.0), at(40.0), to, 60.0), false)
    eq(Rules.arrived(at(40.0), at(19.0), to, 60.0), true)
    eq(Rules.arrived(at(1.0), at(1.0), to, 60.0), true)
end)

test("one number carries the reason and the seconds", function()
    for _, why in ipairs(Rules.WHY) do
        eq({ Rules.unpack(Rules.pack({}, why, 86399)) }, { why, 86399, false })
    end
    eq({ Rules.unpack(Rules.pack({}, nil)) }, { nil, 0, false })
    eq({ Rules.unpack(Rules.pack({ hidden = true }, "level")) }, { nil, 0, true })
    eq({ Rules.unpack(Rules.pack({ hidden = true }, "closed", 5)) }, { "closed", 5, false })
end)
