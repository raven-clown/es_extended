load_module("raven_billing/tests/hands.lua")

--@ What a phone can do for the player who holds it, and what it can not

local start, bill, check = H.start, H.bill, H.check

local function request(playerId, action, data, channel)
    return { W.call(W.out.request, playerId, channel or "phone", action, data) }
end

local function phone(rules)
    start(function(config)
        config.Channels = { phone = rules }
    end)
end

local ALL <const> = { bills = true, history = true, sources = true, answer = true, dispute = true, plan = true, pay = true }

test("bills are only their own", function()
    phone(ALL)
    local mine, other = bill(300, { minutes = 60 }), bill(200, { who = 2, minutes = 60 })
    local ok, list = table.unpack(request(1, "bills", { state = "open", player = 2, identifier = "omar" }))
    eq({ ok, #list, list[1].id, list[1].owed }, { true, 1, mine, 300 })
    eq(request(1, "dispute", { bill = other, text = "Not mine" }), { false, "bill_gone" })
    eq(request(1, "answer", { bill = other, accept = false }), { false, "bill_gone" })
    eq(request(1, "plan", { bill = other, count = 2 }), { false, "bill_gone" })
    eq({ W.bills[other].state, W.bills[other].paid, W.disputes[other] }, { BillBill.OPEN, 0 })
end)

test("open and closed bills", function()
    phone(ALL)
    local first, second = bill(300, { minutes = 60 }), bill(200, { minutes = 60 })
    eq(request(1, "pay", { bill = first }), { true, 300 })
    local function ids(data)
        local out = {}
        for i, row in ipairs(request(1, "bills", data)[2]) do
            out[i] = row.id
        end
        return out
    end
    eq({ ids({ state = "open" }), ids({ state = "closed" }), ids({}), ids(nil) }, { { second }, { first }, { second, first }, { second, first } })
    eq(ids({ state = "closed", before = first }), {})
end)

test("paying: a part, a reference, everything, and for somebody else", function()
    phone(ALL)
    local mine, other, before = bill(300, { minutes = 60 }), bill(200, { who = 2, minutes = 60 }), W.total()
    eq(request(1, "pay", { bill = mine, amount = 100, from = "money", ref = "r1" }), { true, 100 })
    eq(request(1, "pay", { bill = mine, amount = 100, from = "money", ref = "r1" }), { true, 100 })
    eq({ W.bills[mine].paid, W.players[1].cash }, { 100, 900 })
    eq(request(1, "pay", { bill = other, from = "bank" }), { true, 200 })
    eq({ W.bills[other].state, W.players[2].cash, W.players[2].bank, W.players[1].bank }, { BillBill.PAID, 500, 500, 2800 })
    eq(request(1, "pay", {}), { true, 200 })
    eq(W.bills[mine].state, BillBill.PAID)
    check(before, "paid by phone")
end)

test("the same reference of two players are two payments", function()
    phone(ALL)
    local mine, other, before = bill(300, { minutes = 60 }), bill(200, { who = 2, minutes = 60 }), W.total()
    eq(request(1, "pay", { bill = mine, from = "bank", ref = "1" }), { true, 300 })
    eq(request(2, "pay", { bill = other, from = "bank", ref = "1" }), { true, 200 })
    eq(request(2, "pay", { bill = other, from = "bank", ref = "1" }), { true, 200 })
    eq({ W.players[1].bank, W.players[2].bank }, { 2700, 300 })
    check(before, "the same reference")
end)

test("a channel gets no further than its rules", function()
    phone({ bills = true, pay = { part = false, all = false, choose = false, others = false } })
    local mine, other = bill(300, { minutes = 60 }), bill(200, { who = 2, minutes = 60 })
    for _, row in ipairs({
        { "pay", {}, "refused" }, { "pay", { bill = mine, amount = 10 }, "refused" }, { "pay", { bill = mine, from = "bank" }, "refused" }, { "pay", { bill = other }, "bill_gone" },
        { "bills", { state = "closed" }, "not_here" }, { "sources", {}, "not_here" }, { "plan", { count = 2 }, "not_here" }, { "dispute", { bill = mine, text = "No" }, "not_here" },
        { "answer", { bill = mine }, "not_here" },
    }) do
        eq(request(1, row[1], row[2]), { false, row[3] }, row[1])
    end
    eq({ W.bills[mine].paid, W.bills[other].paid }, { 0, 0 })
    eq(#request(1, "bills", {})[2], 1)
    eq(request(1, "pay", { bill = mine, amount = 300 }), { true, 300 }, "all of it is not a part")
    phone({ pay = true })
    eq(request(1, "bills", {}), { false, "not_here" })
end)

test("nonsense does nothing", function()
    phone(ALL)
    local mine, before = bill(300, { minutes = 60 }), W.total()
    eq(request(1, "bills", {}, "tablet"), { false, "not_here" })
    eq({ W.call(W.out.request, 1, {}, "bills") }, { false, "not_here" })
    eq(request(1, "steal", {}), { false, "not_here" })
    eq(request(1, {}, {}), { false, "not_here" })
    for _, who in ipairs({ 9, 0, -1, "sara", 1.5, {} }) do
        eq(request(who, "bills", {}), { false, "offline" })
    end
    for _, value in ipairs({ -5, 0, 1.5, "x", {}, true, 1e18, math.mininteger }) do
        eq(request(1, "pay", { bill = value })[1], false, "bill " .. tostring(value))
        eq(request(1, "pay", { bill = mine, amount = value })[1], false, "amount " .. tostring(value))
        eq(request(1, "plan", { bill = mine, count = value })[1], false, "count " .. tostring(value))
        eq(request(1, "dispute", { bill = mine, text = value })[1], false, "text " .. tostring(value))
        eq(request(1, "bills", { count = value, before = value })[1], true)
        eq(W.disputes[mine], nil)
    end
    eq(request(1, "bills", "all")[1], true)
    eq(W.bills[mine].paid, 0)
    check(before, "nonsense")
end)

test("what a phone should offer", function()
    phone({ bills = true, answer = true, pay = { others = false } })
    local ok, info = table.unpack(request(1, "info"))
    eq({ ok, info.bills, info.answer, info.sources, info.history, info.dispute, info.plan, info.others, info.pay }, { true, true, true, false, false, false, false, false, { part = true, all = true, choose = true } })
    eq({ W.out.getInfo("tablet"), W.out.getInfo("phone").bills, W.out.getInfo().others }, { false, true, true })
end)
