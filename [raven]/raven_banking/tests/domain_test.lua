local function vector(x, y, z, w)
    return { x = x, y = y, z = z, w = w }
end
vector3, vector4 = vector, vector

Config = nil
load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/row.lua")
for _, file in ipairs({ "general", "locale", "events", "features", "rights", "accounts", "channels", "atms" }) do
    load_module("raven_banking/config/config." .. file .. ".lua")
end

load_module("raven_banking/config/config.places.lua")
for _, file in ipairs({ "number", "limits", "move", "office", "wire", "envelope", "features", "rights", "book", "search" }) do
    load_module("raven_banking/shared/domain/" .. file .. ".lua")
end

local Number, Limits, Move, Wire, Book = BankNumber, BankLimits, BankMove, BankWire, BankBook

test("a number has ten digits and notices one wrong digit", function()
    for place = 0, 400 do
        local text = tostring(Number.make("110", place * 2477))
        eq(#text, 10)
        eq(Number.read(text), tonumber(text))
        for i = 1, 10 do
            local digit = (text:byte(i) - 48 + 1 + place % 8) % 10
            local other = text:sub(1, i - 1) .. digit .. text:sub(i + 1)
            if other ~= text then
                eq(Number.read(other), nil, other)
            end
        end
    end
end)

test("a number is read the way people write it, and nothing else is", function()
    local number = Number.make("100", 482031)
    local shown = Number.show(number, Config.NumberFormat)
    assert(shown:match("^%d%d%d%-%d%-%d%d%d%d%d%-%d$"), shown)
    eq(Number.read(shown), number)
    eq(Number.read(" " .. shown:gsub("%-", " ")), number)
    eq(Number.read(number), number)
    eq(Number.read(number + 0.0), number)
    for _, bad in ipairs({ "", "abc", "123", "0" .. tostring(number):sub(2), tostring(number) .. "1", ("1"):rep(5000), -number, 0 / 0, math.huge, true, {} }) do
        eq(Number.read(bad), nil, tostring(bad):sub(1, 20))
    end
    eq(Number.read(nil), nil)
end)

test("prefixes", function()
    for prefix, ok in pairs({ ["1"] = true, ["100"] = true, ["9999"] = true, ["0"] = false, ["01"] = false, ["12345"] = false, [""] = false, ["1a"] = false }) do
        eq(Number.prefixOk(prefix), ok, prefix)
    end
    eq(Number.prefixOk(100), false)
end)

local function reader()
    local said = {}
    return said, function(text, ...)
        said[#said + 1] = select("#", ...) > 0 and text:format(...) or text
    end
end

test("limits: a wrong value turns the action off, never the limit", function()
    local said, say = reader()
    eq(Limits.read(true, say, "withdraw"), {})
    eq(Limits.read(false, say, "withdraw"), nil)
    eq(Limits.read(nil, say, "withdraw"), nil)
    eq(Limits.read({ most = 500, day = false }, say, "withdraw"), { most = 500 })
    eq(#said, 0)
    for _, raw in ipairs({ { most = "many" }, { most = -5 }, { most = 1.5 }, { day = 0 }, { fee = 10 }, { fee = { flat = -1 } }, { fee = { percent = 200 } }, { least = 10, most = 5 }, "yes" }) do
        eq(Limits.read(raw, say, "withdraw"), nil)
    end
    assert(#said >= 9)
end)

test("limits: amounts, fees and the day", function()
    local rule = { least = 10, most = 1000, day = 1500, fee = { flat = 5, percent = 1.5 } }
    eq({ Limits.problem(rule, 9, 0) }, { "least", 10 })
    eq({ Limits.problem(rule, 1001, 0) }, { "most", 1000 })
    eq({ Limits.problem(rule, 1000, 600) }, { "day", 900 })
    eq({ Limits.problem(rule, 10, 1500) }, { "day_over", 1500 })
    eq(Limits.problem(rule, 900, 600), nil)
    eq(Limits.fee(rule, 1000), 20)
    eq(Limits.fee({}, 1000), 0)
    eq(math.type(Limits.fee({ fee = { flat = 0, percent = 0.3 } }, 999)), "integer")
    for _, bad in ipairs({ 0, -1, 1.5, 0 / 0, math.huge, -math.huge, 2 ^ 63, "5", true, 1001 }) do
        eq(Limits.amount(bad, 1000), nil, tostring(bad))
    end
    eq(Limits.amount(1000, 1000), 1000)
    eq(Limits.amount(5.0, 1000), 5)
end)

test("the next step of a move", function()
    local here, away = { here = true, marks = {} }, { here = false, marks = {} }
    eq(Move.next(7, Move.BEGUN, { here = true, marks = { 7 } }, 0, 900), "credit")
    eq(Move.next(7, Move.BEGUN, { here = false, marks = { 7 } }, 0, 900), "credit")
    eq(Move.next(7, Move.BEGUN, here, 0, 900), "cancel")
    eq(Move.next(7, Move.BEGUN, away, 899, 900), "wait")
    eq(Move.next(7, Move.BEGUN, away, 900, 900), "cancel")
    eq(Move.next(7, Move.OWED, here, 0, 900), "give")
    eq(Move.next(7, Move.OWED, away, 99999, 900), "wait")
    eq(Move.next(7, Move.OWED, { here = false, marks = { -7 } }, 0, 900), "close")
    eq(Move.next(7, Move.OWED, { here = true, marks = { 7 } }, 0, 900), "give", "paying is not getting")
    eq(Move.next(7, Move.DONE, here, 0, 900), "wait")
end)

test("stamps only go up, also when the clock goes back", function()
    local last = Move.stamp(0, 1000)
    local later = Move.stamp(last, 900)
    eq(later, last + 1)
    eq(Move.at(Move.stamp(later, 2000)), 2000)
end)

test("texts of players", function()
    eq(Wire.text("  Boat   fund ", 24), "Boat fund")
    eq(Wire.text("a\nb\0c", 24), "abc")
    eq(Wire.text("\u{202E}abc\u{200B}", 24), "abc")
    eq(Wire.text(("x"):rep(40), 24), ("x"):rep(24))
    eq(Wire.text("ค่าเรือ", 24), "ค่าเรือ")
    eq(Wire.text("\255\254", 24), nil)
    eq(Wire.text("   ", 24), nil)
    eq(Wire.text({}, 24), nil)
    eq(Wire.short("Sara Berg"), "Sara B.")
    eq(Wire.short("Sara"), "Sara")
    eq(Wire.short("เมย์ เกษม"), "เมย์ เก.")
end)

test("the config that comes with it has nothing to complain about", function()
    local said = {}
    local book = Book.new(Config, function(what, text)
        said[#said + 1] = what .. " " .. text
    end)
    eq(said, {})
    eq(book.kinds[1].name, "main")
    local on = 0
    for _, place in ipairs(Config.Places) do
        on = on + (place.enable == false and 0 or 1)
    end
    eq(#book.places, on)
    assert(#book.place("atm").points > 100)
    eq(#book.channel("atm").quick, 5)
end)

local function small(change)
    local config = {
        Accounts = { main = { prefix = "1" }, savings = { prefix = "2", create = { most = 1 } } },
        Channels = { desk = { screen = "branch", withdraw = { most = 100, fee = { flat = 5 } }, open = true } },
        Places = { { name = "one", channel = "desk", points = vector3(0.0, 0.0, 0.0) } }, Colors = { { name = "blue", hex = "#0000ff" } },
    }
    if change then
        change(config)
    end
    local said = {}
    return Book.new(config, function(what, text)
        said[#said + 1] = what .. " " .. text
    end), said
end

test("a kind that does not exist is reported wherever the goal has it", function()
    local _, said = small(function(config)
        config.Features = { goal = true }
        config.Channels.desk.features = { goal = { kinds = { "personel" } } }
    end)
    eq(#said, 1)
    assert(said[1]:find("goal.kinds has personel", 1, true), said[1])
end)

test("a place changes single fields of its channel", function()
    local book, said = small(function(config)
        config.Places[1].withdraw = { most = 50 }
        config.Places[1].open = false
        config.Places[2] = { name = "two", channel = "desk", points = vector3(0.0, 0.0, 0.0), withdraw = false }
    end)
    eq(said, {})
    eq(book.place("one").rules.withdraw, { most = 50, fee = { flat = 5, percent = 0 } })
    eq(book.place("one").rules.open, false)
    eq(book.place("two").rules.withdraw, nil)
    eq(book.place("two").rules.open, true)
end)

test("what is wrong in the config is left out and said", function()
    local book, said = small(function(config)
        config.Accounts.other = { prefix = "21" }
        config.Accounts.gold = { prefix = "3", create = { price = { account = "points", count = 5 } } }
        config.Places[2] = { name = "one", channel = "desk", points = vector3(0.0, 0.0, 0.0) }
        config.Places[3] = { name = "three", channel = "nope", points = vector3(0.0, 0.0, 0.0) }
        config.Places[4] = { name = "four", channel = "desk" }
        config.Places[5] = { name = "five", channel = "desk", points = vector3(0.0, 0.0, 0.0), colour = 1 }
    end)
    eq(#book.places, 2)
    eq(book.kind("savings"), nil)
    assert(book.kind("other"))
    eq(book.kind("gold").create, nil)
    eq(#said, 6, table.concat(said, "\n"))
end)

test("ATMs that were found", function()
    local book = small(function(config)
        config.Places[1].models = { "prop_atm_01" }
    end)
    local point = book.found("one", 4, 10.0, 0.0, 0.0)
    eq(point.index, Book.FOUND + 4)
    eq(book.found("one", 4, 10.0, 0.0, 0.0), nil)
    eq(book.found("gone", 5, 10.0, 0.0, 0.0), nil)
    assert(book.near(book.place("one"), 11.0, 0.0, 0.0, 3.0))
    eq(book.near(book.place("one"), 20.0, 0.0, 0.0, 3.0), nil)
end)

test("sql/raven_banking.sql makes the same tables as config.database.lua", function()
    local asked = {}
    Citizen = { CreateThreadNow = function(run) run() end, Await = function(waiting) return waiting.value end }
    promise = { new = function()
        return { resolve = function(self, value) self.value = value end }
    end }
    MySQL = { query = { await = function(query) asked[#asked + 1] = query return {} end } }
    load_module("raven_banking/config/config.database.lua")
    Config.DatabaseCreate()
    local text = __read("raven_banking/sql/raven_banking.sql")
    local function plain(value)
        return (value:gsub(";", " "):gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
    end
    eq(plain(text), plain(table.concat(asked, " ")))
end)

local function complaints()
    local said = {}
    return said, function(text, ...)
        said[#said + 1] = text:format(...)
    end
end

test("features: true, false and options, and what is off stays off below", function()
    local F = BankFeatures
    local said, say = complaints()
    local all = F.read(Config.Features, say)
    eq(said, {})
    eq({ #F.NAMES, all.gang, F.read({}, say).gang, F.read({ gang = true }, say).gang }, { 24, false, false, {} })
    eq({ all.salary, F.read({ salary = true }, say).salary }, { false, { short = "core", jobs = false } })
    eq(F.read({ salary = { short = "part", jobs = { "police" } } }, say).salary, { short = "part", jobs = { "police" } })
    eq(said, {})
    eq(F.read({ salary = { short = "half", jobs = "police" } }, (select(2, complaints()))).salary, { short = "core", jobs = false })
    eq({ all.admin, F.read({ admin = true }, say).admin }, { false, { freeze = true, looks = true, most = 25 } })
    eq({ all.card, all.pin, all.approve, all.payAll, all.schedule }, { false, false, false, false, false })
    eq(all.playerId, { distance = false, name = "short" })
    local some = F.read({ playerId = { distance = 10 }, share = false }, say)
    eq({ some.playerId.distance, some.playerId.name, some.share, some.agency }, { 10, "short", false, {} })
    local place = F.read({ share = true, playerId = { name = "full" }, freeze = false }, say, some)
    eq({ place.share, place.playerId.distance, place.playerId.name, place.freeze }, { false, 10, "full", false })
    eq(said, {})
    local wrong = F.read({ number = "yes", playerId = { distance = -1, name = "both", far = 1 }, robbery = true }, say)
    eq({ wrong.number, wrong.playerId.distance, wrong.playerId.name }, { false, false, "short" })
    eq(#said, 5)
end)

test("features: the ones that change how a bank is used are off until somebody turns them on", function()
    local F = BankFeatures
    local said, say = complaints()
    local bare = F.read({}, say)
    eq({ bare.card, bare.pin, bare.approve, bare.payAll, bare.schedule, bare.share }, { false, false, false, false, false, {} })
    eq({ bare.confirm, bare.favorites, bare.goal, bare.privacy, bare.slipItem }, { false, false, false, false, false }, "a config from before 1.6.0 stays as it was")
    eq(F.read({ confirm = true, favorites = true, goal = true, privacy = true, slipItem = true }, say).confirm, { from = 50000, with = "hold", seconds = 1.2, own = false })
    eq(said, {})
    local bad, tell = complaints()
    local wrong = F.read({ confirm = { from = 0, with = "voice", seconds = 9 }, favorites = { most = 0 }, goal = { kinds = "savings" }, privacy = { ask = "me" }, slipItem = { item = "", days = 0 } }, tell)
    eq({ wrong.confirm.with, wrong.favorites.most, wrong.goal.kinds, wrong.privacy.ask, wrong.slipItem.item }, { "hold", 20, false, "all", "bank_slip" })
    eq(#bad, 8)
    local on = F.read({ card = { items = "gold_card" }, pin = true, approve = { from = 100 }, payAll = { who = "duty" }, schedule = { daily = false } }, say)
    eq(on.card, { items = "gold_card" })
    eq(on.pin, { digits = 4, tries = 3, minutes = 15, must = false })
    eq(on.approve, { from = 100, hours = 24, split = true, shared = false, bosses = false, open = 5 })
    eq({ on.payAll.who, on.payAll.most, on.schedule.daily, on.schedule.weekly }, { "duty", 50000, false, true })
    local place = F.read({ pin = { digits = 6 } }, say, on)
    eq({ place.pin.digits, place.pin.tries, place.approve.from }, { 6, 3, 100 }, "a place that says nothing has what the server has")
    eq(F.read({ pin = true }, say, bare).pin, false, "off for the server is off everywhere")
    eq(said, {})
    F.read({ card = { items = {} }, pin = { digits = 3 }, payAll = { who = "nobody" } }, say)
    eq(#said, 3)
end)

test("search: what staff typed can be an id, a number or a part of one, or a name", function()
    local function read(value)
        return BankSearch.read(value, Wire.text)
    end
    for _, nothing in ipairs({ "", "   ", 5, {} }) do
        eq(read(nothing), nil)
    end
    eq(read(nil), nil)
    eq(read(" 12 "), { text = "12", id = 12 })
    eq(read("1234"), { text = "1234", id = 1234, digits = "1234" })
    eq(read("12-34").digits, "1234")
    eq(read("12-34").id, nil)
    eq(read("1234567").id, nil)
    local number = Number.make("110", 77)
    eq(read(Number.show(tonumber(number), Config.NumberFormat)).number, tonumber(number))
    eq(read("12345678901").digits, nil)
    eq(read("Omar 12"), { text = "Omar 12" })
    eq(BankSearch.jobs(Book.new(Config).kinds, "POLI"), { "job:police" })
    eq(BankSearch.jobs(Book.new(Config).kinds, "%"), {})
end)

test("office: dates of a transfer that repeats", function()
    local O = BankOffice
    local function at(year, month, day, hour)
        return os.time({ year = year, month = month, day = day, hour = hour or 12 })
    end
    local first = at(2026, 1, 31)
    eq(O.at(first, 3, 1), at(2026, 2, 28), "the 31st is the last day of a shorter month")
    eq(O.at(first, 3, 2), at(2026, 3, 31))
    eq(O.at(first, 3, 12), at(2027, 1, 31))
    eq(O.at(first, 1, 1), at(2026, 2, 1))
    eq(O.at(first, 2, 2), at(2026, 2, 14))
    eq(O.next(first, 3, first), at(2026, 2, 28))
    eq(O.next(first, 3, at(2026, 2, 28)), at(2026, 3, 31))
    eq(O.next(first, 3, at(2028, 2, 10)), at(2028, 2, 29), "years without the server are not paid one by one")
    eq(O.next(first, 1, at(2026, 2, 5, 11)), at(2026, 2, 5))
    eq(O.next(first, 2, at(2026, 2, 8)), at(2026, 2, 14))
    eq(O.next(first, 2, first - 5), first)
    for every = 1, 3 do
        local now = first
        for _ = 1, 400 do
            local due = O.next(first, every, now)
            assert(due > now and due - now <= (every == 3 and 31 or every == 2 and 7 or 1) * 86400 + 3600, ("%d: %d after %d"):format(every, due, now))
            now = due
        end
    end
end)

test("rights: a set with a mistake is left out, and a grade without one gets nothing", function()
    local R = BankRights
    local said, say = complaints()
    local list, sets = R.sets({ { name = "a", rights = { "see" } }, { name = "b", rights = { "steal" } }, { name = "a", rights = {} } }, say)
    eq({ #list, sets.a.rights, sets.b }, { 1, R.BIT.see })
    eq(#said, 2)
    local job = R.job("police", { grades = { [2] = "a", [5] = "gone" }, limits = { [2] = { once = "x" } } }, sets, say)
    eq({ job.at(1).rights, job.at(2).rights, job.at(4).rights, job.at(9).rights }, { 0, R.BIT.see, R.BIT.see, 0 })
    eq(job.at(3).once, 0, "a limit nobody can read takes nothing out")
    eq(R.has(job.give, "people"), false)
end)

test("rights: what a gang allows, and what is wrong in the config takes nothing out", function()
    local R = BankRights
    local said, say = complaints()
    local plain = R.gangs({}, say)
    eq({ plain.days, plain.rest, plain.types, plain.at(5) }, { 30, "leader", nil, {} })
    eq({ R.gangOf("gang:12"), R.gangOf("gang:x"), R.gangOf("job:police"), R.isGroup("job:police"), R.isGroup("char1:abc") }, { 12, nil, nil, true, false })
    eq(R.gang(plain, { rank = 2, type = "gang" }), nil)
    eq(R.gang(plain, { bill = true, rank = 2, type = "gang" }), { role = "gang", rights = 0, bill = true })
    eq(R.gang(plain, { see = true, out = true, rank = 1 }).rights, R.of({ "see", "history", "withdraw", "transfer" }))
    eq(said, {})
    local own = R.gangs({ limits = { [1] = {}, [3] = { once = 5 }, [4] = { day = "x" } }, types = { "gang" }, rest = 5, days = 0, share = true }, say)
    eq({ own.at(1).once, own.at(2).once, own.at(3).once, own.at(4).once, own.at(9).day }, { nil, nil, 5, nil, 0 })
    eq({ own.days, own.rest, #said }, { 30, false, 4 })
    eq(R.gang(own, { see = true, rank = 1, type = "family" }), nil)
end)

test("a kind for gangs: only one, and what belongs to other kinds is not used", function()
    local said, config = {}, {}
    local function say(what, text)
        said[#said + 1] = what .. " " .. text
    end
    for name, value in pairs(Config) do
        config[name] = value
    end
    config.Features = { gang = true }
    config.Accounts = { main = Config.Accounts.main, a = { enable = true, label = "A", prefix = "300", gangs = {}, share = {} }, b = { enable = true, label = "B", prefix = "301", gangs = {} } }
    local book = Book.new(config, say)
    eq({ book.gangs ~= nil, book.gangs.share, #book.kinds }, { true, nil, 2 })
    local all = table.concat(said, "\n")
    assert(all:find("belongs to the gang", 1, true) and all:find("has them already", 1, true), all)
    config.Accounts.a, config.Accounts.b, said = nil, nil, {}
    eq(Book.new(config, say).gangs, nil)
    all = table.concat(said, "\n")
    assert(all:find("gang needs a kind", 1, true), all)
end)

test("rights: who gives what to whom", function()
    local R = BankRights
    local owner, now = { role = "owner", rights = R.ALL }, 1000000
    eq(R.grant(owner, { rights = R.ALL, days = 2 }, nil, 0, now), { rights = R.ALL, once = 0, day = 0, till = now + 2 * 86400 })
    local boss = { role = "member", rights = R.ALL, once = 100, day = 300, till = now + 50 }
    eq(select(2, R.grant(boss, { rights = R.BIT.people }, nil, 0, now)), "too_much")
    eq(select(2, R.grant(boss, { rights = R.BIT.withdraw }, nil, 0, now)), "too_much_money")
    eq(select(2, R.grant(boss, { rights = R.BIT.withdraw, once = 100, day = 301 }, nil, 0, now)), "too_much_money")
    eq(R.grant(boss, { rights = R.BIT.withdraw, once = 100, day = 300, days = 9 }, nil, 0, now).till, now + 50, "never longer than they are in it themselves")
    eq(R.grant(boss, { rights = R.BIT.see }, nil, 0, now).rights, R.BIT.see)
    eq(select(2, R.grant(owner, { rights = R.BIT.see | R.BIT.deposit }, R.BIT.see, 0, now)), "too_much")
    for _, wrong in ipairs({ { rights = 0 }, { rights = 128 }, { rights = 1.5 }, { rights = 1, once = -1 }, { rights = 1, day = 0.5 }, { rights = 1, days = 9999 } }) do
        eq(select(2, R.grant(owner, wrong, nil, 0, now)), "refused")
    end
end)
