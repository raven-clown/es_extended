load_module("raven_billing/tests/hands.lua")

--@ Answers that come late or never, and players who leave while something is still being read

local start, bill, ask, answerOf, open, check = H.start, H.bill, H.ask, H.answerOf, H.open, H.check

local HOUR <const> = 3600 * 1000

local function never()
    Citizen.Await(promise.new())
end

local function told(name)
    local out = {}
    for _, event in ipairs(W.heard) do
        if event.name == name then
            out[#out + 1] = event.args
        end
    end
    return out
end

local function short(config)
    config.Features.hold, config.Features.dispute = { hours = 1 }, { hours = 1 }
end

test("a bill that is paid before its time started still reaches the agency", function()
    start(short)
    W.quit(1)
    W.run(3000)
    local ok, id = W.call(W.out.create, "sara", { amount = 400, reason = "Test", agency = "police", minutes = 60 })
    assert(ok, tostring(id))
    local before = W.total()
    W.enter(1, "sara")
    W.run(1500)
    open(1)
    local number = ask(1, "pay", id)
    W.run(500)
    eq((answerOf(number)), true)
    W.run(3 * HOUR)
    eq({ W.bills[id].seen > 0, W.bank["job:police"].balance }, { true, 400 })
    check(before, "in the end")
end)

test("a player who leaves while their bills are read again leaves nothing behind", function()
    for at = 0, 12 do
        start()
        bill(9000, { minutes = 60 })
        W.run(500)
        local person = BillDebtors.of(1).person
        CreateThread(function()
            BillDebtors.reload(person)
        end)
        W.run(at)
        W.quit(1)
        W.run(5000)
        eq(BillDebtors.of(1), nil, "gone after " .. at)
        W.enter(3, "sara")
        W.run(8000)
        eq({ (W.call(W.out.getDebt, 3)), (W.call(W.out.isBlocked, 3, "vault", 4000)) }, { 9000, true }, "back after " .. at)
    end
end)

test("another character on the same id has its own bills", function()
    start()
    bill(9000, { minutes = 60 })
    W.run(500)
    local person = BillDebtors.of(1).person
    CreateThread(function()
        BillDebtors.reload(person)
    end)
    W.run(1)
    W.quit(1)
    W.run(5000)
    W.character("ben", 100, 100)
    W.enter(1, "ben")
    W.run(8000)
    eq((W.call(W.out.getDebt, 1)), 0)
end)

test("a character who comes while the one before on that id is read is read too", function()
    for at = 490, 520 do
        start()
        W.character("ben", 100, 100)
        W.enter(5, "ben")
        W.run(1000)
        bill(50, { who = 5, minutes = 60 })
        W.quit(5)
        W.run(1000)
        bill(9000, { minutes = 60 })
        W.quit(1)
        W.run(2000)
        W.enter(1, "sara")
        W.run(at)
        W.quit(1)
        W.enter(1, "ben")
        W.run(5000)
        eq((W.call(W.out.getDebt, 1)), 50, "after " .. at)
    end
end)

test("a bill written while the others are read again stays", function()
    for at = 0, 12 do
        start()
        bill(900, { minutes = 60 })
        W.run(500)
        local person = BillDebtors.of(1).person
        CreateThread(function()
            W.out.create(1, { amount = 50, reason = "Test", minutes = 60 })
        end)
        W.run(at)
        CreateThread(function()
            BillDebtors.reload(person)
        end)
        W.run(3000)
        eq(BillDebtors.debt(BillDebtors.of(1)), 950, "after " .. at)
    end
end)

test("cancelling twice takes the money from the agency once, also when the first answer comes late", function()
    start(short)
    local id = bill(700, { agency = "police" })
    open(1)
    ask(1, "pay", id)
    W.run(3 * HOUR)
    eq(W.bank["job:police"].balance, 700)
    W.bank["job:police"].balance = 5000
    local before = W.total()
    local real, late = Config.DatabaseClaw, nil
    Config.DatabaseClaw = function(...)
        if not late then
            late = table.pack(...)
            return false
        end
        real(table.unpack(late, 1, late.n))
        return real(...)
    end
    eq({ W.call(W.out.cancel, id, "a") }, { false, "cancel_waits" })
    W.call(W.out.cancel, id, "a")
    W.run(400 * 1000)
    eq({ W.bank["job:police"].balance, W.bills[id].state }, { 4300, BillBill.CANCELLED })
    check(before, "in the end")
end)

test("a bank that stops in the middle of an answer holds nobody up", function()
    start(short)
    local first, second = bill(700, { agency = "police" }), bill(100, { agency = "police" })
    open(1)
    local before, real = W.total(), Config.Bank.change
    Config.Bank.change = never
    local number = ask(1, "pay", first, nil, "1101")
    W.run(30 * 1000)
    eq({ answerOf(number) }, { false, "pay_waits", "info" })
    Config.Bank.change = real
    local other = ask(1, "pay", second, nil, 1)
    W.run(1000)
    eq({ answerOf(other) }, { true, 100 })
    W.run(3 * HOUR)
    eq(W.bank["job:police"].balance, 800)
    check(before, "in the end")
end)

test("nobody waits for the bank before their bills are read", function()
    start()
    local id = bill(700, { minutes = 60 })
    open(1)
    local real = Config.Bank.change
    Config.Bank.change = function() end
    ask(1, "pay", id, nil, "1101")
    W.run(1000)
    W.quit(1)
    W.run(3000)
    Config.Bank.change = never
    W.enter(1, "sara")
    W.character("ben", 100, 100)
    W.enter(4, "ben")
    W.run(3000)
    eq({ BillDebtors.known(1), BillDebtors.known(4) }, { true, true })
    Config.Bank.change = real
    W.run(400 * 1000)
    eq(W.bills[id].state, BillBill.PAID)
end)

test("a payout and a look at the accounts end without an answer", function()
    start(short)
    local id = bill(300, { agency = "police" })
    open(1)
    ask(1, "pay", id)
    W.run(1000)
    local real = Config.Bank.has
    Config.Bank.has, Config.Bank.accounts = never, never
    W.run(2 * HOUR)
    eq(W.bank["job:police"].balance, 0)
    bill(20000, { minutes = 0 })
    W.run(60 * 1000)
    eq(W.players[1].cash + W.players[1].bank, 2000, "cash and main account are still collected")
    Config.Bank.has = real
    W.run(HOUR)
    eq(W.bank["job:police"].balance > 0, true)
end)

test("a payment that is finished later is told once", function()
    start()
    local id = bill(700)
    open(1)
    local real, first = Config.Bank.change, true
    Config.Bank.change = function(...)
        if first then
            first = false
            return nil
        end
        return real(...)
    end
    local hooked = {}
    Config.Hooks.Paid = function(shown, amount)
        hooked[#hooked + 1] = { shown.id, shown.state, amount }
    end
    ask(1, "pay", id, nil, "1101")
    W.run(1000)
    eq(#told("raven_billing:paid"), 0)
    W.run(400 * 1000)
    eq({ W.bills[id].state, #told("raven_billing:paid"), hooked }, { BillBill.PAID, 1, { { id, "paid", 700 } } })
end)

test("a payment that was written although nobody heard so is told once", function()
    for fail = 1, 16 do
        start()
        local id = bill(700)
        open(1)
        W.failAt, W.failHow = W.steps + fail, "after"
        ask(1, "pay", id, nil, 1)
        W.run(400 * 1000)
        W.failAt = nil
        eq(#told("raven_billing:paid"), W.bills[id].paid > 0 and 1 or 0, "after step " .. fail)
    end
end)

test("an account that is closed after it paid does not open the bill again", function()
    start()
    local id = bill(4000)
    open(1)
    local real, first = Config.Bank.change, true
    Config.Bank.change = function(account, ...)
        local answer = real(account, ...)
        if first then
            first = false
            W.bank[1101] = nil
            return nil
        end
        return answer
    end
    ask(1, "pay", id, nil, "1101")
    W.run(400 * 1000)
    eq({ W.payments[next(W.payments)].state, W.bills[id].paid }, { RavenMarks.BEGUN, 0 }, "nobody can say, so it waits")
    W.bank[1101] = { owner = "sara", kind = "personal", balance = 0 }
    W.run(400 * 1000)
    eq({ W.bills[id].paid, W.bills[id].state }, { 4000, BillBill.PAID })
end)

test("the time of everybody is saved when the script stops", function()
    start()
    local ids = { bill(9000, { minutes = 60 }), bill(9000, { minutes = 60, who = 2 }) }
    W.run(60000)
    local sent = {}
    Config.DatabaseLeft = function(list)
        for _, entry in ipairs(list) do
            sent[entry[1]] = entry[2]
        end
        never()
    end
    W.fire("onResourceStop", "raven_billing")
    for _, id in ipairs(ids) do
        assert(sent[id] and sent[id] < 3600, "bill " .. id)
    end
end)

test("without a bank nobody asks for what waits for the agencies", function()
    start(short)
    W.bank["job:police"] = nil
    local id = bill(300, { agency = "police" })
    open(1)
    ask(1, "pay", id)
    W.run(1000)
    local asked = {}
    local real = Config.DatabaseHeld
    Config.DatabaseHeld = function(before, agencies)
        asked = agencies
        return real(before, agencies)
    end
    W.run(2 * HOUR)
    eq(asked, { "" })
    W.bank["job:police"] = { owner = "police", kind = "job", balance = 0 }
    W.run(HOUR)
    eq(W.bank["job:police"].balance, 300)
end)
