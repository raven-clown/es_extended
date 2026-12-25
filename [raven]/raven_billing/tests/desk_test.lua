load_module("raven_billing/tests/hands.lua")

--@ Who may do what: writing bills, answering them, time, guards, commands, exports and the switches

local bill, ask, answerOf, open = H.bill, H.ask, H.answerOf, H.open
local HOUR <const> = 3600 * 1000
local FINE <const>, INVOICE <const> = 1, 2
--@ Places in the list of the police, see config.agencies.lua
local SPEEDING <const>, RED_LIGHT <const>, WEAPON <const> = 1, 3, 8

local function limited(change)
    return function(config)
        config.Limits = { again = 10, issuer = { count = 30, sum = 1000000 }, target = { count = 8, sum = 500000 }, high = 20000 }
        if change then
            change(config)
        end
    end
end

--@ Omar with the pad, sara next to them
local function start(change, grade, job)
    H.start(limited(change))
    W.hire(2, job or "police", grade or 0)
    open(2, "pad")
    W.said, W.flags, W.sent = {}, {}, {}
end

local function issue(kind, target, lines, note)
    local number = ask(2, "issue", kind, target, lines, note)
    W.run(500)
    return answerOf(number)
end

local function said(playerId)
    local out = {}
    for _, row in ipairs(W.said) do
        if row.to == playerId then
            out[#out + 1] = row.key
        end
    end
    return out
end

local function has(list, value)
    for _, entry in ipairs(list) do
        if entry == value then
            return true
        end
    end
    return false
end

local function sentTo(playerId, name)
    local out = {}
    for _, row in ipairs(W.sent) do
        if row.to == playerId and row.name == "raven_billing:" .. name then
            out[#out + 1] = row.args
        end
    end
    return out
end

test("a fine is written, told and logged", function()
    start()
    local ok, id = issue(FINE, 1, { { SPEEDING, 800 }, { RED_LIGHT, 500 } }, " drove  past us ")
    eq(ok, true)
    local row = W.bills[id]
    eq({ row.kind, row.agency, row.amount, row.state, row.left, row.note }, { FINE, "police", 1300, BillBill.OPEN, 600, "drove past us" })
    eq(row.lines, { { "speeding", 800 }, { "red_light", 500 } })
    eq(W.people[row.uid].identifier, "sara")
    eq(W.people[row.issuer].identifier, "omar")
    eq(said(1), { "new_bill" })
    eq(W.said[1].args, { 1300, id, 10 })
    assert(has(W.logs, "Bill written"))
    eq(W.heard[#W.heard].name, "raven_billing:created")
    eq(W.flags, {})
end)

test("what the server does not let through", function()
    local cases = {
        { "over the grade", "grade_most", { { WEAPON, 10000 } }, extra = 5000 },
        { "less than the least", "too_little", { { SPEEDING, 499 } }, extra = 500 },
        { "more than the most", "too_much", { { SPEEDING, 5001 } }, extra = 5000 },
        { "nothing chosen", "no_reason", {} },
        { "the same reason twice", "refused", { { SPEEDING, 500 }, { SPEEDING, 500 } }, odd = true },
        { "a reason that is not there", "refused", { { 99, 500 } }, odd = true },
        { "a reason of their own without the grade", "refused", { { 0, 500, "for fun" } }, odd = true },
        { "not a whole number", "bad_amount", { { SPEEDING, 500.5 } } },
        { "below zero", "bad_amount", { { SPEEDING, -500 } } },
        { "no table", "refused", 5, odd = true },
        { "too many lines", "refused", { { 1, 500 }, { 2, 1000 }, { 3, 500 }, { 4, 300 }, { 5, 1000 }, { 6, 500 }, { 7, 2000 } }, odd = true },
        { "the wrong kind", "refused", { { SPEEDING, 500 } }, kind = INVOICE, odd = true },
        { "themselves", "not_yourself", { { SPEEDING, 500 } }, target = 2, odd = true },
        { "nobody", "too_far", { { SPEEDING, 500 } }, target = 99 },
        { "text as the player", "refused", { { SPEEDING, 500 } }, target = "1", odd = true },
    }
    for _, case in ipairs(cases) do
        start()
        local ok, why, _, extra = issue(case.kind or FINE, case.target or 1, case[3])
        eq({ ok, why, extra }, { false, case[2], case.extra }, case[1])
        eq(#W.flags > 0, case.odd == true, case[1] .. " is odd")
        eq(next(W.bills), nil, case[1] .. " writes nothing")
    end
end)

test("too far away, in another dimension, off duty and with another job", function()
    start()
    W.players[1].coords = vector3(13.0, 0.0, 0.0)
    eq({ select(2, issue(FINE, 1, { { SPEEDING, 500 } })) }, { "too_far", "error" })
    eq(W.flags, {}, "a few steps too far is no cheat")
    W.players[1].coords = vector3(500.0, 0.0, 0.0)
    issue(FINE, 1, { { SPEEDING, 500 } })
    eq(#W.flags, 1)
    W.players[1].coords, W.players[1].bucket = vector3(1.0, 0.0, 0.0), 5
    eq({ select(2, issue(FINE, 1, { { SPEEDING, 500 } })) }, { "too_far", "error" })
    W.players[1].bucket = nil
    W.players[2].duty = false
    eq({ select(2, issue(FINE, 1, { { SPEEDING, 500 } })) }, { "off_duty", "error" })
    W.players[2].duty, W.players[2].job = true, "taxi"
    eq({ select(2, issue(FINE, 1, { { SPEEDING, 500 } })) }, { "no_access", "error" })
    eq(next(W.bills), nil)
end)

test("the pad closes when the job is gone", function()
    start()
    W.hire(2, "taxi", 0)
    eq(#sentTo(2, "shut"), 1)
    ask(2, "issue", FINE, 1, { { SPEEDING, 500 } })
    W.run(500)
    eq(next(W.bills), nil, "nothing without an open pad")
    open(2, "pad")
    eq(#sentTo(2, "window"), 0)
    eq(said(2), { "no_access" })
end)

test("the same reason again, and too much in an hour", function()
    start(function(config)
        config.Limits.target.count = 3
    end)
    eq((issue(FINE, 1, { { SPEEDING, 500 } })), true)
    eq({ issue(FINE, 1, { { RED_LIGHT, 500 }, { SPEEDING, 600 } }) }, { false, "again", "error", 10 })
    W.run(9 * 60 * 1000)
    eq({ issue(FINE, 1, { { SPEEDING, 600 } }) }, { false, "again", "error", 1 })
    W.run(60 * 1000)
    eq((issue(FINE, 1, { { SPEEDING, 600 } })), true)
    eq((issue(FINE, 1, { { RED_LIGHT, 500 } })), true)
    eq({ issue(FINE, 1, { { 4, 300 } }) }, { false, "they_much", "error" })
    W.run(HOUR)
    eq((issue(FINE, 1, { { 4, 300 } })), true)
end)

test("what one player can write in an hour", function()
    start(function(config)
        config.Limits.issuer.sum = 2000
    end)
    eq((issue(FINE, 1, { { SPEEDING, 1900 } })), true)
    eq({ issue(FINE, 1, { { RED_LIGHT, 500 } }) }, { false, "you_much", "error" })
end)

test("who owes a lot needs a higher grade", function()
    start()
    bill(21000, { minutes = 60 })
    eq({ issue(FINE, 1, { { SPEEDING, 500 } }) }, { false, "owes_much", "error" })
    W.hire(2, "police", 3)
    eq((issue(FINE, 1, { { SPEEDING, 500 }, { 0, 100, "Broken lamp" } })), true)
end)

test("two pads at the same moment do not get around the limits", function()
    start()
    W.character("lena", 0, 0)
    W.enter(3, "lena")
    W.hire(3, "police", 0)
    W.run(2000)
    open(3, "pad")
    ask(2, "issue", FINE, 1, { { SPEEDING, 500 } })
    ask(3, "issue", FINE, 1, { { SPEEDING, 500 } })
    W.run(2000)
    local count = 0
    for _ in pairs(W.bills) do
        count = count + 1
    end
    eq(count, 1)
end)

test("players close by: only the ones the client saw, checked by the server", function()
    start()
    W.character("lena", 0, 0)
    W.enter(3, "lena")
    W.run(2000)
    W.players[1].coords, W.players[3].coords = vector3(3.0, 4.0, 0.0), vector3(90.0, 0.0, 0.0)
    bill(100, { minutes = 60 })
    W.events["raven_billing:read"](2, 900, BillWire.READS.near, { 1, 2, 3, 77, "x" })
    W.run(500)
    local ok, rows = answerOf(900)
    eq(ok, true)
    eq(BillWire.people.unpackAll(rows), { { id = 1, name = "sara Berg", apart = 50, owes = 1 } })
end)

test("an invoice waits for the player", function()
    start(nil, 0, "mechanic")
    local ok, id = issue(INVOICE, 1, { { 1, 900 } })
    eq(ok, true)
    eq(W.bills[id].state, BillBill.ASKED)
    eq(said(1), { "new_invoice" })
    eq(W.call(W.out.getDebt, 1), 0, "nothing is owed yet")
    open(1)
    local number = ask(1, "pay", id)
    W.run(500)
    eq({ answerOf(number) }, { false, "bill_gone", "error" })
    ask(1, "accept", id)
    W.run(500)
    eq(W.bills[id].state, BillBill.OPEN)
    eq(W.call(W.out.getDebt, 1), 900)
    assert(has(said(2), "invoice_accepted"))
    W.run(29 * 60 * 1000)
    eq(W.bills[id].paid, 0)
    W.run(2 * 60 * 1000)
    eq(W.bills[id].paid, 900)
end)

test("an invoice that is declined, forgotten or left behind costs nothing", function()
    for _, how in ipairs({ "decline", "forget", "leave" }) do
        start(nil, 0, "mechanic")
        local _, id = issue(INVOICE, 1, { { 1, 900 } })
        if how == "decline" then
            open(1)
            ask(1, "decline", id)
            W.run(500)
        elseif how == "forget" then
            W.run(118 * 1000)
            eq(W.bills[id].state, BillBill.ASKED)
            W.run(5 * 1000)
        else
            W.quit(1)
            W.run(1000)
        end
        eq(W.bills[id].state, BillBill.DECLINED, how)
        assert(has(said(2), "invoice_declined"), how)
        W.run(HOUR)
        eq(W.bills[id].paid, 0, how)
    end
end)

test("nobody can answer or pay the bill of somebody else", function()
    start(nil, 0, "mechanic")
    local _, id = issue(INVOICE, 1, { { 1, 900 } })
    open(2)
    for _, action in ipairs({ "accept", "decline", "pay" }) do
        local number = ask(2, action, id)
        W.run(500)
        eq((answerOf(number)), false, action)
    end
    eq(W.bills[id].state, BillBill.ASKED)
end)

test("only time on the server counts", function()
    start()
    local _, id = issue(FINE, 1, { { SPEEDING, 500 } })
    W.run(6 * 60 * 1000)
    W.quit(1)
    W.run(20 * HOUR)
    eq(W.bills[id].paid, 0)
    assert(W.bills[id].left >= 230 and W.bills[id].left <= 241, "about four minutes are left: " .. W.bills[id].left)
    W.enter(1, "sara")
    W.run(3 * 60 * 1000)
    eq(W.bills[id].paid, 0)
    W.run(90 * 1000)
    eq(W.bills[id].paid, 500)
end)

test("the time survives a restart and a crash", function()
    start()
    local _, id = issue(FINE, 1, { { SPEEDING, 500 } })
    W.run(4 * 60 * 1000)
    W.fire("onResourceStop", "raven_billing")
    W.run(100)
    assert(W.bills[id].left <= 361, "saved when the resource stops")
    W.saveAll()
    W.boot(limited())
    W.enter(1, "sara")
    W.run(5 * 60 * 1000)
    eq(W.bills[id].paid, 0)
    W.run(2 * 60 * 1000 + 30 * 1000)
    eq(W.bills[id].paid, 500)
end)

test("somebody who is not here hears about it when they come", function()
    start()
    W.quit(1)
    eq((W.call(W.out.create, "sara", { amount = 300, reason = "Rent", minutes = 0 })), true)
    eq(W.bills[1].seen, 0)
    W.said = {}
    W.run(HOUR)
    eq(W.bills[1].paid, 0)
    W.enter(1, "sara")
    W.run(4000)
    eq({ said(1), W.bills[1].paid }, { {}, 0 })
    W.run(5000)
    eq({ said(1), W.bills[1].paid }, { { "you_owe" }, 300 })
    assert(W.bills[1].seen > 0, "the wait before the agency gets it counts from here")
end)

test("money can not be hidden, but what is not needed for the bills is free", function()
    start()
    eq({ W.call(W.out.isBlocked, 1, "vault", 4000) }, { false })
    bill(1500, { minutes = 60 })
    eq({ W.call(W.out.isBlocked, 1, "vault", 2500) }, { false })
    local blocked, text = W.call(W.out.isBlocked, 1, "vault", 2501)
    eq(blocked, true)
    assert(text:find("$1500", 1, true), text)
    eq((W.call(W.out.isBlocked, 1, "trunk", 2501)), true)
    eq((W.call(W.out.isBlocked, 1, "bank", 2501)), true)
    eq((W.call(W.out.isBlocked, 1, "given", 2501)), false, "that one can only be answered afterwards")
    eq((W.call(W.out.isBlocked, 1, "anything", 2501)), false)
    eq((W.call(W.out.isBlocked, 99, "vault", 5)), false)
end)

test("savings go to somebody else only while cash and the main account cover the bills", function()
    start()
    eq((W.call(W.out.isBlocked, 1, "savings", 4000)), false)
    bill(4000, { minutes = 60 })
    eq((W.call(W.out.isBlocked, 1, "savings", 4000)), false, "1000 in cash and 3000 in the bank are enough")
    bill(1, { minutes = 60 })
    local blocked, text = W.call(W.out.isBlocked, 1, "savings", 1)
    eq(blocked, true)
    assert(text:find("$4001", 1, true), text)
end)

test("nothing is moved away while nobody knows what a player owes", function()
    start()
    bill(1500, { minutes = 60 })
    W.run(1000)
    W.quit(1)
    W.run(3000)
    W.enter(1, "sara")
    eq({ W.call(W.out.isBlocked, 1, "vault", 4000) }, { true, Config.Locale.not_ready })
    eq((W.call(W.out.isBlocked, 1, "given", 4000)), false)
    W.run(3000)
    eq((W.call(W.out.isBlocked, 1, "vault", 2500)), false)
    eq((W.call(W.out.isBlocked, 1, "vault", 4000)), true)
end)

test("a window that is turned off opens at its place and nowhere else", function()
    start(function(config)
        config.Open = { bills = false, pad = { command = false } }
        config.Points = { { name = "desk", window = "bills", points = vector3(1.0, 0.0, 0.0) } }
    end)
    W.sent = {}
    W.events["raven_billing:open"](1, 1)
    W.run(500)
    eq({ said(1), #sentTo(1, "window") }, { { "no_access" }, 0 })
    W.events["raven_billing:open"](1, 1, 1)
    W.run(500)
    eq(#sentTo(1, "window"), 1)
end)

test("other scripts write nothing at all when that is off", function()
    start(function(config)
        config.Features.script = false
    end)
    for _, kind in ipairs({ false, "fine", "invoice", "admin" }) do
        eq({ W.call(W.out.create, 1, { amount = 5, reason = "Test", kind = kind or nil }) }, { false, "not_here" })
    end
    eq(next(W.bills), nil)
end)

test("a command without the right for it reaches no table", function()
    start()
    local id = bill(500)
    W.run(1000)
    W.character("ben", 100, 100)
    W.enter(4, "ben")
    W.run(3000)
    local queries, people = W.queries, #W.people
    W.commands.cancelbill(4, { tostring(id), "no" })
    W.commands.adminbill(4, { "1", "500", "no" })
    W.run(500)
    eq({ said(4), W.queries - queries, #W.people - people }, { { "no_access", "no_access" }, 0, 0 })
end)

test("a guard that is off lets everything through", function()
    start(function(config)
        config.Features.guard = { vault = false }
    end)
    bill(1500, { minutes = 60 })
    eq((W.call(W.out.isBlocked, 1, "vault", 4000)), false)
    eq((W.call(W.out.isBlocked, 1, "trunk", 4000)), true)
end)

test("the core asks before cash is handed over or dropped", function()
    start()
    eq({ W.call(W.out[W.guard], 1, "money", 1000, 2) }, { false }, "nobody owes anything")
    bill(1500, { minutes = 60 })
    eq({ W.call(W.out[W.guard], 1, "money", 2500, 2) }, { false }, "1500 stay")
    local blocked, text = W.call(W.out[W.guard], 1, "money", 2501, 2)
    eq({ blocked, text }, { true, (Config.Locale.owes_first:gsub("%%s", "1500")) })
    eq((W.call(W.out[W.guard], 1, "money", 2501)), true, "on the ground is the same")
    eq((W.call(W.out[W.guard], 1, "bank", 2501, 2)), true, "a server where money of the bank can be handed over")
    eq((W.call(W.out[W.guard], 1, "black_money", 900000, 2)), false, "bills are never paid with it")
    eq((W.call(W.out[W.guard], 99, "money", 5, 2)), false)
    eq((W.call(W.out.isBlocked, 1, "hand", 2501)), true)
    W.quit(1)
    W.run(3000)
    W.enter(1, "sara")
    eq({ W.call(W.out[W.guard], 1, "money", 1, 2) }, { true, Config.Locale.not_ready })
end)

test("the core is not asked to ask when that is off", function()
    for _, off in ipairs({ { hand = false }, false }) do
        start(function(config)
            config.Features.guard = off
        end)
        bill(1500, { minutes = 60 })
        eq(W.guard, nil)
        eq((W.call(W.out.isBlocked, 1, "hand", 4000)), false)
    end
end)

test("a framework file of an older version starts too, and the console names it", function()
    W.oldFramework = true
    start()
    W.oldFramework = nil
    bill(1500, { minutes = 60 })
    eq({ BillDebtors.ready(), W.guard }, { true })
    assert(table.concat(H.printed, "\n"):find("config.framework.server.lua", 1, true), "the console names the file")
end)

test("giving money away costs the time that was left", function()
    start()
    bill(2500, { minutes = 60 })
    W.fire("esx:onGiveInventoryItem", 1, 2, "item_account", "money", 500)
    W.run(3000)
    eq(W.bills[1].paid, 0, "there is still enough")
    W.players[1].cash, W.players[1].bank = 0, 2400
    W.fire("esx:onGiveInventoryItem", 1, 2, "item_standard", "bread", 5)
    W.run(3000)
    eq(W.bills[1].paid, 0)
    W.fire("esx:onGiveInventoryItem", 1, 2, "item_account", "money", 1000)
    W.run(3000)
    eq(W.bills[1].paid, 2500, "400 of them and the rest from savings")
    assert(has(said(1), "given_due"))
    assert(has(W.logs, "Money given away"))
end)

test("commands: staff, the console and the agency", function()
    start()
    W.commands.adminbill(1, { "2", "500", "Test" })
    W.run(500)
    eq(next(W.bills), nil)
    eq(said(1), { "no_access" })
    W.aces[1] = "command.adminbill"
    W.commands.adminbill(1, { "2", "400", "Broken", "door" })
    W.run(3000)
    eq({ W.bills[1].kind, W.bills[1].amount, W.bills[1].lines, W.bills[1].state }, { 3, 400, { { false, 400, "Broken door" } }, BillBill.OPEN })
    W.commands.adminbill(0, { "sara", "700" })
    W.run(3000)
    eq({ W.bills[2].amount, W.bills[2].paid }, { 700, 700 }, "taken at once")
    W.commands.adminbill(0, { "nobody", "700" })
    W.commands.adminbill(0, { "sara", "x" })
    W.commands.adminbill(0, {})
    W.run(1000)
    eq(W.bills[3], nil)
    W.commands.cancelbill(0, { "#2", "sorry" })
    W.run(1000)
    eq({ W.bills[2].state, W.bills[2].why }, { BillBill.CANCELLED, "sorry" })
end)

test("an agency cancels its own bills from the right grade, never the ones of its people", function()
    start()
    local id = bill(500, { agency = "police", minutes = 60 })
    local other = bill(500, { agency = "mechanic", minutes = 60 })
    local own = bill(500, { agency = "police", who = 2, minutes = 60 })
    W.said = {}
    local function cancel(number)
        W.said = {}
        W.commands.cancelbill(2, { tostring(number) })
        W.run(1000)
        return said(2)[1]
    end
    eq(cancel(id), "no_access")
    W.hire(2, "police", 3)
    eq(cancel(other), "not_your_agency")
    eq(cancel(own), "not_yourself")
    eq(#W.flags, 1)
    eq(cancel(77), "cancel_usage")
    eq(cancel(id), "cancel_done")
    eq({ W.bills[id].state, W.bills[other].state, W.bills[own].state }, { BillBill.CANCELLED, BillBill.OPEN, BillBill.OPEN })
end)

test("staff cancel a bill of every agency, paid or not, and what was paid comes back", function()
    start()
    W.aces[3] = "command.cancelbill"
    open(1)
    for _, agency in ipairs({ "police", "ambulance", "mechanic" }) do
        local waiting, paid = bill(300, { agency = agency, minutes = 60 }), bill(200, { agency = agency, minutes = 60 })
        local had = W.players[1].cash + W.players[1].bank
        local number = ask(1, "pay", paid)
        W.run(500)
        eq({ answerOf(number) }, { true, 200 })
        eq(W.players[1].cash + W.players[1].bank, had - 200)
        W.commands.cancelbill(3, { tostring(waiting), "Wrong", "person" })
        W.commands.cancelbill(3, { tostring(paid) })
        W.run(1000)
        eq({ W.bills[waiting].state, W.bills[waiting].why, W.bills[paid].state }, { BillBill.CANCELLED, "Wrong person", BillBill.CANCELLED }, agency)
        eq(W.players[1].cash + W.players[1].bank, had, agency)
        W.commands.cancelbill(3, { tostring(paid) })
        W.run(1000)
        eq(W.players[1].cash + W.players[1].bank, had, "only once")
    end
end)

test("a switch that is off is refused by the server", function()
    start(function(config)
        config.Features.fine = false
        config.Features.admin = false
        config.Features.pay = false
        config.Features.collect = false
        config.Features.script = true
    end)
    eq(said(2), {})
    eq(#sentTo(2, "window"), 0)
    eq(W.commands.adminbill, nil)
    local id = bill(500, { minutes = 0 })
    open(1)
    local number = ask(1, "pay", id)
    W.run(HOUR)
    eq((answerOf(number)), false)
    eq(W.bills[id].paid, 0)
end)

test("paying a part and choosing can be turned off", function()
    start(function(config)
        config.Features.pay = { part = false, choose = false, all = false }
    end)
    local id = bill(500, { minutes = 60 })
    open(1)
    for _, args in ipairs({ { "pay", id, 100 }, { "pay", id, nil, 2 }, { "payAll" } }) do
        local number = ask(1, table.unpack(args, 1, 4))
        W.run(500)
        eq({ answerOf(number) }, { false, "refused", "error" })
    end
    local number = ask(1, "pay", id)
    W.run(500)
    eq({ answerOf(number) }, { true, 500 })
end)

test("the windows of the client get rows, and only while one is open", function()
    start()
    bill(500, { minutes = 60 })
    W.run(1000)
    W.sent = {}
    W.earn(1, "bank", 50)
    W.run(1000)
    eq(W.sent, {}, "nobody has a window open")
    open(1)
    local index, data = table.unpack(sentTo(1, "window")[1])
    eq(index, 1)
    eq({ data[2], data[3], #data[4], data[5] }, { 1000, 3050, 0, false })
    local row = BillWire.bills.unpackAll(data[1])[1]
    eq({ row.id, row.kind, row.agency, row.amount, row.paid, row.state, row.lines }, { 1, 4, nil, 500, 0, BillBill.OPEN, { { "Test", 500 } } })
    assert(row.left > 3500 and row.left <= 3600)
    eq(BillWire.accounts.unpackAll(data[6]), { { number = 1101, name = "Boat", balance = 4000 } })
    W.sent = {}
    W.earn(1, "bank", 50)
    W.earn(1, "bank", 50)
    W.run(1000)
    eq(#sentTo(1, "bills"), 1, "two changes, one message")
    W.events["raven_billing:close"](1)
    W.run(100)
    W.sent = {}
    W.earn(1, "bank", 50)
    W.run(1000)
    eq(W.sent, {})
end)

test("the history comes in pages", function()
    start()
    for _ = 1, 25 do
        bill(1, { minutes = 0 })
    end
    W.run(5000)
    open(1)
    local data = sentTo(1, "window")[1][2]
    eq({ #data[1], #data[4], data[5] }, { 0, 20, true })
    local last = BillWire.bills.unpackAll(data[4])[20]
    eq(last.id, 6)
    W.events["raven_billing:read"](1, 901, BillWire.READS.history, last.id)
    W.run(500)
    local ok, rows, more = answerOf(901)
    eq({ ok, #rows, more }, { true, 5, false })
end)

test("other scripts read and answer", function()
    start()
    W.invoking = "my_phone"
    local ok, id = W.call(W.out.create, 1, { reasons = { { code = "speeding", amount = 700 }, { label = "Broken window", amount = 200 } }, agency = "police", note = "x", minutes = 60 })
    eq(ok, true)
    local row = W.call(W.out.getBills, 1, { state = "open" })[1]
    eq({ row.id, row.kind, row.agency, row.amount, row.owed, row.state, row.reasons }, {
        id, "script", "police", 900, 900, "open", { { code = "speeding", label = "Speeding", amount = 700 }, { label = "Broken window", amount = 200 } },
    })
    eq({ W.call(W.out.pay, 1, id, 100, "bank") }, { true, 100 })
    eq(W.players[1].bank, 2900)
    eq(W.call(W.out.getDebt, "sara"), 800)
    W.quit(1)
    W.run(100)
    eq(W.call(W.out.getDebt, "sara"), 800, "also when they are not here")
    eq(#W.call(W.out.getBills, "sara"), 1)
    eq({ W.call(W.out.pay, "sara", id) }, { false, "offline" })
    eq({ W.call(W.out.create, "nobody", { amount = 5 }) }, { false, "bad_player" })
    eq({ W.call(W.out.create, "sara", { amount = -5 }) }, { false, "bad_amount" })
    eq({ W.call(W.out.create, "sara", { amount = 5, agency = "circus" }) }, { false, "bad_agency" })
    eq({ W.call(W.out.create, "sara", { amount = 5, minutes = -1 }) }, { false, "bad_time" })
    eq({ W.call(W.out.create, "sara", { amount = 5, accept = true }) }, { false, "offline" })
    eq({ W.call(W.out.create, "sara") }, { false, "bad_amount" })
    W.invoking = nil
end)

test("a phone gets what it needs for a screen of its own", function()
    start()
    eq(W.call(W.out.getInfo), {
        currency = "$", history = true, others = true, pay = { part = true, all = true, choose = true }, dispute = { hours = 48, letters = 200 },
        plan = { least = 50000, most = 5, hours = 24 },
    })
    local function ids(list)
        local out = {}
        for i, source in ipairs(list) do
            out[i] = { source.id, source.balance }
        end
        return out
    end
    eq(ids(W.call(W.out.getSources, 1)), { { "money", 1000 }, { "bank", 3000 }, { 1101, 4000 } })
    eq(W.call(W.out.getSources, "nobody"), {})
    local _, id = W.call(W.out.create, 1, { amount = 700, reason = "Rent", minutes = 60 })
    open(1)
    W.run(HOUR // 2)
    local row = W.call(W.out.getBill, id)
    eq({ row.id, row.owed, row.player, row.state }, { id, 700, "sara", "open" })
    assert(row.left <= 1800, "the time of somebody who is here runs")
    eq({ W.call(W.out.pay, 1, id, 700, W.call(W.out.getSources, 1)[3].id) }, { true, 700 })
    W.quit(1)
    W.run(100)
    eq(W.call(W.out.getBill, id).state, "paid", "also when they are not here")
    eq({ W.call(W.out.getBill, 9999), W.call(W.out.getBill, "x") }, {})
end)

test("the windows that are off are named for other scripts", function()
    start(function(config)
        config.Features.pay, config.Features.history, config.Features.accounts = false, false, false
    end)
    local info = W.call(W.out.getInfo)
    eq({ info.pay, info.history }, { false, false })
    eq(#W.call(W.out.getSources, 1), 2)
end)

test("a message somebody else shows is not shown twice", function()
    start()
    W.takes = { ["raven_billing:created"] = true }
    local _, id = W.call(W.out.create, 1, { amount = 700, reason = "Rent" })
    eq(said(1), {})
    W.call(W.out.cancel, id, "wrong")
    eq(said(1), { "bill_cancelled" })
    W.takes = { ["raven_billing:cancelled"] = true }
    _, id = W.call(W.out.create, 1, { amount = 700, reason = "Rent" })
    W.call(W.out.cancel, id, "wrong")
    W.takes = nil
    eq(#said(1), 2, "only the new bill")
end)

test("hooks can refuse", function()
    W.hooks = function(hooks)
        hooks.WillIssue = function(_, _, data)
            return data.amount ~= 600, "refused"
        end
        hooks.WillPay = function(_, _, amount)
            return amount ~= 77
        end
        hooks.CanCollect = function(playerId)
            return playerId ~= 1
        end
    end
    start()
    W.hooks = nil
    eq({ issue(FINE, 1, { { SPEEDING, 600 } }) }, { false, "refused", "error" })
    local _, id = issue(FINE, 1, { { SPEEDING, 700 } })
    open(1)
    local number = ask(1, "pay", id, 77)
    W.run(HOUR)
    eq((answerOf(number)), false)
    eq(W.bills[id].paid, 0)
end)

test("items and places open the windows", function()
    start(function(config)
        config.Items = { pad = { "ticket_book" }, bills = "wallet" }
        config.NeedsItem = true
        config.Points = { { name = "desk", window = "bills", points = vector3(1.0, 0.0, 0.0), jobs = { police = 0 } } }
    end)
    eq(#sentTo(2, "window"), 0)
    W.usable.wallet(1)
    W.run(500)
    eq(sentTo(1, "window")[1][1], 1)
    W.usable.ticket_book(2)
    W.run(500)
    eq(said(2), { "needs_pad" })
    W.players[2].items.ticket_book = 1
    W.usable.ticket_book(2)
    W.run(500)
    eq(sentTo(2, "window")[1][1], 2)
    W.sent, W.said = {}, {}
    W.events["raven_billing:open"](1, 1, 1)
    W.run(500)
    eq({ said(1), #W.sent }, { { "no_access" }, 0 })
    W.events["raven_billing:open"](1, 2, 1)
    W.events["raven_billing:open"](1, 7)
    W.events["raven_billing:open"](1, "x")
    W.run(500)
    eq(#W.flags, 3)
    W.players[2].coords = vector3(50.0, 0.0, 0.0)
    W.events["raven_billing:open"](2, 1, 1)
    W.run(500)
    eq(#W.sent, 0)
end)

test("two players who write to each other at once both get their bill", function()
    start()
    W.hire(1, "police", 0)
    open(1, "pad")
    local first, second = ask(1, "issue", FINE, 2, { { SPEEDING, 500 } }), ask(2, "issue", FINE, 1, { { SPEEDING, 500 } })
    W.run(3000)
    eq({ (answerOf(first)), (answerOf(second)) }, { true, true })
end)

test("many debtors: collecting stays within what is allowed at once, and everybody is done", function()
    H.start(function(config)
        config.Collect.atOnce = 4
    end)
    for i = 3, 80 do
        W.character("p" .. i, 5000, 0)
        W.enter(i, "p" .. i)
    end
    W.run(3000)
    local collect, now, most = BillDebtors.collect, 0, 0
    BillDebtors.collect = function(...)
        now = now + 1
        most = math.max(most, now)
        collect(...)
        now = now - 1
    end
    for i = 3, 80 do
        CreateThread(function()
            W.out.create(i, { amount = 1000, minutes = 0 })
        end)
    end
    --@ 78 players, 4 at once. One round a second would need 20 of them
    W.run(8 * 1000)
    local done = 0
    for i = 3, 80 do
        done = done + (W.players[i].cash == 4000 and 1 or 0)
    end
    eq({ done, most, W.unfinished() }, { 78, 4, 0 })
end)

test("nobody is forgotten who gets in line while others are being served", function()
    for _, gap in ipairs({ 40, 300, 700 }) do
        for _, atOnce in ipairs({ 1, 4 }) do
            H.start(function(config)
                config.Collect.atOnce = atOnce
            end)
            for i = 3, 22 do
                W.character("p" .. i, 5000, 0)
                W.enter(i, "p" .. i)
            end
            W.run(3000)
            local collect = BillDebtors.collect
            BillDebtors.collect = function(...)
                Wait(900)
                collect(...)
            end
            for i = 3, 22 do
                CreateThread(function()
                    W.out.create(i, { amount = 1000, minutes = 0 })
                end)
                W.run(gap)
            end
            W.run(60 * 1000)
            local left = {}
            for i = 3, 22 do
                if W.players[i].cash ~= 4000 then
                    left[#left + 1] = i
                end
            end
            eq(left, {}, ("%d at once, one every %d ms"):format(atOnce, gap))
        end
    end
end)

test("whoever wrote a disputed bill does not cancel it with the command, as an agency or as staff", function()
    start()
    W.character("lena", 0, 0)
    W.enter(3, "lena")
    W.run(3000)
    W.hire(2, "police", 3)
    W.aces[3] = "command.cancelbill"
    open(1)
    local id = bill(500, { agency = "police", kind = "fine", minutes = 60 })
    local function by(playerId)
        W.said = {}
        W.commands.cancelbill(playerId, { tostring(id) })
        W.run(1000)
        return playerId == 0 and "" or said(playerId)[1]
    end
    local function wrote(playerId)
        W.bills[id].issuer = W.call(BillPeople.here, Config.FrameworkPlayer(playerId)).uid
    end
    ask(1, "dispute", id, "No")
    W.run(1000)
    eq(W.disputes[id].state, BillDispute.OPEN)
    wrote(2)
    eq(by(2), "judge_own")
    wrote(3)
    eq(by(3), "judge_own")
    eq({ W.bills[id].state, W.disputes[id].state, #W.flags }, { BillBill.OPEN, BillDispute.OPEN, 0 })
    by(0)
    eq({ W.bills[id].state, W.disputes[id].state }, { BillBill.CANCELLED, BillDispute.CANCELLED }, "the console")
end)
