load_module("raven_billing/tests/hands.lua")

--@ Money never gets lost and is never taken twice: the power goes out at every single step, the database fails at every single step,
--@ players leave in the middle and pay while the server collects

local start, bill, ask, answerOf, open, payout, recover, check = H.start, H.bill, H.ask, H.answerOf, H.open, H.payout, H.recover, H.check

local HOUR <const> = 3600 * 1000
local KEEP <const> = 2000

--@ What can happen to money. setup prepares it, run does it
local OPS <const> = {
    {
        "paying a bill from cash", setup = function()
            return { bill(700) }
        end, run = function(ids)
            ask(1, "pay", ids[1], nil, 1)
        end,
    },
    {
        "paying a part from the main account", setup = function()
            return { bill(700) }
        end, run = function(ids)
            ask(1, "pay", ids[1], 300, 2)
        end,
    },
    {
        "paying three bills from everywhere", setup = function()
            return { bill(700), bill(900), bill(1200) }
        end, run = function()
            ask(1, "payAll")
        end,
    },
    {
        "paying from savings", setup = function()
            return { bill(700) }
        end, run = function(ids)
            ask(1, "pay", ids[1], nil, "1101")
        end,
    },
    {
        "the server collects", setup = function()
            return {}
        end, run = function()
            CreateThread(function()
                W.out.create(1, { amount = 3500, reason = "Test", minutes = 0 })
            end)
        end,
    },
    {
        "cancelling with the money still here", setup = function()
            local id = bill(700, { agency = "police" })
            ask(1, "pay", id)
            W.run(3000)
            return { id }
        end, run = function(ids)
            CreateThread(function()
                W.out.cancel(ids[1], "Wrong person")
            end)
        end,
    },
    {
        "cancelling after the agency has it", setup = function()
            local id = bill(700, { agency = "police" })
            ask(1, "pay", id)
            W.run(3000)
            W.run(2 * HOUR)
            eq(W.bank["job:police"].balance, 700)
            open(1)
            return { id }
        end, run = function(ids)
            CreateThread(function()
                W.out.cancel(ids[1], "Wrong person")
            end)
        end,
    },
    {
        "money goes on to the agency", setup = function()
            local id = bill(700, { agency = "police" })
            ask(1, "pay", id)
            W.run(3000)
            for _, row in pairs(W.bills) do
                row.seen = row.seen - 2 * 3600
            end
            return { id }
        end, run = function()
            payout()
        end,
    },
}

local function prepare(op)
    start(function(config)
        config.Features.hold = { hours = 1 }
    end)
    open(1)
    return op.setup()
end

for _, op in ipairs(OPS) do
    test("no crash: " .. op[1], function()
        local ids = prepare(op)
        local before = W.total()
        op.run(ids)
        W.run(10 * 1000)
        check(before, op[1])
    end)

    test("a crash at every step: " .. op[1], function()
        local step, crashed = 0, 0
        repeat
            step = step + 1
            local ids = prepare(op)
            W.saveAll()
            local before = W.total()
            W.steps, W.crashAt = 0, step
            op.run(ids)
            W.run(10 * 1000)
            local down = W.down
            if down then
                crashed = crashed + 1
                recover()
            end
            check(before, ("%s, step %d"):format(op[1], step))
        until not down
        assert(crashed >= 4, "there were steps to crash at: " .. crashed)
    end)

    for _, how in ipairs({ "before", "after" }) do
        test(("the database fails %s every write: %s"):format(how, op[1]), function()
            for step = 1, 80 do
                local ids = prepare(op)
                local before = W.total()
                W.steps, W.failAt, W.failHow = 0, step, how
                op.run(ids)
                W.run(400 * 1000)
                local reached = W.steps >= step
                check(before, ("%s, step %d"):format(op[1], step))
                if not reached then
                    break
                end
            end
        end)
    end

    test("the player leaves at every moment: " .. op[1], function()
        for moment = 0, 40 do
            for _, unsaved in ipairs(moment % 3 == 0 and { false, true } or { moment % 2 == 0 }) do
                local ids = prepare(op)
                W.saveAll()
                local before = W.total()
                op.run(ids)
                W.run(moment)
                W.quit(1, unsaved)
                if moment % 4 < 2 then
                    W.run(3000)
                    W.enter(1, "sara")
                end
                W.run(400 * 1000)
                if not W.players[1] then
                    W.enter(1, "sara")
                    W.run(30 * 1000)
                end
                check(before, ("%s, left after %d ms, unsaved %s"):format(op[1], moment, tostring(unsaved)))
            end
        end
    end)
end

test("the server takes cash first, then the bank, then savings, and leaves the minimum", function()
    start()
    local id = bill(1500, { minutes = 0 })
    W.run(5000)
    eq({ W.players[1].cash, W.players[1].bank }, { 0, 2500 }, "cash is empty before the bank is touched")
    eq(W.bills[id].state, BillBill.PAID)
    id = bill(9000, { minutes = 0 })
    W.run(5000)
    eq({ W.players[1].cash, W.players[1].bank, W.bank[1101].balance }, { 0, KEEP, 0 })
    eq(W.bank[1301].balance, 9000, "the family account is not touched")
    eq(W.bills[id].paid, 4500)
    eq(W.bills[id].state, BillBill.OPEN)
end)

test("a bill cancelled while the player comes in is never paid", function()
    for at = 0, 1200, 4 do
        start()
        W.quit(1)
        W.run(3000)
        local ok, id = W.call(W.out.create, "sara", { amount = 400, reason = "Test", agency = "police", minutes = 0 })
        assert(ok, tostring(id))
        local before = W.total()
        W.enter(1, "sara")
        W.run(at)
        local cancelled = W.call(W.out.cancel, id, "no")
        W.run(120 * 1000)
        if cancelled then
            eq({ W.bills[id].state, W.players[1].cash + W.players[1].bank }, { BillBill.CANCELLED, 4000 }, "cancelled after " .. at)
            eq(BillDebtors.of(1), nil, "still known after " .. at)
        end
        check(before, "after " .. at)
    end
end)

test("a payment for a bill that is over is not written", function()
    start()
    local id = bill(400, { minutes = 60 })
    W.run(1000)
    W.bills[id].state = BillBill.CANCELLED
    eq({ W.call(W.out.pay, 1, id) }, { false, "database" })
    W.run(30 * 1000)
    eq({ W.bills[id].paid, W.players[1].cash + W.players[1].bank, BillDebtors.of(1) }, { 0, 4000 })
    eq(W.unfinished(), 0)
end)

test("money spent while the payment is written still leaves the minimum", function()
    start()
    W.bank[1101] = nil
    local begin, spent = Config.DatabaseBegin, false
    Config.DatabaseBegin = function(...)
        local ok = begin(...)
        if not spent then
            spent, W.players[1].bank = true, W.players[1].bank - 1000
        end
        return ok
    end
    local id = bill(1500, { minutes = 0 })
    W.run(5000)
    eq({ spent, W.players[1].cash + W.players[1].bank, W.bills[id].paid }, { true, KEEP, 1000 })
end)

test("what stays can also be in savings", function()
    start()
    W.players[1].cash, W.players[1].bank = 0, 500
    bill(9000, { minutes = 0 })
    W.run(5000)
    eq({ W.players[1].bank, W.bank[1101].balance }, { 500, 1500 })
end)

test("the rest is taken from the next money that comes in, several of them at once", function()
    start()
    W.bank[1101] = nil
    local id = bill(5000, { minutes = 0 })
    W.run(5000)
    eq(W.bills[id].paid, 2000)
    W.sent = {}
    W.earn(1, "bank", 400)
    W.run(3000)
    W.earn(1, "money", 300)
    W.run(3000)
    eq(W.bills[id].paid, 2000, "not yet")
    W.run(8000)
    eq(W.bills[id].paid, 2700)
    local slips = 0
    for _, row in ipairs(W.sent) do
        slips = slips + (row.name == "raven_billing:slip" and 1 or 0)
    end
    eq(slips, 1, "one slip for both")
    eq(W.players[1].cash + W.players[1].bank, KEEP)
end)

test("money without an event is found by the sweep", function()
    start()
    W.bank[1101] = nil
    local id = bill(5000, { minutes = 0 })
    W.run(5000)
    W.players[1].bank = W.players[1].bank + 1000
    W.run(250 * 1000)
    eq(W.bills[id].paid, 2000)
    W.run(60 * 1000)
    eq(W.bills[id].paid, 3000)
end)

test("paying while the server collects takes it once", function()
    for moment = 0, 30 do
        start()
        open(1)
        local id = bill(900, { minutes = 1 })
        local before = W.total()
        W.run(58 * 1000)
        W.run(1000 + moment * 40)
        local number = ask(1, "pay", id)
        W.run(5000)
        eq(W.bills[id].paid, 900)
        eq(W.players[1].cash + W.players[1].bank, 3100, "once, moment " .. moment)
        assert(answerOf(number) ~= nil, "there is an answer")
        check(before, "moment " .. moment)
    end
end)

test("many presses at once pay a part once", function()
    start()
    open(1)
    local id = bill(1000)
    local before, numbers = W.total(), {}
    for i = 1, 6 do
        numbers[i] = ask(1, "pay", id, 200)
    end
    W.run(5000)
    local done = 0
    for _, number in ipairs(numbers) do
        done = done + (answerOf(number) == true and 1 or 0)
    end
    eq(done, 1)
    eq(W.bills[id].paid, 200)
    check(before, "presses")
end)

test("the same request again gets the same answer and does nothing", function()
    start()
    open(1)
    local id = bill(1000)
    local number = ask(1, "pay", id, 200)
    W.run(3000)
    W.sent = {}
    W.events["raven_billing:do"](1, number, BillWire.DOES.pay, id, 200)
    W.run(3000)
    eq({ answerOf(number) }, { true, 200 })
    eq(W.bills[id].paid, 200)
end)

test("a reference writes one bill, also after a crash", function()
    start()
    W.invoking = "raven_shop"
    local ok, id = W.call(W.out.create, 1, { amount = 250, reason = "Rent", ref = "7" })
    eq(ok, true)
    eq({ W.call(W.out.create, 1, { amount = 250, reason = "Rent", ref = "7" }) }, { true, id })
    eq({ W.call(W.out.create, 1, { amount = 300, reason = "Rent", ref = "7" }) }, { false, "ref_used" })
    W.saveAll()
    recover()
    eq({ W.call(W.out.create, 1, { amount = 250, reason = "Rent", ref = "7" }) }, { true, id })
    W.invoking = "other"
    eq((W.call(W.out.create, 1, { amount = 300, reason = "Rent", ref = "7" })), true, "another script has its own")
    W.invoking = nil
end)

test("an agency without the money keeps its bill as it is", function()
    start()
    open(1)
    local id = bill(700, { agency = "police" })
    ask(1, "pay", id)
    W.run(3000)
    W.run(49 * HOUR)
    W.bank["job:police"].balance = 100
    local before = W.total()
    eq({ W.call(W.out.cancel, id) }, { false, "agency_poor" })
    W.run(3000)
    eq(W.bills[id].state, BillBill.PAID)
    check(before, "poor")
    W.bank["job:police"].balance = 700
    eq({ W.call(W.out.cancel, id) }, { true, 700 })
    W.run(3000)
    eq({ W.bank["job:police"].balance, W.players[1].cash, W.players[1].bank }, { 0, 300, 3700 })
end)

test("a cancelled bill gives money back once, however often it is asked", function()
    start()
    open(1)
    local id = bill(700, { agency = "police" })
    ask(1, "pay", id)
    W.run(3000)
    local before, done = W.total(), 0
    for _ = 1, 8 do
        CreateThread(function()
            local ok = W.out.cancel(id)
            done = done + (ok and 1 or 0)
        end)
    end
    W.run(20 * 1000)
    eq(done, 1)
    check(before, "asked often")
    eq(W.players[1].cash + W.players[1].bank, 4000)
end)

test("a payment that is finished while its bill is cancelled goes back and is counted", function()
    for read = 1, 2 do
        start()
        open(1)
        local id = bill(700, { agency = "police" })
        local taken, settle, parts = Config.DatabaseTaken, BillPayments.settle, Config.DatabaseParts
        Config.DatabaseTaken = function()
            Wait(1)
            return false
        end
        ask(1, "pay", id)
        W.run(3000)
        Config.DatabaseTaken = taken
        local before, payment, reads = W.total(), next(W.payments), 0
        BillPayments.settle = function() end
        Config.DatabaseParts = function(...)
            reads = reads + 1
            if reads == read then
                Config.DatabaseTaken(payment, os.time())
            end
            return parts(...)
        end
        eq({ W.call(W.out.cancel, id) }, { true, 700 }, "read " .. read)
        BillPayments.settle, Config.DatabaseParts = settle, parts
        W.run(400 * 1000)
        check(before, "read " .. read)
        eq(W.players[1].cash + W.players[1].bank, 4000)
    end
end)

test("a refund waits for somebody who is not here", function()
    start()
    open(1)
    local id = bill(700)
    ask(1, "pay", id)
    W.run(3000)
    local before = W.total()
    W.quit(1)
    eq({ W.call(W.out.cancel, id) }, { true, 700 })
    W.run(100 * 1000)
    eq(W.total(), before)
    eq(W.unfinished(), 1)
    W.enter(1, "sara")
    W.run(30 * 1000)
    eq({ W.players[1].cash, W.players[1].bank }, { 300, 3700 })
    check(before, "came back")
end)

test("without an account of the agency the money waits, and without one in the config it goes", function()
    start(function(config)
        config.Agencies.ambulance.account = false
    end)
    open(1)
    W.bank["job:police"] = nil
    bill(500, { agency = "police" })
    local gone = bill(300, { agency = "ambulance" })
    ask(1, "payAll")
    W.run(3000)
    local before = W.total()
    W.run(60 * HOUR)
    eq(W.unfinished(), 0, "nothing was tried")
    W.bank["job:police"] = { owner = "police", kind = "job", balance = 0 }
    W.run(400 * 1000)
    eq(W.bank["job:police"].balance, 500)
    eq(W.call(W.out.cancel, gone), true, "and it can still be given back")
    W.run(3000)
    check(before, "waited")
end)

test("nothing is sent on before the time is over", function()
    start()
    open(1)
    ask(1, "pay", bill(700, { agency = "police" }))
    W.run(47 * HOUR)
    eq(W.bank["job:police"].balance, 0)
    W.run(2 * HOUR)
    eq(W.bank["job:police"].balance, 700)
end)

test("a payment waits while the core still saves somebody who left", function()
    start()
    local before = W.total()
    W.noSave = true
    local id = bill(500, { minutes = 0 })
    W.run(15 * 1000)
    eq(W.players[1].cash, 500)
    W.run(100 * 1000)
    W.slowQuit(1)
    W.run(100 * 1000)
    eq(W.unfinished(), 1, "nobody knows yet")
    W.landed("sara")
    W.noSave = false
    W.run(100 * 1000)
    eq(W.bills[id].paid, 500)
    W.enter(1, "sara")
    W.run(100 * 1000)
    check(before, "after the late save")
end)

test("a payment of somebody the core could not save is taken back, and collected when they come", function()
    start()
    local before = W.total()
    W.noSave = true
    local id = bill(500, { minutes = 0 })
    W.run(60 * 1000)
    W.quit(1, true)
    W.run(30 * 1000)
    eq(W.unfinished(), 1, "counted from when they left")
    W.noSave = false
    W.run(100 * 1000)
    eq({ W.unfinished(), W.bills[id].paid }, { 0, 0 })
    W.enter(1, "sara")
    W.run(30 * 1000)
    eq({ W.players[1].cash, W.bills[id].paid }, { 500, 500 })
    check(before, "after giving up")
end)

test("money that is still on its way is not asked for again", function()
    start()
    open(1)
    local id = bill(500)
    W.noSave = true
    local number = ask(1, "pay", id)
    W.run(20 * 1000)
    eq({ answerOf(number) }, { true, 500 })
    local again = ask(1, "pay", id)
    W.run(3000)
    eq({ answerOf(again) }, { false, "bill_gone", "error" })
    eq(W.players[1].cash, 500)
    W.noSave = false
    W.run(100 * 1000)
    eq(W.bills[id].state, BillBill.PAID)
end)

test("a framework that refuses costs nothing", function()
    for _, what in ipairs({ "take", "bank" }) do
        start()
        open(1)
        local id = bill(1500)
        local before = W.total()
        W.refuse = what
        local number = ask(1, "pay", id)
        W.run(3000)
        eq((answerOf(number)), false)
        eq({ W.players[1].cash, W.players[1].bank }, { 1000, 3000 }, "cash that was taken already is back")
        W.refuse = nil
        W.run(100 * 1000)
        check(before, "refused " .. what)
    end
end)

test("a refund the framework refuses comes later", function()
    start()
    open(1)
    local id = bill(700)
    ask(1, "pay", id)
    W.run(3000)
    local before = W.total()
    W.refuse = "give"
    eq(W.call(W.out.cancel, id), true)
    W.run(3000)
    eq(W.players[1].bank, 3000)
    W.refuse = nil
    W.run(100 * 1000)
    eq(W.players[1].bank, 3700)
    check(before, "later")
end)

test("a bank that is away holds nothing up", function()
    start()
    open(1)
    local id = bill(20000, { minutes = 0 })
    W.run(5000)
    W.bank[1101].balance = 4000
    local before = W.total()
    W.bankGone = true
    W.run(320 * 1000)
    eq(W.unfinished(), 1, "nobody knows whether it paid")
    W.earn(1, "bank", 1000)
    before = before + 1000
    W.run(30 * 1000)
    eq(W.players[1].cash + W.players[1].bank, KEEP, "the rest is still collected")
    W.bankGone = nil
    W.run(400 * 1000)
    check(before, "the bank is back")
    eq(W.bills[id].paid, 2000 + 4000 + 4000 + 1000)
end)
