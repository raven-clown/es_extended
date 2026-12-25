load_module("raven_billing/tests/hands.lua")

--@ The window of staff. Omar has the right, Sara owes and has none

local start, bill, check = H.start, H.bill, H.check

local number = 0
local function staff(playerId, what, ...)
    number = number + 1
    W.events["raven_billing:staff"](playerId, number, BillWire.STAFFS[what], ...)
    W.run(3000)
    return { H.answerOf(number) }
end

local function open(change)
    start(change)
    W.aces[2] = "command.billadmin"
    W.commands.billadmin(2)
    W.run(500)
end

local function sent(name, playerId)
    local count = 0
    for _, row in ipairs(W.sent) do
        count = count + (row.name == "raven_billing:" .. name and row.to == playerId and 1 or 0)
    end
    return count
end

local function people(answer)
    return BillWire.found.unpackAll(answer[2])
end

test("only the ace opens it, and it is asked again with every request", function()
    start()
    W.commands.billadmin(1)
    W.run(500)
    eq({ sent("admin", 1), #W.flags }, { 0, 0 })
    staff(1, "find", "omar")
    eq(#W.flags, 1, "nobody without the right has this window")
    W.aces[2] = "command.billadmin"
    W.commands.billadmin(2)
    W.run(500)
    eq(sent("admin", 2), 1)
    local id = bill(300, { minutes = 60 })
    W.aces[2] = nil
    eq(staff(2, "cancel", id, "Wrong"), {})
    eq({ W.bills[id].state, sent("shut", 2), #W.flags }, { BillBill.OPEN, 1, 1 })
    staff(2, "cancel", id, "Wrong")
    eq({ W.bills[id].state, #W.flags }, { BillBill.OPEN, 1 }, "a late request is no cheating")
end)

test("found by player id, number of a bill, name and identifier", function()
    open()
    W.character("lena", 0, 0)
    local id = bill(300, { minutes = 60 })
    bill(200, { minutes = 60 })
    local row = people(staff(2, "find", "1"))[1]
    eq({ row.identifier, row.id, row.count, row.owed }, { "sara", 1, 2, 500 })
    row = people(staff(2, "find", "#" .. id))[1]
    eq({ row.identifier, row.bill }, { "sara", id })
    eq(people(staff(2, "find", "lena"))[1].identifier, "lena", "somebody without a bill who is away")
    eq(W.people[3], nil, "looking writes nobody down")
    eq({ staff(2, "find", "s")[2], staff(2, "find", "%%")[2], staff(2, "find", "")[2] }, { {}, {}, {} })
end)

test("a bill for somebody who is away, with a name on it", function()
    open()
    W.character("lena", 0, 0)
    local answer = staff(2, "write", "lena", 700, "Damage", 1)
    eq(answer[1], true)
    local made = W.bills[answer[2]]
    eq({ W.people[made.uid].identifier, made.amount, made.agency, W.people[made.issuer].identifier }, { "lena", 700, BillDebtors.book.agencies[1].name, "omar" })
    eq(answer[3][1], "lena")
    eq(#answer[4], 1, "the fresh list comes with the answer")
    eq(staff(2, "write", "lena", 700, "", 1)[1], false)
    eq(staff(2, "write", "nobody", 700, "Damage")[1], false)
    eq(staff(2, "write", "lena", -5, "Damage")[1], false)
    eq(staff(2, "write", "lena", 700, "Damage", 99)[1], false)
end)

test("another amount: more, less, and less than what was paid", function()
    open()
    local id, before = bill(300, { minutes = 60 }), W.total()
    local answer = staff(2, "edit", id, 500, "Forgot something")
    eq({ answer[1], W.bills[id].amount, W.bills[id].state }, { true, 500, BillBill.OPEN })
    eq({ BillDebtors.of(1).bills[id].amount, W.people[W.bills[id].judge].identifier, W.bills[id].why }, { 500, "omar", "Forgot something" })
    W.call(W.out.pay, 1, id, 400, "money")
    answer = staff(2, "edit", id, 100, "Too much")
    eq({ answer[1], answer[2], W.bills[id].amount, W.bills[id].paid, W.bills[id].state }, { true, 300, 100, 100, BillBill.PAID })
    eq(W.bills[id].fight or 0, 0, "nobody disputed it")
    eq(staff(2, "edit", id, 200, "More again")[1], false, "a paid bill does not get dearer")
    eq(staff(2, "edit", id, 100, "Same")[1], false)
    eq(staff(2, "edit", id, 50, " ")[1], false)
    W.run(60000)
    check(before, "changed")
end)

test("cancelled: everything goes back", function()
    open()
    local id, before = bill(300, { minutes = 60 }), W.total()
    W.call(W.out.pay, 1, id, 120, "money")
    local answer = staff(2, "cancel", id, "Wrong person")
    eq({ answer[1], answer[2], W.bills[id].state }, { true, 120, BillBill.CANCELLED })
    eq(staff(2, "cancel", id, "Again")[1], false)
    W.run(60000)
    check(before, "cancelled")
    eq({ W.players[1].cash, W.players[1].bank }, { 880, 3120 })
end)

test("debts cleared: what was paid stays paid", function()
    open()
    local first, second, before = bill(300, { minutes = 60 }), bill(200, { minutes = 60 }), W.total()
    W.call(W.out.pay, 1, first, 120, "money")
    local answer = staff(2, "clear", "sara", "New start")
    eq({ answer[1], answer[2] }, { true, 380 })
    eq({ W.bills[first].state, W.bills[first].amount, W.bills[second].state }, { BillBill.PAID, 120, BillBill.CANCELLED })
    eq({ BillDebtors.of(1) == nil, W.players[1].cash }, { true, 880 }, "nobody who owes something any more")
    eq(staff(2, "clear", "sara", "Again")[1], false)
    W.run(60000)
    check(before, "cleared")
end)

test("what is off is refused, the same number twice does nothing", function()
    open(function(config)
        config.Features.staff = { write = false, edit = false, cancel = true, clear = false, writers = false }
    end)
    local id = bill(300, { minutes = 60 })
    eq({ staff(2, "write", "sara", 5, "No")[1], staff(2, "edit", id, 5, "No")[1], staff(2, "clear", "sara", "No")[1] }, { false, false, false })
    eq({ W.bills[id].amount, W.bills[id].state }, { 300, BillBill.OPEN })
    number = number - 1
    eq(staff(2, "cancel", id, "Late")[1], false, "the answer is the one from before")
    eq(W.bills[id].state, BillBill.OPEN)
    start(function(config)
        config.Features.staff = false
    end)
    eq({ W.commands.billadmin, W.events["raven_billing:staff"] }, {})
end)

test("less for a bill somebody disputes decides it, more does not", function()
    open()
    local id = bill(300, { minutes = 60, kind = "fine", agency = "police" })
    H.open(1)
    H.ask(1, "dispute", id, "Not me")
    W.run(2000)
    eq(W.disputes[id].state, BillDispute.OPEN)
    eq(staff(2, "edit", id, 400, "More")[1], true)
    eq({ W.bills[id].amount, W.disputes[id].state }, { 400, BillDispute.OPEN })
    eq(staff(2, "edit", id, 100, "Less")[1], true)
    eq({ W.bills[id].amount, W.disputes[id].state, BillDebtors.of(1).bills[id].fight }, { 100, BillDispute.LOWERED, BillDispute.LOWERED })
end)

local function ids(rows)
    local out = {}
    for i, row in ipairs(BillWire.bills.unpackAll(rows or {})) do
        out[i] = row.id
    end
    return out
end

test("older bills are of whoever is asked for, whoever was looked at last", function()
    open()
    local hers, theirs = bill(300, { minutes = 60 }), bill(200, { who = 2, minutes = 60 })
    W.call(W.out.pay, 1, hers)
    W.call(W.out.pay, 2, theirs)
    local answer = staff(2, "look", "sara")
    eq({ answer[1], ids(answer[3]), ids(answer[4]) }, { true, {}, { hers } })
    eq(ids(staff(2, "older", "omar", 0)[2]), { theirs })
    eq(ids(staff(2, "older", "sara", 0)[2]), { hers })
    eq({ staff(2, "older", "nobody", 0)[1], staff(2, "older", 0)[1], staff(2, "older", "sara", "x")[1] }, { false, false, false })
end)

test("a bill that is older than the first page comes with the answer", function()
    open(function(config)
        config.History.page = 5
    end)
    local first = bill(300, { minutes = 60 })
    W.call(W.out.pay, 1, first)
    for _ = 1, 6 do
        W.call(W.out.pay, 1, (bill(10, { minutes = 60 })))
    end
    local answer = staff(2, "look", "sara", first)
    eq({ #answer[4], answer[5], ids(answer[6]) }, { 5, true, { first } })
    eq(staff(2, "look", "sara")[6], nil)
    eq(staff(2, "look", "omar", first)[6], nil, "only a bill of theirs")
    answer = staff(2, "cancel", first, "Wrong")
    eq({ answer[1], answer[3][1], #answer[5], ids(answer[7]) }, { true, "sara", 5, { first } })
    eq(BillWire.bills.unpackAll(answer[7])[1].why, "Wrong")
end)

test("a long reason stays whole in the window, and a script loses only the end", function()
    open()
    local long, thai = ("a"):rep(120), ("ก"):rep(120)
    for _, text in ipairs({ long, thai }) do
        eq(W.bills[staff(2, "write", "sara", 50, text)[2]].lines[1][3], text)
    end
    eq(W.bills[bill(50, { reason = thai, minutes = 60 })].lines[1][3], ("ก"):rep(60))
end)

test("a change that fails keeps the name and the reason of the one before", function()
    open()
    local id = bill(300, { minutes = 60, agency = "police" })
    eq(staff(2, "edit", id, 400, "First")[1], true)
    W.call(W.out.pay, 1, id, nil, "money")
    W.run(49 * 3600 * 1000)
    eq(W.bank["job:police"].balance, 400)
    W.bank["job:police"].balance = 0
    eq(staff(2, "cancel", id, "Second")[1], false)
    eq({ W.bills[id].state, W.people[W.bills[id].judge].identifier, W.bills[id].why }, { BillBill.PAID, "omar", "First" })
end)

test("the exports", function()
    start()
    local id = bill(300, { minutes = 60 })
    eq({ W.call(W.out.change, id, 400, "More") }, { true, 0 })
    eq({ W.call(W.out.change, id, 0, "No") }, { false, "bad_amount" })
    eq(W.call(W.out.find, "sara")[1].owed, 400)
    eq({ W.call(W.out.openStaff, 1) }, { false, "no_access" })
    eq({ W.call(W.out.clear, 1, "Gift") }, { true, 400 })
    eq({ W.call(W.out.clear, 1, "Gift") }, { false, "nothing_owed" })
end)

test("a crash at every step of a change", function()
    for _, case in ipairs({ { "raise", 500 }, { "lower", 100 }, { "clear" } }) do
        local at = 0
        while true do
            at = at + 1
            assert(at < 200, "it never ends")
            start()
            local id = bill(300, { minutes = 600 })
            W.call(W.out.pay, 1, id, 200, "money")
            local before, over = W.total(), false
            W.steps, W.crashAt = 0, at
            CreateThread(function()
                if case[2] then
                    W.out.change(id, case[2], "Test")
                else
                    W.out.clear("sara", "Test")
                end
                over = true
            end)
            W.run(5000)
            W.crashAt = nil
            if over and not W.down then
                break
            end
            H.recover()
            check(before, ("%s, crash at %d"):format(case[1], at))
        end
        assert(at > 2, case[1] .. " has steps")
    end
end)

test("nobody decides about a dispute over a bill they have to pay", function()
    start()
    W.aces[1] = "command.billadmin"
    W.commands.billadmin(1)
    W.run(500)
    local id, other = bill(300, { minutes = 60, kind = "fine", agency = "police" }), bill(200, { minutes = 60 })
    H.open(1)
    H.ask(1, "dispute", id, "Not me")
    W.run(2000)
    W.commands.billadmin(1)
    W.run(500)
    eq({ staff(1, "edit", id, 1, "Mine")[1], staff(1, "edit", id, 900, "Mine")[1], staff(1, "cancel", id, "Mine")[1] }, { false, false, false })
    eq({ staff(1, "clear", "sara", "Mine")[1], W.bills[other].state }, { true, BillBill.CANCELLED })
    eq({ W.bills[id].state, W.bills[id].amount, W.disputes[id].state }, { BillBill.OPEN, 300, BillDispute.OPEN })
end)

test("a hook can refuse to clear a bill that is paid in part", function()
    open()
    local id = bill(300, { minutes = 60 })
    W.call(W.out.pay, 1, id, 120, "money")
    local asked = nil
    Config.Hooks.WillChange = function(playerId, row, amount, reason)
        asked = { playerId, row.id, amount, reason }
        return false
    end
    eq(staff(2, "clear", "sara", "Gift")[1], false)
    eq({ asked, W.bills[id].amount }, { { 2, id, 120, "Gift" }, 300 })
end)

--@ A bill of Sara that somebody here wrote, and she says it is wrong
local function disputed(writer, amount)
    local id = bill(amount or 300, { minutes = 60, kind = "fine", agency = "police" })
    if writer then
        W.bills[id].issuer = W.call(BillPeople.here, Config.FrameworkPlayer(writer)).uid
    end
    H.open(1)
    H.ask(1, "dispute", id, "Not me")
    W.run(2000)
    eq(W.disputes[id].state, BillDispute.OPEN)
    return id
end

test("whoever wrote a bill changes nothing about it while its dispute is open", function()
    open()
    local id, part = disputed(2), disputed(2, 500)
    W.call(W.out.pay, 1, part, 120, "money")
    local no = { false, "judge_own", "error" }
    eq(staff(2, "cancel", id, "Mine"), no)
    eq(staff(2, "edit", id, 100, "Mine"), no)
    eq(staff(2, "edit", id, 900, "Mine"), no)
    eq(staff(2, "clear", "sara", "Mine"), no, "one without a payment and one that is paid in part")
    for number, amount in pairs({ [id] = 300, [part] = 500 }) do
        eq({ W.bills[number].state, W.bills[number].amount, W.disputes[number].state }, { BillBill.OPEN, amount, BillDispute.OPEN })
    end
    eq(W.bills[part].paid, 120)

    local other = bill(200, { minutes = 60 })
    local answer = staff(2, "clear", "sara", "Mine")
    eq({ answer[1], answer[2], #answer[4] }, { true, 200, 2 }, "the others are cleared, these stay in the list")
    eq({ W.bills[other].state, W.bills[id].state, W.bills[part].amount }, { BillBill.CANCELLED, BillBill.OPEN, 500 })
end)

test("a paid bill stays as it is too, while whoever wrote it waits for the decision", function()
    open()
    local id = disputed(2)
    W.call(W.out.pay, 1, id, nil, "money")
    eq({ staff(2, "cancel", id, "Mine")[1], staff(2, "edit", id, 100, "Mine")[1] }, { false, false })
    eq({ W.bills[id].state, W.bills[id].amount, W.disputes[id].state }, { BillBill.PAID, 300, BillDispute.OPEN })
end)

test("writers change their bills without a dispute, and after it", function()
    open()
    local function mine()
        local id = bill(300, { minutes = 60, agency = "police" })
        W.bills[id].issuer = W.call(BillPeople.here, Config.FrameworkPlayer(2)).uid
        return id
    end
    local id = mine()
    eq({ staff(2, "edit", id, 400, "More")[1], staff(2, "edit", id, 100, "Less")[1], staff(2, "cancel", id, "Gone")[1] }, { true, true, true })
    id = mine()
    eq({ staff(2, "clear", "sara", "Gift")[1], W.bills[id].state }, { true, BillBill.CANCELLED })
    id = disputed(2)
    eq({ W.call(W.out.judge, id, "keep") }, { true, 0 })
    eq({ W.disputes[id].state, staff(2, "cancel", id, "Gone")[1], W.bills[id].state }, { BillDispute.KEPT, true, BillBill.CANCELLED })
end)

test("a disputed bill of a script is nobody's own, and scripts change the ones of everybody", function()
    open()
    local first, second, third = disputed(), disputed(), disputed()
    eq({ W.bills[first].issuer, staff(2, "edit", first, 400, "More")[1], staff(2, "edit", first, 100, "Less")[1] }, { 0, true, true })
    eq({ staff(2, "cancel", second, "Gone")[1], staff(2, "clear", "sara", "Gift")[1], W.bills[third].state }, { true, true, BillBill.CANCELLED })
    first, second = disputed(2), disputed(2)
    eq({ (W.call(W.out.change, first, 400, "More")), (W.call(W.out.change, first, 100, "Less")), (W.call(W.out.cancel, second, "Gone")) }, { true, true, true })
end)

test("whoever paid for somebody else can not end the dispute, but ask for more, and without one they are free", function()
    open()
    local id, free = bill(300, { minutes = 60, kind = "fine", agency = "police" }), bill(200, { minutes = 60 })
    for _, number in ipairs({ id, free }) do
        eq({ W.call(W.out.payFor, 2, number, 50, "money") }, { true, 50 })
    end
    H.open(1)
    H.ask(1, "dispute", id, "Not me")
    W.run(2000)
    local no = { false, "not_yourself", "error" }
    eq({ staff(2, "cancel", id, "Back"), staff(2, "edit", id, 100, "Back") }, { no, no })
    eq({ staff(2, "edit", id, 400, "More")[1], W.disputes[id].state }, { true, BillDispute.OPEN })
    eq({ staff(2, "cancel", free, "Back")[1], W.bills[free].state }, { true, BillBill.CANCELLED })
end)
