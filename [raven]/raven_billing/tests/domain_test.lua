Config = nil
load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/row.lua")
for _, file in ipairs({ "general", "locale", "features", "agencies", "collect", "places" }) do
    if file == "places" then
        vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    end
    load_module("raven_billing/config/config." .. file .. ".lua")
end
for _, file in ipairs({ "bill", "split", "grace", "dispute", "plan", "penalty", "features", "channels", "wire", "issue", "book" }) do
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

test("what a config of an older version does not name stays off", function()
    local out = Features.read({}, function() end)
    eq({ out.dispute, out.plan, out.office, out.debtors, out.garage, out.shops, out.arrive, out.late }, { false, false, false, false, false, false, false, false })
    out = Features.read({ garage = true, late = { percent = 10 }, plan = true }, function() end)
    eq({ out.garage, out.late, out.plan }, { { days = 3, amount = 0, duty = true }, { percent = 10, most = 50 }, { least = 50000, most = 5, hours = 24 } })
end)

test("disputes and instalments fit to the rest of the config", function()
    local book, said = read(function(config)
        config.Features.hold, config.Features.dispute = { hours = 10 }, { hours = 30, kinds = { "fine", "tax" } }
        config.Features.collect = false
        config.Agencies.police.judge, config.Agencies.police.office = nil, "boss"
    end)
    eq({ book.features.hold.hours, book.features.dispute.kinds, book.features.plan }, { 30, { true }, false })
    local police = book.agency("police")
    eq({ police.judge, police.office }, { police.cancel, false })
    local all = table.concat(said, "\n")
    for _, part in ipairs({ "dispute.kinds does not know tax", "hold.hours is shorter", "plan needs collect" }) do
        assert(all:find(part, 1, true), "nothing said about: " .. part .. "\n" .. all)
    end
end)

test("how long a bill can be disputed", function()
    local rules = { hours = 2, kinds = { [1] = true } }
    local function left(change)
        local bill = { kind = 1, state = Bill.OPEN, seen = 19000 }
        for k, v in pairs(change) do
            bill[k] = v
        end
        return BillDispute.left(bill, 20000, rules)
    end
    eq({ left({}), left({ seen = 0 }), left({ state = Bill.PAID }) }, { 6200, 7200, 6200 })
    eq({ left({ seen = 12800 }) or "none", left({ seen = 12801 }), left({ kind = 2 }) or "none", left({ fight = 2 }) or "none", left({ state = Bill.CANCELLED }) or "none", left({ state = Bill.ASKED }) or "none" },
        { "none", 1, "none", "none", "none", "none" })
    eq(BillDispute.left({ kind = 1, state = Bill.OPEN }, 20000, false), nil)
end)

test("nobody decides about their own bill", function()
    local about, judge = { uid = 1, issuer = 2, agency = 5 }, { uid = 3, agency = 5, grade = 4 }
    local barred = BillDispute.barred
    eq(barred(about, judge, 4), nil)
    eq({ barred(about, judge, 5), barred(about, judge, false), barred(about, { uid = 3, agency = 6, grade = 9 }, 0) }, { "no_access", "no_access", "not_your_agency" })
    eq({ barred(about, { uid = 2, agency = 5, grade = 9 }, 0), barred(about, { uid = 1, agency = 5, grade = 9 }, 0) }, { "judge_own", "not_yourself" })
    eq(barred({ uid = 1, issuer = 2, agency = 5, passed = true }, judge, 0), "dispute_passed")
    about.passed = true
    eq({ barred(about, { uid = 2, agency = 5, grade = 9 }, 0), barred(about, { uid = 1, agency = 5, grade = 9 }, 0) }, { "judge_own", "not_yourself" }, "before the time")
    eq({ barred(about, { staff = true, uid = 1 }, false), barred(about, { staff = true, uid = 2 }, false) }, { "not_yourself", "judge_own" })
    eq({ barred(about, { staff = true, uid = 3 }, false), barred(about, { staff = true }, false) }, {})
    local own = BillDispute.own
    eq({ own(about, 1), own(about, 2), own({ uid = 2, issuer = 2 }, 2) }, { "not_yourself", "judge_own", "judge_own" })
    eq({ own({ uid = 1, issuer = 0 }, 3), own({ uid = 1, issuer = 0 }, 0), own({ uid = 1, issuer = 0 }, nil), own(about, 3) }, {}, "a script wrote it")
end)

test("twenty thousand random cuts: exactly the sum goes back, what still waits here first", function()
    math.randomseed(20261225)
    for _ = 1, 20000 do
        local parts, all, here = {}, 0, 0
        for i = 1, math.random(0, 6) do
            local amount, out = math.random(1, 9000), math.random(2) == 1
            parts[i], all, here = { payment = i, amount = amount, out = out }, all + amount, here + (out and 0 or amount)
        end
        local sum = math.random(0, all + 50)
        local cuts, claw = BillDispute.cuts(parts, sum)
        if sum > all then
            eq(cuts, nil)
        else
            local cut, seen = 0, {}
            for _, row in ipairs(cuts) do
                local part = parts[row.payment]
                assert(not seen[row.payment] and row.amount > 0 and row.amount <= part.amount)
                eq(row.all, row.amount == part.amount)
                cut, seen[row.payment] = cut + row.amount, true
            end
            eq({ cut, claw }, { sum, math.max(0, sum - here) })
        end
    end
end)

test("twenty thousand random refunds: everybody gets what they paid, the rest is for the owner", function()
    math.randomseed(20261226)
    for _ = 1, 20000 do
        local from, all, paid = {}, 0, {}
        for i = 1, math.random(0, 6) do
            local uid, amount = math.random(1, 4), math.random(0, 9000)
            from[i], all, paid[uid] = { uid = uid, amount = amount }, all + amount, (paid[uid] or 0) + amount
        end
        local sum = all + math.random(-50, 50)
        local back = Split.back(from, 1, sum)
        if sum < all then
            eq(back, nil)
        else
            local total, seen = 0, {}
            for _, row in ipairs(back) do
                assert(not seen[row.uid] and row.sum > 0)
                seen[row.uid], total = true, total + row.sum
                eq(row.sum, (paid[row.uid] or 0) + (row.uid == 1 and sum - all or 0))
            end
            eq(total, sum)
        end
    end
end)

test("some of the money is theirs", function()
    local parts = { { uid = 4 }, { uid = 7 } }
    eq({ BillDispute.paidBy(parts, 7), BillDispute.paidBy(parts, 5), BillDispute.paidBy(parts, nil), BillDispute.paidBy(nil, 7) }, { true, false, false, false })
    eq({ BillDispute.barred({ uid = 1, issuer = 2, agency = 5, parts = parts }, { uid = 7, staff = true }, false) }, { "not_yourself" })
end)

test("a channel never does more than the switches", function()
    local function channels(raw, change)
        local features, said = Features.read(copy(Config.Features), function() end), {}
        if change then
            change(features)
        end
        return BillChannels.read(raw, features, function(what, text)
            said[#said + 1] = what .. " " .. text
        end), said
    end
    local shipped = {}
    load_module("raven_billing/config/config.channels.lua")
    shipped = Config.Channels
    local out, said = channels(shipped)
    eq({ said, out.phone.pay, out.phone.plan, out.phone.dispute }, { {}, { part = true, all = true, choose = true, others = true }, true, true })
    out = channels(shipped, function(features)
        features.pay.others, features.pay.part, features.dispute, features.plan, features.history = false, false, false, false, false
    end)
    eq(out.phone, { bills = true, history = false, sources = true, answer = true, dispute = false, plan = false, pay = { part = false, all = true, choose = true, others = false } })
    out = channels(shipped, function(features)
        features.pay = false
    end)
    eq({ out.phone.pay, out.phone.plan }, { false, false })
    eq(channels(shipped, function(features)
        features.channels = false
    end), {})
    out, said = channels({ tablet = { bills = true, pay = { others = false } }, off = false, kiosk = {}, bad = 5, odd = { bills = "yes", magic = true, pay = { tip = true } } })
    eq({ out.tablet.pay, out.off, out.bad }, { { part = true, all = true, choose = true, others = false } })
    eq(out.kiosk, { bills = false, history = false, sources = false, answer = false, dispute = false, plan = false, pay = false })
    eq({ out.odd.bills, #said }, { false, 4 })
end)

test("instalments always end at nothing, whatever is paid in between", function()
    local rules = { least = 1000, most = 5 }
    eq({ BillPlan.barred(1000, 2, rules), BillPlan.barred(1001, 1, rules), BillPlan.barred(1001, 6, rules), BillPlan.barred(1001, 2.0, rules), BillPlan.barred(1001, "2", rules) },
        { "plan_small", "refused", "refused", "refused", "refused" })
    eq(BillPlan.barred(1001, 5, rules), nil)
    for _ = 1, 20000 do
        local owed, count, last = math.random(1001, 10 ^ math.random(4, 11) // 1), math.random(2, 30), math.huge
        for left = count, 1, -1 do
            local part = BillPlan.part(owed, left)
            assert(part >= 0 and part <= owed and part <= last)
            owed, last = owed - part, part
            if math.random(5) == 1 then
                owed = owed - math.random(0, owed)
            end
        end
        eq(owed, 0)
    end
end)

test("days, limits and the fee of a late bill", function()
    eq(BillPenalty.day(os.time({ year = 2026, month = 12, day = 5, hour = 12 })), 20261205)
    local rule = { days = 3, amount = 500 }
    eq({ BillPenalty.on(rule, 3, 500), BillPenalty.on(rule, 2, 500), BillPenalty.on(rule, 3, 499), BillPenalty.on(false, 9, 999), BillPenalty.on({ days = 0, amount = 0 }, 0, 0) }, { true, false, false, false, false })
    local bill, late = { amount = 1010, fee = 0 }, { percent = 20, most = 50 }
    for _ = 1, 10 do
        local more = BillPenalty.fee(bill, late)
        bill.amount, bill.fee = bill.amount + more, bill.fee + more
    end
    eq({ bill.fee, bill.amount }, { 505, 1515 })
end)

test("rows travel and come back the same", function()
    local row = { id = 5, kind = 1, amount = 100, paid = 0, state = 2, created = 9, lines = { { 1, 100 } }, held = 7 }
    eq(Wire.bills.unpackAll({ Wire.bills.pack(row) })[1], row)
    eq({ Wire.DOES.issue, Wire.READS.near, Wire.WINDOWS.pad }, { 5, 2, 2 })
end)
