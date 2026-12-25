load_module("raven_billing/tests/hands.lua")

--@ Somebody pays the bill of somebody else through another script

local start, bill, ask, answerOf, open, recover, check = H.start, H.bill, H.ask, H.answerOf, H.open, H.recover, H.check

local function payFor(...)
    return { W.call(W.out.payFor, ...) }
end

local function answer(number)
    W.run(1000)
    return { answerOf(number) }
end

local function purse(id)
    return { W.players[id].cash, W.players[id].bank }
end

test("the money comes from the payer and the owner hears about it", function()
    start()
    local id, before = bill(300, { minutes = 60 }), W.total()
    W.said = {}
    eq(payFor(2, id, 100, "money"), { true, 100 })
    eq({ purse(1), purse(2) }, { { 1000, 3000 }, { 400, 500 } })
    eq(payFor(2, id, nil, "bank"), { true, 200 })
    eq({ W.bills[id].state, W.bills[id].paid, purse(2) }, { BillBill.PAID, 300, { 400, 300 } })
    local heard = 0
    for _, row in ipairs(W.said) do
        heard = heard + (row.to == 1 and row.key == "paid_for_you" and 1 or 0)
    end
    eq(heard, 2)
    check(before, "paid by somebody else")
end)

test("a reference pays once", function()
    start()
    local id, before = bill(300, { minutes = 60 }), W.total()
    eq(payFor(2, id, 100, "money", "m1"), { true, 100 })
    eq(payFor(2, id, 100, "money", "m1"), { true, 100 })
    eq(purse(2), { 400, 500 })
    eq(payFor(1, id, 100, "money", "m1"), { false, "ref_used" })
    eq(W.bills[id].paid, 100)
    check(before, "the same reference")
end)

test("what is refused moves nothing", function()
    start()
    local id, before = bill(300, { minutes = 60 }), W.total()
    eq(payFor(2, 999, nil, "money"), { false, "bill_gone" })
    eq(payFor(9, id, nil, "money"), { false, "offline" })
    eq(payFor(2, id, -5, "money"), { false, "bad_amount" })
    eq(payFor(2, id, nil, "1101"), { false, "account_gone" }, "the savings of the owner are not theirs")
    local big = bill(5000, { minutes = 60 })
    eq(payFor(2, big, nil, "money"), { false, "no_cash" })
    eq(purse(2), { 500, 500 })
    check(before, "refused")
    start(function(config)
        config.Features.pay = { others = false }
    end)
    eq(payFor(2, bill(300, { minutes = 60 }), nil, "money"), { false, "refused" })
end)

test("whoever owes money pays their own bills first", function()
    local function owing(others)
        start(function(config)
            config.Features.guard = { others = others }
        end)
        bill(800, { who = 2, minutes = 60 })
        return bill(300, { minutes = 60 })
    end
    local id = owing(true)
    eq(payFor(2, id, 201, "money"), { false, "owes_first", 800 })
    eq(purse(2), { 500, 500 })
    eq(payFor(2, id, 200, "money"), { true, 200 }, "what the debt does not need is free")
    eq(payFor(2, id, 1, "bank"), { false, "owes_first", 800 })
    eq(payFor(2, owing(false), 300, "money"), { true, 300 })
end)

test("two payments at once do not get around that", function()
    for gap = 0, 12 do
        start(function(config)
            config.Features.guard = { others = true }
        end)
        W.character("mali", 1000, 0)
        W.enter(3, "mali")
        W.run(3000)
        bill(800, { who = 2, minutes = 60 })
        local one, two = bill(150, { minutes = 60 }), bill(150, { who = 3, minutes = 60 })
        local before = W.total()
        for _, id in ipairs({ one, two }) do
            CreateThread(function()
                W.out.payFor(2, id, nil, "money")
            end)
            W.run(gap)
        end
        W.run(10 * 1000)
        eq({ W.bills[one].paid + W.bills[two].paid, purse(2) }, { 150, { 350, 500 } }, "gap " .. gap)
        eq(W.total(), before)
    end
end)

test("everybody gets back what they paid", function()
    start(function(config)
        config.Features.hold = { hours = 1 }
    end)
    local id, before = bill(900, { agency = "police", minutes = 600 }), W.total()
    eq(payFor(2, id, 400, "money"), { true, 400 })
    eq({ W.call(W.out.pay, 1, id, 500, "bank") }, { true, 500 })
    eq({ W.call(W.out.cancel, id, "no") }, { true, 900 })
    W.run(10 * 1000)
    eq({ purse(1), purse(2) }, { { 1000, 3000 }, { 100, 900 } })
    check(before, "cancelled")
end)

test("a payer who is away gets it when they come back", function()
    start()
    local id, before = bill(400, { minutes = 600 }), W.total()
    eq(payFor(2, id, 400, "money"), { true, 400 })
    W.quit(2)
    W.run(3000)
    eq({ W.call(W.out.cancel, id, "no") }, { true, 400 })
    W.run(10 * 1000)
    W.enter(2, "omar")
    W.run(10 * 1000)
    eq(purse(2), { 100, 900 })
    check(before, "the payer was away")
end)

test("the bill of somebody who is away can be paid", function()
    start()
    local id, before = bill(400, { minutes = 600 }), W.total()
    W.quit(1)
    W.run(3000)
    eq(payFor(2, id, 400, "money"), { true, 400 })
    eq(W.bills[id].state, BillBill.PAID)
    W.enter(1, "sara")
    W.run(10 * 1000)
    eq({ W.call(W.out.getDebt, 1) }, { 0 })
    check(before, "the owner was away")
end)

test("whoever paid a bill does not decide about it", function()
    start()
    open(1)
    local id = bill(400, { agency = "police", kind = "fine", minutes = 600 })
    eq(payFor(2, id, 100, "money"), { true, 100 })
    eq(answer(ask(1, "dispute", id, "I was not there")), { true })
    open(2, "office")
    eq(answer(ask(2, "judge", id, 3, 0, "Gone")), { false, "not_yourself", "error" })
    eq({ W.disputes[id].state, W.bills[id].state }, { BillDispute.OPEN, BillBill.OPEN })
end)

test("nor whoever pays while they decide", function()
    for _, verdict in ipairs({ 2, 3 }) do
        start()
        Config.Hooks.WillJudge = function()
            Wait(500)
        end
        open(1)
        local id = bill(400, { agency = "police", kind = "fine", minutes = 600 })
        eq(answer(ask(1, "dispute", id, "I was not there")), { true })
        open(2, "office")
        local number = ask(2, "judge", id, verdict, verdict == 2 and 50 or 0, "Less")
        W.run(100)
        eq(payFor(2, id, 100, "money"), { true, 100 })
        W.run(3000)
        eq({ answerOf(number) }, { false, "not_yourself", "error" })
        eq({ W.disputes[id].state, W.bills[id].amount, W.bills[id].paid }, { BillDispute.OPEN, 400, 100 })
    end
end)

test("a leader does not cancel a bill they paid, staff can", function()
    start()
    local id = bill(400, { agency = "police", kind = "fine", minutes = 600 })
    eq(payFor(2, id, 100, "money"), { true, 100 })
    W.said = {}
    W.commands.cancelbill(2, { tostring(id), "gone" })
    W.run(3000)
    eq(W.bills[id].state, BillBill.OPEN)
    W.commands.cancelbill(0, { tostring(id), "gone" })
    W.run(3000)
    eq(W.bills[id].state, BillBill.CANCELLED)
end)

test("the ledger is right after a restart", function()
    start()
    local id, before = bill(400, { minutes = 600 }), W.total()
    eq(payFor(2, id, 150, "bank"), { true, 150 })
    W.saveAll()
    recover()
    eq(W.bills[id].paid, 150)
    check(before, "a restart")
end)
