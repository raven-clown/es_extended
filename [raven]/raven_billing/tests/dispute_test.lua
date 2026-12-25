load_module("raven_billing/tests/hands.lua")

--@ Disputes: who can say it, who decides, what happens to the money meanwhile, the window of the leaders and the command of staff

local start, bill, ask, answerOf, open = H.start, H.bill, H.ask, H.answerOf, H.open
local HOUR <const> = 3600 * 1000
local KEEP <const>, LOWER <const>, CANCEL <const> = 1, 2, 3

local function answer(number)
    W.run(1000)
    return { answerOf(number) }
end

local function fine(amount, data)
    data = data or {}
    data.agency, data.kind = data.agency or "police", data.kind or "fine"
    return bill(amount, data)
end

local function said(playerId, key)
    for _, row in ipairs(W.said) do
        if row.to == playerId and row.key == key then
            return row.args
        end
    end
end

local function lastSent(playerId, name)
    for i = #W.sent, 1, -1 do
        if W.sent[i].to == playerId and W.sent[i].name == "raven_billing:" .. name then
            return W.sent[i].args
        end
    end
end

local function rowOf(id)
    W.run(200)
    for _, packed in ipairs(lastSent(1, "bills")[1]) do
        local row = BillWire.bills.unpack(packed)
        if row.id == id then
            return row
        end
    end
end

test("once for each bill, with a text, and only for fines and invoices", function()
    start()
    open(1)
    local id = fine(500)
    eq(rowOf(id).argue, 48 * 3600)
    W.said = {}
    eq(answer(ask(1, "dispute", id, "  ")), { false, "dispute_text", "error" })
    eq(answer(ask(1, "dispute", id, 5)), { false, "dispute_text", "error" })
    eq(answer(ask(1, "dispute", id, "I was not there")), { true })
    eq({ rowOf(id).argue, rowOf(id).fight }, { nil, BillDispute.OPEN })
    eq(said(2, "dispute_new"), { id }, "the leader on duty hears it")
    eq(answer(ask(1, "dispute", id, "Again")), { false, "dispute_gone", "error" })
    eq(answer(ask(1, "dispute", bill(100), "From a script")), { false, "dispute_gone", "error" })
    eq(W.logs[#W.logs], "Bill written")
end)

test("nobody disputes the bill of somebody else", function()
    start()
    local id = fine(500)
    open(2)
    eq(answer(ask(2, "dispute", id, "No")), { false, "bill_gone", "error" })
    eq(#W.flags, 1)
    eq(W.disputes[id], nil)
end)

test("the time ends, also for a bill that is paid", function()
    start()
    open(1)
    local early, late = fine(200), fine(300)
    ask(1, "pay", early)
    W.run(3000)
    eq(answer(ask(1, "dispute", early, "Paid and still wrong")), { true })
    W.bills[late].seen = W.bills[late].seen - 48 * 3600
    eq(answer(ask(1, "dispute", late, "Too late")), { false, "dispute_gone", "error" })
end)

test("the money is taken meanwhile, but the agency waits for the decision", function()
    start(function(config)
        config.Features.hold, config.Features.dispute = { hours = 1 }, { hours = 1, staff = 500 }
    end)
    open(1)
    local id, other = fine(500, { minutes = 1 }), fine(300, { minutes = 1 })
    ask(1, "dispute", id, "No")
    W.run(5 * HOUR)
    eq({ W.bills[id].paid, W.bills[other].paid, W.bank["job:police"].balance }, { 500, 300, 300 })
    eq({ W.call(W.out.judge, id, "keep", nil, "Camera 4") }, { true, 0 })
    eq(said(1, "dispute_kept"), { id })
    W.run(400 * 1000)
    eq(W.bank["job:police"].balance, 800)
end)

test("who can decide", function()
    start()
    W.character("lena", 0, 0)
    W.enter(3, "lena")
    W.hire(3, "police", 1)
    W.run(1000)
    open(1)
    open(3, "office")
    eq(lastSent(3, "window"), nil, "not with that grade")
    open(2, "office")
    local window = lastSent(2, "window")
    eq({ window[1], window[2][1], window[2][2], window[2][10] }, { BillWire.WINDOWS.office, BillDebtors.book.agency("police").index, {}, true })

    local mine = fine(500)
    W.bills[mine].issuer = W.call(BillPeople.here, Config.FrameworkPlayer(2)).uid
    ask(1, "dispute", mine, "No")
    W.run(500)
    local row = BillWire.disputes.unpack(lastSent(2, "disputes")[1][1])
    eq({ row.id, row.mine, row.text, row.name }, { mine, true, "No", "sara Berg" })
    eq(answer(ask(2, "judge", mine, KEEP, nil, "")), { false, "judge_own", "error" })

    local other = fine(400, { agency = "ambulance" })
    ask(1, "dispute", other, "No")
    W.run(500)
    eq(#lastSent(2, "disputes")[1], 1, "only the own agency")
    eq(answer(ask(2, "judge", other, KEEP, nil, "")), { false, "not_your_agency", "error" })

    local own = fine(100, { who = 2 })
    open(2)
    ask(2, "dispute", own, "No")
    W.run(500)
    open(2, "office")
    eq(answer(ask(2, "judge", own, CANCEL, nil, "")), { false, "not_yourself", "error" })

    local good = fine(700)
    ask(1, "dispute", good, "No")
    W.run(500)
    eq(answer(ask(2, "judge", good, LOWER, 700, "")), { false, "judge_amount", "error" })
    eq(answer(ask(2, "judge", good, LOWER, 1.5, "")), { false, "judge_amount", "error" })
    eq(answer(ask(2, "judge", good, 9, 5, "")), { false, "refused", "error" })
    eq(answer(ask(2, "judge", good, LOWER, 200, "Only a little too fast")), { true, 0 })
    eq({ W.bills[good].amount, W.disputes[good].answer, W.disputes[good].judge }, { 200, "Only a little too fast", W.bills[mine].issuer })
    eq(said(1, "dispute_lowered"), { good, 200 })
    eq({ rowOf(good).amount, rowOf(good).verdict, rowOf(good).fight }, { 200, "Only a little too fast", BillDispute.LOWERED })
    eq(answer(ask(2, "judge", good, KEEP, nil, "")), { false, "dispute_over", "error" })

    W.hire(2, "police", 1)
    W.run(200)
    eq(lastSent(2, "shut") ~= nil, true, "the window closes with the job")
end)

test("two judges at once decide once", function()
    for moment = 0, 12 do
        start()
        open(1)
        local id = fine(700)
        ask(1, "pay", id)
        W.run(3000)
        ask(1, "dispute", id, "No")
        W.run(500)
        local before, done = W.total(), 0
        for i = 1, 2 do
            CreateThread(function()
                Wait((i - 1) * moment)
                if W.out.judge(id, "lower", 100 * i, "") then
                    done = done + 1
                end
            end)
        end
        W.run(20 * 1000)
        eq({ done, W.bills[id].amount, W.players[1].cash + W.players[1].bank }, { 1, 100, 3900 }, "moment " .. moment)
        H.check(before, "moment " .. moment)
    end
end)

test("nobody can say that a bill stays while its money is on the way back", function()
    start(function(config)
        config.Features.hold = false
    end)
    open(1)
    local id = fine(700)
    ask(1, "pay", id)
    W.run(400 * 1000)
    eq(W.bank["job:police"].balance, 700)
    ask(1, "dispute", id, "No")
    W.run(1000)
    local before, real = W.total(), Config.Bank.change
    Config.Bank.change = function()
        return nil
    end
    eq({ W.call(W.out.judge, id, "cancel", nil, "") }, { false, "cancel_waits" })
    eq({ W.call(W.out.judge, id, "keep", nil, "") }, { false, "cancel_waits" })
    Config.Bank.change = real
    W.run(400 * 1000)
    eq({ W.bills[id].state, W.disputes[id].state }, { BillBill.CANCELLED, BillDispute.CANCELLED })
    eq({ W.call(W.out.judge, id, "keep", nil, "") }, { false, "dispute_over" })
    H.check(before, "in the end")
end)

test("what nobody decided goes to staff, and the agency can not decide any more", function()
    start(function(config)
        config.Features.dispute = { staff = 1 }
    end)
    W.character("lena", 0, 0)
    W.enter(3, "lena")
    W.aces[3] = "command.judgebill"
    open(1)
    local id = fine(500, { minutes = 600 })
    ask(1, "dispute", id, "No")
    W.run(500)
    eq(said(3, "dispute_new"), nil)
    W.run(2 * HOUR)
    eq(said(3, "dispute_staff"), { id })
    open(2, "office")
    eq(answer(ask(2, "judge", id, KEEP, nil, "")), { false, "dispute_passed", "error" })
    W.commands.judgebill(2, { tostring(id), "keep" })
    W.run(1000)
    eq(said(2, "no_access"), {})
    W.said = {}
    W.commands.judgebill(3, {})
    W.run(1000)
    eq(said(3, "judge_list"), { id, 500, "sara Berg", "No" })
    W.commands.judgebill(3, { tostring(id), "perhaps" })
    W.run(1000)
    eq(said(3, "judge_usage"), { "judgebill" })
    W.commands.judgebill(3, { "#" .. id, "300", "Half", "of", "it" })
    W.run(1000)
    eq({ W.bills[id].amount, W.disputes[id].answer }, { 300, "Half of it" })
    W.said = {}
    W.commands.judgebill(3, {})
    W.run(1000)
    eq(said(3, "judge_none"), {})
end)

test("staff does not decide about a bill of their own either, the console does", function()
    start()
    open(1)
    open(2)
    W.aces[1], W.aces[2] = "command.judgebill", "command.judgebill"
    local id = fine(3000, { minutes = 600 })
    W.bills[id].issuer = W.call(BillPeople.here, Config.FrameworkPlayer(2)).uid
    ask(1, "dispute", id, "No")
    W.run(500)
    W.commands.judgebill(1, { tostring(id), "1" })
    W.run(1000)
    eq(said(1, "not_yourself"), {})
    W.commands.judgebill(2, { tostring(id), "keep" })
    W.run(1000)
    eq(said(2, "judge_own"), {})
    eq({ W.bills[id].amount, W.disputes[id].state }, { 3000, BillDispute.OPEN })
    W.commands.judgebill(0, { tostring(id), "1000" })
    W.run(1000)
    eq(W.bills[id].amount, 1000)
end)

test("the leaders see what they can decide before what waits for staff", function()
    start()
    open(1)
    local ids = {}
    for i = 1, 62 do
        ids[i] = fine(10 + i)
        W.disputes[ids[i]] = { bill = ids[i], agency = "police", state = BillDispute.OPEN, passed = i < 62, text = "No", judge = 0, answer = "", asked = os.time() - 100 + i, closed = 0 }
    end
    open(2, "office")
    local rows = lastSent(2, "window")[2][2]
    eq({ #rows, BillWire.disputes.unpack(rows[1]).id }, { 60, ids[62] })
end)

local function names(list, key)
    local out = {}
    for _, row in ipairs(list) do
        out[row[key] or row] = (out[row[key] or row] or 0) + 1
    end
    return out
end

test("a decision the bank answers late is announced once it is done, or that nothing came of it", function()
    local function late(verdict, amount, poor, crash)
        start(function(config)
            config.Features.hold = false
        end)
        open(1)
        local id = fine(700)
        ask(1, "pay", id)
        W.run(400 * 1000)
        ask(1, "dispute", id, "No")
        W.run(1000)
        open(2, "office")
        local before, real = W.total(), Config.Bank.change
        Config.Bank.change = function()
            return nil
        end
        eq(answer(ask(2, "judge", id, verdict, amount, "Looked at it")), { false, "cancel_waits", "info" })
        if poor then
            W.bank["job:police"].balance, before = 0, before - 700
        end
        W.heard, W.said, W.logs, W.sent = {}, {}, {}, {}
        if crash then
            W.saveAll()
            H.recover()
        else
            Config.Bank.change = real
            W.run(400 * 1000)
        end
        H.check(before, "in the end")
        return id, names(W.heard, "name"), names(W.logs, "")
    end

    for _, crash in ipairs({ false, true }) do
        local id, heard, logs = late(LOWER, 200, false, crash)
        eq({ W.bills[id].amount, W.disputes[id].state }, { 200, BillDispute.LOWERED })
        eq({ heard["raven_billing:judged"], heard["raven_billing:cancelled"], logs["Dispute decided"] }, { 1, nil, 1 })
        eq(said(1, "dispute_lowered"), { id, 200 })
        for _, event in ipairs(W.heard) do
            if event.name == "raven_billing:judged" then
                eq({ event.args[1].id, event.args[1].dispute, event.args[2], event.args[3], event.args[4] }, { id, "lowered", "lower", "Looked at it", 500 })
            end
        end
        if not crash then
            eq(lastSent(2, "disputes")[1], {}, "the window of the leaders")
        end
    end

    local id, heard, logs = late(CANCEL)
    eq({ W.bills[id].state, W.disputes[id].state }, { BillBill.CANCELLED, BillDispute.CANCELLED })
    eq({ heard["raven_billing:judged"], heard["raven_billing:cancelled"], logs["Dispute decided"], logs["Bill cancelled"] }, { 1, 1, 1, 1 })
    eq(said(1, "bill_cancelled"), { id })

    id, heard = late(LOWER, 200, true)
    eq({ W.bills[id].amount, W.disputes[id].state, heard["raven_billing:judged"] }, { 700, BillDispute.OPEN, nil })
    eq(said(2, "agency_poor"), {})
end)

test("a payment that is finished in the same moment makes no decision that is not written", function()
    for _, verdict in ipairs({ "lower", "cancel" }) do
        for read = 1, 3 do
            start()
            open(1)
            local id = fine(700, { minutes = 600 })
            ask(1, "dispute", id, "No")
            W.run(1000)
            local taken, settle, parts = Config.DatabaseTaken, BillPayments.settle, Config.DatabaseParts
            Config.DatabaseTaken = function()
                Wait(1)
                return false
            end
            ask(1, "pay", id, 100)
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
            local ok = W.call(W.out.judge, id, verdict, 300, "")
            BillPayments.settle, Config.DatabaseParts = settle, parts
            local bill, what = W.bills[id], ("%s, read %d"):format(verdict, read)
            eq(bill.state == BillBill.CANCELLED or bill.amount == 300, ok, what)
            eq(W.disputes[id].state ~= BillDispute.OPEN, ok, what)
            W.run(400 * 1000)
            H.check(before, what)
        end
    end
end)

test("a bill without an agency, or one that lets nobody decide, is for staff at once", function()
    start(function(config)
        config.Agencies.police.judge = false
        config.Features.dispute = { kinds = { "fine", "script" } }
    end)
    open(1)
    local id, script = fine(500), bill(100)
    ask(1, "dispute", id, "No")
    ask(1, "dispute", script, "No")
    W.run(500)
    eq({ W.disputes[id].passed, W.disputes[script].passed }, { true, true })
end)

test("an open dispute survives a crash, and a cancelled bill closes it", function()
    start()
    open(1)
    local id = fine(500)
    ask(1, "dispute", id, "No")
    W.run(500)
    W.saveAll()
    H.recover()
    open(1)
    eq(BillDebtors.of(1).bills[id].fight, BillDispute.OPEN)
    eq({ W.call(W.out.cancel, id, "Wrong person") }, { true, 0 })
    eq({ W.disputes[id].state, W.disputes[id].answer }, { BillDispute.CANCELLED, "Wrong person" })
end)

test("hooks can refuse, other scripts hear about it", function()
    W.hooks = function(hooks)
        hooks.WillDispute = function(_, shown, text)
            return shown.amount ~= 500 or text ~= "No", "refused"
        end
        hooks.WillJudge = function(_, _, verdict)
            return verdict ~= "cancel"
        end
    end
    start()
    W.hooks = nil
    open(1)
    local id, other = fine(500), fine(600)
    eq(answer(ask(1, "dispute", id, "No")), { false, "refused", "error" })
    eq({ W.call(W.out.dispute, 1, other, "Not me") }, { true })
    eq({ W.call(W.out.judge, other, "cancel") }, { false, "refused" })
    eq({ W.call(W.out.judge, other, "lower", 50, "Fine") }, { true, 0 })
    local heard = {}
    for _, entry in ipairs(W.heard) do
        if entry.name == "raven_billing:disputed" or entry.name == "raven_billing:judged" then
            heard[#heard + 1] = { entry.name:sub(15), entry.args[1].dispute, entry.args[1].amount, entry.args[2] }
        end
    end
    eq(heard, { { "disputed", "open", 600, "Not me" }, { "judged", "lowered", 50, "lower" } })
end)

test("a switch that is off is refused, and what is still open can be decided", function()
    start(function(config)
        config.Features.dispute, config.Features.office = false, false
    end)
    open(1)
    local id = fine(500)
    eq(rowOf(id).argue, nil)
    eq(answer(ask(1, "dispute", id, "No")), { false, "refused", "error" })
    open(2, "office")
    eq(lastSent(2, "window"), nil)
    W.disputes[id] = { bill = id, agency = "police", state = BillDispute.OPEN, passed = false, text = "Old", judge = 0, answer = "", asked = os.time(), closed = 0 }
    W.run(1300 * 1000)
    eq(W.disputes[id].passed, true)
    eq({ W.call(W.out.judge, id, "keep") }, { true, 0 })
end)

test("the leaders see debtors, income and writers of their agency", function()
    start(function(config)
        config.Features.hold = { hours = 100 }
    end)
    open(1)
    local paid, open_ = fine(400), fine(9000, { minutes = 0 })
    W.run(5000)
    BillPeople.here(Config.FrameworkPlayer(2))
    for _, id in ipairs({ paid, open_ }) do
        W.bills[id].issuer = 2
    end
    local who = W.people[W.bills[open_].uid]
    who.day, who.days = 20261224, 3
    open(2, "office")
    local data = lastSent(2, "window")[2]
    local debtor = BillWire.debtors.unpack(data[3][1])
    eq({ debtor.name, debtor.days, debtor.owed, debtor.here, data[4] }, { "sara Berg", 3, 9400 - W.bills[open_].paid - W.bills[paid].paid, true, false })
    eq({ #data[5], data[5][14], data[7], data[8] }, { 14, W.bills[open_].paid + W.bills[paid].paid, W.bills[open_].paid + W.bills[paid].paid, debtor.owed })
    local writer = BillWire.writers.unpack(data[9][1])
    eq({ writer.name, writer.count, writer.sum, writer.cancelled, writer.lowered }, { "omar Berg", 2, 9400, 0, 0 })
end)

test("staff without a character is not the console while a bill is disputed", function()
    start()
    open(1)
    W.aces[7], W.aces[8] = "command.cancelbill", "command.judgebill"
    local id, free = fine(500, { minutes = 60 }), fine(300, { minutes = 60 })
    ask(1, "dispute", id, "No")
    W.run(500)
    W.commands.cancelbill(7, { tostring(id), "Mine" })
    W.commands.judgebill(8, { tostring(id), "keep" })
    W.commands.judgebill(8, { tostring(id), "100" })
    W.run(1000)
    eq({ said(7, "not_ready"), said(8, "not_ready") }, { {}, {} })
    eq({ W.bills[id].state, W.bills[id].amount, W.disputes[id].state }, { BillBill.OPEN, 500, BillDispute.OPEN })
    W.commands.cancelbill(7, { tostring(free), "Wrong" })
    W.run(1000)
    eq(W.bills[free].state, BillBill.CANCELLED, "nobody disputes this one")
end)
