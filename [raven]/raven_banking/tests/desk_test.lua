load_module("raven_banking/tests/world.lua")

--@ What the window can ask for, and what somebody can send who writes their own requests

local M, DOES, READS
local request = 0

local function start(change)
    W.fresh()
    W.character("sara", 10000, 50000)
    W.character("omar", 3000, 8000)
    W.boot(change)
    M, DOES, READS = BankMove, BankWire.DOES, BankWire.READS
    W.enter(1, "sara")
    W.enter(2, "omar")
    W.run(1000)
    for _, name in ipairs({ "sara", "omar" }) do
        assert(W.call(W.out.create, name, "personal", { name = "Boat" }))
        assert(W.call(W.out.add, W.call(W.out.getAccounts, name)[2].number, 5000))
    end
    W.flags, W.said, W.sent = {}, {}, {}
end

local function numberOf(who, place)
    return W.call(W.out.getAccounts, who)[place].number
end

local function open(playerId, place, point)
    W.events["raven_banking:use"](playerId, place or 2, point or 1)
    W.run(100)
end

local function answerOf(number)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.name == "raven_banking:answer" and row.args[1] == number then
            return table.unpack(row.args, 2, row.args.n)
        end
    end
end

local function send(event, playerId, what, ...)
    request = request + 1
    W.events[event](playerId, request, what, ...)
    W.run(3000)
    return answerOf(request)
end

local function move(playerId, action, ...)
    return send("raven_banking:move", playerId, DOES[action], ...)
end

local function read(playerId, what, ...)
    return send("raven_banking:read", playerId, READS[what], ...)
end

local function last(name)
    for i = #W.sent, 1, -1 do
        if W.sent[i].name == name then
            return W.sent[i]
        end
    end
end

test("the window opens with the accounts of the player and nobody else's", function()
    start()
    open(1)
    local args = last("raven_banking:show").args
    eq({ args[1], args[2], args[3] }, { 2, 1, BankAccounts.book.channel("branch").index })
    local rows = BankWire.accounts.unpackAll(args[4])
    eq(#rows, 2)
    eq({ rows[1].balance, rows[2].balance, args[5] }, { 50000, 5000, 10000 })
end)

test("who is far away, dead or in another dimension does not get in", function()
    start(function(config)
        config.Places[2].bucket = 0
    end)
    W.players[1].coords = vector3(4.0, 0.0, 0.0)
    open(1)
    eq(last("raven_banking:show"), nil)
    eq(W.said[#W.said].key, "too_far")
    W.players[1].coords, W.players[1].dead = vector3(0.0, 0.0, 0.0), true
    open(1)
    eq(W.said[#W.said].key, "dead")
    W.players[1].dead, W.players[1].bucket = nil, 5
    open(1)
    eq(W.said[#W.said].key, "no_access")
    open(1, 99)
    open(1, 2, 7)
    open(1, "2", {})
    eq(last("raven_banking:show"), nil)
end)

test("walking away closes the bank before money moves", function()
    start()
    open(1)
    W.players[1].coords = vector3(60.0, 0.0, 0.0)
    move(1, "withdraw", numberOf(1, 1), 500)
    eq(W.players[1].cash, 10000)
    assert(last("raven_banking:close"))
    eq(W.said[#W.said].key, "too_far")
end)

test("use from far away is told to the anti-cheat, and to the console when that did not take it", function()
    start()
    local told, lines, cheat, taken = {}, {}, Console.cheat, true
    Console.cheat = function(part, text, ...)
        lines[#lines + 1] = part .. ": " .. text:format(...)
    end
    Config.FrameworkReport = function(...)
        told[#told + 1] = { ... }
        return taken
    end
    local function away(metres)
        W.players[1].coords = vector3(metres, 0.0, 0.0)
        open(1)
        W.run(60000)
    end
    away(10.0)
    eq({ #told, #lines }, { 0, 0 }, "a few metres are lag")
    away(60.0)
    eq({ #told, told[1][1], told[1][2], #lines }, { 1, 1, "bankingFar", 0 })
    assert(told[1][3]:find("from 60 metres away", 1, true), told[1][3])
    taken = false
    away(60.0)
    eq({ #told, #lines }, { 2, 1 })
    assert(lines[1]:find("from 60 metres away", 1, true), lines[1])
    Config.FrameworkReport = nil
    away(60.0)
    eq({ #lines, #W.flags }, { 2, 0 }, "a config folder from before")
    Console.cheat = cheat
    eq(last("raven_banking:show"), nil)
end)

test("who asks again and again from far away is one report and one line in a minute", function()
    start()
    local told, lines, cheat = 0, 0, Console.cheat
    Console.cheat = function() lines = lines + 1 end
    Config.FrameworkReport = function()
        told = told + 1
        return false
    end
    W.players[1].coords, W.players[2].coords = vector3(60.0, 0.0, 0.0), vector3(60.0, 0.0, 0.0)
    for _ = 1, 100 do
        open(1)
    end
    eq({ told, lines }, { 1, 1 })
    open(2)
    eq({ told, lines }, { 2, 2 }, "somebody else is not hidden by it")
    W.run(60000)
    open(1)
    eq({ told, lines }, { 3, 3 })
    Console.cheat = cheat
end)

test("nothing works without an open window", function()
    start()
    local own, theirs = numberOf(1, 1), numberOf(2, 1)
    eq(move(1, "withdraw", own, 500), nil)
    eq(read(1, "history", own), nil)
    eq(read(1, "number", tostring(theirs)), nil)
    eq(W.players[1].cash, 10000)
end)

test("accounts of others can not be used, read, changed or closed", function()
    start()
    open(1)
    local own, theirs = numberOf(1, 1), numberOf(2, 2)
    for _, action in ipairs({ "withdraw", "deposit" }) do
        eq({ move(1, action, theirs, 100) }, { false, "not_yours", "error" })
    end
    eq({ move(1, "transfer", theirs, 100, tostring(own)) }, { false, "not_yours", "error" })
    eq({ move(1, "close", theirs) }, { false, "not_yours", "error" })
    eq({ move(1, "settings", theirs, 1, "Mine") }, { false, "not_yours", "error" })
    eq({ read(1, "history", theirs) }, { false, "not_yours", "error" })
    eq(W.call(W.out.getBalance, theirs), 5000)
end)

test("amounts that are none", function()
    start()
    open(1)
    local own, theirs = numberOf(1, 2), numberOf(2, 2)
    for _, amount in ipairs({ 0, -500, 1.5, 0 / 0, math.huge, -math.huge, "500", true, {}, 2 ^ 63, math.maxinteger, math.mininteger }) do
        eq(move(1, "withdraw", own, amount), false, tostring(amount))
        eq(move(1, "deposit", own, amount), false, tostring(amount))
        eq(move(1, "transfer", own, amount, tostring(theirs)), false, tostring(amount))
    end
    eq(move(1, "withdraw", own), false)
    eq({ W.players[1].cash, W.players[1].bank, W.call(W.out.getBalance, own), W.call(W.out.getBalance, theirs) }, { 10000, 50000, 5000, 5000 })
    assert(#W.flags >= 20, "somebody hears of it")
end)

test("requests that make no sense", function()
    start()
    open(1)
    for _, what in ipairs({ 0, 99, -1, "deposit", 1.5, {} }) do
        send("raven_banking:move", 1, what, 1, 1)
        send("raven_banking:read", 1, what, 1, 1)
    end
    eq(#W.flags, 12)
    W.events["raven_banking:move"](1, "x", 1)
    W.events["raven_banking:move"](1)
    W.run(100)
    eq(W.errors, {})
    move(1, "transfer", numberOf(1, 1), 5, {}, {})
    move(1, "open", "personal", {}, {})
    move(1, "open", 1, 1, "Second main")
    move(1, "settings", numberOf(1, 1), 99, {})
    read(1, "history", {}, {})
    read(1, "history", numberOf(1, 1), -5)
    read(1, "number", {})
    eq(W.errors, {})
    eq(#W.call(W.out.getAccounts, 1), 2)
end)

test("the ATM only does what its channel lets it", function()
    start()
    open(1, 1)
    local main, own = numberOf(1, 1), numberOf(1, 2)
    eq({ move(1, "withdraw", main, 50001) }, { false, "most", "error", 50000 })
    eq(move(1, "withdraw", main, 5000), true)
    eq({ move(1, "close", own) }, { false, "not_here", "error" })
    eq({ move(1, "open", 2, 1) }, { false, "not_here", "error" })
    eq({ move(1, "settings", own, 1) }, { false, "not_here", "error" })
end)

test("a limit a day counts what was moved, for every account on its own", function()
    start(function(config)
        config.Channels.branch.withdraw = { day = 1000 }
    end)
    open(1)
    local main, own = numberOf(1, 1), numberOf(1, 2)
    eq(move(1, "withdraw", main, 700), true)
    eq({ move(1, "withdraw", main, 400) }, { false, "day", "error", 300 })
    eq(move(1, "withdraw", main, 300), true)
    eq({ move(1, "withdraw", main, 1) }, { false, "day_over", "error", 1000 })
    eq(move(1, "withdraw", own, 1000), true)
    eq({ move(1, "withdraw", own, 1) }, { false, "day_over", "error", 1000 })
    W.run(86400 * 1000)
    eq(move(1, "withdraw", own, 1000), true, "a new day")
end)

test("closing the window and opening it again does not get around the limit of a day", function()
    start(function(config)
        config.Channels.branch.transfer = { day = 1000 }
    end)
    open(1)
    local main, theirs = numberOf(1, 1), numberOf(2, 1)
    for _ = 1, 4 do
        request = request + 1
        W.events["raven_banking:move"](1, request, DOES.transfer, main, 1000, tostring(theirs))
        W.events["raven_banking:leave"](1)
        W.events["raven_banking:use"](1, 2, 1)
        W.run(3)
    end
    W.run(5000)
    eq({ W.players[1].bank, W.players[2].bank }, { 49000, 9000 })
    eq(answerOf(request), false)
end)

test("a window that was opened again shows what the move before it left", function()
    start()
    open(1)
    request = request + 1
    W.events["raven_banking:move"](1, request, DOES.withdraw, numberOf(1, 2), 1000)
    W.events["raven_banking:leave"](1)
    W.events["raven_banking:use"](1, 2, 1)
    W.run(5000)
    local args = last("raven_banking:accounts").args
    eq({ BankWire.accounts.unpackAll(args[1])[2].balance, args[2] }, { 4000, 11000 })
end)

test("a fee is taken on top, and there has to be enough for it", function()
    start(function(config)
        config.Channels.branch.transfer = { fee = { flat = 10, percent = 1 } }
    end)
    open(1)
    local own, theirs = numberOf(1, 2), numberOf(2, 2)
    eq({ move(1, "transfer", own, 5000, tostring(theirs)) }, { false, "no_money", "error" })
    eq({ select(4, move(1, "transfer", own, 1000, tostring(theirs))) }, { 1000, 20 })
    eq(W.call(W.out.getBalance, own), 3980)
    eq(W.call(W.out.getBalance, theirs), 6000)
end)

test("a hook that answers nonsense does not hand out money", function()
    for _, value in ipairs({ -500, 0 / 0, math.huge, "free", {} }) do
        W.hooks = function(hooks)
            hooks.Fee = function()
                return value
            end
        end
        start()
        W.hooks = nil
        open(1)
        local own = numberOf(1, 2)
        local ok = move(1, "withdraw", own, 100)
        local left = W.call(W.out.getBalance, own)
        assert(ok and left <= 4900 or not ok and left == 5000, tostring(value))
    end
end)

test("hooks can say no", function()
    W.hooks = function(hooks)
        hooks.WillMove = function(_, action)
            return action ~= "withdraw", "no_access"
        end
        hooks.WillClose = function()
            return false
        end
        hooks.WillCreate = function()
            error("a mistake in a hook")
        end
    end
    start()
    W.hooks = nil
    open(1)
    local own = numberOf(1, 2)
    eq({ move(1, "withdraw", own, 100) }, { false, "no_access", "error" })
    eq({ move(1, "close", own) }, { false, "refused", "error" })
    eq(move(1, "deposit", own, 100), true)
end)

test("numbers that do not exist: after ten of them it waits", function()
    start(function(config)
        config.WrongNumbers = { most = 10, minutes = 5 }
    end)
    open(1)
    local theirs = numberOf(2, 1)
    for _ = 1, 10 do
        eq({ read(1, "number", "1234567890") }, { false, "bad_number", "error" })
    end
    eq({ read(1, "number", tostring(theirs)) }, { false, "wrong_numbers", "error", 5 })
    eq({ move(1, "transfer", numberOf(1, 1), 5, tostring(theirs)) }, { false, "wrong_numbers", "error", 5 })
    W.quit(1)
    W.enter(1, "sara")
    W.run(1000)
    open(1)
    eq(read(1, "number", tostring(theirs)), false, "joining again does not help")
    W.run(301 * 1000)
    eq({ read(1, "number", tostring(theirs)) }, { true, theirs, "omar B." })
end)

test("opening costs, has a limit and gives back nothing it should not", function()
    start(function(config)
        config.Accounts.personal.create = { most = 2, price = { account = "bank", count = 5000 } }
    end)
    open(1)
    local kind = BankAccounts.book.kind("personal").index
    eq(move(1, "open", kind, 3, "Car"), true)
    eq(W.players[1].bank, 45000)
    eq({ move(1, "open", kind, 3, "House") }, { false, "kind_most", "error" })
    eq(#W.call(W.out.getAccounts, 1), 3)
    open(2)
    W.players[2].bank = 10
    eq({ move(2, "open", kind, 3) }, { false, "no_money", "error" })
    eq(#W.call(W.out.getAccounts, 2), 2)
    eq(#W.accounts, 5 + W.agencies(), "the account that was not paid for is gone, the ones of the jobs stay")
end)

test("many at once do not get more accounts than allowed", function()
    start(function(config)
        config.Accounts.personal.create = { most = 2 }
    end)
    open(1)
    local kind = BankAccounts.book.kind("personal").index
    for _ = 1, 8 do
        request = request + 1
        W.events["raven_banking:move"](1, request, DOES.open, kind, 1, "x")
        W.events["raven_banking:leave"](1)
        W.events["raven_banking:use"](1, 2, 1)
        W.run(5)
    end
    W.run(5000)
    assert(#W.call(W.out.getAccounts, 1) <= 3, "main and two")
end)

test("a job and a requirement keep a kind for some", function()
    start(function(config)
        config.Accounts.personal.create = { jobs = { police = 2 }, require = { groups = { vip = true } } }
    end)
    open(1)
    local kind = BankAccounts.book.kind("personal").index
    eq({ move(1, "open", kind, 1) }, { false, "no_access", "error" })
    W.players[1].job, W.players[1].grade = "police", 2
    W.allowed = false
    eq({ move(1, "open", kind, 1) }, { false, "no_access", "error" })
    W.allowed = nil
    eq(move(1, "open", kind, 1), true)
end)

test("closing sends the rest to the main account, and the number is gone", function()
    start()
    open(1)
    local main, own = numberOf(1, 1), numberOf(1, 2)
    eq({ move(1, "close", main) }, { false, "account_main", "error" })
    eq(move(1, "close", own), true)
    eq(W.players[1].bank, 55000)
    eq({ move(1, "deposit", own, 5) }, { false, "not_yours", "error" })
    open(2)
    eq({ move(2, "transfer", numberOf(2, 1), 5, tostring(own)) }, { false, "bad_number", "error" })
end)

test("the history of an account", function()
    start()
    open(1)
    local own, theirs = numberOf(1, 2), numberOf(2, 1)
    eq(move(1, "transfer", own, 1200, tostring(theirs), "  rent \n of May "), true)
    local ok, rows, further, days, count = read(1, "history", own)
    eq({ ok, further, days, count }, { true, false, { 29, 5000, 1200 }, 30 })
    local row = BankWire.history.unpack(rows[1])
    eq({ row.amount, row.after, row.who, row.other, row.person, row.note }, { -1200, 3800, 0, theirs, "omar B.", "rent of May" })
    eq(M.KINDS[row.kind], "transfer")
    open(2)
    row = BankWire.history.unpack(select(2, read(2, "history", theirs))[1])
    eq({ row.amount, row.after, row.who, row.person }, { 1200, 9200, "sara B.", "sara B." })
    local _, page, _, nothing = read(1, "history", own, row.id)
    eq(nothing, nil, "the days only come with the first page")
    assert(#page >= 1)
end)

test("the days of the graph", function()
    start(function(config)
        config.History.graph = 7
    end)
    open(1)
    local own = numberOf(1, 2)
    assert(W.call(W.out.remove, own, 300))
    W.epoch = W.epoch + 2 * 86400
    assert(W.call(W.out.add, own, 50))
    open(1)
    local _, _, _, days, count, today = read(1, "history", own)
    eq({ days, count }, { { 4, 5000, 300, 6, 50, 0 }, 7 })
    eq(os.date("%H:%M:%S", today), "00:00:00")
    W.epoch = W.epoch - 2 * 86400
    Config.History.graph = false
    eq({ select(4, read(1, "history", own)) }, {})
    Config.History.graph, Config.History.days = 30, 5
    eq(select(5, read(1, "history", own)), 5, "not longer than the rows are kept")
    Config.History.others = false
    eq({ select(4, read(1, "history", numberOf(1, 1))) }, {}, "a balance that cannot be counted back")
end)

test("a row that is written while the history is read waits for the next time", function()
    start()
    open(1)
    local own = numberOf(1, 2)
    local plain = Config.DatabaseHistory
    function Config.DatabaseHistory(account, ...)
        local rows = plain(account, ...)
        W.history[#W.history + 1] = { account = account, id = rows[1].id + 1, kind = M.KIND.deposit, amount = 7, after = 5007 }
        return rows
    end
    local _, rows, _, days = read(1, "history", own)
    Config.DatabaseHistory = plain
    eq({ BankWire.history.unpack(rows[1]).after, days }, { 5000, { 29, 5000, 0 } })
    eq(select(4, read(1, "history", own)), { 29, 5007, 0 })
end)

test("what other scripts do to the main account is in its history", function()
    start()
    open(1)
    local player = W.players[1]
    for i = 1, 3 do
        player.bank = player.bank + 100
        W.fire("esx:addAccountMoney", 1, "bank", 100, "paycheck")
    end
    player.bank = player.bank - 50
    W.fire("esx:removeAccountMoney", 1, "bank", 50, "fine")
    W.fire("esx:addAccountMoney", 1, "money", 50, "not the bank")
    local _, rows = read(1, "history", numberOf(1, 1))
    local list = BankWire.history.unpackAll(rows)
    eq(#list, 2)
    eq({ list[1].amount, list[1].after, list[1].note }, { -50, 50250, "fine" })
    eq({ list[2].amount, list[2].after, list[2].note }, { 300, 50300, "paycheck" })
end)

test("what the core calls Unknown gets no note", function()
    start()
    W.players[1].bank = W.players[1].bank + 5
    W.fire("esx:addAccountMoney", 1, "bank", 5, "Unknown")
    open(1)
    local _, rows = read(1, "history", numberOf(1, 1))
    eq(BankWire.history.unpack(rows[1]).note or "", "")
end)

test("people close by and the last ones", function()
    start()
    open(1)
    local ok, near, recent = read(1, "people")
    eq({ ok, #near, #recent }, { true, 1, 0 })
    eq(BankWire.people.unpack(near[1]), { number = numberOf(2, 1), person = "omar B." })
    W.players[2].coords = vector3(50.0, 0.0, 0.0)
    move(1, "transfer", numberOf(1, 1), 5, tostring(numberOf(2, 2)))
    ok, near, recent = read(1, "people")
    eq({ ok, #near, #recent }, { true, 0, 1 })
end)

test("exports answer scripts and refuse nonsense", function()
    start()
    W.invoking = "my_shop"
    local own, main = numberOf(1, 2), numberOf(1, 1)
    eq({ W.call(W.out.add, own, -5) }, { false, "bad_amount" })
    eq({ W.call(W.out.add, own, 0 / 0) }, { false, "bad_amount" })
    eq({ W.call(W.out.add, own, "5") }, { false, "bad_amount" })
    eq({ W.call(W.out.add, "nobody", 5) }, { false, "bad_number" })
    eq({ W.call(W.out.remove, own, 5001) }, { false, "no_money" })
    eq({ W.call(W.out.transfer, own, own, 5) }, { false, "same_account" })
    eq(W.call(W.out.remove, "main:sara", 100, { note = "tax" }), true)
    eq(W.players[1].bank, 49900)
    eq(W.call(W.out.getBalance, main), 49900)
    eq({ W.call(W.out.close, main) }, { false, "account_main" })
    eq({ W.call(W.out.close, own) }, { false, "account_busy" })
    eq(W.call(W.out.add, own, 5, { ref = "a" }), true)
    eq(W.call(W.out.add, own, 5, { ref = "a" }), true)
    eq({ W.call(W.out.add, own, 6, { ref = "a" }) }, { false, "ref_used" })
    eq(W.call(W.out.getBalance, own), 5005)
    W.invoking = "another"
    eq(W.call(W.out.add, own, 5, { ref = "a" }), true)
    eq(W.call(W.out.getBalance, own), 5010, "references of two scripts are not the same")
    W.invoking = nil
end)

test("rows that wait are sent when the resource stops", function()
    start()
    W.players[1].bank = W.players[1].bank + 250
    W.fire("esx:addAccountMoney", 1, "bank", 250, "paycheck")
    local before = #W.history
    W.fire("onResourceStop", "another")
    W.run(1)
    eq(#W.history, before)
    W.fire("onResourceStop", "raven_banking")
    eq(BankHistory.waiting(), 0, "nothing runs any more after this")
    W.run(5)
    eq({ W.history[#W.history].amount, W.history[#W.history].note }, { 250, "paycheck" })
end)

test("somebody who is not here", function()
    start()
    W.quit(2)
    eq(W.call(W.out.getBalance, "main:omar"), nil)
    eq({ W.call(W.out.remove, "main:omar", 5) }, { false, "offline" })
    eq(W.call(W.out.add, "main:omar", 70), true)
    W.enter(2, "omar")
    W.run(3000)
    eq(W.players[2].bank, 8070)
end)

test("only staff who asked can add ATMs, and only around them", function()
    start()
    local scanned = W.events["raven_banking:scanned"]
    scanned(1, { 1, 20.0, 0.0, 0.0 })
    W.run(100)
    eq(#W.flags, 1)
    eq(#W.places, 0)
    W.commands.bankscan(1)
    scanned(1, { 1, 20.0, 0.0, 0.0, 1, 21.0, 0.0, 0.0, 1, 500.0, 0.0, 0.0, 2, 30.0, 0.0, 0.0, 1, 0 / 0, 0.0, 0.0, "x", {}, 1, 2, 1, 1.0, 0.0, 0.0 })
    W.run(100)
    eq(#W.places, 1, "one new one, its twin and the known one are left out")
    scanned(1, { 1, 40.0, 0.0, 0.0 })
    W.run(100)
    eq(#W.places, 1, "asked once, answered once")
    W.players[1].coords = vector3(20.0, 0.0, 0.0)
    open(1, 1, BankBook.FOUND + 1)
    assert(last("raven_banking:show"), "it can be used at once")
end)

test("an ATM the server does not know", function()
    start()
    open(1, 1, BankBook.LOOSE)
    eq(last("raven_banking:show"), nil)
    start(function(config)
        config.Strict = false
    end)
    open(1, 1, BankBook.LOOSE)
    assert(last("raven_banking:show"))
    open(2, 2, BankBook.LOOSE)
    eq(last("raven_banking:show").to, 1, "a branch is no ATM")
end)

test("old rows go and the balances still add up", function()
    start(function(config)
        config.History.days = 1
    end)
    local left, moved = 3, 0
    Config.DatabaseCleanHistory = function()
        left = left - 1
        return left
    end
    Config.DatabaseCleanMoves = function()
        moved = moved + 1
        return 0
    end
    Config.DatabaseWrong = function(after)
        if after == 0 then
            return { { number = 1, owner = "sara", balance = 5, sum = 6 } }, 9
        end
        return {}, nil
    end
    eq({ W.call(BankClean.old) }, { 3, 0 })
    eq(W.call(BankClean.check), 1)
    eq(moved, 1)
end)
