load_module("raven_agency/tests/world.lua")

local ACCOUNT <const> = "job:ambulance"
local HOUR <const> = 3600

local function start(change, features)
    W.fresh()
    W.duty.ambulance = true
    W.character("kit", { job = "ambulance", grade = 1, name = "Kit Arden" })
    W.character("mara", { job = "ambulance", grade = 4, name = "Mara Holt" })
    W.character("noor", { job = "ambulance", grade = 3, name = "Noor Sand" })
    W.character("tess", { job = "ambulance", grade = 0, name = "Tess Orman" })
    W.character("anna", { name = "Anna Reed" })
    W.boot(function(config)
        config.Features.idle = false
        config.Features.pay = features == nil and true or features
        config.Duty.cooldown = 0
        config.Agencies.police.pay, config.Agencies.council.pay = false, false
        if change then
            change(config)
        end
    end)
    W.enter(1, "kit", 500.0)
    W.enter(2, "mara", 500.0)
    W.enter(3, "noor", 500.0)
end

local function fine()
    eq({ W.errors, W.flags, W.console }, { {}, {}, {} })
end

local function duty(id, on)
    W.setDuty(id, on)
    W.run(50)
end

local function case(id, more)
    local out = { id = id, at = os.time(), paid = 1000, about = "anna", crew = { { member = "kit", name = "Kit Arden", counts = true, seconds = 100 } } }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    W.work[#W.work + 1] = out
    return out
end

--@ To the Sunday of the epoch, a minute after the pay
local function sunday()
    local moment = os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 59, sec = 0 })
    W.seconds(moment - os.time() + 60)
end

local function got(name)
    return W.bank["main:" .. name] or 0
end

local function page(id, last)
    local out = W.ask(id, "pay", { last = last }, 1000)
    if out then
        local rows = {}
        for _, row in ipairs(AgencyWire.pay.unpackAll(out.rows)) do
            rows[row.name] = row
        end
        out.rows = rows
    end
    return out
end

--@ One hour of Kit and one of Mara, and one case. 1200 + 1800 for the hours, 600 + 350 for the case, and 10 percent off
local KIT <const>, MARA <const> = 1935, 1620

local function week()
    duty(1, true)
    duty(2, true)
    W.seconds(HOUR)
    duty(1, false)
    duty(2, false)
    case(1)
    W.seconds(1)
end

test("a week is paid at its end, also to somebody who is away", function()
    start()
    week()
    W.quit(2)
    sunday()
    eq({ got("kit"), got("mara"), W.bank[ACCOUNT] }, { KIT, MARA, 100000 - KIT - MARA })
    eq(#W.runs, 1)
    eq({ W.runs[1].started, W.runs[1].income, W.runs[1].cases, W.runs[1].over > 0 }, { W.runs[1].started, 1000, 1, true })
    eq(os.date("%H:%M:%S", W.runs[1].ended), "23:59:00")
    eq({ W.told(1), #W.told_all("paid") }, { "got_pay", 2 })
    W.seconds(7 * 86400)
    eq({ got("kit"), got("mara"), #W.runs }, { KIT, MARA, 2 })
    fine()
end)

test("an hour is paid by the rank it was worked with", function()
    start()
    duty(1, true)
    W.seconds(HOUR)
    W.setJob(1, "ambulance", 2)
    W.seconds(HOUR)
    W.setJob(1, "ambulance", 0)
    W.run(50)
    duty(1, false)
    local row = page(1).rows["Kit Arden"]
    eq({ row.seconds, row.salary }, { 2 * HOUR, 2700 })
    eq(W.saved("kit"), 2 * HOUR)
    fine()
end)

test("the hours that run right now are paid once, one half in each run", function()
    start(function(config)
        config.Pay.fund = 0
    end)
    duty(1, true)
    sunday()
    local first = W.runs[1].lines[1].seconds
    eq(first, W.runs[1].ended - W.shifts[1].started)
    W.seconds(HOUR)
    duty(1, false)
    W.seconds(7 * 86400)
    eq(W.runs[2].lines[1].seconds, HOUR + 60)
    eq(first + W.runs[2].lines[1].seconds, W.saved("kit"))
end)

test("somebody who was thrown out still gets what they earned", function()
    start()
    week()
    W.setJob(1, "unemployed", 0)
    W.run(100)
    sunday()
    eq(got("kit"), KIT)
end)

--@ What has to be true no matter when the power went
local function whole(name)
    eq({ got("kit"), got("mara"), W.bank[ACCOUNT] }, { KIT, MARA, 100000 - KIT - MARA }, name)
    eq(#W.runs, 1, name)
    for _, line in ipairs(W.runs[1].lines) do
        eq(line.state, AgencyPay.PAID, name)
    end
end

test("the bank, or whoever knows the work, does not answer: nothing is paid until they do", function()
    start()
    week()
    W.workDown = true
    sunday()
    eq({ #W.runs, got("kit") }, { 0, 0 })
    W.workDown, W.bankDown = nil, true
    W.seconds(60)
    eq({ #W.runs, got("kit") }, { 0, 0 })
    W.bankDown = nil
    W.seconds(60)
    whole("after it answered")
    eq(os.date("%H:%M:%S", W.runs[1].ended), "23:59:00")
    eq(#W.console, 1)
end)

test("the bank stops in the middle of a run", function()
    start()
    week()
    W.seconds(os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 58, sec = 50 }) - os.time())
    local real = Config.Bank.pay
    Config.Bank.pay = function(...)
        local how = real(...)
        W.bankDown = true
        return how
    end
    W.seconds(100)
    eq({ got("kit"), got("mara") }, { KIT, 0 })
    --@ What is on its way is neither lost nor in the next run
    eq(page(2).rows["Mara Holt"], nil)
    W.restart()
    W.bankDown = nil
    W.seconds(60)
    whole("after the bank was back")
end)

test("too little money: the same part for everybody, and the rest in the next run", function()
    start()
    week()
    W.bank[ACCOUNT] = 1000
    eq(page(2).part, 28)
    sunday()
    eq({ got("kit"), got("mara") }, { KIT * 1000 // (KIT + MARA), MARA * 1000 // (KIT + MARA) })
    W.bank[ACCOUNT] = 100000
    eq(page(1).rows["Kit Arden"].carried, KIT - got("kit"))
    W.seconds(7 * 86400)
    eq({ got("kit"), got("mara") }, { KIT, MARA })
    fine()
end)

test("somebody takes the money out in between: nothing below zero, and it comes later", function()
    start()
    week()
    local real = Config.Bank.pay
    Config.Bank.pay = function(...)
        W.bank[ACCOUNT] = 1700
        Config.Bank.pay = real
        return real(...)
    end
    sunday()
    eq({ got("kit"), got("mara"), W.bank[ACCOUNT] }, { 0, MARA, 1700 - MARA })
    W.bank[ACCOUNT] = 100000
    W.seconds(7 * 86400)
    eq({ got("kit"), got("mara") }, { KIT, MARA })
end)

test("a bill paid later, and one that is taken back", function()
    start(function(config)
        config.Pay.fund = 0
    end)
    local late, back = case(1, { paid = 0 }), case(2)
    W.run(100)
    sunday()
    eq(got("kit"), 350 + 950)
    late.paid, late.changed, back.paid, back.changed = 2000, os.time(), 0, os.time()
    W.seconds(1)
    eq(page(1).rows["Kit Arden"].share, 1200 - 600)
    W.seconds(7 * 86400)
    eq(got("kit"), 1300 + 600)
    W.seconds(14 * 86400)
    eq(got("kit"), 1900)
    fine()
end)

test("work that is written in the last moment of a run is in the next one, once", function()
    start()
    sunday()
    case(1, { at = W.runs[1].ended - 5 })
    W.seconds(7 * 86400)
    eq(got("kit"), 855)
    W.seconds(7 * 86400)
    eq(got("kit"), 855)
end)

test("what another resource says is looked at", function()
    start()
    W.work = {
        "text", { id = "x", at = 1 }, { id = 5, at = os.time(), paid = -5, crew = {} }, { id = 6, at = os.time(), paid = 1e15, crew = {} }, { id = 7, at = os.time(), paid = 10 },
        { id = 8, at = os.time(), paid = 100, crew = { { member = 5 }, "a", { member = "kit" } } }, { id = 8, at = os.time(), paid = 100, crew = { { member = "kit" } } },
    }
    for _, entry in ipairs(W.work) do
        if type(entry) == "table" then
            entry.at = os.time()
        end
    end
    local real = Config.Work
    Config.Work = function()
        return W.work
    end
    W.seconds(5)
    eq(page(1).rows["Kit Arden"].share, 60)
    Config.Work = real
    eq(#W.console, 1)
end)

test("a leader pays now, and a second press has nothing more to pay", function()
    start()
    week()
    eq(W.ask(1, "paynow", {}, 1000), false)
    eq({ W.told(1), #W.runs }, { "no_right", 0 })
    W.events["raven_agency:ask"](2, 7, AgencyWire.ASK.paynow, {})
    W.events["raven_agency:ask"](3, 7, AgencyWire.ASK.paynow, {})
    W.seconds(5)
    whole("two at once")
    eq({ W.told(3), W.told(2) }, { "no_pay", "got_pay" })
    eq(W.runs[1].by, "mara")
    sunday()
    eq({ got("kit"), #W.runs }, { KIT, 2 })
    fine()
end)

test("a leader who loses the rank while it is worked out pays nobody", function()
    start()
    week()
    W.slow = 200
    W.events["raven_agency:ask"](2, 7, AgencyWire.ASK.paynow, {})
    W.run(300)
    W.setJob(2, "ambulance", 0)
    W.seconds(20)
    eq({ #W.runs, W.told(2) }, { 0, "no_right" })
end)

test("a bonus and a deduction by hand", function()
    start(function(config)
        config.Pay.most.extra = 1000
    end)
    week()
    local n = AgencyPeople.number
    local function extra(id, name, amount, reason)
        local ok = W.ask(id, "extra", { n = n(name), amount = amount, reason = reason }, 1000)
        return ok and "ok" or W.told(id)
    end
    eq({ extra(2, "kit", 400, "Night shift"), extra(2, "kit", -100, "Lost a car"), extra(2, "tess", 5, "Welcome") }, { "ok", "ok", "ok" })
    eq({ extra(1, "tess", 5, "Welcome"), extra(3, "mara", 5, "Friend"), extra(2, "kit", 0, "Nothing"), extra(2, "kit", 1.5, "Half"), extra(2, "kit", 5, " "), extra(2, "kit", 701, "Too much"), extra(2, "kit", 2000, "Too much") },
        { "no_right", "too_high", "no_amount", "no_amount", "no_reason", "too_much", "too_much" })
    eq(#W.flags, 0)
    eq(extra(2, "mara", 100, "Myself"), "not_self")
    eq(#W.flags, 1)
    local row = page(1).rows["Kit Arden"]
    eq({ row.extra, row.total }, { 300, KIT + 300 })
    local slip = AgencyWire.extra.unpackAll(W.ask(1, "slip", { n = n("kit") }).rows)
    eq({ #slip, slip[1].amount, slip[1].reason, slip[2].by }, { 2, -100, "Lost a car", "Mara Holt" })
    eq(W.ask(1, "slip", { n = n("tess") }), false)
    sunday()
    eq({ got("kit"), got("tess") }, { KIT + 300, 5 })
    eq({ page(1).rows["Kit Arden"], #W.ask(1, "slip", { n = n("kit"), last = true }).rows, #W.ask(1, "slip", { n = n("kit") }).rows }, { nil, 2, 0 })
end)

test("two bonuses at once never go over the most", function()
    start(function(config)
        config.Pay.most.extra = 1000
    end)
    for _ = 1, 3 do
        W.events["raven_agency:ask"](2, 7, AgencyWire.ASK.extra, { n = AgencyPeople.number("kit"), amount = 400, reason = "Well done" })
    end
    W.seconds(3)
    eq({ page(1).rows["Kit Arden"].extra, W.told(2) }, { 800, "too_much" })
end)

test("a deduction makes nobody pay, what is left of it waits", function()
    start()
    week()
    W.call(W.out.addPay, "kit", -2000, { reason = "Broke the door" })
    sunday()
    eq(got("kit"), 0)
    eq(page(1).rows["Kit Arden"].carried, KIT - 2000)
    --@ Whoever left does not stay on the list for it
    W.setJob(1, "unemployed", 0)
    W.seconds(20)
    eq(page(2).rows["Kit Arden"], nil)
end)

test("other rules count from the next run on", function()
    start()
    week()
    eq(W.ask(1, "rules", { change = "share 0" }), false)
    eq(W.ask(2, "rules", { change = "share 101" }), false)
    eq(W.ask(2, "rules", { change = "share 0,s1 0,s4 5000" }, 1000), {})
    local now = page(2)
    eq({ now.rules, now.coming, now.rows["Kit Arden"].total }, { "", "s1 0,s4 5000,share 0", KIT })
    W.crash()
    W.enter(2, "mara", 500.0)
    sunday()
    eq(got("kit"), KIT)
    eq({ W.pay.ambulance.rules, W.pay.ambulance.coming }, { "s1 0,s4 5000,share 0" })
    W.enter(1, "kit", 500.0)
    duty(1, true)
    W.seconds(HOUR)
    duty(1, false)
    case(2)
    W.seconds(1)
    eq(page(1).rows["Kit Arden"].total, 315)
    local line = nil
    for _, entry in pairs(W.log) do
        line = entry.kind == AgencyWire.KIND.rules and entry or line
    end
    eq({ line.byName, line.reason }, { "Mara Holt", "share 60 0,s1 1200 0,s4 1800 5000" })
end)

test("a low rank only gets their own line", function()
    start()
    week()
    local own = page(1)
    eq({ own.all, own.income == nil, own.cases == nil, own.rows["Kit Arden"].total, own.rows["Mara Holt"] == nil }, { false, true, true, KIT, true })
    local all = page(2)
    eq({ all.all, all.income, all.cases, all.rows["Mara Holt"].pay, all.part, all.bank }, { true, 1000, 1, MARA, nil, true })
    fine()
end)

test("without a bank the sums are shown and nobody is paid", function()
    start()
    W.state.raven_banking = "missing"
    week()
    eq({ page(2).bank, page(2).rows["Kit Arden"].pay }, { false, KIT })
    sunday()
    eq({ got("kit"), #W.runs, W.runs[1].over > 0, W.runs[1].lines[1].state }, { 0, 1, true, AgencyPay.SHOWN })
    W.state.raven_banking = "started"
    W.seconds(7 * 86400)
    eq({ got("kit"), page(2, true).rows["Kit Arden"] }, { 0 })
    fine()
end)

test("the pay is off at first: no page, no run and no loop", function()
    start(nil, false)
    week()
    eq({ W.ask(2, "pay"), W.ask(2, "paynow"), W.ask(2, "extra", { n = AgencyPeople.number("kit"), amount = 5, reason = "Hello" }), W.ask(2, "rules", { change = "share 5" }) }, { false, false, false, false })
    eq({ W.call(W.out.payNow, "ambulance") }, { false, "not_now" })
    sunday()
    eq({ #W.runs, W.pay }, { 0, {} })
end)

test("time while the pay was off is not paid when it comes back", function()
    start()
    week()
    sunday()
    W.boot(function(config)
        config.Features.idle, config.Features.pay = false, false
    end)
    duty(1, true)
    W.seconds(5 * HOUR)
    duty(1, false)
    W.crash()
    W.boot(function(config)
        config.Features.idle, config.Features.pay = false, true
    end)
    W.seconds(7 * 86400)
    eq(got("kit"), KIT)
end)

test("options of the pay that are off refuse a player and not a script", function()
    start(nil, { now = false, extras = false, rules = false })
    week()
    eq({ W.ask(2, "paynow"), W.ask(2, "extra", { n = AgencyPeople.number("kit"), amount = 5, reason = "Hello" }), W.ask(2, "rules", { change = "share 5" }) }, { false, false, false })
    eq({ W.call(W.out.setPayRules, "ambulance", { fund = 0, salary = { [1] = 100 } }) }, { true })
    eq({ W.call(W.out.addPay, "kit", 65) }, { true })
    eq(W.call(W.out.getPay, "ambulance").lines[1].total, KIT + 65)
    eq({ W.call(W.out.payNow, "ambulance") }, { true })
    W.seconds(5)
    eq({ got("kit"), W.pay.ambulance.rules, W.call(W.out.getPay, "ambulance", true).lines[1].paid }, { KIT + 65, "fund 0,s1 100", true })
    eq({ W.call(W.out.payNow, "ambulance", { by = 99 }) }, { false, "nobody" })
end)

test("the console says that the framework pays as well, once", function()
    start()
    for _ = 1, 3 do
        W.fire("esx:onPaycheck", 1, 100, "ambulance")
        W.fire("esx:onPaycheck", 1, 100, "police")
        W.fire("esx:onPaycheck", 1, 0, "ambulance")
    end
    eq(#W.console, 1)
end)

test("a character that is gone is not asked for again", function()
    start()
    week()
    W.quit(1)
    W.users.kit = nil
    sunday()
    eq({ got("kit"), got("mara"), W.runs[1].over > 0 }, { 0, MARA, true })
    eq(page(2).rows["Kit Arden"], nil)
end)

test("somebody the bank never saw gets it with the next run", function()
    start()
    W.bank[ACCOUNT] = 100000
    W.strangers.kit = true
    week()
    sunday()
    eq({ got("kit"), got("mara") }, { 0, MARA })
    W.strangers.kit = nil
    W.seconds(7 * 86400)
    eq(got("kit"), KIT)
end)

test("the most by hand counts over the time of a run, no matter how often it is paid in between", function()
    start(function(config)
        config.Pay.most.extra = 1000
    end)
    W.bank[ACCOUNT] = 100000
    local function extra(amount)
        return W.ask(2, "extra", { n = AgencyPeople.number("kit"), amount = amount, reason = "Well done" }, 1000) and "ok" or W.told(2)
    end
    eq({ extra(math.mininteger), extra(math.mininteger + 1), extra(math.maxinteger), extra(-1e300), extra(0 / 0) }, { "too_much", "too_much", "too_much", "no_amount", "no_amount" })
    eq({ extra(1000), W.ask(2, "paynow", {}, 1000) ~= false }, { "ok", true })
    W.seconds(5)
    eq({ got("kit"), extra(1) }, { 1000, "too_much" })
    --@ Taking it off again gives no room for another one
    eq({ extra(-1000), extra(-1), extra(1000) }, { "ok", "too_much", "too_much" })
    sunday()
    eq({ extra(1000), extra(1) }, { "ok", "too_much" })
end)

test("a mistake inside whoever knows the work is not a missing export", function()
    start()
    week()
    W.workError = "@raven_ambulance/server/work.lua:9: No such export getBill in resource raven_billing"
    sunday()
    eq({ #W.runs, got("kit") }, { 0, 0 })
    W.workError = "No such export getWork in resource raven_ambulance"
    W.seconds(60)
    --@ An older version of it: only the hour
    eq({ #W.runs, got("kit") }, { 1, 1080 })
end)

test("an account the bank does not have is said once", function()
    start()
    W.bank[ACCOUNT] = nil
    week()
    sunday()
    eq({ W.runs[1].lines[1].state, #W.console }, { AgencyPay.SHOWN, 1 })
    W.seconds(7 * 86400)
    eq(#W.console, 1)
end)

test("the bank is gone for good in the middle of a run: one line nobody is sure of, the others wait for the next run", function()
    for _, gone in ipairs({ "resource", "account" }) do
        start()
        duty(3, true)
        week()
        duty(3, false)
        W.seconds(os.time({ year = 2026, month = 12, day = 27, hour = 23, min = 58, sec = 50 }) - os.time())
        local real, asked = Config.Bank.pay, 0
        Config.Bank.pay = function(...)
            asked = asked + 1
            if asked == 2 then
                if gone == "resource" then
                    W.state.raven_banking = "missing"
                else
                    W.bank[ACCOUNT] = nil
                end
            end
            return real(...)
        end
        W.seconds(100)
        local function states()
            local out = {}
            for i, line in ipairs(W.runs[1].lines) do
                out[i] = line.state
            end
            return out
        end
        eq(states(), { AgencyPay.PAID, AgencyPay.OPEN, AgencyPay.OPEN }, gone)
        W.seconds(86400)
        eq({ states(), W.runs[1].over > 0 }, { { AgencyPay.PAID, AgencyPay.LOST, AgencyPay.SHORT }, true }, gone)
        local third = W.runs[1].lines[3]
        W.state.raven_banking, W.bank[ACCOUNT] = "started", 100000
        W.seconds(7 * 86400)
        eq(got(third.member), third.pay, gone)
    end
end)

test("a bill that is older than what is kept does not count again", function()
    start(function(config)
        config.Pay.keep = 60
    end)
    local entry = case(1, { paid = 2000 })
    W.seconds(1)
    sunday()
    --@ A Saturday, so that the last run was six days ago
    W.seconds(os.time({ year = 2027, month = 2, day = 27, hour = 12 }) - os.time())
    entry.paid, entry.changed = 1000, os.time()
    W.seconds(20)
    local row = page(2).rows["Kit Arden"]
    eq(row ~= nil and row.share > 0, false)
end)
