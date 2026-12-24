load_module("raven_banking/tests/world.lua")

--@ Money never gets lost and never doubles: the power goes out at every single step, the database fails at every single step, players
--@ leave in the middle, press at the same time and send nonsense

local printed = {}
local realPrint = print
print = function(text)
    text = tostring(text)
    if text:match("^ok ") or text:match("^FAIL") then
        return realPrint(text)
    end
    printed[#printed + 1] = text
end

local M

local function free(config)
    config.Channels.branch.transfer = { fee = { flat = 7 } }
    config.Settle = { every = 20, giveUp = 60 }
end

--@ Two players with a savings account each
local function start(change)
    W.fresh()
    W.character("sara", 10000, 50000)
    W.character("omar", 3000, 8000)
    W.boot(function(config)
        free(config)
        if change then
            change(config)
        end
    end)
    M = BankMove
    W.enter(1, "sara")
    W.enter(2, "omar")
    W.run(1000)
    for id, name in pairs({ [1] = "sara", [2] = "omar" }) do
        assert(W.call(W.out.create, name, "personal", { name = "Boat" }))
        assert(W.call(W.out.add, W.call(W.out.getAccounts, id)[2].number, 5000))
    end
    W.saveAll()
end

local function numberOf(who, place)
    return W.call(W.out.getAccounts, who)[place].number
end

local request = 0
local function ask(playerId, action, ...)
    request = request + 1
    W.events["raven_banking:move"](playerId, request, BankWire.DOES[action], ...)
    return request
end

local function answerOf(number)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.name == "raven_banking:answer" and row.args[1] == number then
            return table.unpack(row.args, 2, row.args.n)
        end
    end
end

local function open(playerId, place)
    W.events["raven_banking:use"](playerId, place or 2, 1)
    W.run(100)
end

--@ Everybody comes back, and the bank has all the time it needs
local function recover()
    W.down = false
    W.boot(free)
    for i, name in ipairs({ "sara", "omar" }) do
        W.enter(i, name)
    end
    W.run(200 * 1000)
end

local function check(before, what)
    eq(W.total() + W.fees(), before, what .. ": all the money")
    eq(W.wrong(), {}, what .. ": the history adds up")
    eq(W.unfinished(), 0, what .. ": nothing is left on its way")
    for _, live in pairs(W.players) do
        eq(live.marks, {}, what .. ": no marks stay on " .. live.identifier)
        assert(live.cash >= 0 and live.bank >= 0, what .. ": nobody is below zero")
    end
    for _, account in ipairs(W.accounts) do
        assert(account.state ~= M.PENDING, what .. ": no account waits for its price")
    end
end

local OPS <const> = {
    { "cash into the main account", function(n)
        ask(1, "deposit", n.main, 500)
    end },
    { "cash into savings", function(n)
        ask(1, "deposit", n.own, 500)
    end },
    { "savings into cash", function(n)
        ask(1, "withdraw", n.own, 500)
    end },
    { "main into cash", function(n)
        ask(1, "withdraw", n.main, 500)
    end },
    { "main to savings", function(n)
        ask(1, "transfer", n.main, 500, tostring(n.own))
    end },
    { "savings to main", function(n)
        ask(1, "transfer", n.own, 500, tostring(n.main))
    end },
    { "main to the main of somebody else", function(n)
        ask(1, "transfer", n.main, 500, tostring(n.theirs), "rent")
    end },
    { "main to the savings of somebody else", function(n)
        ask(1, "transfer", n.main, 500, tostring(n.other))
    end },
    { "savings to the main of somebody else", function(n)
        ask(1, "transfer", n.own, 500, tostring(n.theirs))
    end },
    { "savings to savings", function(n)
        ask(1, "transfer", n.own, 500, tostring(n.other))
    end },
    { "opening an account with a price", function()
        ask(1, "open", BankAccounts.book.kind("personal").index, 1, "Car")
    end },
    { "closing an account with money", function(n)
        ask(1, "close", n.own)
    end },
}

local function numbers()
    return { main = numberOf(1, 1), own = numberOf(1, 2), theirs = numberOf(2, 1), other = numberOf(2, 2) }
end

for _, op in ipairs(OPS) do
    test("no crash: " .. op[1], function()
        start()
        open(1)
        local before, n = W.total() + W.fees(), numbers()
        op[2](n)
        W.run(5000)
        eq(answerOf(request), true, op[1] .. " works")
        check(before, op[1])
    end)

    test("a crash at every step: " .. op[1], function()
        local step, crashed = 0, 0
        repeat
            step = step + 1
            start()
            open(1)
            local before, n = W.total() + W.fees(), numbers()
            W.steps, W.crashAt = 0, step
            op[2](n)
            W.run(5000)
            local down = W.down
            if down then
                crashed = crashed + 1
                recover()
            end
            check(before, ("%s, step %d"):format(op[1], step))
        until not down
        assert(crashed >= (op[1]:match("cash into the main") and 1 or 4), "there were steps to crash at: " .. crashed)
    end)

    for _, how in ipairs({ "before", "after" }) do
        test(("the database fails %s every write: %s"):format(how, op[1]), function()
            for step = 1, 60 do
                start()
                open(1)
                local before, n = W.total() + W.fees(), numbers()
                W.steps, W.failAt, W.failHow = 0, step, how
                op[2](n)
                W.run(200 * 1000)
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
                start()
                open(1)
                local before, n = W.total() + W.fees(), numbers()
                op[2](n)
                W.run(moment)
                W.quit(1, unsaved)
                if moment % 4 < 2 then
                    W.run(3000)
                    W.enter(1, "sara")
                end
                W.run(200 * 1000)
                if not W.players[1] then
                    W.enter(1, "sara")
                    W.run(5000)
                end
                local swapped = op[1] == "cash into the main account" or op[1] == "main into cash"
                if not (unsaved and swapped) then
                    check(before, ("%s, left after %d ms, unsaved %s"):format(op[1], moment, tostring(unsaved)))
                end
            end
        end
    end)
end

test("a transfer waits for somebody who is not here", function()
    start()
    W.quit(2)
    open(1)
    local before, n = W.total() + W.fees(), nil
    n = { main = numberOf(1, 1), own = numberOf(1, 2), theirs = numberOf("omar", 1) }
    ask(1, "transfer", n.main, 500, tostring(n.theirs))
    W.run(1000)
    eq(answerOf(request), true)
    ask(1, "transfer", n.own, 300, tostring(n.theirs))
    W.run(1000)
    eq(W.users.omar.bank, 8000, "nothing yet")
    eq(W.unfinished(), 2)
    eq(W.total() + W.fees(), before)
    recover()
    eq(W.players[2].bank, 8800, "it was there when they came")
    check(before, "offline")
end)

test("two presses at once spend the money once", function()
    start(function(config)
        config.Channels.branch.withdraw = true
        config.Channels.branch.transfer = true
    end)
    open(1)
    open(2)
    local before, n = W.total() + W.fees(), numbers()
    W.players[1].bank, W.players[1].cash = 600, 0
    before = W.total() + W.fees()
    local first = ask(1, "transfer", n.main, 500, tostring(n.other))
    local second = ask(1, "transfer", n.main, 500, tostring(n.other))
    W.run(5000)
    eq(answerOf(first), true)
    eq({ answerOf(second) }, { false, "busy", "error" })
    check(before, "two presses")
    eq(W.players[1].bank, 100)
end)

test("the same request again gets the same answer and does nothing", function()
    start()
    open(1)
    local n = numbers()
    local number = ask(1, "withdraw", n.own, 100)
    W.run(3000)
    local cash = W.players[1].cash
    W.sent = {}
    W.events["raven_banking:move"](1, number, BankWire.DOES.withdraw, n.own, 100)
    W.run(3000)
    eq(answerOf(number), true)
    eq(W.players[1].cash, cash)
end)

test("many scripts at once on one account", function()
    start()
    local before, n = W.total(), numbers()
    local done = 0
    for i = 1, 30 do
        CreateThread(function()
            local ok = W.out.remove(n.own, 1000, { note = "rent" })
            done = done + (ok and 1 or 0)
        end)
    end
    W.run(5000)
    eq(done, 5, "it had 5000")
    eq(W.total(), before - 5000)
    eq(W.wrong(), {})
end)

test("transfers against each other do not lock up", function()
    start()
    local before, n, done = W.total(), numbers(), 0
    for i = 1, 40 do
        CreateThread(function()
            local from, to = n.own, n.other
            if i % 2 == 0 then
                from, to = to, from
            end
            W.out.transfer(from, to, 10 + i)
            done = done + 1
        end)
    end
    W.run(20000)
    eq(done, 40)
    eq(W.total(), before)
    eq(W.wrong(), {})
end)

test("a reference moves money once, also after a crash", function()
    start()
    W.invoking = "raven_shop"
    local n = numbers()
    local ok, id = W.call(W.out.add, n.own, 250, { ref = "bill 7" })
    eq(ok, true)
    eq({ W.call(W.out.add, n.own, 250, { ref = "bill 7" }) }, { true, id })
    eq({ W.call(W.out.add, n.own, 300, { ref = "bill 7" }) }, { false, "ref_used" })
    W.invoking = "other"
    eq((W.call(W.out.add, n.own, 300, { ref = "bill 7" })), true, "another script has its own")
    W.invoking = "raven_shop"
    W.saveAll()
    recover()
    eq({ W.call(W.out.add, n.own, 250, { ref = "bill 7" }) }, { true, id })
    eq(W.call(W.out.getBalance, n.own), 5550)
    W.invoking = nil
end)

test("a payment waits while the core still saves somebody who left", function()
    start()
    local before = W.total() + W.fees()
    open(1)
    W.noSave = true
    ask(1, "transfer", numberOf(1, 1), 1000, tostring(numberOf(2, 1)))
    W.run(15 * 1000)
    eq(W.players[1].bank, 48993)
    --@ Longer than giveUp, and nobody could write the row of the player
    W.run(100 * 1000)
    W.slowQuit(1)
    W.run(100 * 1000)
    eq(W.unfinished(), 1, "nobody knows yet")
    W.landed("sara")
    W.noSave = false
    W.run(100 * 1000)
    eq(W.players[2].bank, 9000)
    W.enter(1, "sara")
    W.run(100 * 1000)
    check(before, "after the late save")
end)

test("a payment of somebody the core could not save is taken back after giveUp", function()
    start()
    local before = W.total() + W.fees()
    open(1)
    W.noSave = true
    ask(1, "transfer", numberOf(1, 1), 1000, tostring(numberOf(2, 1)))
    W.run(100 * 1000)
    W.quit(1, true)
    W.run(30 * 1000)
    eq(W.unfinished(), 1, "counted from when they left")
    W.noSave = false
    W.run(100 * 1000)
    W.enter(1, "sara")
    W.run(1000)
    eq({ W.players[1].bank, W.players[2].bank }, { 50000, 8000 })
    check(before, "after giving up")
end)

test("a reference belongs to the script that uses it", function()
    start()
    local own = numberOf(1, 2)
    W.invoking = "shop_a"
    eq({ (W.call(W.out.add, own, 5, { ref = "1" })), (W.call(W.out.add, own, 5, { ref = "1" })) }, { true, true })
    W.invoking = "shop_b"
    eq((W.call(W.out.add, own, 5, { ref = "1" })), true)
    W.invoking = nil
    eq(W.call(W.out.getBalance, own), 5010)
end)

test("an answer that fails once is no closed account, and a closed account gives the money back", function()
    for _, closed in ipairs({ false, true }) do
        start()
        local before, taken = W.total() + W.fees(), Config.DatabaseTaken
        local own = numberOf(1, 2)
        assert(W.call(W.out.remove, own, 5000))
        before = before - 5000
        open(1)
        Config.DatabaseTaken = function(...)
            Config.DatabaseTaken = taken
            if closed then
                for _, account in ipairs(W.accounts) do
                    account.state = account.number == own and M.CLOSED or account.state
                end
                return taken(...)
            end
            return false
        end
        local id = ask(1, "deposit", own, 500)
        W.run(5000)
        local ok, why = answerOf(id)
        eq({ ok, closed and why or nil }, { not closed, closed and "target_gone" or nil })
        W.run(100 * 1000)
        eq(W.players[1].cash, closed and 10000 or 9500)
        check(before, "closed " .. tostring(closed))
    end
end)

test("a deleted account gives the money back", function()
    start()
    open(1)
    local before, n = W.total() + W.fees(), numbers()
    ask(1, "transfer", n.main, 500, tostring(n.own))
    local row
    while true do
        W.run(1)
        local begun = false
        for _, move in pairs(W.moves) do
            begun = begun or move.state == M.BEGUN
        end
        if begun then
            break
        end
    end
    for i, account in ipairs(W.accounts) do
        if account.number == n.own then
            row = table.remove(W.accounts, i)
            break
        end
    end
    for i = #W.history, 1, -1 do
        if W.history[i].account == row.id then
            table.remove(W.history, i)
        end
    end
    W.run(5000)
    eq({ answerOf(request) }, { false, "target_gone", "error" })
    check(before - row.balance, "deleted")
    eq(W.players[1].bank, 50000)
end)

test("a framework that refuses costs nothing", function()
    start()
    open(1)
    local before, n = W.total() + W.fees(), numbers()
    W.refuse = "take"
    ask(1, "transfer", n.main, 500, tostring(n.own))
    W.run(3000)
    eq(answerOf(request), false)
    ask(1, "deposit", n.main, 500)
    W.run(3000)
    eq(answerOf(request), false)
    W.refuse = "give"
    ask(1, "withdraw", n.own, 500)
    W.run(3000)
    eq(W.total() + W.fees(), before, "it waits")
    W.refuse = nil
    W.run(200 * 1000)
    check(before, "refused")
end)

test("players who are never saved do not get accounts filled from nothing", function()
    start()
    open(1)
    local n = numbers()
    W.noSave = true
    ask(1, "deposit", n.own, 500)
    W.run(20000)
    eq({ answerOf(request) }, { true, answerOf(request) and select(2, answerOf(request)), true, 500, 0 }, "it is still on its way")
    eq(W.call(W.out.getBalance, n.own), 5000)
    W.quit(1, true)
    W.noSave = nil
    W.run(200 * 1000)
    W.enter(1, "sara")
    W.run(5000)
    eq(W.players[1].cash, 10000, "the cash never left them")
    eq(W.call(W.out.getBalance, n.own), 5000)
    eq(W.unfinished(), 0)
end)

--@ Everything at once, with nonsense in between

local function fuzz(seed, rounds, failRate)
    math.randomseed(seed)
    start()
    open(1)
    open(2)
    local before = W.total() + W.fees()
    local n = numbers()
    local list = { n.main, n.own, n.theirs, n.other }
    local odd = { -5, 0, 1.5, 0 / 0, 1 / 0, "7", {}, true, 1e18, 9007199254740993, math.mininteger }
    W.failRate, W.failHow = failRate, seed % 2 == 0 and "after" or "before"
    local gone = {}
    for _ = 1, rounds do
        local id, dice = math.random(1, 2), math.random(1, 100)
        if W.players[id] then
            local a, b = list[math.random(4)], list[math.random(4)]
            local amount = math.random(6) == 1 and odd[math.random(#odd)] or math.random(1, 3000)
            if dice <= 25 then
                ask(id, "deposit", a, amount)
            elseif dice <= 50 then
                ask(id, "withdraw", a, amount)
            elseif dice <= 85 then
                ask(id, "transfer", a, amount, math.random(8) == 1 and odd[math.random(#odd)] or tostring(b), math.random(4) == 1 and odd[math.random(#odd)] or nil)
            elseif dice <= 90 then
                W.events["raven_banking:move"](id, odd[math.random(#odd)], odd[math.random(#odd)], odd[math.random(#odd)], a, b)
            elseif dice <= 94 then
                W.events["raven_banking:read"](id, 1, math.random(0, 4), a, odd[math.random(#odd)])
            elseif dice <= 97 then
                W.events["raven_banking:use"](id, math.random(0, 3), odd[math.random(#odd)])
                W.events["raven_banking:use"](id, 2, 1)
            else
                local identifier = W.players[id].identifier
                W.quit(id)
                gone[id] = identifier
            end
        elseif gone[id] and dice <= 30 then
            W.enter(id, gone[id])
            W.run(60)
            W.events["raven_banking:use"](id, 2, 1)
        end
        W.run(math.random(0, 12))
    end
    W.failRate = nil
    for id, identifier in pairs(gone) do
        if not W.players[id] then
            W.enter(id, identifier)
        end
    end
    W.run(200 * 1000)
    check(before, "seed " .. seed)
end

test("thousands of random requests", function()
    for seed = 1, 12 do
        fuzz(seed, 1000, nil)
    end
end)

test("thousands of random requests while the database fails now and then", function()
    for seed = 21, 32 do
        fuzz(seed, 1000, 0.04)
    end
end)

test("random crashes in the middle of everything", function()
    for seed = 41, 100 do
        math.randomseed(seed)
        start()
        open(1)
        open(2)
        local before, n = W.total() + W.fees(), numbers()
        local list = { n.main, n.own, n.theirs, n.other }
        W.steps, W.crashAt = 0, math.random(1, 300)
        for _ = 1, 60 do
            for id = 1, 2 do
                if not W.down then
                    ask(id, ({ "deposit", "withdraw", "transfer" })[math.random(3)], list[math.random(4)], math.random(1, 2000), tostring(list[math.random(4)]))
                end
            end
            W.run(math.random(1, 15))
            --@ The core saves everybody now and then, with everything a player has at that moment
            if not W.down and math.random(5) == 1 then
                W.saveAll()
            end
        end
        --@ Cash and main account of one player only change together, in the same row, so a crash takes both back
        if W.down then
            recover()
        else
            W.run(200 * 1000)
        end
        check(before, "seed " .. seed)
    end
end)
