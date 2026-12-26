load_module("raven_lib/shared/domain/row.lua")
for _, name in ipairs({ "features", "rights", "wire", "settings", "book", "rules", "pile", "charges", "term", "ring" }) do
    load_module(("raven_police/shared/domain/%s.lua"):format(name))
end
vector3 = function(x, y, z)
    return { x = x, y = y, z = z }
end
vector4 = function(x, y, z, w)
    return { x = x, y = y, z = z, w = w }
end

local function heard()
    local list = {}
    return list, function(text, ...)
        list[#list + 1] = text:format(...)
    end
end

local function defaults()
    Config = nil
    for _, name in ipairs({ "general", "locale", "events", "features", "jobs", "cuffs", "actions", "board", "charges", "jail", "records", "curfew" }) do
        load_module(("raven_police/config/config.%s.lua"):format(name))
    end
    return Config
end

test("the config it comes with has no mistake", function()
    local list = {}
    PoliceBook.new(defaults(), function(what, text)
        list[#list + 1] = what .. " " .. text
    end)
    eq(list, {})
end)

test("ring: the gap to the edge, above and below too, and how long nobody has to look", function()
    local ring = { x = 100.0, y = 0.0, z = 30.0, radius = 50 }
    local function gap(x, z)
        return PoliceRing.gap(ring, { x = x, y = 0.0, z = z }, 80)
    end
    eq({ gap(100.0, 30.0), gap(150.0, 30.0), gap(170.0, 30.0), gap(100.0, 130.0) }, { -50.0, 0.0, 20.0, 20.0 })
    eq({ PoliceRing.rest(20, 100, 500, 5000), PoliceRing.rest(200, 100, 500, 5000), PoliceRing.rest(9000, 100, 500, 5000) }, { 500, 2000, 5000 })
end)

test("curfew: the settings that come with it are good, and mistakes are said", function()
    local config, list, say = defaults(), heard()
    local rule = PoliceSettings.read(config, say).curfew
    eq({ #list, rule.sizes, rule.usual, rule.most, rule.exempt.police }, { 0, { 20, 40, 60, 80, 100, 150 }, 3, 15, true })
    config.Curfew.sizes = { 2, "wide", 30 }
    config.Curfew.usual, config.Curfew.most = 7, 900
    config.Chase.seconds = "soon"
    local settings = PoliceSettings.read(config, say)
    eq({ settings.curfew.sizes, settings.curfew.usual, settings.curfew.most, settings.chase.seconds, #list >= 4 }, { { 30 }, 1, 15, 10, true })
end)

test("places: a center that knows no w is read, and one that is wrong is said", function()
    local config, list, say = defaults(), heard()
    config.Prisons.prison.center = setmetatable({ x = 1680.0, y = 2600.0, z = 45.0 }, { __index = function(_, key)
        error("no field " .. key)
    end })
    local settings = PoliceSettings.read(config, say)
    eq({ settings.places[1].center.y, #list }, { 2600.0, 0 })
    config.Prisons.prison.center = "there"
    settings = PoliceSettings.read(config, say)
    eq({ settings.places[1].center.y, #list >= 1 }, { 2565.6, true })
end)

test("features: missing ones are on, false and true and a table work, mistakes are said", function()
    local list, say = heard()
    local on = PoliceFeatures.read({ card = { logo = false }, escort = false, seach = true, cuff = "yes", board = { cards = "no", foo = true } }, say)
    eq(on.card, { job = true, group = true, logo = false, photo = true })
    eq(on.escort, false)
    eq(on.cuff, false)
    eq(on.menu, {})
    eq(on.board.cards, false)
    eq(on.board.merge, true)
    eq(#list, 4)
    eq(PoliceFeatures.read("off", say).menu, false)
end)

test("features: a card without any of its extras is still a card", function()
    local on = PoliceFeatures.read({ card = { job = false, group = false, logo = false, photo = false } }, error)
    eq(on.card, { job = false, group = false, logo = false, photo = false })
end)

test("rights: a higher grade has everything of the lower ones", function()
    local jobs = PoliceRights.read({ police = { [0] = { "card" }, [3] = { "cuff" }, [5] = { "history" } }, council = { [2] = { "card" } } }, error)
    eq(PoliceRights.of(jobs, "police", 0), { card = true })
    eq(PoliceRights.of(jobs, "police", 4), { card = true, cuff = true })
    eq(PoliceRights.has(jobs, "police", 9, "history"), true)
    eq(PoliceRights.of(jobs, "council", 1), nil)
    eq(PoliceRights.of(jobs, "taxi", 9), nil)
    eq(PoliceRights.of(jobs, nil, 9), nil)
end)

test("rights: what is wrong in the table is said and gives nobody a right", function()
    local list, say = heard()
    local jobs = PoliceRights.read({ police = { [0] = { "cards", "cuff" }, x = { "card" } }, council = "all", [1] = {} }, say)
    eq(PoliceRights.of(jobs, "police", 0), { cuff = true })
    eq(jobs.council, nil)
    eq(#list, 4)
    eq(PoliceRights.read(nil, say), {})
end)

test("book: off duty has no rights, unless the config does not ask for duty", function()
    local config = defaults()
    local book = PoliceBook.new(config)
    eq(PoliceBook.rights(book, { name = "police", grade = 0, onDuty = false }), nil)
    eq(PoliceBook.rights(book, { name = "police", grade = 0, onDuty = true }).cuff, true)
    eq(PoliceBook.rights(book, nil), nil)
    config.Duty = false
    eq(PoliceBook.rights(PoliceBook.new(config), { name = "police", grade = 0, onDuty = false }).cuff, true)
end)

test("book: a line never has half a letter, a line break or too much in it", function()
    eq(PoliceBook.line("  a\nb   c  ", 20), "a b c")
    eq(PoliceBook.line("กขคงจ", 3), "กขค")
    eq(PoliceBook.line("ab\255\254c", 10), "abc")
    eq(PoliceBook.line(nil, 10), "")
end)

test("settings: numbers out of range and words that do not exist fall back and are said", function()
    local config, list = defaults(), {}
    config.Cuffs.distance, config.Cuffs.needs = 400, { hand = true, hands = false }
    config.Card.place = "top"
    config.Board.results = { caught = true, gone = true }
    config.Kinds[2].id = "call"
    config.Kinds[5] = { label = "No id" }
    local settings = PoliceSettings.read(config, function(text, ...)
        list[#list + 1] = text:format(...)
    end)
    eq(settings.cuffs.distance, 1.5)
    eq(settings.cuffs.needs, { hands = false, fallen = true, stunned = true })
    eq(settings.card.place, "right")
    eq(settings.board.results, { true })
    eq(settings.kindOf.call.index, 1)
    eq(#settings.kinds, 5)
    eq(#list, 6)
end)

test("settings: a board without any result can still be closed", function()
    local config = defaults()
    config.Board.results = {}
    eq(PoliceSettings.read(config, function() end).board.results, { [PoliceWire.END.nobody] = true })
end)

local WELL <const> = { bucket = 0 }

test("rules: two people have to be close, alive, on foot and in the same dimension", function()
    local function why(me, other, gap)
        return PoliceRules.meet(setmetatable(me, { __index = WELL }), setmetatable(other, { __index = WELL }), gap, 1.5)
    end
    eq(why({}, {}, 1), nil)
    eq(why({}, {}, 2.4), nil)
    eq(why({}, {}, 2.6), "too_far")
    eq(why({}, {}, 0 / 0), "too_far")
    eq(why({ dead = true }, {}, 1), "you_dead")
    eq(why({ cuffed = true }, {}, 1), "you_in_cuffs")
    eq(why({ vehicle = 5 }, {}, 1), "in_vehicle")
    eq(why({}, { vehicle = 5 }, 1), "target_vehicle")
    eq(why({}, { dead = true }, 1), "target_dead")
    eq(why({}, { bucket = 3 }, 1), "too_far")
end)

test("rules: one of the conditions that are on is enough, without any everybody can be handcuffed", function()
    local needs = { hands = true, fallen = false, stunned = true }
    eq(PoliceRules.helpless(needs, {}), false)
    eq(PoliceRules.helpless(needs, { fallen = true }), false)
    eq(PoliceRules.helpless(needs, { hands = true }), true)
    eq(PoliceRules.helpless(needs, { stunned = true }), true)
    eq(PoliceRules.helpless({ hands = false, fallen = false, stunned = false }, {}), true)
end)

test("rules: handcuffs last until their time is over or somebody stayed away too long", function()
    eq(PoliceRules.still({ till = 0, away = 0 }, 1000, 10), true)
    eq(PoliceRules.still({ till = 900, away = 0 }, 1000, 10), false)
    eq(PoliceRules.still({ till = 0, away = 400 }, 1000, 10), true)
    eq(PoliceRules.still({ till = 0, away = 399 }, 1000, 10), false)
end)

local RULE <const> = { open = 5, taken = 30, officers = 2, most = 3, merge = { meters = 60, seconds = 60 }, again = 10 }

local function who(id)
    return { id = id, identifier = "o" .. id, name = "Officer " .. id }
end

test("pile: a new case takes the smallest number that is free", function()
    local pile = PolicePile.new(RULE, true)
    local a, b = pile.add({ id = 1, kind = 1, x = 0, y = 0 }, 100), pile.add({ id = 2, kind = 1, x = 0, y = 0 }, 100)
    eq({ a.n, b.n }, { 1, 2 })
    eq(pile.drop(a), true)
    eq(pile.drop(a), false)
    eq(pile.add({ id = 3, kind = 1, x = 0, y = 0 }, 100).n, 1)
    pile.add({ id = 4, kind = 1, x = 0, y = 0 }, 100)
    eq(pile.full(), true)
end)

test("pile: the same kind close by and soon is the same case, for as long as it goes on", function()
    local pile = PolicePile.new(RULE, true)
    local case = pile.add({ id = 1, kind = 1, x = 0, y = 0 }, 100)
    eq(pile.same(1, 40, 40, 150), case)
    eq(pile.same(1, 50, 50, 150), nil)
    eq(pile.same(2, 0, 0, 150), nil)
    eq(pile.same(1, 0, 0, 161), nil)
    pile.again(case, 160)
    eq(pile.same(1, 0, 0, 220), case)
    eq(case.count, 2)
    eq(PolicePile.new(RULE, false).same(1, 0, 0, 100), nil)
end)

test("pile: one case for each officer, and only so many officers", function()
    local pile = PolicePile.new(RULE, true)
    local a, b = pile.add({ id = 1, kind = 1, x = 0, y = 0 }, 100), pile.add({ id = 2, kind = 2, x = 0, y = 0 }, 100)
    eq(pile.take(a, who(1), 110), nil)
    eq(pile.take(a, who(1), 110), "on_it")
    eq(pile.take(b, who(1), 110), "have_case")
    eq(pile.take(a, who(2), 200), nil)
    eq(pile.take(a, who(3), 200), "case_full")
    eq({ a.taken, a.till }, { 110, 110 + 1800 })
    pile.drop(b)
    eq(pile.take(b, who(3), 200), "case_gone")
end)

test("pile: the next officer owns a case when the first one leaves, without anybody it waits again", function()
    local pile = PolicePile.new(RULE, true)
    local case = pile.add({ id = 1, kind = 1, x = 0, y = 0 }, 100)
    pile.take(case, who(1), 110)
    pile.take(case, who(2), 120)
    pile.leave(1, 130)
    eq(case.crew[1].id, 2)
    eq(pile.waiting(), 0)
    pile.leave(2, 140)
    eq({ pile.waiting(), case.taken, case.till }, { 1, 0, 140 + 300 })
    eq(pile.leave(2, 140), nil)
end)

test("pile: a case is over when nobody took it for minutes, and later when somebody did", function()
    local pile = PolicePile.new(RULE, true)
    local case = pile.add({ id = 1, kind = 1, x = 0, y = 0 }, 100)
    eq(#pile.over(399), 0)
    eq(#pile.over(400), 1)
    pile.take(case, who(1), 390)
    eq(#pile.over(400), 0)
    eq(#pile.over(390 + 1800), 1)
end)

test("pile: only who was there gets it counted, and nobody for a report of their own", function()
    local case = { by = "o3", crew = { { identifier = "o1", name = "A", taken = 10, arrived = 95 }, { identifier = "o2", name = "B", taken = 10, arrived = 0 }, { identifier = "o3", name = "C", taken = 10, arrived = 20 } } }
    local function fresh()
        return true
    end
    local crew = PolicePile.crew(case, true, fresh)
    eq({ crew[1].counts, crew[1].seconds }, { true, 85 })
    eq({ crew[2].counts, crew[2].seconds }, { false })
    eq(crew[3].counts, false)
    eq(PolicePile.crew(case, false, fresh)[1].counts, false)
    eq(PolicePile.crew(case, true, function()
        return false
    end)[1].counts, false)
end)
