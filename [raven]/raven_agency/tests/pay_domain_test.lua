for _, name in ipairs({ "features", "settings", "book", "rules", "pay" }) do
    load_module(("raven_agency/shared/domain/%s.lua"):format(name))
end

local Pay = AgencyPay
local GRADES <const> = { { grade = 0 }, { grade = 1 }, { grade = 2 }, { grade = 3 } }

local function stamp(text)
    local y, m, d, h, i = text:match("(%d+)-(%d+)-(%d+) (%d+):(%d+)")
    return os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = tonumber(h), min = tonumber(i), sec = 0 })
end

local function rule(every, day)
    return { every = every, day = day, hour = 23, min = 59 }
end

local function next_(after, every, day)
    return os.date("%Y-%m-%d %H:%M", Pay.next(stamp(after), rule(every, day)))
end

local function read(config)
    local said = {}
    local book = AgencyBook.new(config, function(_, text)
        said[#said + 1] = text
    end)
    return book.settings, said
end

local function rules(more)
    local out = read({ Agencies = { a = { pay = { salary = { [0] = 1000, [2] = 1500 } } } } }).agencies.a.pay
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    return out
end

local function work(more)
    local out = { id = 1, at = 1000, paid = 1000, about = "p", crew = { { member = "a", name = "A", counts = true, seconds = 100 } } }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    return out
end

local function lines(all, more)
    local with = rules(more)
    for i, entry in ipairs(all.work or {}) do
        all.work[i] = Pay.count(entry, entry.before, with, 0)
    end
    for _, key in ipairs({ "work", "worked", "extras", "carried" }) do
        all[key] = all[key] or {}
    end
    return Pay.lines(all, with)
end

test("the next time to pay", function()
    eq(next_("2026-12-25 10:00", "week", 7), "2026-12-27 23:59")
    eq(next_("2026-12-27 23:58", "week", 7), "2026-12-27 23:59")
    eq(next_("2026-12-27 23:59", "week", 7), "2027-01-03 23:59")
    eq(next_("2026-12-25 10:00", "week", 5), "2026-12-25 23:59")
    eq(next_("2026-12-25 10:00", "week", 4), "2026-12-31 23:59")
    eq(next_("2026-12-31 23:59", "day", 1), "2027-01-01 23:59")
    eq(next_("2026-01-31 23:59", "month", 31), "2026-02-28 23:59")
    eq(next_("2026-12-05 00:00", "month", 1), "2027-01-01 23:59")
    eq(Pay.next(0, { every = false }), nil)
end)

test("a server that was off for weeks pays once, up to the last time that is over", function()
    eq(Pay.due(stamp("2026-12-01 10:00"), stamp("2026-12-25 10:00"), rule("week", 7)), stamp("2026-12-20 23:59"))
    eq(Pay.due(stamp("2026-12-20 23:59"), stamp("2026-12-25 10:00"), rule("week", 7)), nil)
    eq(Pay.due(stamp("2026-12-20 23:59"), stamp("2026-12-27 23:59"), rule("week", 7)), stamp("2026-12-27 23:59"))
    eq(Pay.due(0, stamp("2026-12-27 23:59"), rule(false)), nil)
end)

test("the config of the pay says its mistakes once, and an agency only says what is another one", function()
    local settings, said = read({
        Pay = { every = "year", at = "25:00", share = 200, salary = { [0] = 5, boss = 1 }, fast = false, speed = 1, keep = 3, most = { fund = 300 } },
        Everyone = { anywhere = true },
        Agencies = { a = {}, b = { pay = { share = 10, most = { extra = 7 }, salary = { [1] = 9 } } }, c = { pay = false, work = { resource = "x" } } },
    })
    eq(#said, 8, table.concat(said, "; "))
    local a, b = settings.agencies.a.pay, settings.agencies.b.pay
    eq({ a.every, a.day, a.hour, a.min, a.share, a.within, a.keep, a.salary, a.limits.fund }, { "week", 7, 23, 59, 60, 0, 180, { [0] = 5 }, 100 })
    eq({ b.share, b.limits.extra, b.salary }, { 10, 7, { [1] = 9 } })
    eq({ settings.agencies.c.pay, settings.agencies.c.work }, {})
end)

test("share, bonus and salary, and what stays in the account", function()
    local list, income, cases = lines({ work = { work() }, worked = { { member = "a", grade = 3, seconds = 5400 } } })
    local a = list[1]
    eq({ income, cases, a.cases, a.share, a.bonus, a.salary, a.cut, a.total, a.pay }, { 1000, 1, 1, 600, 350, 2250, 320, 2880, 2880 })
    eq(lines({ work = { work() } }, { from = { share = true } })[1].cut, 60)
    --@ Two ranks in one run, and never a coin for every part of an hour that is rounded
    eq(lines({ worked = { { member = "a", grade = 0, seconds = 1800 }, { member = "a", grade = 2, seconds = 1801 } } }, { fund = 0 })[1].salary, 1250)
end)

test("helpers get their part, nobody the same money twice", function()
    local crew = { { member = "a", name = "A", counts = true, seconds = 100 }, { member = "b", name = "B", counts = true }, { member = "c", name = "C", counts = true, seconds = 800 }, { member = "a", name = "A", counts = true } }
    local by = {}
    for _, entry in ipairs((lines({ work = { work({ paid = 1001, crew = crew }) } }, { share = 100, fund = 0 }))) do
        by[entry.member] = { entry.share, entry.bonus, entry.cases }
    end
    eq(by, { a = { 601, 350, 1 }, b = { 200, 200, 1 }, c = { 200, 200, 1 } })
    local list = lines({ work = { work({ crew = crew }) } }, { helpers = false, fund = 0 })
    eq({ list[1].member, list[1].bonus, list[2].bonus, list[2].cases }, { "a", 350, 0, 1 })
end)

test("a bill that is paid later gives a share and no second bonus", function()
    local with = rules()
    local first = Pay.count(work({ paid = 0 }), nil, with, 0)
    eq({ first.first, first.share, first.income }, { true, 0, 0 })
    eq(Pay.count(work({ paid = 0 }), first, with, 0), nil)
    local late = Pay.count(work(), first, with, 0)
    eq({ late.first, late.share, late.income, late.shared }, { false, 600, 1000, 600 })
end)

test("one that is taken back takes off what was given, whatever the rules are by then", function()
    local given = Pay.count(work(), nil, rules(), 0)
    local other = rules({ share = 10, taker = 10 })
    local half = Pay.count(work({ paid = 500 }), given, other, 0)
    eq({ half.income, half.share, half.shared, half.taker }, { -500, -300, 300, 60 })
    local none = Pay.count(work({ paid = 0 }), half, other, 0)
    eq({ none.income, none.share, none.shared }, { -500, -300, 0 })
    local list = Pay.lines({ work = { none }, worked = {}, extras = {}, carried = {} }, rules())
    eq({ list[1].share, list[1].cut, list[1].total, list[1].pay, list[1].cases }, { -300, -30, -270, 0, 0 })
end)

test("work from before the pay was turned on gives no bonus", function()
    local old = Pay.count(work({ at = 500 }), nil, rules(), 1000)
    eq({ old.first, old.share }, { false, 600 })
end)

test("treating oneself and cases that do not count give nothing extra", function()
    eq(#lines({ work = { work({ about = "a" }) } }), 0)
    local list, _, cases = lines({ work = { work({ crew = { { member = "a", name = "A", counts = false, seconds = 1 } } }) } }, { fund = 0 })
    eq({ list[1].cases, list[1].share, list[1].bonus, cases }, { 0, 600, 0, 0 })
end)

test("what a leader adds or takes and what is left from before is never cut", function()
    local a = lines({ work = { work() }, extras = { { member = "a", name = "A", amount = 500 }, { member = "a", amount = -100 } }, carried = { { member = "a", amount = -55 } } })[1]
    eq({ a.extra, a.carried, a.cut, a.total }, { 400, -55, 95, 1200 })
end)

test("too little money gives everybody the same part and never more than there is", function()
    local function three()
        return { { pay = 1000, total = 1000 }, { pay = 501, total = 501 }, { pay = 0, total = -20 } }
    end
    local list = three()
    eq({ Pay.fit(list, 750), list[1].pay, list[2].pay, list[3].pay }, { 1501, 499, 250, 0 })
    list = three()
    eq({ Pay.fit(list, -5), list[1].pay, list[2].pay }, { 1501, 0, 0 })
    list = three()
    eq({ Pay.fit(list, nil), list[1].pay }, { 1501, 1000 })
    list = { { pay = 4000000000000 }, { pay = 6000000000000 } }
    Pay.fit(list, 5000000000000)
    eq({ list[1].pay, list[2].pay }, { 2000000000000, 3000000000000 })
end)

test("only what nobody got goes on into the next run", function()
    local function left(state, total, pay)
        return Pay.left({ state = state, total = total, pay = pay })
    end
    eq({ left(Pay.PAID, 100, 60), left(Pay.SHORT, 100, 60), left(Pay.NONE, -30, 0), left(Pay.LOST, 100, 100), left(Pay.SHOWN, 100, 100), left(Pay.OPEN, 100, 100) }, { 40, 100, -30, 0, 0, 0 })
end)

test("what a leader may change, and nothing else", function()
    local base = Pay.with(rules(), GRADES)
    eq(base.salary, { [0] = 1000, [1] = 1000, [2] = 1500, [3] = 1500 })
    local limits = base.limits
    local after, what = Pay.change("share 50,s2 1700", base, "fund 5", limits)
    eq(after, "fund 5,s2 1700,share 50")
    eq(what, { { key = "share", value = 50, old = 60 }, { key = "s2", value = 1700, old = 1500 } })
    local now = Pay.with(rules(), GRADES, after)
    eq({ now.share, now.fund, now.salary }, { 50, 5, { [0] = 1000, [1] = 1000, [2] = 1700, [3] = 1500 } })
    eq(Pay.change("fund 10", base, "fund 5", limits), "")
    for _, bad in ipairs({ "share 101", "share -1", "share 1.5", "taker 1", "limits 1", "s9 5", "s2 5001", "share", "", "share 5,,", "x", "share 50;fund 1", "s2 99999999999999999999" }) do
        eq((Pay.change(bad, base, nil, limits)), nil, bad)
    end
    eq((Pay.change({}, base, nil, limits)), nil)
end)

test("large numbers are easy to read", function()
    eq({ AgencyBook.number(0), AgencyBook.number(999), AgencyBook.number(1000), AgencyBook.number(-1234567) }, { "0", "999", "1,000", "-1,234,567" })
end)

test("a rule has one name, no matter how it is written", function()
    local base = Pay.with({ share = 60, perCase = 200, bonus = 150, fund = 10, salary = { [0] = 1000 } }, { { grade = 0 }, { grade = 1 } })
    local limits = { share = 100, perCase = 2000, bonus = 2000, salary = 5000, fund = 100 }
    eq(Pay.change("s01 4000,s001 3000", base, "s1 2000", limits), "s1 3000")
end)
