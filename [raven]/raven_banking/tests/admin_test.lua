load_module("raven_banking/tests/world.lua")

--@ The window of staff: who gets it, what it finds and shows, and freezing from it

local M, ADMIN, DOES
local request = 0
local SARA <const>, OMAR <const>, KIM <const> = 1, 2, 3
local NAMES <const> = { "sara", "omar", "kim" }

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

local function ask(playerId, what, ...)
    return send("raven_banking:adminAsk", playerId, assert(ADMIN[what], what), ...)
end

local function start(change)
    W.fresh()
    for _, name in ipairs(NAMES) do
        W.character(name, 10000, 100000)
    end
    W.boot(function(config)
        config.Features.admin = true
        if change then
            change(config)
        end
    end)
    M, ADMIN, DOES = BankMove, BankWire.ADMINS, BankWire.DOES
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
    W.aces[KIM] = "command.bankadmin"
    W.said, W.flags, W.sent = {}, {}, {}
end

local function command(playerId)
    W.commands.bankadmin(playerId, {})
    W.run(100)
end

local function got(playerId, name)
    for _, row in ipairs(W.sent) do
        if row.to == playerId and row.name == name then
            return row
        end
    end
end

local function mainOf(name)
    return W.call(W.out.getAccount, "main:" .. name).number
end

--@ An account of sara with 50000 in it
local function shared(name)
    W.events["raven_banking:use"](SARA, 2, 1)
    W.run(200)
    local ok, number = send("raven_banking:move", SARA, DOES.open, BankAccounts.book.kind("shared").index, 1, name or "Boat")
    assert(ok, number)
    assert(W.call(W.out.add, number, 50000))
    return number
end

local function found(playerId, text)
    local ok, rows, more = ask(playerId, "find", text)
    assert(ok, rows)
    return BankWire.found.unpackAll(rows), more
end

local function numbers(rows)
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = row.number
    end
    table.sort(out)
    return out
end

local function looks()
    local count = 0
    for _, title in ipairs(W.logs) do
        count = count + (title == "Account looked at" and 1 or 0)
    end
    return count
end

local function clean()
    eq(W.errors, {})
    eq(W.wrong(), {})
end

test("only who has the ace gets the window, and an ask without it is noticed", function()
    start()
    command(OMAR)
    eq({ got(OMAR, "raven_banking:admin"), W.said[1].key }, { nil, "no_access" })
    eq(ask(OMAR, "find", "sara"), nil)
    eq(ask(OMAR, "freeze", mainOf("sara"), "Tax"), nil)
    eq({ #W.flags, W.flags[1].id }, { 2, OMAR })
    eq({ W.call(W.out.openAdmin, OMAR) }, { false, "no_access" })
    command(KIM)
    assert(got(KIM, "raven_banking:admin"))
    eq(#found(KIM, "sara"), 1)
    assert(W.call(W.out.openAdmin, KIM))
    clean()
end)

test("somebody whose right was just taken away is late, not cheating", function()
    start()
    command(KIM)
    W.aces[KIM] = nil
    W.events["raven_banking:adminAsk"](KIM, 1, ADMIN.find, "sara")
    W.events["raven_banking:adminAsk"](KIM, 2, ADMIN.find, "omar")
    W.run(100)
    eq({ answerOf(1), answerOf(2), #W.flags }, { nil, nil, 0 })
end)

test("the right is asked for every time, so taking it away ends the window", function()
    start()
    command(KIM)
    W.aces[KIM] = nil
    eq(ask(KIM, "freeze", mainOf("sara"), "Tax"), nil)
    assert(got(KIM, "raven_banking:close"))
    eq(W.said[#W.said].key, "no_access")
    eq(W.accounts[1].frozen, 0)
    eq(#W.flags, 0)
end)

test("nothing answers before the window is open, after it closed or after a bank opened", function()
    start()
    eq(ask(KIM, "find", "sara"), nil)
    assert(got(KIM, "raven_banking:close"))
    command(KIM)
    found(KIM, "sara")
    W.events["raven_banking:leave"](KIM)
    W.run(10)
    eq(ask(KIM, "find", "sara"), nil)
    command(KIM)
    W.events["raven_banking:use"](KIM, 2, 1)
    W.run(200)
    eq(ask(KIM, "find", "sara"), nil)
    eq(#W.flags, 0, "staff who are late are not cheating")
end)

test("opening it ends the bank window of the same player", function()
    start()
    W.events["raven_banking:use"](KIM, 2, 1)
    W.run(200)
    command(KIM)
    local ok = send("raven_banking:move", KIM, DOES.deposit, mainOf("kim"), 10)
    eq(ok == true, false)
    eq(W.players[KIM].bank, 100000)
end)

test("found by id, number, a part of it, name in any case, identifier, account name and job", function()
    start()
    local boat = shared("Boat of Joy")
    local own = mainOf("sara")
    command(KIM)
    local both = numbers({ { number = own }, { number = boat } })
    eq(numbers(found(KIM, "1")), both)
    eq(found(KIM, tostring(own))[1].number, own)
    eq(found(KIM, BankNumber.show(boat, Config.NumberFormat))[1].number, boat)
    local part = {}
    for _, row in ipairs(found(KIM, tostring(boat):sub(4, 9))) do
        part[row.number] = true
    end
    assert(part[boat])
    eq(numbers(found(KIM, "SARA b")), both)
    eq(numbers(found(KIM, "sara")), both)
    eq(numbers(found(KIM, "joy")), { boat })
    local job = assert(W.call(W.out.getAccount, "job:police"))
    eq(numbers(found(KIM, "poli")), { job.number })
    eq(#found(KIM, "nobody at all"), 0)
    eq(#found(KIM, "%"), 0, "signs of a query are letters")
    clean()
end)

test("a row says who, how much, whether they are here, and nothing it does not know", function()
    start()
    command(KIM)
    local row = found(KIM, "sara")[1]
    eq({ row.balance, row.person, row.id, row.owner, row.frozen, row.closed }, { 100000, "sara Berg", SARA, "sara", nil, nil })
    W.quit(SARA)
    W.run(100)
    row = found(KIM, "sara")[1]
    eq({ row.balance, row.id }, { 100000, nil })
    W.users.sara.bank = nil
    eq(found(KIM, "sara")[1].balance, nil)
end)

test("without a text every frozen account comes, and more than the config says is cut", function()
    start(function(config)
        config.Features.admin = { most = 5 }
    end)
    command(KIM)
    eq(#found(KIM), 0)
    W.call(W.out.freeze, mainOf("omar"), "Debt")
    local rows, more = found(KIM)
    eq({ #rows, rows[1].person, rows[1].frozen, more }, { 1, "omar Berg", "Debt", false })
    for i = 1, 6 do
        W.call(W.out.create, "sara", "personal", { name = "Pot " .. i })
    end
    rows, more = found(KIM, "sara")
    eq({ #rows, more }, { 5, true })
end)

test("looking into an account shows members, money, history and events, and is written down once", function()
    start()
    local number = shared()
    assert(W.call(W.out.setMember, number, OMAR, { set = "spend", once = 300 }))
    send("raven_banking:move", SARA, DOES.deposit, number, 70)
    command(KIM)
    W.logs = {}
    local ok, account, people, grades, log, rows, more, days, count, today = ask(KIM, "look", number)
    assert(ok, account)
    account, people, log, rows = BankWire.found.unpack(account), BankWire.members.unpackAll(people), BankWire.log.unpackAll(log), BankWire.history.unpackAll(rows)
    eq({ account.number, account.balance, account.name }, { number, 50070, "Boat" })
    eq({ people[1].person, people[1].role, people[2].person, people[2].once, people[2].fixed }, { "sara Berg", "owner", "omar Berg", 300, true })
    eq({ rows[1].amount, rows[1].after, #grades, more }, { 70, 50070, 0, false })
    assert(#log >= 1 and days and count and today)
    ask(KIM, "look", number)
    eq(looks(), 1)
    clean()
end)

test("whoever asks for an account and closes the window at once is written down too, and gets nothing", function()
    start()
    command(KIM)
    W.logs = {}
    W.events["raven_banking:adminAsk"](KIM, 900001, ADMIN.look, mainOf("sara"))
    W.events["raven_banking:leave"](KIM)
    W.run(3000)
    eq({ looks(), answerOf(900001) }, { 1, nil })
end)

test("the history of an account comes only after looking into it", function()
    start()
    local sara, omar = mainOf("sara"), mainOf("omar")
    command(KIM)
    W.logs = {}
    eq({ ask(KIM, "history", sara, math.maxinteger) }, { false, "refused", "error" })
    assert(ask(KIM, "look", sara))
    assert(ask(KIM, "look", omar))
    assert(ask(KIM, "history", sara, math.maxinteger), "both were looked at")
    eq(looks(), 2)
    command(KIM)
    eq((ask(KIM, "history", sara, math.maxinteger)), false, "a new window starts from nothing")
end)

test("looks = false writes nothing down and older rows still come", function()
    start(function(config)
        config.Features.admin = { looks = false }
    end)
    command(KIM)
    W.logs = {}
    assert(ask(KIM, "look", mainOf("sara")))
    assert(ask(KIM, "history", mainOf("sara"), math.maxinteger))
    eq(looks(), 0)
end)

test("one search at a time for each of the staff", function()
    start()
    command(KIM)
    W.events["raven_banking:adminAsk"](KIM, 900001, ADMIN.find, "sara")
    W.events["raven_banking:adminAsk"](KIM, 900002, ADMIN.find, "omar")
    W.run(3000)
    eq({ (answerOf(900001)), (answerOf(900002)) }, { true, false })
    eq(#found(KIM, "omar"), 1)
end)

test("a job account shows its grades and none of them can be changed there", function()
    start()
    local number = W.call(W.out.getAccount, "job:police").number
    command(KIM)
    local ok, account, _, grades = ask(KIM, "look", number)
    assert(ok, account)
    grades = BankWire.grades.unpackAll(grades)
    assert(#grades > 0)
    for _, grade in ipairs(grades) do
        eq(grade.fixed, true)
    end
end)

test("older rows come page by page", function()
    start()
    local number = shared()
    for i = 1, 70 do
        assert(W.call(W.out.add, number, i))
    end
    command(KIM)
    local _, _, _, _, _, rows, more = ask(KIM, "look", number)
    local seen = #rows
    eq(more, true)
    while more do
        local ok, next, again = ask(KIM, "history", number, BankWire.history.unpack(rows[#rows]).id)
        assert(ok, next)
        rows, more, seen = next, again, seen + #next
    end
    eq(seen, 71)
end)

test("freezing needs a reason, holds the money, tells the owner and is written down", function()
    start()
    local number = shared()
    command(KIM)
    W.logs = {}
    eq({ ask(KIM, "freeze", number, "") }, { false, "freeze_why", "error" })
    eq({ ask(KIM, "freeze", number, "  ") }, { false, "freeze_why", "error" })
    eq({ ask(KIM, "freeze", number, 5) }, { false, "freeze_why", "error" })
    local ok, account, log = ask(KIM, "freeze", number, "Tax debt")
    assert(ok, account)
    eq(BankWire.found.unpack(account).frozen, "Tax debt")
    local newest = BankWire.log.unpackAll(log)[1]
    eq({ M.DEEDS[newest.kind], newest.who, newest.text }, { "frozen", "kim Berg", "Tax debt" })
    eq(select(2, send("raven_banking:move", SARA, DOES.withdraw, number, 10)), "frozen")
    eq(W.logs, { "Account frozen" })
    ok, account = ask(KIM, "freeze", number)
    assert(ok, account)
    eq(BankWire.found.unpack(account).frozen, nil)
    eq({ ask(KIM, "freeze", number) }, { false, "not_frozen", "error" })
    assert(send("raven_banking:move", SARA, DOES.withdraw, number, 10))
    clean()
end)

test("an account that is frozen is not called failed because reading it again failed", function()
    start()
    local number = mainOf("sara")
    command(KIM)
    local seen = Config.DatabaseSeen
    Config.DatabaseSeen = function()
        error("gone")
    end
    eq({ ask(KIM, "freeze", number, "Tax") }, { true })
    Config.DatabaseSeen = seen
    eq(found(KIM)[1].frozen, "Tax")
end)

test("freeze = false only looks, and with freezing off nothing is frozen from here either", function()
    start(function(config)
        config.Features.admin = { freeze = false }
    end)
    command(KIM)
    eq({ ask(KIM, "freeze", mainOf("sara"), "Tax") }, { false, "not_here", "error" })
    assert(ask(KIM, "look", mainOf("sara")))
    start(function(config)
        config.Features.freeze = false
    end)
    command(KIM)
    eq({ ask(KIM, "freeze", mainOf("sara"), "Tax") }, { false, "not_here", "error" })
    eq(#found(KIM), 0)
end)

test("a closed account can be found and looked at, not frozen", function()
    start()
    local _, number = W.call(W.out.create, "sara", "personal", { name = "Old" })
    assert(W.call(W.out.close, number))
    command(KIM)
    eq(found(KIM, tostring(number))[1].closed, true)
    assert(ask(KIM, "look", number))
    eq({ ask(KIM, "freeze", number, "Tax") }, { false, "bad_number", "error" })
end)

test("an account that was closed while it was frozen is closed", function()
    start()
    local _, number = W.call(W.out.create, "sara", "personal", { name = "Old" })
    assert(W.call(W.out.freeze, number, "Tax"))
    assert(W.call(W.out.close, number))
    command(KIM)
    local row = found(KIM, tostring(number))[1]
    eq({ row.closed, row.frozen, row.since }, { true, nil, nil })
    row = W.call(W.out.findAccounts, tostring(number))[1]
    eq({ row.closed, row.frozen }, { true, nil })
end)

test("what is not a request is refused, and does not break the window", function()
    start()
    command(KIM)
    for _, wrong in ipairs({ { "find", 5 }, { "find", {} }, { "look" }, { "look", "1" }, { "look", 1.5 }, { "look", -1 }, { "history", mainOf("sara") }, { "history", mainOf("sara"), "x" }, { "freeze", {}, "Tax" } }) do
        eq((ask(KIM, table.unpack(wrong))), false)
    end
    W.events["raven_banking:adminAsk"](KIM, "x", 1)
    W.events["raven_banking:adminAsk"](KIM, 1, 99)
    W.run(10)
    eq(#W.flags, 2)
    eq(#found(KIM, "sara"), 1)
    eq(W.errors, {})
end)

test("a database that is gone gives an answer and the next try works", function()
    start()
    command(KIM)
    local number = mainOf("sara")
    W.failRate = 1
    eq({ ask(KIM, "find", "sara") }, { false, "staff_database", "error" })
    eq({ ask(KIM, "look", number) }, { false, "staff_database", "error" })
    eq({ ask(KIM, "freeze", number, "Tax") }, { false, "staff_database", "error" })
    W.failRate = nil
    eq(#found(KIM, "sara"), 1)
    assert(ask(KIM, "freeze", number, "Tax"))
end)

test("a script that asks what a phone can do hears nothing of it", function()
    start()
    local features = W.call(W.out.getInfo, "phone").features
    eq({ features.admin, features.number }, { nil, true })
end)

test("it is off until the config says so", function()
    start(function(config)
        config.Features.admin = nil
    end)
    eq(W.commands.bankadmin, nil)
end)

test("admin = false leaves no command, no event and no answer", function()
    start(function(config)
        config.Features.admin = false
    end)
    eq({ W.commands.bankadmin, W.events["raven_banking:adminAsk"] }, {})
    eq({ W.call(W.out.openAdmin, KIM) }, { false, "not_here" })
    eq({ W.call(W.out.findAccounts, "sara") }, { false, "not_here" })
end)

test("without the command the export still opens it, with the same ace", function()
    start(function(config)
        config.AdminCommand = false
    end)
    eq(W.commands.bankadmin, nil)
    eq({ W.call(W.out.openAdmin, SARA) }, { false, "no_access" })
    assert(W.call(W.out.openAdmin, KIM))
end)

test("another script finds the same accounts with plain fields", function()
    start()
    local row = W.call(W.out.findAccounts, "sara")[1]
    eq({ row.number, row.kind, row.owner, row.person, row.balance, row.source, row.closed }, { mainOf("sara"), "main", "sara", "sara Berg", 100000, SARA, false })
end)
