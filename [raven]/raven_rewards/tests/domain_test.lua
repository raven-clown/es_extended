for _, file in ipairs({ "row", "things" }) do
    load_module(("raven_lib/shared/domain/%s.lua"):format(file))
end
for _, file in ipairs({ "days", "features", "book", "rules", "claim", "wire" }) do
    load_module(("raven_rewards/shared/domain/%s.lua"):format(file))
end

local Days, Features, Book, Rules, Claim, Wire = RewardDays, RewardFeatures, RewardBook, RewardRules, RewardClaim, RewardWire
local DAY <const>, HOUR <const> = 86400, 3600

local function listener()
    local said = {}
    return function(text, ...)
        said[#said + 1] = select("#", ...) > 0 and text:format(...) or text
    end, said
end

local function silent() end

--@ 2026-12-28 00:00 UTC, a Monday
local MONDAY <const> = Days.civil(2026, 12, 28)

local function bookOf(change)
    local config = {
        Day = { zone = "+07:00", cut = "05:00" },
        Round = { every = "month" },
        Today = {
            { hours = 1, give = { item = "bread" } },
            { hours = 2, give = { item = "water" }, premium = true },
        },
        Calendar = {
            normal = { { give = { account = "money", count = 100 } }, { give = { item = "bread" } }, { hours = 10, give = { item = "gold" } } },
            premium = { { give = { vehicle = "sultan", days = 7 } } },
        },
        Streak = { steps = { { days = 3, give = { item = "bread" } }, { days = 7, give = { item = "gold" } } } },
    }
    for key, value in pairs(change or {}) do
        config[key] = value
    end
    local said = {}
    return Book.new(config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end), said
end

local function person()
    return { days = {}, streak = { start = 0, last = -1, count = 0 }, claims = {} }
end

test("days: numbers and dates are the same thing", function()
    eq(Days.civil(1970, 1, 1), 0)
    eq(Days.civil(2000, 2, 29), 11016)
    for _, date in ipairs({ { 1970, 1, 1 }, { 2024, 2, 29 }, { 2026, 12, 31 }, { 2027, 1, 1 }, { 2100, 3, 1 } }) do
        eq({ Days.date(Days.civil(date[1], date[2], date[3])) }, date)
    end
    for day = MONDAY, MONDAY + 800 do
        eq(Days.civil(Days.date(day)), day)
    end
end)

test("days: a day begins at the hour of the config in its zone", function()
    local clock = Days.new({ zone = "+07:00", cut = "05:00" }, nil, silent)
    --@ 05:00 in +07:00 is 22:00 UTC of the day before
    local begins = MONDAY * DAY - 2 * HOUR
    eq({ clock.of(begins - 1), clock.of(begins), clock.of(begins + DAY - 1) }, { MONDAY - 1, MONDAY, MONDAY })
    eq(clock.from(MONDAY), begins)
    eq({ clock.left(begins), clock.left(begins + DAY - 1) }, { DAY, 1 })
    clock = Days.new({ zone = "-03:30" }, nil, silent)
    eq(clock.from(MONDAY), MONDAY * DAY + 3 * HOUR + 1800)
end)

test("days: a zone or an hour that is no such thing is told", function()
    for _, raw in ipairs({ "7", "+25:00", "+07:60", "Bangkok", 7 }) do
        eq(Days.zone(raw), nil)
    end
    local say, said = listener()
    Days.new({ zone = "Bangkok", cut = "24:00" }, { every = "year" }, say)
    eq(#said, 3)
end)

test("days: the zone of the server follows its clock", function()
    local clock = Days.new({ zone = "server" }, nil, silent)
    local noon = os.time({ year = 2026, month = 12, day = 28, hour = 12 })
    eq(clock.of(noon), MONDAY)
    eq(clock.from(MONDAY), os.time({ year = 2026, month = 12, day = 28, hour = 0 }))
end)

test("days: rounds are a month, a week or a number of days", function()
    local month = Days.new({ zone = "+00:00" }, { every = "month" }, silent)
    eq({ month.roundOf(Days.civil(2027, 2, 14)) }, { Days.civil(2027, 2, 1), 28 })
    eq({ month.roundOf(Days.civil(2026, 12, 31)) }, { Days.civil(2026, 12, 1), 31 })
    local week = Days.new({ zone = "+00:00" }, { every = "week" }, silent)
    eq({ week.roundOf(MONDAY) }, { MONDAY, 7 })
    eq({ week.roundOf(MONDAY + 6) }, { MONDAY, 7 })
    eq({ week.roundOf(MONDAY + 7) }, { MONDAY + 7, 7 })
    local ten = Days.new({ zone = "+00:00" }, { every = 10, start = "2026-12-28" }, silent)
    eq({ ten.roundOf(MONDAY + 9) }, { MONDAY, 10 })
    eq({ ten.roundOf(MONDAY - 1) }, { MONDAY - 10, 10 })
end)

test("features: what is not named is on, standing still counts until it is turned on", function()
    local say, said = listener()
    eq(Features.read(nil, say), { today = {}, calendar = { premium = true }, streak = {}, idle = false })
    eq(Features.read({ idle = true, streak = false }, say), { today = {}, calendar = { premium = true }, streak = false, idle = { minutes = 10, meters = 2 } })
    eq(Features.read({ idle = { minutes = 5 } }, say).idle, { minutes = 5, meters = 2 })
    eq(said, {})
end)

test("features: a mistake is told", function()
    local say, said = listener()
    local out = Features.read({ today = 3, idle = { minutes = 0, speed = 1 }, mail = true }, say)
    eq({ out.today, out.idle.minutes }, { false, 10 })
    eq(#said, 4)
    say, said = listener()
    eq(Features.read("all", say), { today = false, calendar = false, streak = false, idle = false })
    eq(#said, 1)
end)

test("book: rewards are found by what they take", function()
    local book, said = bookOf()
    eq(said, {})
    eq({ book.today.list[1].slot, book.today.list[2].slot, book.today.bySlot[120].premium }, { 60, 120, true })
    local normal = book.calendar[Book.NORMAL]
    eq({ normal.list[1].slot, normal.list[2].slot, normal.list[3].slot }, { 1, 2, Book.HOURS + 10 })
    eq(book.calendar[Book.PREMIUM].bySlot[1].things[1], { kind = "vehicle", name = "sultan", count = 1, days = 7, type = "car" })
    eq({ book.streak.length, book.premium, #book.all() }, { 7, true, 8 })
end)

test("book: a mistake leaves out one reward and tells it", function()
    local book, said = bookOf({ Today = {
        { give = { item = "bread" } }, { hours = 1 }, { hours = 1, give = { item = "bread" } }, { minutes = 60, give = { item = "water" } }, { hours = 25, give = { item = "bread" } }, 5,
        { hours = 3, give = { vehicle = "sultan", type = "train" } }, { hours = 4, give = { { item = "bread", count = 0 }, { item = "water" } } },
    } })
    eq({ #book.today.list, book.today.list[1].slot, book.today.list[2].slot, #book.today.list[2].things }, { 2, 60, 240, 1 })
    eq(#said, 8)
end)

test("book: what is off is not there", function()
    local book = bookOf({ Features = { today = false, calendar = { premium = false }, streak = false } })
    eq({ #book.today.list, #book.calendar[0].list, #book.calendar[1].list, #book.streak.list, book.premium }, { 0, 3, 0, 0, false })
end)

test("rules: time over the hour of a new day goes to both days", function()
    local clock = Days.new({ zone = "+07:00", cut = "05:00" }, nil, silent)
    local begins = clock.from(MONDAY)
    eq(Rules.spread(clock, begins + 600, 1000), { { MONDAY - 1, 400 }, { MONDAY, 600 } })
    eq(Rules.spread(clock, begins + 600, 600), { { MONDAY, 600 } })
    eq(Rules.spread(clock, begins, 0), { { MONDAY, 0 } })
    local days, sum = Rules.spread(clock, begins + 10, 2 * DAY + 20), 0
    for _, part in ipairs(days) do
        sum = sum + part[2]
    end
    eq({ #days, sum }, { 4, 2 * DAY + 20 })
end)

test("rules: being there counts the day, unless a least time is asked for", function()
    local book, who = bookOf(), person()
    local now = book.clock.from(MONDAY) + 100
    local changed, streak = Rules.add(book, who, now, 0)
    eq({ changed, streak, who.streak }, { { [MONDAY] = true }, true, { start = MONDAY, last = MONDAY, count = 1 } })
    eq({ Rules.add(book, who, now, 0) }, { n = nil, [2] = false })
    book, who = bookOf({ Day = { zone = "+07:00", cut = "05:00", least = 30 } }), person()
    Rules.add(book, who, now, 0)
    eq(who.streak.count, 0)
    Rules.add(book, who, now + 1799, 1799)
    eq({ who.streak.count, (Rules.round(book, who, MONDAY)) }, { 0, 0 })
    Rules.add(book, who, now + 1800, 1)
    eq({ who.streak.count, (Rules.round(book, who, MONDAY)) }, { 1, 1 })
end)

test("rules: a missed day starts the streak again, or is forgiven", function()
    local streak = { start = 10, last = 12, count = 3 }
    eq(Rules.count(streak, 13, 13, 0), true)
    eq(streak, { start = 10, last = 13, count = 4 })
    Rules.count(streak, 15, 15, 0)
    eq(streak, { start = 15, last = 15, count = 1 })
    streak = { start = 10, last = 12, count = 3 }
    Rules.count(streak, 15, 15, 2)
    eq(streak, { start = 10, last = 15, count = 4 })
    Rules.count(streak, 19, 19, 2)
    eq(streak, { start = 19, last = 19, count = 1 })
end)

test("rules: a clock that goes back or jumps gives no day twice", function()
    local streak = { start = 10, last = 12, count = 3 }
    eq({ Rules.count(streak, 11, 11, 0), Rules.count(streak, 12, 12, 0), streak.count }, { false, false, 3 })
    --@ It was years ahead once, and is right again
    streak = { start = 5000, last = 5000, count = 1 }
    eq({ Rules.count(streak, 20, 20, 0), streak.last, streak.count }, { true, 20, 1 })
    eq({ Rules.count(streak, 20, 20, 0), Rules.count(streak, 21, 21, 0), streak.count }, { false, true, 2 })
    --@ Two days ahead while somebody was there: both are taken back, and count once when they come
    streak = { start = 10, last = 12, count = 3 }
    for _, day in ipairs({ 13, 14, 12, 13, 14 }) do
        Rules.count(streak, day, day, 0)
    end
    eq(streak, { start = 10, last = 14, count = 5 })
end)

test("rules: a streak that is over shows nothing", function()
    local book, who = bookOf(), person()
    who.streak = { start = 10, last = 12, count = 3 }
    eq({ Rules.streak(book, who, 12), Rules.streak(book, who, 13), Rules.streak(book, who, 14) }, { 3, 3, 0 })
end)

test("rules: the steps of the streak begin again after the last one", function()
    local streak = bookOf().streak
    local function name(days)
        local entry = Rules.step(streak, days)
        return entry and entry.slot or 0
    end
    eq({ name(0), name(3), name(4), name(7), name(8), name(10), name(14) }, { 0, 3, 0, 7, 0, 3, 7 })
    streak = bookOf({ Streak = { again = false, steps = { { days = 3, give = { item = "bread" } } } } }).streak
    eq({ name(3), name(6) }, { 3, 0 })
end)

test("rules: a reward is theirs once it is reached, and once", function()
    local book, who = bookOf(), person()
    who.days[MONDAY] = 3599
    eq({ Rules.look(book, who, MONDAY, Book.TODAY, 60, 0, false) }, { nil, "not_yet", "1:" .. MONDAY .. ":60:0" })
    who.days[MONDAY] = 3600
    local entry, period, key = Rules.look(book, who, MONDAY, Book.TODAY, 60, 0, false)
    eq({ entry.slot, period }, { 60, MONDAY })
    who.claims[key] = Claim.DONE
    eq(select(2, Rules.look(book, who, MONDAY, Book.TODAY, 60, 0, false)), "had")
    who.days[MONDAY + 1] = 3600
    eq(Rules.look(book, who, MONDAY + 1, Book.TODAY, 60, 0, false).slot, 60)
end)

test("rules: premium needs the pass, on both kinds of lists", function()
    local book, who = bookOf(), person()
    who.days[MONDAY] = 7200
    eq(select(2, Rules.look(book, who, MONDAY, Book.TODAY, 120, 0, false)), "no_premium")
    eq(Rules.look(book, who, MONDAY, Book.TODAY, 120, 0, true).slot, 120)
    eq(select(2, Rules.look(book, who, MONDAY, Book.CALENDAR, 1, Book.PREMIUM, false)), "no_premium")
    eq(Rules.look(book, who, MONDAY, Book.CALENDAR, 1, Book.PREMIUM, true).slot, 1)
end)

test("rules: the calendar counts days or hours of its round only", function()
    local book, who = bookOf(), person()
    local first = Days.civil(2026, 12, 1)
    who.days = { [first - 1] = 20 * HOUR, [first] = 6 * HOUR, [first + 1] = 4 * HOUR - 1, [first + 500] = 9 * HOUR }
    local days, seconds, begins, length = Rules.round(book, who, first + 1)
    eq({ days, seconds, begins, length }, { 2, 10 * HOUR - 1, first, 31 })
    eq(Rules.look(book, who, first + 1, Book.CALENDAR, 2, 0, false).slot, 2)
    eq(select(2, Rules.look(book, who, first + 1, Book.CALENDAR, Book.HOURS + 10, 0, false)), "not_yet")
    who.days[first + 1] = 4 * HOUR
    eq(Rules.look(book, who, first + 1, Book.CALENDAR, Book.HOURS + 10, 0, false).hours, 10)
    eq((Rules.round(book, who, Days.civil(2027, 1, 1))), 0)
end)

test("rules: what nobody could ask for is refused", function()
    local book, who = bookOf(), person()
    who.days[MONDAY] = DAY
    who.streak = { start = MONDAY - 9, last = MONDAY, count = 10 }
    for _, ask in ipairs({ { 1, 61, 0 }, { 1, 60, 1 }, { 1, -60, 0 }, { 2, 99, 0 }, { 2, 1, 2 }, { 2, 1, -1 }, { 3, 4, 0 }, { 3, 3, 1 }, { 3, -4, 0 }, { 4, 1, 0 }, { 0, 1, 0 } }) do
        eq(select(2, Rules.look(book, who, MONDAY, ask[1], ask[2], ask[3], true)), "not_here")
    end
    eq(Rules.look(book, who, MONDAY, Book.STREAK, 10, 0, false).slot, 3)
    eq(select(2, Rules.look(book, who, MONDAY, Book.STREAK, 14, 0, false)), "not_yet")
end)

test("rules: steps from before stay on the screen until they are taken", function()
    local book, who = bookOf(), person()
    who.streak = { start = MONDAY, last = MONDAY + 9, count = 10 }
    local today = MONDAY + 9
    eq(Rules.base(book, who, today), 0)
    who.claims[Rules.key(Book.STREAK, MONDAY, 3, 0)] = Claim.DONE
    eq(Rules.base(book, who, today), 0)
    who.claims[Rules.key(Book.STREAK, MONDAY, 7, 0)] = Claim.DONE
    eq(Rules.base(book, who, today), 7)
    who.claims[Rules.key(Book.STREAK, MONDAY, 10, 0)] = Claim.DONE
    eq(Rules.base(book, who, today), 7)
    eq({ Rules.base(book, who, today + 5), Rules.base(bookOf({ Streak = {} }), who, today) }, { 0, 0 })
end)

test("claim: the bag is one part, everything else is on its own", function()
    local bread, car, money, points = { kind = "item" }, { kind = "vehicle" }, { kind = "account" }, { kind = "custom" }
    eq(Claim.parts({ car, bread, points, money }), { { bag = { bread, money } }, { thing = car, at = 1 }, { thing = points, at = 3 } })
    eq(Claim.parts({ car }), { { thing = car, at = 1 } })
    eq({ Claim.next(0) }, { 1, false })
    eq({ Claim.next(Claim.began(2)) }, { 2, true })
    eq({ Claim.next(Claim.ended(2)) }, { 3, false })
end)

test("claim: a row that somebody broke is not read", function()
    eq(Claim.things({ { kind = "item", name = "bread", count = "2" } })[1].count, 2)
    for _, raw in ipairs({ "x", {}, { 1 }, { { kind = "item", name = "bread" } }, { { kind = "item", name = "bread", count = 0 } }, { { name = "bread", count = 1 } } }) do
        eq(Claim.things(raw), nil)
    end
end)

test("wire: the number of a reward says its track and whether it is still on its way", function()
    for _, one in ipairs({ { 5, 0, false }, { 5, 1, false }, { Book.HOURS + 5, 1, true }, { 1, 0, true } }) do
        eq({ Wire.read(Wire.code(one[1], one[2], one[3])) }, one)
    end
end)
