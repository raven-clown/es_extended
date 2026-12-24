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
for _, file in ipairs({ "number", "limits", "move", "wire", "envelope", "features", "rights", "book" }) do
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
    eq(#F.NAMES, 11)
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
