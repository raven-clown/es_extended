load_module("raven_billing/tests/hands.lua")

--@ Everything at once, with nonsense in between. The money there is stays the same

local start, bill, ask, open, payout, recover, check = H.start, H.bill, H.ask, H.open, H.payout, H.recover, H.check

local function fuzz(seed, rounds, failRate)
    math.randomseed(seed)
    start(function(config)
        config.Features.hold, config.Features.dispute = { hours = 1 }, { hours = 30, kinds = { "script" } }
        config.Features.plan = { least = 100, hours = 3 }
        config.Features.late = { percent = 5, most = 50 }
    end)
    open(1)
    open(2)
    local before = W.total()
    local odd = { -5, 0, 1.5, 0 / 0, 1 / 0, "7", {}, true, 1e18, 9007199254740993, math.mininteger }
    local function some(value)
        return math.random(7) == 1 and odd[math.random(#odd)] or value
    end
    --@ Somebody decides about what is disputed, not about any number
    local function disputed()
        local ids = {}
        for number, row in pairs(W.disputes) do
            if row.state == BillDispute.OPEN then
                ids[#ids + 1] = number
            end
        end
        table.sort(ids)
        return ids[math.random(1, math.max(1, #ids))] or 1
    end
    --@ A bill of the player that is a few hours old at most
    local function fresh(id)
        local debtor = BillDebtors.of(id)
        local number = debtor and next(debtor.bills)
        return number or math.max(1, W.nextBill - 1)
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
            elseif dice <= 30 then
                local ref = math.random(4) == 1 and "again" .. math.random(20) or nil
                CreateThread(function()
                    local ok = W.out.payFor(id, some(math.random(2) == 1 and fresh(3 - id) or number), some(math.random(1, 700)), ({ "money", "bank", "1101" })[math.random(3)], ref)
                    H.did.others = H.did.others + (ok and 1 or 0)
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
            elseif dice <= 89 then
                local identifier = W.players[id].identifier
                W.quit(id)
                gone[id] = identifier
            elseif dice <= 93 then
                ask(id, "dispute", some(fresh(id)), some("Wrong"))
            elseif dice <= 98 then
                CreateThread(function()
                    W.out.judge(some(disputed()), ({ "keep", "lower", "lower", "cancel" })[math.random(4)], some(math.random(1, 700)), "Looked at it")
                end)
            else
                ask(id, "plan", some(math.random(2) == 1 and 0 or number), some(math.random(2, 5)))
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
    for _, row in pairs(W.disputes) do
        H.did.lowered = H.did.lowered + (row.state == BillDispute.LOWERED and 1 or 0)
    end
    for _, title in ipairs(W.logs) do
        H.did.plans = H.did.plans + (title == "Instalments" and 1 or 0)
    end
end

function H.fuzz(from, to, failRate)
    H.did = { lowered = 0, plans = 0, others = 0 }
    for seed = from, to do
        fuzz(seed, 1000, failRate)
    end
    local seeds = to - from + 1
    assert(H.did.lowered > seeds and H.did.plans > seeds and H.did.others > seeds * 4, ("%d lowered, %d plans, %d for others"):format(H.did.lowered, H.did.plans, H.did.others))
end

--@ The power goes out in the middle of everything
function H.crashes(from, to)
    for seed = from, to do
        math.randomseed(seed)
        start(function(config)
            config.Features.dispute, config.Features.plan = { kinds = { "script" } }, { least = 100 }
        end)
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
                    local dice, number = math.random(9), math.random(1, W.nextBill)
                    if dice == 1 then
                        CreateThread(function()
                            W.out.create(id, { amount = math.random(1, 600), agency = "police", minutes = 0 })
                        end)
                    elseif dice == 2 then
                        CreateThread(function()
                            W.out.cancel(number, "no")
                        end)
                    elseif dice == 3 then
                        ask(id, "dispute", number, "Wrong")
                    elseif dice == 4 then
                        CreateThread(function()
                            W.out.judge(number, "lower", math.random(1, 500), "Looked at it")
                        end)
                    elseif dice == 5 then
                        ask(id, "plan", 0, math.random(2, 5))
                    elseif dice <= 7 then
                        CreateThread(function()
                            W.out.payFor(id, number, math.random(1, 300), dice == 6 and "money" or "bank")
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
end

return H
