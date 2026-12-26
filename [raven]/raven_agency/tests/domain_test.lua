for _, name in ipairs({ "features", "settings", "book", "pay", "rules", "span" }) do
    load_module(("raven_agency/shared/domain/%s.lua"):format(name))
end

local function read(config)
    local said = {}
    local book = AgencyBook.new(config, function(_, text)
        said[#said + 1] = text
    end)
    return book, said
end

local POINT <const> = { coords = { x = 1, y = 2, z = 3 } }

test("the config that comes with it has nothing wrong in it", function()
    vec3 = function(x, y, z)
        return { x = x, y = y, z = z }
    end
    Config = nil
    for _, name in ipairs({ "general", "features", "agencies", "duty", "members", "pay" }) do
        load_module(("raven_agency/config/config.%s.lua"):format(name))
    end
    local book, said = read(Config)
    eq(said, {})
    eq(book.settings.order, { "ambulance", "council", "police" })
    eq(book.settings.agencies.police.account, "job:police")
    eq(book.features.gear, false)
end)

test("an empty config works, and every mistake is said", function()
    local book, said = read({})
    eq({ book.settings.save, book.settings.week, book.settings.home.job, said }, { 60, 1, "unemployed", {} })
    book, said = read({
        Features = { windw = true, rank = "yes", invite = { nearby = true, id = 3 } }, Week = 9, Shifts = { save = 5 }, Kick = { least = 0 },
        Agencies = { police = { points = { POINT, { coords = 5 } }, rights = { [0] = { "see", "fly" }, a = 1 }, colour = 1, most = 0 }, unemployed = {}, [5] = {} },
    })
    eq(#said, 14)
    eq({ book.features.rank, book.features.invite, book.settings.save, #book.settings.agencies.police.points, book.settings.agencies.police.most }, { false, { near = true, id = false }, 60, 1, nil })
    eq(book.settings.order, { "police" })
end)

test("switches that are no table turn everything off", function()
    local book = read({ Features = true })
    for name, value in pairs(book.features) do
        eq(value, false, name)
    end
end)

test("an agency takes what it does not say from everyone", function()
    local book, said = read({
        Everyone = { most = 30, rights = { [1] = { "kick" } }, points = { POINT }, account = "gov", leave = { job = "taxi", grade = 1 }, gear = { "armband", radio = 2 } },
        Agencies = { a = {}, b = { most = false, rights = { [4] = { "kick" }, [2] = { "kick" } }, account = false, leave = { job = "b" }, gear = false } },
    })
    local a, b = book.settings.agencies.a, book.settings.agencies.b
    eq({ a.most, a.rights, a.account, a.leave, a.gear }, { 30, { kick = 1 }, "gov", { job = "taxi", grade = 1 }, { { item = "armband", count = 1 }, { item = "radio", count = 2 } } })
    eq({ b.most, b.rights, b.account, b.leave, b.gear }, { nil, { kick = 2 }, nil, { job = "unemployed", grade = 0 }, nil })
    eq(#said, 1)
end)

test("nobody could come on duty without a place", function()
    local _, said = read({ Agencies = { a = {}, b = { anywhere = true } } })
    eq(#said, 1)
end)

local agency <const> = { name = "police", most = 5, rights = { see = 0, invite = 2, rank = 2, kick = 3 } }
local GRADES <const> = { [0] = true, [1] = true, [2] = true, [3] = true, [4] = true }
local function who(name, grade, job)
    return { identifier = name, grade = grade, job = job or "police" }
end

test("every pair of ranks: nobody reaches as high as themselves", function()
    for actor = 0, 4 do
        for target = 0, 4 do
            for grade = -1, 5 do
                local ok = AgencyRules.rank(agency, GRADES, who("a", actor), who("b", target), grade)
                eq(ok, actor >= 2 and target < actor and grade < actor and grade ~= target and GRADES[grade] == true, ("%d %d %d"):format(actor, target, grade))
            end
            eq((AgencyRules.kick(agency, who("a", actor), who("b", target))), actor >= 3 and target < actor)
        end
    end
end)

test("a rule without somebody, or with somebody of another job, is a no", function()
    eq({ AgencyRules.rank(agency, GRADES, nil, who("b", 0), 1) }, { false, "no_agency" })
    eq({ AgencyRules.rank(agency, GRADES, who("a", 4, "taxi"), who("b", 0), 1) }, { false, "no_agency" })
    eq({ AgencyRules.rank(agency, GRADES, who("a", 4), nil, 1) }, { false, "not_here" })
    eq({ AgencyRules.rank(agency, GRADES, who("a", 4), who("a", 0), 1) }, { false, "not_self" })
    eq({ AgencyRules.rank(agency, GRADES, who("a", 4), who("b", 0)) }, { false, "no_rank" })
    eq({ AgencyRules.rank(agency, GRADES, nil, who("b", 0), 4, true) }, { true })
    eq({ AgencyRules.kick(agency, nil, who("b", 0, "taxi"), true) }, { false, "not_here" })
end)

test("inviting looks at the rank, the place and the other agency", function()
    local function ask(actor, target, grade, isAgency, poach, count)
        return select(2, AgencyRules.invite(agency, actor, target, grade, isAgency, poach, count))
    end
    eq(ask(who("a", 2), who("b", 0, "none"), 0, false, true, 4), nil)
    eq(ask(who("a", 2), who("b", 0, "none"), 0, false, true, 5), "full")
    eq(ask(who("a", 1), who("b", 0, "none"), 0), "no_right")
    eq(ask(who("a", 2), who("b", 0, "none"), 2), "too_high")
    eq(ask(who("a", 2), who("b", 0), 0), "already")
    eq(ask(who("a", 2), who("b", 0, "medic"), 0, true, false), "elsewhere")
    eq(ask(who("a", 2), who("b", 0, "medic"), 0, true, true), nil)
    eq(ask(who("a", 2), nil, 0), "nobody")
end)

test("rights are one number, each with its own place", function()
    eq({ AgencyRules.bits(agency, 0), AgencyRules.bits(agency, 2), AgencyRules.bits(agency, 3) }, { 1, 1 + 4 + 8, 1 + 4 + 8 + 16 })
end)

test("gear that is owed is not given again until its time", function()
    eq({ AgencyRules.gear(2, nil, 100, 50), AgencyRules.gear(2, { 1, 90 }, 100, 50), AgencyRules.gear(2, { 5, 90 }, 100, 50), AgencyRules.gear(2, { 5, 50 }, 100, 50) }, { 2, 1, 0, 2 })
end)

test("days, weeks and months begin at midnight", function()
    local at = os.time({ year = 2026, month = 3, day = 1, hour = 15, min = 20 })
    local function text(moment)
        return os.date("%Y-%m-%d %H:%M", moment)
    end
    eq({ text(AgencySpan.day(at)), text(AgencySpan.day(at, 1)), text(AgencySpan.month(at)) }, { "2026-03-01 00:00", "2026-02-28 00:00", "2026-03-01 00:00" })
    eq({ text(AgencySpan.week(at, 1)), text(AgencySpan.week(at, 7)), text(AgencySpan.week(at, 6)) }, { "2026-02-23 00:00", "2026-03-01 00:00", "2026-02-28 00:00" })
    local days = AgencySpan.days(at, 7)
    eq({ #days, text(days[1]), text(days[7]), text(days[8]) }, { 8, "2026-02-23 00:00", "2026-03-01 00:00", "2026-03-02 00:00" })
end)

test("what two spans share", function()
    eq({ AgencySpan.within(10, 20, 0, 15), AgencySpan.within(10, 20, 15, 30), AgencySpan.within(10, 20, 20, 30), AgencySpan.within(10, 20, 0, 5) }, { 5, 5, 0, 0 })
end)

test("a line of text keeps whole letters and no control signs", function()
    eq(AgencyBook.line("  a\n\tb  c ", 10), "a b c")
    eq(AgencyBook.line(("ก"):rep(4), 3), ("ก"):rep(3))
    eq(AgencyBook.line("ab\255cd", 10), "abcd")
    eq({ AgencyBook.line(nil, 5), AgencyBook.line(12, 5) }, { "", "12" })
end)
