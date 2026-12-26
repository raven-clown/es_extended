load_module("raven_council/tests/world.lua")
W.fresh()
W.boot()

local Rules = CouncilRules
local said

local function say(text, ...)
    said[#said + 1] = text:format(...)
end

local function settings(change)
    said = {}
    local config = W.copy({ Council = Config.Council, Police = Config.Police, Menu = Config.Menu, Service = Config.Service, Work = Config.Work, Watch = Config.Watch, Places = Config.Places, History = Config.History })
    if change then
        change(config)
    end
    return CouncilSettings.read(config, say, false)
end

test("the config that comes with it has no mistakes", function()
    eq(W.console, {})
    local got = settings()
    eq(said, {})
    eq(got.order, { "delperro", "vespucci" })
    eq(#got.places.vespucci.spots, 18)
    eq(#got.places.delperro.spots, 14)
    eq(got.service.most, 100)
end)

test("features: true, false, a table, and what is wrong is said and off", function()
    said = {}
    local got = CouncilFeatures.read({ service = { id = false }, peace = { car = false, fight = false }, change = "yes", shoe = true, police = true }, say)
    eq(got.service, { near = true, id = false })
    eq(got.peace, false, "nothing left of it")
    eq(got.change, false)
    eq(got.police, {})
    eq(#said, 2)
    eq(CouncilFeatures.read({}, say).police, false, "off until somebody turns it on")
    eq(CouncilFeatures.read("no", say).menu, false, "a broken table turns nothing on")
end)

test("grades have the rights of the grades below them", function()
    local got = settings(function(config)
        config.Council = { council = { [0] = { "menu", "see" }, [2] = { "give" }, [3] = { "see", "fly" } } }
    end)
    eq(Rules.has(got.jobs, "council", 0, "see"), true)
    eq(Rules.has(got.jobs, "council", 1, "give"), false)
    eq(Rules.has(got.jobs, "council", 5, "give"), true)
    eq(Rules.has(got.jobs, "taxi", 5, "give"), false)
    eq(Rules.has(got.jobs, nil, 5, "give"), false)
    eq(#said, 1)
end)

test("places with mistakes are left out, and a spot outside of its place is no trap", function()
    local got = settings(function(config)
        config.Places.vespucci.spots[3] = vec3(0.0, 0.0, 0.0)
        config.Places.vespucci.spots[4] = "here"
        config.Places.delperro.spots = { vec3(-1825.0, -870.0, 3.0) }
        config.Places.empty = {}
        config.Places.gone = { enable = false }
    end)
    eq(got.order, { "vespucci" })
    eq(#got.places.vespucci.spots, 16)
    eq(#said, 4)
end)

test("numbers that make no sense are replaced", function()
    local got = settings(function(config)
        config.Service.most, config.Work.seconds, config.Watch.every, config.Work.another = "many", -5, 0, false
        config.Service.least = 200
    end)
    eq(got.service.most, 100)
    eq(got.service.least, 1)
    eq(got.work.ms, 5000)
    eq(got.watch.every, 2000)
    eq(got.work.another, nil)
    eq(#said, 4)
end)

test("whole numbers only, no text and nothing endless", function()
    eq(Rules.count(20, 1, 100), 20)
    eq(Rules.count(20.0, 1, 100), 20)
    for _, bad in ipairs({ 0, 101, 1.5, "20", 1 / 0, 0 / 0, true, {} }) do
        eq(Rules.count(bad, 1, 100), nil)
    end
end)

test("the next spot is another one, far enough, and inside of the place", function()
    local place = Council.book.settings.places.vespucci
    local last
    for _ = 1, 2000 do
        local spot = Rules.pick(place, last, 15, math.random)
        if last then
            assert(spot.index ~= last.index)
            assert(Rules.flat(spot, last) >= 15, "only " .. Rules.flat(spot, last))
        end
        assert(Rules.inside(place, spot))
        last = spot
    end
end)

test("without a spot far enough the furthest one is taken", function()
    local place = { spots = { { x = 0, y = 0, z = 0 }, { x = 3, y = 0, z = 0 }, { x = 9, y = 0, z = 0 } }, spread = 0 }
    eq(Rules.pick(place, { x = 0, y = 0, index = 1 }, 50, math.random).index, 3)
end)

test("the time from one spot to the next", function()
    eq(Rules.walk({ x = 0, y = 0 }, { x = 56.6, y = 0 }, 3.3, 10), 5000)
    eq(Rules.walk({ x = 0, y = 0 }, { x = 2, y = 0 }, 3.3, 10), 0)
end)

test("dates", function()
    eq(Rules.date(0), { year = "1970", month = "01", day = "01", hour = "00", minute = "00" })
    eq(Rules.date(951782399), { year = "2000", month = "02", day = "28", hour = "23", minute = "59" })
    eq(Rules.date(951782400), { year = "2000", month = "02", day = "29", hour = "00", minute = "00" })
    eq(Rules.date(1798761599), { year = "2026", month = "12", day = "31", hour = "23", minute = "59" })
end)

test("a line of text loses what a screen stumbles over and is cut between two letters", function()
    eq(CouncilBook.line("  a\n\tb  c ", 80), "a b c")
    eq(CouncilBook.line("ทิ้งขยะ", 3), "ทิ้")
    eq(CouncilBook.line("ab\255c", 10), "abc")
    eq(CouncilBook.line(nil, 10), "")
end)
