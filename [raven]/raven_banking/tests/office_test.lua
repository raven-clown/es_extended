load_module("raven_banking/tests/world.lua")

--@ ATMs placed in the game, cards and PINs, payments two people have to agree to, paying a whole job, and transfers that repeat

local O, DOES, READS
local request = 0
local SARA <const>, OMAR <const>, MAY <const>, POLL <const>, KIM <const> = 1, 2, 3, 4, 5
local NAMES <const> = { "sara", "omar", "may", "poll", "kim" }
local ATM <const>, BRANCH <const> = 1, 2
local DAY <const> = 86400000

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
    return send("raven_banking:move", playerId, assert(DOES[action], action), ...)
end

local function read(playerId, what, ...)
    return send("raven_banking:read", playerId, assert(READS[what], what), ...)
end

local function out(name, ...)
    return W.call(W.out[name], ...)
end

local function open(playerId, place)
    W.events["raven_banking:use"](playerId, place or BRANCH, 1)
    W.run(300)
end

local function said(playerId, key)
    local count, last = 0, nil
    for _, row in ipairs(W.said) do
        if row.to == playerId and row.key == key then
            count, last = count + 1, row
        end
    end
    return last, count
end

local function shows(playerId)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.to == playerId and row.name == "raven_banking:show" then
            return BankWire.accounts.unpackAll(row.args[4]), BankWire.approvals.unpackAll(row.args[8])
        elseif row.to == playerId and row.name == "raven_banking:accounts" then
            return BankWire.accounts.unpackAll(row.args[1]), BankWire.approvals.unpackAll(row.args[4])
        end
    end
end

local function shown(playerId, number)
    for _, account in ipairs((shows(playerId))) do
        if account.number == number then
            return account
        end
    end
end

local function mainOf(name)
    return out("getAccount", "main:" .. name).number
end

local function balance(number)
    return out("getBalance", number)
end

local function bank(playerId)
    return W.players[playerId].bank
end

--@ sara, omar and may manage the police, poll is in it too
local function boot(change)
    W.boot(change)
    O, DOES, READS = BankOffice, BankWire.DOES, BankWire.READS
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
end

local function hire()
    for id, grade in ipairs({ 4, 4, 4, 0 }) do
        W.hire(id, "police", grade, true)
    end
    W.run(300)
end

local function begin(change, money)
    W.fresh()
    for _, name in ipairs(NAMES) do
        W.character(name, 10000, 100000)
    end
    boot(change)
    hire()
    W.saveAll()
    local number = out("getAccount", "job:police").number
    assert(out("add", number, money or 500000))
    for id in ipairs(NAMES) do
        open(id)
    end
    W.said, W.flags = {}, {}
    return number
end

local function start(features, money)
    return begin(function(config)
        for name, value in pairs(features or {}) do
            config.Features[name] = value
        end
    end, money)
end

--@ The answer as soon as it is there
local function quick(playerId, action, ...)
    request = request + 1
    W.events["raven_banking:move"](playerId, request, DOES[action], ...)
    for _ = 1, 3000 do
        W.run(1)
        if answerOf(request) ~= nil then
            break
        end
    end
    return answerOf(request)
end

--@ The power goes and comes back
local function restart(features)
    W.boot(function(config)
        for name, value in pairs(features or {}) do
            config.Features[name] = value
        end
    end)
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
    hire()
    for id in ipairs(NAMES) do
        open(id)
    end
end

local ALL <const> = 5 * 110000 + 500000

local function clean(total)
    W.run(5000)
    eq(W.total() + W.fees(), total or ALL)
    eq(W.wrong(), {})
    eq(W.errors, {})
    eq(W.unfinished(), 0)
end

--@ Placing

local function place(playerId, x, heading, model)
    W.players[playerId].coords = vector3(x, 0.0, 0.0)
    W.commands.bankplace(playerId, {})
    W.events["raven_banking:placed"](playerId, x, 1.0, -1.0, heading, model)
    W.run(200)
end

test("place: an ATM is there for everybody at once, after a restart too, and gone when it is taken away", function()
    start()
    place(SARA, 300.0, 370.0, 1)
    assert(said(SARA, "place_added"))
    eq({ #W.places, W.places[1].heading, W.places[1].model }, { 1, 10.0, "prop_atm_01" })
    local point = BankBook.FOUND + 1
    eq(GlobalState.raven_banking[1][7], 1)
    W.saveAll()
    restart()
    eq({ GlobalState.raven_banking[1][2], GlobalState.raven_banking[1][6] }, { 1, 10.0 })
    W.sent = {}
    W.players[OMAR].coords = vector3(300.0, 0.0, 0.0)
    W.events["raven_banking:use"](OMAR, ATM, point)
    W.run(300)
    assert(shown(OMAR, mainOf("omar")))

    W.players[SARA].coords = vector3(301.0, 0.0, 0.0)
    W.commands.bankplace(SARA, { "remove" })
    W.run(300)
    assert(said(SARA, "place_removed"))
    eq({ #W.places, #GlobalState.raven_banking }, { 0, 0 })
    eq((move(OMAR, "withdraw", mainOf("omar"), 10)), nil, "whoever stood there can not go on")
    eq(W.players[OMAR].cash, 10000)
    W.commands.bankplace(SARA, { "remove" })
    W.run(300)
    assert(said(SARA, "place_none"))
    W.saveAll()
    restart()
    eq(#GlobalState.raven_banking, 0)
end)

test("place: only who asked, only around them, and not where one is already", function()
    start()
    W.events["raven_banking:placed"](OMAR, 300.0, 0.0, 0.0, 0.0, 1)
    W.run(100)
    eq({ #W.flags, #W.places }, { 1, 0 })
    W.commands.bankplace(SARA, {})
    W.events["raven_banking:placed"](SARA, 300.0, 0.0, 0.0, 0.0, 1)
    W.run(100)
    assert(said(SARA, "place_far"))
    for _, wrong in ipairs({ { 0 / 0, 0.0, 0.0, 0.0, 1 }, { 5.0, 5.0, 0.0, "x", 1 }, { 5.0, 5.0, 0.0, 0.0, 9 }, { 5.0, 5.0, 0.0, 0.0, 1.5 }, { {}, 5.0, 0.0, 0.0, 1 } }) do
        W.said = {}
        W.players[SARA].coords = vector3(5.0, 5.0, 0.0)
        W.commands.bankplace(SARA, {})
        W.events["raven_banking:placed"](SARA, table.unpack(wrong))
        W.run(100)
        assert(said(SARA, "refused"))
    end
    W.commands.bankplace(SARA, {})
    W.events["raven_banking:placed"](SARA)
    W.run(100)
    eq({ #W.places, #W.flags }, { 0, 1 }, "leaving it is fine")
    place(SARA, 300.0, 0.0, 1)
    W.said = {}
    place(SARA, 300.0, 0.0, 1)
    assert(said(SARA, "place_known"))
    W.commands.bankplace(SARA, { "bank" })
    assert(said(SARA, "place_unknown"))
    eq(#W.places, 1)
end)

test("place: the database is away while one is placed or taken away", function()
    start()
    W.failAt = W.steps + 1
    place(SARA, 300.0, 0.0, 1)
    assert(said(SARA, "database"))
    eq(#(GlobalState.raven_banking or {}), 0)
    place(SARA, 300.0, 0.0, 1)
    W.said = {}
    W.failAt = W.steps + 1
    W.commands.bankplace(SARA, { "remove" })
    W.run(200)
    assert(said(SARA, "database"))
    eq({ #W.places, #GlobalState.raven_banking }, { 1, 1 })
end)

--@ Card

test("card: an ATM wants one, a branch and a phone do not", function()
    start({ card = { items = { "bank_card", "gold_card" } } })
    W.sent = {}
    open(SARA, ATM)
    eq({ shows(SARA) }, {})
    assert(said(SARA, "no_card"))
    open(SARA, BRANCH)
    assert(shows(SARA))
    assert(out("pay", SARA, mainOf("sara"), "main:omar", 5))
    W.players[SARA].items.gold_card = 1
    W.sent = {}
    open(SARA, ATM)
    assert(shows(SARA))
    W.players[SARA].items.gold_card = 0
    W.said = {}
    eq((move(SARA, "withdraw", mainOf("sara"), 10)), nil, "it was given away with the window open")
    assert(said(SARA, "no_card"))
    eq(W.players[SARA].cash, 10000)
end)

--@ PIN

test("pin: the hash is the one everybody else gets", function()
    start()
    eq(BankPin.sha256(""), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    eq(BankPin.sha256("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    eq(BankPin.sha256("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"), "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1")
    local one, two = BankPin.make("1234"), BankPin.make("1234")
    eq({ BankPin.fits(one, "1234"), BankPin.fits(two, "1234"), BankPin.fits(one, "1235"), BankPin.fits("", "1234"), one == two }, { true, true, false, false, false })
    assert(#one <= 128 and not one:find("1234$"))
end)

test("pin: an ATM shows nothing of an account before the right one was typed", function()
    start({ pin = true })
    local number = mainOf("sara")
    assert(move(SARA, "code", number, "4711"))
    assert(not W.accounts[1].pin or not W.accounts[1].pin:find("4711", 1, true))
    eq(shown(SARA, number).lock, "has")
    open(SARA, ATM)
    eq({ shown(SARA, number).lock, shown(SARA, number).balance }, { "ask", nil })
    for _, action in ipairs({ "withdraw", "deposit" }) do
        eq({ move(SARA, action, number, 10) }, { false, "pin_first", "error" })
    end
    eq({ move(SARA, "transfer", number, 10, tostring(mainOf("omar"))) }, { false, "pin_first", "error" })
    eq(select(2, read(SARA, "history", number)), "pin_first")
    eq({ move(SARA, "unlock", number, "0000") }, { false, "pin_wrong", "error", 2 })
    assert(move(SARA, "unlock", number, "4711"))
    eq({ shown(SARA, number).lock, shown(SARA, number).balance }, { "has", 100000 })
    assert(move(SARA, "withdraw", number, 10))
    open(SARA, ATM)
    eq(shown(SARA, number).lock, "ask", "every visit asks again")
    clean()
end)

test("pin: too many wrong ones close the account at every ATM, also after a restart, until a new one is set", function()
    start({ pin = true })
    local number = mainOf("sara")
    assert(move(SARA, "code", number, "4711"))
    open(SARA, ATM)
    move(SARA, "unlock", number, "0000")
    open(SARA, ATM)
    eq({ move(SARA, "unlock", number, "0001") }, { false, "pin_wrong", "error", 1 }, "walking away does not start again")
    eq({ move(SARA, "unlock", number, "0002") }, { false, "pin_locked", "error", 15 })
    eq({ move(SARA, "unlock", number, "4711") }, { false, "pin_locked", "error", 15 })
    W.saveAll()
    restart({ pin = true })
    open(SARA, ATM)
    eq(select(2, move(SARA, "unlock", number, "4711")), "pin_locked")
    W.run(16 * 60000)
    open(SARA, ATM)
    assert(move(SARA, "unlock", number, "4711"))
    for _ = 1, 3 do
        move(SARA, "unlock", number, "0000")
    end
    open(SARA, BRANCH)
    assert(move(SARA, "code", number, "9999"))
    open(SARA, ATM)
    assert(move(SARA, "unlock", number, "9999"))
end)

test("pin: many tries at the same time are counted one by one", function()
    start({ pin = true })
    local number = mainOf("sara")
    move(SARA, "code", number, "4711")
    open(SARA, ATM)
    for i = 1, 30 do
        W.events["raven_banking:move"](SARA, 1000 + i, DOES.unlock, number, ("%04d"):format(i))
    end
    W.run(20000)
    local _, wrongs = said(SARA, "pin_wrong")
    eq(wrongs <= 2, true)
    for i = 1, 30 do
        eq((answerOf(1000 + i)) ~= true, true)
    end
end)

test("pin: who sets it, what it may be, and must", function()
    local police = start({ pin = { must = true, digits = 6 } })
    local number = mainOf("sara")
    eq({ move(POLL, "code", police, "123456") }, { false, "no_right", "error" })
    eq(select(2, move(SARA, "code", mainOf("omar"), "123456")), "not_yours")
    for _, wrong in ipairs({ "1234", "12345a", 123456, "1234567" }) do
        eq(select(2, move(SARA, "code", number, wrong)), "refused")
    end
    eq(#W.flags, 4)
    eq({ move(SARA, "code", number, "") }, { false, "pin_must", "error" })
    open(SARA, ATM)
    eq({ shown(SARA, number).lock, shown(SARA, number).balance }, { "none", nil })
    eq(select(2, move(SARA, "withdraw", number, 10)), "pin_missing")
    eq(select(2, move(SARA, "code", number, "123456")), "not_here")
    open(SARA, BRANCH)
    assert(move(SARA, "withdraw", number, 10), "a branch never asks")
    assert(move(SARA, "code", number, "123456"))
    eq(select(2, move(SARA, "unlock", number, "123456")), "not_here")
end)

test("pin: taken away again, and off", function()
    start({ pin = true })
    local number = mainOf("sara")
    assert(move(SARA, "code", number, "4711"))
    assert(move(SARA, "code", number, ""))
    open(SARA, ATM)
    eq({ shown(SARA, number).lock, shown(SARA, number).balance }, { nil, 100000 })
    open(SARA, BRANCH)
    assert(move(SARA, "code", number, "4711"))
    W.saveAll()
    restart()
    open(SARA, ATM)
    eq({ shown(SARA, number).lock, shown(SARA, number).balance }, { nil, 100000 }, "with the feature off nobody is locked out")
    eq(select(2, move(SARA, "unlock", number, "4711")), "not_here")
end)

--@ A second person

local APPROVE <const> = { approve = { from = 1000 } }

local function waits(playerId)
    return select(2, shows(playerId))
end

test("approve: nothing leaves before somebody else said yes", function()
    local number = start(APPROVE)
    eq({ move(SARA, "withdraw", number, 1000) }, { false, "approval_asked", "info" })
    eq({ balance(number), W.players[SARA].cash }, { 500000, 10000 })
    assert(said(OMAR, "approval_new"))
    eq(said(POLL, "approval_new"), nil)
    eq(said(SARA, "approval_new"), nil)
    local row = waits(OMAR)[1]
    eq({ row.kind, row.number, row.amount, row.who, row.me }, { "withdraw", number, 1000, "sara B.", nil })
    eq({ waits(SARA)[1].me, #waits(POLL) }, { true, 0 })
    eq({ move(SARA, "judge", row.id, true) }, { false, "approval_own", "error" })
    eq(select(2, move(POLL, "judge", row.id, true)), "approval_gone")
    eq(select(2, move(KIM, "judge", row.id, true)), "approval_gone")
    assert(move(OMAR, "judge", row.id, true))
    eq({ balance(number), W.players[SARA].cash, W.players[OMAR].cash }, { 499000, 11000, 10000 })
    assert(said(SARA, "approval_yes"))
    eq(select(2, move(MAY, "judge", row.id, true)), "approval_gone")
    eq(#waits(SARA), 0)
    clean()
end)

test("approve: a transfer, no, and taking it back", function()
    local number = start(APPROVE)
    eq(select(2, move(SARA, "transfer", number, 2000, tostring(mainOf("kim")), "For the boat")), "approval_asked")
    local row = waits(OMAR)[1]
    eq({ row.other, row.person, row.note }, { mainOf("kim"), "kim B.", "For the boat" })
    assert(move(OMAR, "judge", row.id, false))
    assert(said(SARA, "approval_no"))
    eq({ bank(KIM), balance(number) }, { 100000, 500000 })
    move(SARA, "transfer", number, 2000, tostring(mainOf("kim")))
    local id = waits(SARA)[1].id
    assert(move(SARA, "judge", id, false))
    eq(select(2, move(OMAR, "judge", id, true)), "approval_gone")
    move(SARA, "transfer", number, 2000, tostring(mainOf("kim")))
    assert(move(MAY, "judge", waits(MAY)[1].id, true))
    eq({ bank(KIM), balance(number) }, { 102000, 498000 })
    clean()
end)

test("approve: small ones go, many small ones do not, and own accounts are left alone", function()
    local number = start(APPROVE)
    assert(move(SARA, "withdraw", number, 600))
    eq(select(2, move(SARA, "withdraw", number, 400)), "approval_asked")
    assert(move(OMAR, "withdraw", number, 999), "everybody counts for themselves")
    assert(move(SARA, "withdraw", mainOf("sara"), 5000))
    eq(select(2, out("makeEnvelope", SARA, number, 2000, { shares = 2 })), "approval_transfer")
    clean()
end)

test("approve: two people at the same time, and a repeated click", function()
    local number = start(APPROVE)
    move(SARA, "withdraw", number, 5000)
    local id = waits(OMAR)[1].id
    for i, playerId in ipairs({ OMAR, MAY, OMAR, MAY }) do
        W.events["raven_banking:move"](playerId, 500 + i, DOES.judge, id, true)
    end
    W.run(5000)
    eq({ balance(number), W.players[SARA].cash }, { 495000, 15000 })
    move(SARA, "withdraw", number, 5000)
    id = waits(OMAR)[1].id
    W.events["raven_banking:move"](OMAR, 600, DOES.judge, id, true)
    W.events["raven_banking:move"](MAY, 601, DOES.judge, id, false)
    W.run(5000)
    eq((answerOf(600)) ~= (answerOf(601)), true, "one of them came first")
    eq(balance(number), answerOf(600) and 490000 or 495000)
    clean()
end)

test("approve: every rule is looked at again when somebody says yes", function()
    local number = start(APPROVE)
    move(SARA, "withdraw", number, 5000)
    local id = waits(OMAR)[1].id
    W.hire(SARA, "police", 0, true)
    W.run(300)
    eq({ move(OMAR, "judge", id, true) }, { false, "approval_lost", "error" })
    W.hire(SARA, "police", 4, true)
    W.run(300)
    W.quit(SARA)
    W.run(300)
    eq(select(2, move(OMAR, "judge", id, true)), "approval_away")
    W.enter(SARA, "sara")
    W.run(500)
    W.hire(SARA, "police", 4, true)
    W.hire(MAY, "police", 3, true)
    W.run(300)
    assert(out("remove", number, 496000))
    eq(select(2, move(OMAR, "judge", id, true)), "no_money")
    assert(out("add", number, 496000))
    W.run(25 * 3600000)
    open(OMAR)
    eq({ #waits(OMAR), select(2, move(OMAR, "judge", id, true)) }, { 0, "approval_over", "error" })
    eq(balance(number), 500000)
    clean()
end)

test("approve: nobody confirms more than they could take out themselves", function()
    local number = start({ approve = { from = 1000 } })
    W.hire(MAY, "police", 3, true)
    W.run(300)
    move(SARA, "withdraw", number, 60000)
    open(MAY)
    eq({ move(MAY, "judge", waits(MAY)[1].id, true) }, { false, "most", "error", 50000 })
    start({ approve = { from = 1000, bosses = true, open = 2 } })
    W.hire(MAY, "police", 3, true)
    W.run(300)
    number = out("getAccount", "job:police").number
    for _ = 1, 2 do
        eq(select(2, move(SARA, "withdraw", number, 2000)), "approval_asked")
    end
    eq({ move(SARA, "withdraw", number, 2000) }, { false, "approval_most", "error" })
    open(MAY)
    eq(#waits(MAY), 0)
    eq(#waits(OMAR), 2)
end)

test("approve: the power goes at any moment while somebody says yes", function()
    for at = 1, 150 do
        local number = start(APPROVE)
        move(SARA, "transfer", number, 5000, tostring(mainOf("kim")))
        local id = waits(OMAR)[1].id
        W.saveAll()
        W.crashAt = W.steps + at
        move(OMAR, "judge", id, true)
        local down = W.down
        restart(APPROVE)
        W.run(130000)
        local again, why = move(MAY, "judge", id, true)
        eq({ again or why == "approval_gone", balance(number), bank(KIM) }, { true, 495000, 105000 }, "step " .. at)
        clean()
        if not down then
            return
        end
    end
    error("it never came through")
end)

test("approve: the same payment of a phone asks once and is paid once", function()
    local number = start(APPROVE)
    local function pay()
        return out("pay", SARA, number, "main:kim", 3000, { ref = "phone-1" })
    end
    eq({ pay() }, { false, "approval_asked" })
    eq({ pay() }, { false, "approval_asked" })
    local list = out("getApprovals", OMAR)
    eq(#list, 1)
    eq({ out("answerApproval", SARA, list[1].id, true) }, { false, "approval_own" })
    assert(out("answerApproval", OMAR, list[1].id, true))
    eq(bank(KIM), 103000)
    eq((pay()), true, "it hears that it was paid")
    eq({ bank(KIM), balance(number) }, { 103000, 497000 })
    clean()
end)

--@ Paying everybody

test("payall: everybody at the job gets the same, once", function()
    local number = start({ payAll = true })
    W.character("away", 0, 50)
    W.users.away.job, W.users.away.grade = "police", 1
    local ok, counts = read(SARA, "staff", number)
    eq({ ok, counts }, { true, { 4, 4, 5 } })
    W.hire(POLL, "police", 0, false)
    W.run(300)
    ok, counts = read(SARA, "staff", number)
    eq(counts, { 3, 4, 5 })
    local fine, _, _, total = move(SARA, "payall", number, 1000, 3, "Bonus")
    eq({ fine, total }, { true, 5000 })
    W.run(3000)
    eq({ bank(SARA), bank(OMAR), bank(MAY), bank(POLL), bank(KIM), balance(number) }, { 101000, 101000, 101000, 101000, 100000, 495000 })
    assert(said(SARA, "payall_done"))
    W.enter(9, "away")
    W.run(3000)
    eq(W.players[9].bank, 1050, "whoever was away has it when they come")
    clean(ALL + 50)
end)

test("payall: who may, how much, and when there is not enough", function()
    local number = start({ payAll = { most = 2000, people = 3, who = "online", self = false } })
    eq(select(2, read(SARA, "staff", number)), { 3, 3 })
    eq({ move(SARA, "payall", number, 2001, 1) }, { false, "payall_most", "error", 2000 })
    eq(select(2, move(SARA, "payall", number, 100, 3)), "refused")
    eq(select(2, move(SARA, "payall", number, 100, 1, 5)), "refused")
    eq(select(2, move(POLL, "payall", number, 100, 1)), "no_right")
    eq(select(2, move(KIM, "payall", number, 100, 1)), "not_yours")
    eq(select(2, move(SARA, "payall", mainOf("sara"), 100, 1)), "not_here")
    assert(out("remove", number, 499000))
    eq({ move(SARA, "payall", number, 400, 1) }, { false, "no_money", "error" })
    eq(balance(number), 1000)
    assert(out("add", number, 499000))
    W.hire(KIM, "police", 0, true)
    W.run(300)
    eq({ move(SARA, "payall", number, 100, 1) }, { false, "payall_people", "error", 3 })
    open(SARA, ATM)
    eq(select(2, move(SARA, "payall", number, 100, 1)), "not_here")
    clean()
end)

test("payall: the money runs out or the account is frozen in the middle", function()
    for _, stop in ipairs({ "money", "frozen" }) do
        local number = start({ payAll = true })
        request = request + 1
        W.events["raven_banking:move"](SARA, request, DOES.payall, number, 1000, 1)
        for _ = 1, 400 do
            W.run(1)
            if W.wages[1] and W.wages[1].state == O.PAID then
                break
            end
        end
        eq(W.wages[1].state, O.PAID)
        local gone = 0
        if stop == "money" then
            gone = W.accounts[#W.accounts].balance
            for _, row in ipairs(W.accounts) do
                if row.number == number then
                    gone = row.balance - 500
                end
            end
            CreateThread(function()
                W.out.remove(number, gone)
            end)
        else
            CreateThread(function()
                W.out.freeze(number, "Tax")
            end)
        end
        W.run(20000)
        local paid = 0
        for _, row in ipairs(W.wages) do
            paid = paid + row.state
        end
        local _, payroll = next(W.payrolls)
        if paid < #W.wages then
            eq({ payroll.state, said(SARA, "payall_stopped").args }, { O.STOPPED, { paid, 4 } }, stop)
        end
        W.run(5000)
        eq({ W.wrong(), W.errors, W.unfinished() }, { {}, {}, 0 })
    end
end)

test("payall: the power goes at any moment, and everybody still has it once", function()
    for at = 1, 200, 1 do
        local number = start({ payAll = true })
        W.saveAll()
        W.crashAt = W.steps + at
        move(SARA, "payall", number, 1000, 1)
        W.run(5000)
        local down = W.down
        restart({ payAll = true })
        W.run(200000)
        local wages = next(W.payrolls) and 1 or 0
        eq({ bank(SARA), bank(OMAR), bank(MAY), bank(POLL), balance(number) },
            { 100000 + wages * 1000, 100000 + wages * 1000, 100000 + wages * 1000, 100000 + wages * 1000, 500000 - wages * 4000 }, "step " .. at)
        clean()
        if not down then
            return
        end
    end
    error("it never came through")
end)

test("payall: the database fails now and then", function()
    math.randomseed(7)
    for how = 1, 2 do
        local number = start({ payAll = true })
        assert(move(SARA, "payall", number, 1000, 1))
        W.failRate, W.failHow = 0.1, how == 1 and "before" or "after"
        W.run(400000)
        W.failRate = nil
        W.run(200000)
        eq({ bank(SARA), bank(OMAR), bank(MAY), bank(POLL), balance(number) }, { 101000, 101000, 101000, 101000, 496000 }, W.failHow)
        eq(W.wrong(), {})
    end
end)

test("payall: a large one waits for a second person", function()
    local number = start({ payAll = true, approve = { from = 3000 } })
    eq(select(2, move(SARA, "payall", number, 1000, 1, "Bonus")), "approval_asked")
    W.run(130000)
    eq(balance(number), 500000)
    local row = waits(OMAR)[1]
    eq({ row.kind, row.amount, row.people, row.note, row.other }, { "payall", 4000, 4, "Bonus", nil })
    assert(move(OMAR, "judge", row.id, true))
    W.run(5000)
    eq({ balance(number), bank(POLL) }, { 496000, 101000 })
    move(SARA, "payall", number, 1000, 1)
    assert(move(OMAR, "judge", waits(OMAR)[1].id, false))
    W.run(130000)
    eq(balance(number), 496000)
    clean()
end)

test("payall: several in a row count together before the first one is through", function()
    local number = start({ payAll = true, approve = { from = 5000 } })
    eq((quick(SARA, "payall", number, 1000, 1)), true)
    eq(select(2, quick(SARA, "payall", number, 1000, 1)), "approval_asked")
    eq(select(2, quick(SARA, "withdraw", number, 1000)), "approval_asked")
    W.run(5000)
    eq(balance(number), 496000)
    clean()
end)

test("payall: counts for the limit of the place and of whoever pays", function()
    local number = begin(function(config)
        config.Features.payAll = true
        config.Channels.branch.transfer = { day = 5000 }
    end)
    eq((quick(SARA, "payall", number, 1000, 1)), true)
    eq({ quick(OMAR, "payall", number, 1000, 1) }, { false, "day", "error", 1000 })
    W.run(5000)
    eq(select(2, move(SARA, "transfer", number, 1001, tostring(mainOf("kim")))), "day")
    assert(move(SARA, "transfer", number, 1000, tostring(mainOf("kim"))))
    clean()
end)

test("payall: whoever asked has to be allowed to do it when it is confirmed, and who left the job gets nothing", function()
    local number = start({ payAll = true, approve = { from = 3000 } })
    move(SARA, "payall", number, 1000, 1)
    local id = waits(OMAR)[1].id
    W.hire(SARA, "unemployed", 0, true)
    W.run(300)
    eq({ move(OMAR, "judge", id, true) }, { false, "approval_lost", "error" })
    W.run(130000)
    eq(balance(number), 500000)
    W.hire(SARA, "police", 4, true)
    W.hire(POLL, "unemployed", 0, true)
    W.run(300)
    assert(move(OMAR, "judge", id, true))
    W.run(5000)
    eq({ balance(number), bank(POLL), bank(SARA) }, { 497000, 100000, 101000 })
    clean()
end)

test("approve: a limit of a day and a limit of nothing hold for whoever confirms", function()
    for _, limit in ipairs({ { day = 1000 }, { once = 0 } }) do
        local number = begin(function(config)
            config.Features.approve = { from = 5000 }
            config.Accounts.agency.jobs.police.limits = { [3] = limit, [4] = {} }
        end)
        W.hire(MAY, "police", 3, true)
        W.run(300)
        open(MAY)
        move(SARA, "withdraw", number, 60000)
        eq((move(MAY, "judge", waits(MAY)[1].id, true)), false)
        eq(balance(number), 500000)
        clean()
    end
end)

test("approve: a shared account is not emptied by closing it, and one without anybody else asks nobody", function()
    start({ approve = { from = 5000, shared = true } })
    local kind = nil
    for i, entry in ipairs(BankAccounts.book.kinds) do
        kind = entry.name == "shared" and i or kind
    end
    assert(move(SARA, "open", kind, 1, "Us"))
    local number = nil
    for _, row in ipairs(W.accounts) do
        number = row.kind == "shared" and row.number or number
    end
    assert(out("add", number, 50000))
    open(SARA)
    assert(move(SARA, "withdraw", number, 6000))
    assert(move(SARA, "invite", number, tostring(mainOf("kim")), BankRights.ALL & ~BankRights.BIT.people, 0, 0, 0))
    open(KIM)
    assert(move(KIM, "answer", number, true))
    open(SARA)
    eq(select(2, move(SARA, "withdraw", number, 6000)), "approval_asked")
    eq({ move(SARA, "close", number) }, { false, "approval_transfer", "error" })
    eq(balance(number), 44000)
end)

test("notice: a payment that repeats and one for everybody are told too", function()
    local number = start({ schedule = true, payAll = true })
    assert(move(OMAR, "settings", number, 1, "Police", 1000))
    W.said = {}
    assert(move(SARA, "schedule", number, 5000, tostring(mainOf("kim")), nil, 1, 1))
    eq(select(2, said(OMAR, "taken")), 1)
    assert(move(SARA, "payall", number, 5000, 1))
    W.run(5000)
    eq(select(2, said(OMAR, "taken")), 2)
    clean()
end)

--@ Again and again

local DAILY <const>, WEEKLY <const>, MONTHLY <const> = 1, 2, 3

test("schedule: goes out at once and then every day, until it is stopped", function()
    start({ schedule = true })
    local own, kim = mainOf("sara"), mainOf("kim")
    local ok, id, _, amount, _, next_at = move(SARA, "schedule", own, 100, tostring(kim), "Rent", DAILY)
    eq({ ok, amount, next_at }, { true, 100, W.schedules[id].first + 86400 })
    eq(bank(KIM), 100100)
    W.run(DAY + 120000)
    eq(bank(KIM), 100200)
    local fine, rows = read(SARA, "schedules", own)
    local row = BankWire.schedules.unpackAll(rows)[1]
    eq({ fine, row.id, row.amount, row.other, row.person, row.mine, row.every, row.note, row.times }, { true, id, 100, kim, "kim B.", true, "daily", "Rent", nil })
    eq(select(2, move(OMAR, "unschedule", id)), "schedule_gone")
    assert(move(SARA, "unschedule", id))
    eq(select(2, move(SARA, "unschedule", id)), "schedule_gone")
    W.run(2 * DAY)
    eq(bank(KIM), 100200)
    clean()
end)

test("schedule: a number of times, and what can not go out does not start", function()
    start({ schedule = { least = 50, perPlayer = 1, monthly = false } })
    local own, kim = mainOf("sara"), tostring(mainOf("kim"))
    eq({ move(SARA, "schedule", own, 49, kim, nil, DAILY) }, { false, "least", "error", 50 })
    eq(select(2, move(SARA, "schedule", own, 100, kim, nil, MONTHLY)), "not_here")
    eq(select(2, move(SARA, "schedule", own, 100, kim, nil, 4)), "refused")
    eq(select(2, move(SARA, "schedule", own, 100, kim, nil, DAILY, -1)), "refused")
    eq(select(2, move(SARA, "schedule", own, 100, tostring(own), nil, DAILY)), "same_account")
    eq(select(2, move(SARA, "schedule", own, 100000, kim, nil, DAILY)) ~= nil, true)
    local before = bank(SARA)
    if before == 0 then
        assert(out("add", own, 100000))
    end
    for _, row in pairs(W.schedules) do
        row.state = O.OVER
    end
    local kims = bank(KIM)
    assert(move(SARA, "schedule", own, 100, kim, nil, WEEKLY, 2))
    eq({ move(SARA, "schedule", own, 100, kim, nil, DAILY) }, { false, "schedule_most", "error", 1 })
    W.run(8 * DAY)
    assert(said(SARA, "schedule_done"))
    W.run(8 * DAY)
    eq(bank(KIM), kims + 200)
    open(SARA, ATM)
    eq(select(2, move(SARA, "schedule", own, 100, kim, nil, DAILY)), "not_here")
end)

test("schedule: no money at the start ends it, no money later is a missed date, three of them end it", function()
    start({ schedule = true })
    local own, kim = mainOf("sara"), tostring(mainOf("kim"))
    W.players[SARA].bank = 150
    eq(select(2, move(SARA, "schedule", own, 200, kim, nil, DAILY)), "no_money")
    eq(#W.call(Config.DatabaseSchedules, 1), 0)
    local _, id = move(SARA, "schedule", own, 100, kim, nil, DAILY)
    W.run(DAY + 120000)
    eq({ W.schedules[id].misses, W.schedules[id].state, bank(SARA) }, { 1, O.ON, 50 })
    assert(said(SARA, "schedule_failed"))
    W.players[SARA].bank = 1000
    W.run(DAY)
    eq({ W.schedules[id].misses, bank(SARA) }, { 0, 900 })
    W.players[SARA].bank = 0
    W.run(3 * DAY)
    eq(W.schedules[id].state, O.STOPPED)
    assert(said(SARA, "schedule_stopped"))
end)

test("schedule: the server was off over several dates", function()
    local police = start({ schedule = true })
    local kim = tostring(mainOf("kim"))
    assert(move(SARA, "schedule", police, 100, kim, nil, DAILY))
    W.saveAll()
    W.down = true
    W.epoch = W.epoch + 5 * 86400 + 3600
    restart({ schedule = true })
    W.run(130000)
    eq(bank(KIM), 100200, "once and not five times")
    W.run(DAY)
    eq(bank(KIM), 100300)
    W.epoch = W.epoch - 5 * 86400 - 3600
    clean()
end)

test("schedule: from the account of a player it waits until they come, from the one of a job it does not", function()
    local police = start({ schedule = true })
    local kim = tostring(mainOf("kim"))
    assert(move(SARA, "schedule", mainOf("sara"), 100, kim, nil, DAILY))
    assert(move(SARA, "schedule", police, 1000, kim, nil, DAILY))
    W.quit(SARA)
    W.run(3 * DAY)
    eq(bank(KIM), 100000 + 100 + 4000)
    W.enter(SARA, "sara")
    W.run(130000)
    eq(bank(KIM), 100000 + 200 + 4000)
    clean()
end)

test("schedule: whoever lost the right does not send any more", function()
    local police = start({ schedule = true })
    local _, id = move(SARA, "schedule", police, 1000, tostring(mainOf("kim")), nil, DAILY)
    W.hire(SARA, "police", 0, true)
    W.run(DAY + 120000)
    eq({ W.schedules[id].state, bank(KIM), balance(police) }, { O.STOPPED, 101000, 499000 })
    W.hire(SARA, "police", 4, true)
    W.run(300)
    _, id = move(SARA, "schedule", police, 1000, tostring(mainOf("kim")), nil, DAILY)
    W.quit(SARA)
    W.users.sara.job = "none"
    W.run(DAY + 120000)
    eq({ W.schedules[id].state, bank(KIM) }, { O.STOPPED, 102000 }, "also when they are not here")
    clean()
end)

test("schedule: a boss sees and stops the ones of others", function()
    local police = start({ schedule = true })
    local _, id = move(SARA, "schedule", police, 1000, tostring(mainOf("kim")), nil, DAILY)
    local _, rows = read(OMAR, "schedules", police)
    local row = BankWire.schedules.unpackAll(rows)[1]
    eq({ row.id, row.who, row.mine }, { id, "sara B.", true })
    assert(move(OMAR, "unschedule", id))
    eq(W.schedules[id].state, O.STOPPED)
end)

test("schedule: a large one waits for a second person, and small ones add up", function()
    local police = start({ schedule = true, approve = { from = 3000 } })
    local kim = tostring(mainOf("kim"))
    eq(select(2, move(SARA, "schedule", police, 3000, kim, nil, WEEKLY)), "approval_asked")
    eq(bank(KIM), 100000)
    local row = waits(OMAR)[1]
    eq({ row.kind, row.every, row.other }, { "schedule", "weekly", mainOf("kim") })
    assert(move(OMAR, "judge", row.id, true))
    W.run(3000)
    eq(bank(KIM), 103000)
    W.run(7 * DAY + 120000)
    eq(bank(KIM), 106000, "the next ones do not ask again")
    assert(move(OMAR, "schedule", police, 1400, kim, nil, DAILY))
    eq(select(2, move(OMAR, "schedule", police, 1400, kim, nil, DAILY)), "approval_asked")
    clean()
end)

test("schedule: what still goes out today counts for the second person", function()
    local number = start({ schedule = true, approve = { from = 5000 } })
    assert(move(SARA, "schedule", number, 2400, tostring(mainOf("kim")), nil, DAILY))
    W.run(DAY - 100000)
    open(SARA)
    eq(select(2, move(SARA, "withdraw", number, 4900)), "approval_asked")
    assert(move(SARA, "withdraw", number, 2000))
    clean()
end)

test("schedule: a no means nothing repeats, whatever the database did not answer", function()
    local seen = 0
    for at = 1, 45 do
        for _, how in ipairs({ "before", "after" }) do
            local number = start({ schedule = true })
            local kim = tostring(mainOf("kim"))
            W.failAt, W.failHow = W.steps + at, how
            local ok = move(SARA, "schedule", number, 1000, kim, nil, DAILY)
            W.failAt = nil
            W.run(130000)
            local on = 0
            for _, row in pairs(W.schedules) do
                on = on + (row.state == O.ON and 1 or 0)
            end
            if ok then
                eq({ on, balance(number) }, { 1, 499000 }, at .. how)
            else
                seen = seen + 1
                eq({ on, balance(number) }, { 0, 500000 }, at .. how)
            end
        end
    end
    assert(seen > 0)
end)

test("schedule: the power goes at any moment of a date", function()
    for at = 1, 80 do
        local police = start({ schedule = true })
        local _, id = move(SARA, "schedule", police, 1000, tostring(mainOf("kim")), nil, DAILY)
        W.run(DAY - 200000)
        W.saveAll()
        for _ = 1, 400 do
            if os.time() >= W.schedules[id].due then
                break
            end
            W.run(1000)
        end
        W.crashAt = W.steps + at
        W.run(100000)
        local down = W.down
        restart({ schedule = true })
        W.run(130000)
        eq({ bank(KIM), balance(police), W.schedules[id].misses }, { 102000, 498000, 0 }, "step " .. at)
        clean()
        if not down then
            return
        end
    end
    error("it never came through")
end)

test("schedule: the power goes while it is made", function()
    for at = 1, 80 do
        local police = start({ schedule = true })
        local kim = tostring(mainOf("kim"))
        W.saveAll()
        W.crashAt = W.steps + at
        move(SARA, "schedule", police, 1000, kim, nil, DAILY)
        local down = W.down
        restart({ schedule = true })
        W.run(130000)
        local id, row = next(W.schedules)
        local made = id and row.state ~= O.ASKED and 1 or 0
        eq({ bank(KIM), balance(police) }, { 100000 + made * 1000, 500000 - made * 1000 }, "step " .. at)
        clean()
        if not down then
            return
        end
    end
    error("it never came through")
end)

test("schedule: for a phone", function()
    start({ schedule = true })
    eq({ out("addSchedule", SARA, "main", mainOf("kim"), 100, { every = "yearly" }) }, { false, "refused" })
    eq({ out("addSchedule", SARA, "main:omar", mainOf("kim"), 100, { every = "daily" }) }, { false, "not_yours" })
    local ok, id = out("addSchedule", SARA, mainOf("sara"), mainOf("kim"), 100, { every = "daily", times = 3 })
    eq(ok, true)
    local rows = out("getSchedules", SARA, mainOf("sara"))
    eq({ #rows, rows[1].id, rows[1].times }, { 1, id, 2 })
    eq({ out("stopSchedule", OMAR, id) }, { false, "schedule_gone" })
    eq((out("stopSchedule", SARA, id)), true)
    clean()
end)

--@ Off

test("everything here is off until somebody turns it on", function()
    local number = start()
    eq(select(2, move(SARA, "code", number, "1234")), "not_here")
    eq(select(2, move(SARA, "payall", number, 10, 1)), "not_here")
    eq(select(2, move(SARA, "schedule", number, 10, tostring(mainOf("kim")), nil, DAILY)), "not_here")
    eq(select(2, move(SARA, "judge", 5, true)), "not_here")
    eq(select(2, read(SARA, "staff", number)), "not_here")
    eq(select(2, read(SARA, "schedules", number)), "not_here")
    assert(move(SARA, "withdraw", number, 90000))
    eq(out("getApprovals", SARA), {})
    eq(out("answerApproval", SARA, 5, true), false)
    eq(#W.flags, 0)
    clean()
end)
