load_module("raven_billing/tests/hands.lua")

--@ Everything at once, with nonsense in between. The money there is stays the same

local start, bill, ask, open, payout, recover, check = H.start, H.bill, H.ask, H.open, H.payout, H.recover, H.check

local function fuzz(seed, rounds, failRate)
    math.randomseed(seed)
    start(function(config)
        config.Features.hold = { hours = 1 }
    end)
    open(1)
    open(2)
    local before = W.total()
    local odd = { -5, 0, 1.5, 0 / 0, 1 / 0, "7", {}, true, 1e18, 9007199254740993, math.mininteger }
    local function some(value)
        return math.random(7) == 1 and odd[math.random(#odd)] or value
    end
    W.failRate, W.failHow = failRate, seed % 2 == 0 and "after" or "before"
    local gone = {}
    for _ = 1, rounds do
        local id, dice = math.random(1, 2), math.random(1, 100)
        if W.players[id] then
            local number = math.random(1, math.max(1, W.nextBill))
            if dice <= 22 then
                local agency = ({ "police", "ambulance", nil })[math.random(3)]
                CreateThread(function()
                    W.out.create(id, { amount = some(math.random(1, 1500)), agency = agency, minutes = math.random(0, 2), accept = math.random(6) == 1 or nil })
                end)
            elseif dice <= 45 then
                ask(id, "pay", some(number), some(math.random(1, 900)), ({ 1, 2, "1101", nil })[math.random(4)])
            elseif dice <= 52 then
                ask(id, "payAll", ({ 1, 2, "1101", nil })[math.random(4)])
            elseif dice <= 58 then
                ask(id, math.random(2) == 1 and "accept" or "decline", some(number))
            elseif dice <= 68 then
                CreateThread(function()
                    W.out.cancel(some(number), "no")
                end)
            elseif dice <= 78 then
                local amount = math.random(1, 900)
                before = before + amount
                W.earn(id, math.random(2) == 1 and "bank" or "money", amount)
            elseif dice <= 81 then
                W.events["raven_billing:do"](id, some(1), some(1), some(1), some(1))
            elseif dice <= 84 then
                payout()
            elseif dice <= 87 then
                W.run(math.random(1, 90) * 60 * 1000)
            elseif dice <= 90 then
                local identifier = W.players[id].identifier
                W.quit(id)
                gone[id] = identifier
            end
        elseif gone[id] and dice <= 30 then
            W.enter(id, gone[id])
            W.run(700)
            W.events["raven_billing:open"](id, 1)
        end
        W.run(math.random(0, 12))
    end
    W.failRate = nil
    for id, identifier in pairs(gone) do
        if not W.players[id] then
            W.enter(id, identifier)
        end
    end
    W.run(400 * 1000)
    check(before, "seed " .. seed)
    local paid, cancelled = 0, 0
    for _, row in pairs(W.bills) do
        paid, cancelled = paid + (row.state == BillBill.PAID and 1 or 0), cancelled + (row.state == BillBill.CANCELLED and 1 or 0)
    end
    assert(paid > 5 and cancelled > 5, "something happened")
end

test("thousands of random requests", function()
    for seed = 1, 15 do
        fuzz(seed, 1000, nil)
    end
end)

test("thousands of random requests while the database fails now and then", function()
    for seed = 21, 35 do
        fuzz(seed, 1000, 0.04)
    end
end)

test("random crashes in the middle of everything", function()
    for seed = 41, 120 do
        math.randomseed(seed)
        start()
        open(1)
        open(2)
        for _ = 1, 3 do
            bill(math.random(100, 900), { who = math.random(2), agency = "police" })
        end
        W.saveAll()
        local before = W.total()
        W.steps, W.crashAt = 0, math.random(1, 250)
        for _ = 1, 60 do
            for id = 1, 2 do
                if not W.down then
                    local dice, number = math.random(4), math.random(1, W.nextBill)
                    if dice == 1 then
                        CreateThread(function()
                            W.out.create(id, { amount = math.random(1, 600), agency = "police", minutes = 0 })
                        end)
                    elseif dice == 2 then
                        CreateThread(function()
                            W.out.cancel(number, "no")
                        end)
                    else
                        ask(id, "pay", number, math.random(1, 500))
                    end
                end
            end
            W.run(math.random(1, 15))
            if not W.down and math.random(5) == 1 then
                W.saveAll()
            end
        end
        if W.down then
            recover()
        else
            W.run(400 * 1000)
        end
        check(before, "seed " .. seed)
    end
end)
