load_module("raven_billing/tests/hands.lua")

--@ Instalments, and what happens after days without paying

local start, bill, ask, answerOf, open = H.start, H.bill, H.ask, H.answerOf, H.open
local HOUR <const> = 3600 * 1000
local DAY <const> = 24 * HOUR

local function answer(number)
    W.run(1000)
    return { answerOf(number) }
end

local function said(playerId, key)
    for _, row in ipairs(W.said) do
        if row.to == playerId and row.key == key then
            return row.args
        end
    end
end

local function money()
    return W.players[1].cash + W.players[1].bank
end

local function small(config)
    config.Features.plan = { least = 1000 }
end

--@ sara has nothing but what a test gives her
local function poor(change)
    start(change)
    W.bank[1101] = nil
    W.players[1].cash, W.players[1].bank = 0, 0
end

--@ Another day begins. A second of a test is one round over all debtors, so nobody waits for the whole of it
local function morrow(count)
    W.epoch = W.epoch + (count or 1) * 24 * 3600
    W.run(3000)
end

test("a large debt is paid in instalments, the first one now", function()
    start(small)
    open(1)
    local ids = { bill(1500), bill(900) }
    eq(answer(ask(1, "plan", 0, 1)), { false, "refused", "error" })
    eq(answer(ask(1, "plan", 0, 6)), { false, "refused", "error" })
    eq(answer(ask(1, "plan", 0, 2.5)), { false, "refused", "error" })
    eq(answer(ask(1, "plan", ids[2], 3)), { false, "plan_small", "error", 1000 })
    eq(answer(ask(1, "plan", 0, 4)), { true, 600 })
    eq(money(), 3400)
    eq(answer(ask(1, "plan", 0, 3)), { false, "plan_there", "error" })
    local plan = W.call(W.out.getPlan, 1)
    eq({ plan.left, plan.amount, plan.owed, plan.bills }, { 3, 600, 1800, ids })
    W.run(DAY - 10000)
    eq({ money(), W.call(W.out.getDebt, 1) }, { 3400, 1800 }, "the bills themselves wait")
    W.run(20 * 1000)
    eq(money(), 2800)
    W.run(DAY)
    eq(money(), 2200)
    W.bank[1101].balance = 0
    W.players[1].bank = W.players[1].bank + 5000
    W.run(DAY)
    eq({ money(), W.call(W.out.getDebt, 1), BillDebtors.of(1) }, { 6600, 0 })
    eq({ W.bills[ids[1]].state, W.bills[ids[2]].state }, { BillBill.PAID, BillBill.PAID })
end)

test("one that can not be paid ends it, everything is due", function()
    start(small)
    open(1)
    W.bank[1101] = nil
    local id = bill(4000)
    eq(answer(ask(1, "plan", id, 2)), { true, 2000 })
    W.players[1].cash, W.players[1].bank = 0, 2500
    W.run(DAY + 20 * 1000)
    eq({ W.bills[id].paid, money(), W.bills[id].plan }, { 2500, 2000, false })
    eq(said(1, "plan_ended"), {})
    W.earn(1, "bank", 300)
    W.run(20 * 1000)
    eq({ W.bills[id].paid, money() }, { 2800, 2000 }, "and is taken like before")
end)

test("a problem of the server ends no instalments, the missed one is spread over the others", function()
    local function planned()
        start(small)
        open(1)
        local id = bill(4000, { minutes = 600 })
        eq(answer(ask(1, "plan", 0, 4)), { true, 1000 })
        W.players[1].bank = 100000
        local who = W.people[W.bills[id].uid]
        who.plan_next, BillDebtors.of(1).plan.next = os.time(), os.time()
        return id, who
    end
    local function goes_on(id, who, what)
        eq({ W.bills[id].paid, W.bills[id].plan, who.plan_left }, { 1000, true, 2 }, what)
        eq(said(1, "plan_ended"), nil, what)
        W.run(DAY + 20000)
        eq({ W.bills[id].paid, who.plan_left }, { 2500, 1 }, what .. ", a day later")
    end

    local id, who = planned()
    W.bank[1101].balance = 0
    local begin, count = Config.DatabaseBegin, 0
    Config.DatabaseBegin = function(...)
        count = count + 1
        if count == 1 then
            Wait(5)
            return false
        end
        return begin(...)
    end
    W.run(20 * 1000)
    goes_on(id, who, "the payment could not be written")

    id, who = planned()
    local step = Config.DatabasePlanStep
    Config.DatabasePlanStep = function(...)
        local ok = step(...)
        W.quit(1)
        return ok
    end
    W.run(5000)
    Config.DatabasePlanStep = step
    W.enter(1, "sara")
    W.run(20 * 1000)
    goes_on(id, who, "they left in that moment")

    id, who = planned()
    W.players[1].cash, W.players[1].bank, W.bank[1101].balance = 0, 0, 50000
    local accounts, asked = Config.Bank.accounts, 0
    Config.Bank.accounts = function(...)
        asked = asked + 1
        if asked == 1 then
            error("no answer")
        end
        return accounts(...)
    end
    W.run(20 * 1000)
    goes_on(id, who, "the bank gave no answer")
end)

test("midnight is not the same second for everybody", function()
    local at = os.time({ year = 2026, month = 12, day = 25, hour = 0 })
    local first, all = 0, 0
    for uid = 1, 6000 do
        first = first + (BillPenalty.day(at, uid) == 20261225 and 1 or 0)
        all = all + (BillPenalty.day(at + 600, uid) == 20261225 and 1 or 0)
    end
    eq({ first, all }, { 10, 6000 })
end)

test("days away do not pile up instalments, and a crash in between takes none twice", function()
    start(small)
    open(1)
    local id = bill(4000)
    ask(1, "plan", id, 4)
    W.run(3000)
    W.quit(1)
    morrow(9)
    W.enter(1, "sara")
    W.run(20 * 1000)
    eq({ W.bills[id].paid, W.people[W.bills[id].uid].plan_left }, { 2000, 2 }, "one of them")
    W.saveAll()
    H.recover()
    eq({ W.bills[id].paid, W.call(W.out.getPlan, 1).left }, { 2000, 2 })
end)

test("paying by hand or a cheaper bill makes the next ones smaller", function()
    start(small)
    open(1)
    local id = bill(3000, { agency = "police", kind = "fine" })
    ask(1, "plan", id, 3)
    W.run(3000)
    eq(answer(ask(1, "pay", id, 500)), { true, 500 })
    eq(W.call(W.out.getPlan, 1).amount, 750)
    ask(1, "dispute", id, "No")
    W.run(1000)
    eq({ W.call(W.out.judge, id, "lower", 1700, "") }, { true, 0 })
    eq(W.call(W.out.getPlan, 1).amount, 100)
end)

test("not enough for the first one starts nothing", function()
    poor(small)
    open(1)
    local id = bill(4000)
    eq(answer(ask(1, "plan", id, 2)), { false, "no_money", "error" })
    eq({ W.bills[id].plan, W.call(W.out.getPlan, 1) }, { false })
end)

test("when the instalments can not be written the money still counts", function()
    start(small)
    open(1)
    local id, plan = bill(4000), Config.DatabasePlan
    Config.DatabasePlan = function()
        return false
    end
    eq(answer(ask(1, "plan", id, 2)), { false, "plan_unsaved", "error" })
    Config.DatabasePlan = plan
    W.run(20 * 1000)
    eq({ W.bills[id].paid, W.call(W.out.getPlan, 1) }, { 2000 })
end)

test("a new bill beside the instalments is due on its own time", function()
    start(small)
    open(1)
    local id = bill(3000)
    ask(1, "plan", id, 3)
    W.run(3000)
    local other = bill(200, { minutes = 1 })
    W.run(70 * 1000)
    eq({ W.bills[other].paid, W.bills[id].paid }, { 200, 1000 })
end)

test("only days in the game with an overdue bill count, each one once", function()
    poor()
    local id = bill(500, { minutes = 0 })
    W.run(5000)
    local who = W.people[W.bills[id].uid]
    eq(who.day, 0, "a minute has to pass")
    W.run(60 * 1000)
    eq({ who.days, who.day > 0 }, { 0, true })
    morrow()
    morrow()
    eq(who.days, 2)
    W.quit(1)
    morrow(5)
    W.enter(1, "sara")
    W.run(70 * 1000)
    eq({ who.days, BillDebtors.of(1).days }, { 3, 3 }, "one for coming back")
    W.earn(1, "bank", 5000)
    W.run(20 * 1000)
    eq(W.bills[id].state, BillBill.PAID)
    bill(100)
    eq({ who.days, who.day }, { 0, 0 }, "a new bill starts anew")
end)

test("every day costs more, up to the most, and not while it is disputed", function()
    poor(function(config)
        config.Features.late = { percent = 20, most = 50 }
        config.Features.dispute = { kinds = { "script" } }
    end)
    open(1)
    local id, other = bill(1000, { minutes = 0 }), bill(500, { minutes = 0 })
    ask(1, "dispute", other, "No")
    W.run(70 * 1000)
    local amounts = {}
    for i = 1, 4 do
        morrow()
        amounts[i] = W.bills[id].amount
    end
    eq(amounts, { 1200, 1400, 1500, 1500 })
    eq({ W.bills[other].amount, W.bills[id].fee, BillDebtors.of(1).bills[id].amount }, { 500, 500, 1500 })
    eq(said(1, "late_fee"), { 200 })
end)

test("no vehicle and no trade after days, and why", function()
    poor(function(config)
        config.Features.garage, config.Features.shops = { days = 1, amount = 400 }, { days = 2, only = { "weapons" } }
    end)
    local id = bill(500, { minutes = 0 })
    W.run(70 * 1000)
    eq({ W.out.isBlocked(1, "garage") }, { false })
    morrow()
    eq({ W.out.isBlocked(1, "garage") }, { true, "You owe $500 for 1 days. No vehicle until your bills are paid" })
    eq({ W.out.isBlocked(1, "shops", "weapons"), W.out.isBlocked(2, "garage"), W.out.isBlocked(9, "garage") }, { false, false, false })
    W.hire(1, "ambulance", 0)
    eq({ W.out.isBlocked(1, "garage") }, { false }, "on duty for an agency")
    morrow()
    eq({ W.out.isBlocked(1, "shops", "weapons"), W.out.isBlocked(1, "shops", "food") }, { true, false })
    eq((W.call(W.out.cancel, id, "no")), true)
    eq({ W.out.isBlocked(1, "shops", "weapons") }, { false })
end)

test("coming back does not open the garage, not even for a moment", function()
    poor(function(config)
        config.Features.garage, config.Features.shops = { days = 1 }, { days = 1 }
    end)
    bill(500, { minutes = 0 })
    W.run(70 * 1000)
    morrow()
    W.quit(1)
    W.run(1000)
    W.enter(1, "sara")
    for moment = 0, 80 do
        eq({ (W.out.isBlocked(1, "garage")), (W.out.isBlocked(1, "shops", "food")) }, { true, true }, "moment " .. moment)
        W.run(100)
    end
    eq((W.out.isBlocked(1, "garage")), true)
end)

test("instalments end the days and the penalties", function()
    poor(function(config)
        small(config)
        config.Features.garage = { days = 1 }
    end)
    open(1)
    bill(3000, { minutes = 0 })
    W.run(70 * 1000)
    morrow()
    eq((W.out.isBlocked(1, "garage")), true)
    W.players[1].bank = 1000
    eq(answer(ask(1, "plan", 0, 3)), { true, 1000 })
    W.run(3000)
    eq({ W.out.isBlocked(1, "garage"), W.people[1].days }, { false, 0 })
end)

test("the agency on duty hears that somebody came who does not pay", function()
    poor(function(config)
        config.Features.arrive = { days = 1 }
    end)
    bill(500, { agency = "police", minutes = 0 })
    W.run(70 * 1000)
    morrow()
    W.quit(1)
    W.run(1000)
    W.enter(1, "sara")
    W.run(20 * 1000)
    eq(said(2, "debtor_here"), { "sara Berg", 500, 1 })
    W.said = {}
    W.hire(2, "police", 4, false)
    W.quit(1)
    W.run(1000)
    W.enter(1, "sara")
    W.run(20 * 1000)
    eq(said(2, "debtor_here"), nil, "not off duty")
end)

test("a day the database could not write is counted when it is back", function()
    poor()
    local id = bill(500, { minutes = 0 })
    W.run(70 * 1000)
    local day = Config.DatabaseDay
    Config.DatabaseDay = function()
        return false
    end
    morrow()
    W.run(40 * 1000)
    eq(W.people[W.bills[id].uid].days, 0)
    Config.DatabaseDay = day
    W.run(40 * 1000)
    eq({ W.people[W.bills[id].uid].days, BillDebtors.of(1).days }, { 1, 1 })
end)

test("without a feature that needs them no days are counted", function()
    poor(function(config)
        config.Features.debtors = false
    end)
    local id = bill(500, { minutes = 0 })
    W.run(70 * 1000)
    morrow(2)
    eq(W.people[W.bills[id].uid].day, 0)
end)
