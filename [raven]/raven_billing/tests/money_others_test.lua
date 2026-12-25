load_module("raven_billing/tests/steps.lua")

--@ The money of bills that somebody else pays, see tests/steps.lua

local bill, check, recover = H.bill, H.check, H.recover

local function pay(id, amount, from, ref)
    CreateThread(function()
        W.out.payFor(2, id, amount, from, ref)
    end)
end

local function both()
    return { W.players[1].cash + W.players[1].bank, W.players[2].cash + W.players[2].bank }
end

--@ Sara paid 500 of 900 and Omar the rest
local function shared()
    local id = bill(900, { agency = "police", minutes = 600 })
    assert(W.call(W.out.pay, 1, id, 500, "bank"))
    assert(W.call(W.out.payFor, 2, id, 400, "money"))
    return id
end

local function paidOut(id)
    W.bills[id].seen = W.bills[id].seen - 2 * 3600
    W.run(310 * 1000)
    eq(W.bank["job:police"].balance, 900)
end

H.steps({
    {
        "somebody else pays from cash", setup = function()
            return { bill(300, { minutes = 600 }) }
        end, run = function(ids)
            pay(ids[1], nil, "money", "a")
        end, after = function(ids)
            eq({ W.bills[ids[1]].paid, both() }, { 300, { 4000, 700 } })
        end,
    },
    {
        "somebody else pays from a savings account", setup = function()
            W.bank[1201] = { owner = "omar", kind = "personal", balance = 1000 }
            return { bill(300, { minutes = 600 }) }
        end, run = function(ids)
            pay(ids[1], 200, "1201", "b")
        end, after = function(ids)
            eq({ W.bills[ids[1]].paid, both(), W.bank[1201].balance }, { 200, { 4000, 1000 }, 800 })
        end,
    },
    {
        "a bill of two payers is cancelled", setup = function()
            return { shared() }
        end, run = function(ids)
            CreateThread(function()
                W.out.cancel(ids[1], "no")
            end)
        end, after = function(ids)
            eq({ W.bills[ids[1]].state, both() }, { BillBill.CANCELLED, { 4000, 1000 } })
        end,
    },
    {
        "a bill of two payers is cancelled after the agency has it", setup = function()
            local id = shared()
            paidOut(id)
            return { id }
        end, run = function(ids)
            CreateThread(function()
                W.out.cancel(ids[1], "no")
            end)
        end, after = function(ids)
            eq({ W.bills[ids[1]].state, both(), W.bank["job:police"].balance }, { BillBill.CANCELLED, { 4000, 1000 }, 0 })
        end,
    },
    {
        "a bill of two payers costs less", setup = function()
            local id = bill(900, { agency = "police", kind = "fine", minutes = 600 })
            assert(W.call(W.out.pay, 1, id, 500, "bank"))
            assert(W.call(W.out.payFor, 2, id, 400, "money"))
            assert(W.call(W.out.dispute, 1, id, "No"))
            return { id }
        end, run = function(ids)
            CreateThread(function()
                W.out.judge(ids[1], "lower", 100, "Less")
            end)
        end, after = function(ids)
            local now = both()
            eq({ W.bills[ids[1]].paid, now[1] + now[2] }, { 100, 4900 })
            assert(now[1] <= 4000 and now[2] <= 1000, "nobody gets more than they paid")
        end,
    },
})

test("the payer leaves at every moment", function()
    for moment = 0, 40 do
        for _, unsaved in ipairs({ false, true }) do
            H.start()
            local id = bill(300, { minutes = 600 })
            W.saveAll()
            local before = W.total()
            pay(id, 300, moment % 2 == 0 and "money" or "bank", "m")
            W.run(moment)
            W.quit(2, unsaved)
            W.run(400 * 1000)
            W.enter(2, "omar")
            W.run(30 * 1000)
            check(before, ("left after %d ms, unsaved %s"):format(moment, tostring(unsaved)))
        end
    end
end)

test("two people pay the same bill at once", function()
    for gap = 0, 20 do
        H.start()
        local id = bill(400, { minutes = 600 })
        local before = W.total()
        pay(id, nil, "money")
        W.run(gap)
        CreateThread(function()
            W.out.pay(1, id, nil, "money")
        end)
        W.run(10 * 1000)
        eq(W.bills[id].paid, 400)
        check(before, "gap " .. gap)
    end
end)

test("a silent bank pays for somebody who joins right then", function()
    for gap = 0, 10 do
        H.start()
        W.bank[1201] = { owner = "omar", kind = "personal", balance = 5000 }
        W.quit(1)
        W.run(3000)
        local _, id = W.call(W.out.create, "sara", { amount = 400, reason = "Test", minutes = 0 })
        local before, change = W.total(), Config.Bank.change
        Config.Bank.change = function(...)
            local answer = change(...)
            Wait(25000)
            return answer
        end
        W.enter(1, "sara")
        W.run(495 + gap)
        pay(id, 400, "1201")
        W.run(60 * 1000)
        Config.Bank.change = change
        W.run(400 * 1000)
        eq(W.bills[id].paid, 400, "gap " .. gap)
        check(before, "gap " .. gap)
    end
end)

test("two people pay for each other at once", function()
    H.start(function(config)
        config.Features.guard = { others = false }
    end)
    local one, two = bill(200, { minutes = 600 }), bill(200, { who = 2, minutes = 600 })
    local before = W.total()
    pay(one, nil, "money")
    CreateThread(function()
        W.out.payFor(1, two, nil, "money")
    end)
    W.run(10 * 1000)
    eq({ W.bills[one].paid, W.bills[two].paid }, { 200, 0 }, "the second one is busy")
    eq({ W.call(W.out.payFor, 1, two, nil, "money") }, { true, 200 })
    check(before, "for each other")
end)

test("the same reference after a crash pays once", function()
    local step = 0
    repeat
        step = step + 1
        H.start()
        local id = bill(300, { minutes = 600 })
        W.saveAll()
        local before = W.total()
        W.steps, W.crashAt = 0, step
        pay(id, 100, "money", "same")
        W.run(10 * 1000)
        local down = W.down
        W.crashAt = nil
        if down then
            recover()
        end
        eq({ W.call(W.out.payFor, 2, id, 100, "money", "same") }, { true, 100 })
        W.run(10 * 1000)
        eq(W.bills[id].paid, 100)
        check(before, "step " .. step)
    until not down
end)
