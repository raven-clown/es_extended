load_module("raven_billing/tests/world.lua")

--@ What the money tests share: two players, their requests, and what has to be true when everything is over

local H = {}

H.printed = {}
local realPrint = print
print = function(text)
    text = tostring(text)
    if text:match("^ok ") or text:match("^FAIL") then
        return realPrint(text)
    end
    H.printed[#H.printed + 1] = text
end

local function quick(config)
    config.Settle = { every = 20, giveUp = 60 }
    config.Collect.join = 5
    config.Limits = { again = 0, issuer = { count = 0, sum = 0 }, target = { count = 0, sum = 0 }, high = 0 }
end

--@ Sara owes, Omar is with the police. Sara has a savings account and the police has one
function H.start(change)
    W.fresh()
    W.character("sara", 1000, 3000)
    W.character("omar", 500, 500)
    W.bank[1101] = { owner = "sara", kind = "personal", balance = 4000 }
    W.bank[1301] = { owner = "sara", kind = "family", balance = 9000 }
    W.bank["job:police"] = { owner = "police", kind = "job", balance = 0 }
    W.boot(function(config)
        quick(config)
        if change then
            change(config)
        end
    end)
    W.enter(1, "sara")
    W.enter(2, "omar")
    W.hire(2, "police", 4)
    W.run(8000)
end

function H.bill(amount, data)
    data = data or {}
    data.amount, data.reason = amount, data.reason or "Test"
    local ok, id = W.call(W.out.create, data.who or 1, data)
    assert(ok, tostring(id))
    return id
end

local request = 0
function H.ask(playerId, action, ...)
    request = request + 1
    W.events["raven_billing:do"](playerId, request, BillWire.DOES[action], ...)
    return request
end

function H.answerOf(number)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.name == "raven_billing:answer" and row.args[1] == number then
            return table.unpack(row.args, 2, row.args.n)
        end
    end
end

function H.open(playerId, window)
    W.events["raven_billing:open"](playerId, BillWire.WINDOWS[window or "bills"])
    W.run(100)
end

--@ One round of the loop that sends money on
function H.payout()
    CreateThread(function()
        pcall(BillPayout.work)
    end)
end

--@ Everybody comes back, and the server has all the time it needs
function H.recover()
    W.down = false
    W.boot(quick)
    for i, name in ipairs({ "sara", "omar" }) do
        W.enter(i, name)
    end
    W.run(400 * 1000)
end

function H.check(before, what)
    eq(W.errors, {}, what .. ": no errors")
    eq(W.total(), before, what .. ": all the money")
    eq(W.wrong(), {}, what .. ": the bills add up")
    eq(W.unfinished(), 0, what .. ": nothing is left on its way")
    for _, live in pairs(W.players) do
        eq(live.marks, {}, what .. ": no marks stay on " .. live.identifier)
        assert(live.cash >= 0 and live.bank >= 0, what .. ": nobody is below zero")
    end
    for _, account in pairs(W.bank) do
        assert(account.balance >= 0, what .. ": no account is below zero")
    end
    for _, playerId in ipairs({ 1, 2 }) do
        local debtor = BillDebtors.of(playerId)
        for id, known in pairs(debtor and debtor.bills or {}) do
            eq(known.paid, W.bills[id].paid, what .. ": memory knows what was paid")
            eq(known.held or 0, 0, what .. ": nothing is held any more")
        end
    end
end

_G.H = H
return H
