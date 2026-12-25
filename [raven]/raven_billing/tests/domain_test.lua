Config = nil
load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/row.lua")
for _, file in ipairs({ "general", "locale", "features", "agencies", "collect", "places" }) do
    if file == "places" then
        vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    end
    load_module("raven_billing/config/config." .. file .. ".lua")
end
for _, file in ipairs({ "bill", "split", "grace", "features", "wire", "issue", "book" }) do
    load_module("raven_billing/shared/domain/" .. file .. ".lua")
end

local Bill, Split, Grace, Issue, Wire, Features = BillBill, BillSplit, BillGrace, BillIssue, BillWire, BillFeatures

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end

--@ The book over the shipped config, with what the config says about its mistakes
local function read(change)
    local config, said = copy(Config), {}
    if change then
        change(config)
    end
    return BillBook.new(config, function(what, text)
        said[#said + 1] = what .. " " .. text
    end), said
end

test("fifty thousand random splits: nothing is lost and the minimum always stays", function()
    math.randomseed(20261224)
    local touched = 0
    for round = 1, 50000 do
        local places, all = {}, 0
        for i = 1, math.random(1, 4) do
            local have = math.random(4) == 1 and 0 or math.random(0, 10 ^ math.random(1, 9) // 1)
            places[i], all = { name = "p" .. i, have = have }, all + have
        end
        local bills, owed = {}, 0
        for i = 1, math.random(1, 6) do
            local amount = math.random(1, 10 ^ math.random(1, 8) // 1)
            local paid = math.random(0, amount)
            local held = math.random(0, amount - paid)
            bills[i], owed = { id = i, amount = amount, paid = paid, held = held }, owed + amount - paid - held
        end
        local keep = math.random(0, 5000)
        eq(Split.total(bills), owed)
        local taken, total = Split.take(places, owed, keep)
        local out, after = 0, {}
        for _, place in ipairs(places) do
            after[place.name] = place.have
        end
        for i, entry in ipairs(taken) do
            out, after[entry.name] = out + entry.amount, after[entry.name] - entry.amount
            assert(entry.amount > 0 and after[entry.name] >= 0, "round " .. round .. ": a place went below zero")
            for before = 1, i - 1 do
                assert(after[taken[before].name] == 0, "round " .. round .. ": the next place was touched before this one was empty")
            end
        end
        assert(out == total and total <= owed, "round " .. round .. ": more was taken than owed")
        assert(total == 0 or all - total >= keep, "round " .. round .. ": the minimum did not stay")
        assert(total == math.min(owed, math.max(0, all - keep)), "round " .. round .. ": it could have been more")
        local parts, left = Split.parts(bills, total)
        local sum = 0
        for i, part in ipairs(parts) do
            sum = sum + part.amount
            assert(part.amount > 0 and part.amount <= Split.owed(bills[part.bill]), "round " .. round .. ": a bill got too much")
            assert(i == #parts or part.amount == Split.owed(bills[part.bill]), "round " .. round .. ": the next bill came before this one was paid")
        end
        assert(sum == total and left == 0, "round " .. round .. ": the parts are not the sum")
        touched = touched + (total > 0 and 1 or 0)
    end
    assert(touched > 30000, "most rounds took something: " .. touched)
end)

test("the longest wait is paid first", function()
    local ids = {}
    for i, bill in ipairs(Split.sort({ { id = 3, due = 50 }, { id = 2, due = 90 }, { id = 1, due = 50 } })) do
        ids[i] = bill.id
    end
    eq(ids, { 1, 3, 2 })
end)

test("money may leave as long as the debt stays", function()
    eq({ Split.mayLeave(5000, 5000, 0), Split.mayLeave(5000, 1000, 4000), Split.mayLeave(5000, 1001, 4000) }, { true, true, false })
end)

test("the time that is left", function()
    eq({ Grace.due(600, 1000), Grace.left(1600, 1200), Grace.left(1600, 1700), Grace.over({ due = 10 }, 10), Grace.over({ due = 11 }, 10) }, { 1600, 400, 0, true, false })
end)

test("amounts", function()
    eq({ Bill.amount(1, 10), Bill.amount(10.0, 10) }, { 1, 10 })
    for _, wrong in ipairs({ 0, -1, 11, 1.5, 0 / 0, math.huge, -math.huge, "5", {}, true }) do
        eq(Bill.amount(wrong, 10), nil, tostring(wrong))
    end
end)

test("texts", function()
    eq(Bill.text("  a \n\t b  ", 20), "a b")
    eq(Bill.text("ab\u{202E}cd\u{200B}", 20), "abcd")
    eq(Bill.text("ขับเร็ว", 6), "ขับเร็")
    for _, wrong in ipairs({ "", "   ", "\u{200B}", "\xff\xfe", 5, {} }) do
        eq(Bill.text(wrong, 20), nil)
    end
    eq(Bill.text(("x"):rep(100), 20), nil, "far too long is not cut, it is refused")
    eq({ Bill.short("Sara Berg"), Bill.short("Sara"), Bill.short("ธีรภัทร วงศ์"), Bill.short("เมย์ เกษม") }, { "Sara B.", "Sara", "ธีรภัทร ว.", "เมย์ เก." })
end)

test("lines from the database", function()
    eq(Bill.lines({ { "speeding", 500 }, { false, 20.0, "Own" }, { "x" }, 5 }), { { "speeding", 500 }, { false, 20, "Own" } })
    eq(Bill.lines(nil), {})
end)

local book = read()
local police = book.agency("police")
local LIMITS <const> = { lines = 6, text = 60, most = 100000000 }

local function why(...)
    local lines, reason, extra, odd = Issue.lines(...)
    return { lines == nil, reason, extra or false, odd or false }
end

test("the shipped config has no mistakes", function()
    local _, said = read()
    eq(said, {})
end)

test("what a grade can write", function()
    eq({ Issue.most(police, 0), Issue.most(police, 1), Issue.most(police, 2), Issue.most(police, 9) }, { 5000, 5000, 50000, 200000 })
    eq(Issue.most({ grades = { [2] = 50 } }, 1), nil)
    eq({ Issue.reaches(false, 9), Issue.reaches(3, 2), Issue.reaches(3, 3), Issue.reaches(0, 0) }, { false, false, true, true })
    eq({ Issue.barred(police, { grade = 0, duty = true }), Issue.barred(police, { grade = 0, duty = false }) }, { nil, "off_duty" })
    eq(Issue.barred({ grades = {}, duty = false }, { grade = 5 }), "no_access")
end)

test("lines of a new bill", function()
    local lines, sum = Issue.lines(police, 3, { { 1, 800 }, { 3, 500 }, { 0, 200, " loud  music " } }, LIMITS)
    eq({ lines, sum }, { { { "speeding", 800 }, { "red_light", 500 }, { false, 200, "loud music" } }, 1500 })
    eq(why(police, 0, {}, LIMITS), { true, "no_reason", false, false })
    eq(why(police, 0, { { 1, 499 } }, LIMITS), { true, "too_little", 500, false })
    eq(why(police, 0, { { 1, 5001 } }, LIMITS), { true, "too_much", 5000, false })
    eq(why(police, 0, { { 1, 5000 }, { 3, 500 } }, LIMITS), { true, "grade_most", 5000, false })
    eq(why(police, 0, { { 0, 10, "own" } }, LIMITS), { true, "refused", false, true })
    eq(why(police, 3, { { 0, 10, " " } }, LIMITS), { true, "no_reason", false, false })
    eq(why(police, 0, { { 99, 10 } }, LIMITS), { true, "refused", false, true })
    eq(why(police, 0, { { 1, 500 }, { 1, 500 } }, LIMITS), { true, "refused", false, true })
    eq(why(police, 0, { { "1", 500 } }, LIMITS), { true, "refused", false, true })
    eq(why(police, 0, { { 1, 500.5 } }, LIMITS), { true, "bad_amount", false, false })
    eq(why(police, 0, "x", LIMITS), { true, "refused", false, true })
    eq(why(police, 0, { {}, {}, {}, {}, {}, {}, {} }, LIMITS), { true, "refused", false, true })
end)

test("too much in an hour", function()
    local now, rules = 100000, { again = 600, issuer = { count = 3, sum = 1000 }, target = { count = 2, sum = 500 } }
    local function bill(uid, issuer, amount, age, state, code)
        return { uid = uid, issuer = issuer, amount = amount, created = now - age, state = state or Bill.OPEN, lines = { { code or "x", amount } } }
    end
    local about = { uid = 1, issuer = 2, amount = 100, lines = { { "speeding", 100 } } }
    eq(Issue.tooMuch(now, {}, about, rules), nil)
    eq({ Issue.tooMuch(now, { bill(1, 9, 5, 60, nil, "speeding") }, about, rules) }, { "again", 9 })
    eq(Issue.tooMuch(now, { bill(1, 9, 5, 600, nil, "speeding") }, about, rules), nil)
    eq(Issue.tooMuch(now, { bill(1, 9, 5, 60, Bill.CANCELLED, "speeding") }, about, rules), nil)
    eq(Issue.tooMuch(now, { bill(3, 2, 1, 5), bill(4, 2, 1, 5), bill(5, 2, 1, 5) }, about, rules), "you_much")
    eq(Issue.tooMuch(now, { bill(3, 2, 901, 5) }, about, rules), "you_much")
    eq(Issue.tooMuch(now, { bill(1, 7, 1, 5), bill(1, 8, 1, 5) }, about, rules), "they_much")
    eq(Issue.tooMuch(now, { bill(1, 7, 401, 5) }, about, rules), "they_much")
    eq(Issue.tooMuch(now, { bill(1, 7, 401, 3600) }, about, rules), nil)
    local free = { again = 0, issuer = { count = 0, sum = 0 }, target = { count = 0, sum = 0 } }
    eq(Issue.tooMuch(now, { bill(1, 2, 10 ^ 9 // 1, 5, nil, "speeding") }, about, free), nil)
end)

test("mistakes in the config are said and do no harm", function()
    local broken, said = read(function(config)
        config.Agencies = {
            police = {
                kinds = { "fine", "admin" }, grades = { [0] = -5, x = 1, [1] = true }, colour = "red",
                templates = { { code = "a b" }, { code = "ok", min = 50, max = 10 }, { code = "ok" }, 5 },
            },
            empty = {}, off = { enable = false, nonsense = 1 }, wrong = 5,
        }
        config.Kinds.fine = { minutes = "ten" }
        config.Kinds.tax = {}
        config.Collect.keep = -1
        config.Collect.order = { "dirty" }
        config.Points = { { window = "shop" }, { window = "pad" }, { window = "bills", points = { x = 1, y = 2, z = 3 }, text = "Hi", size = 3 } }
        config.Limits.issuer = { count = "many" }
    end)
    local agency = broken.agency("police")
    eq({ agency.kinds, agency.grades, agency.custom, #agency.templates, agency.templates[1].min, agency.templates[1].max }, { { 1 }, { [1] = 0 }, false, 1, 50, 50 })
    eq({ broken.agency("off"), broken.agency("wrong"), broken.agency("empty").custom }, { nil, nil, 0 })
    eq({ broken.kinds[1].minutes, broken.collect.keep, broken.order, #broken.points, broken.points[1].name }, { 30, 2000, { "money", "bank" }, 1, "bills3" })
    local all = table.concat(said, "\n")
    for _, part in ipairs({
        "police kinds can only be", "police grades has to look like", "police does not know colour", "police template 1", "police template 3", "police template 4", "police has no account",
        "empty needs kinds", "empty needs grades", "wrong has to be a table", "Config.Kinds.fine minutes", "Config.Kinds does not know tax", "Config.Collect keep", "Config.Collect.order does not know dirty",
        "Config.Points 1 window", "Config.Points 2 needs points", "Config.Points 3 does not know size", "Config.Limits limits.issuer.count",
    }) do
        assert(all:find(part, 1, true), "nothing said about: " .. part .. "\n" .. all)
    end
    assert(not all:find("nonsense", 1, true), "an agency that is off is not read")
end)

test("terms of an agency go over the ones of the kind", function()
    local changed = read(function(config)
        config.Agencies.mechanic.minutes, config.Agencies.mechanic.accept = 5, false
        config.Agencies.police.accept = true
    end)
    eq({ changed.terms(2, changed.agency("mechanic")) }, { 300, false })
    eq({ changed.terms(2, changed.agency("ambulance")) }, { 1800, true })
    eq({ changed.terms(1, changed.agency("police")) }, { 600, false }, "a fine never asks")
    eq({ changed.terms(4) }, { 1800, false })
end)

test("switches", function()
    local said = {}
    local out = Features.read({ pay = false, hold = { hours = 0 }, guard = { vault = false, garage = true }, summary = 5, magic = true }, function(text, ...)
        said[#said + 1] = text:format(...)
    end)
    eq({ out.pay, out.hold.hours, out.guard.vault, out.guard.trunk, out.summary, out.collect.join }, { false, 48, false, true, false, true })
    eq(#said, 4)
    local off = read(function(config)
        config.Features.fine, config.Features.points = false, false
    end)
    eq({ off.writes(off.agency("police")), off.has(1), #off.points }, { {}, false, 0 })
end)

test("rows travel and come back the same", function()
    local row = { id = 5, kind = 1, amount = 100, paid = 0, state = 2, created = 9, lines = { { 1, 100 } }, held = 7 }
    eq(Wire.bills.unpackAll({ Wire.bills.pack(row) })[1], row)
    eq({ Wire.DOES.issue, Wire.READS.near, Wire.WINDOWS.pad }, { 5, 2, 2 })
end)
