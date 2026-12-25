load_module("raven_billing/tests/steps.lua")

--@ The money of instalments and of days that cost more, see tests/steps.lua

local bill, ask = H.bill, H.ask

local function row()
    return W.people[W.bills[1].uid]
end

--@ The next instalment is due right now
local function due()
    row().plan_next, BillDebtors.of(1).plan.next = os.time(), os.time()
end

local function money()
    return W.players[1].cash + W.players[1].bank
end

H.steps({
    {
        "the first instalment", setup = function()
            return { bill(700), bill(900) }
        end, run = function()
            ask(1, "plan", 0, 4)
        end, after = function(ids)
            eq({ W.bills[ids[1]].paid, W.bills[ids[2]].paid, W.bills[ids[1]].plan, W.bills[ids[2]].plan }, { 400, 0, true, true })
            eq({ row().plan_left, row().plan_next > os.time(), money() }, { 3, true, 3600 })
        end,
    },
    {
        "the next instalment", setup = function()
            local ids = { bill(700), bill(900) }
            ask(1, "plan", 0, 4)
            W.run(3000)
            due()
            return ids
        end, run = function() end, after = function(ids)
            eq({ W.bills[ids[1]].paid, W.bills[ids[2]].paid, row().plan_left, money() }, { 700, 100, 2, 3200 })
        end,
    },
    {
        "an instalment that can not be paid", setup = function()
            local ids = { bill(4000), bill(3000) }
            W.bank[1101] = nil
            ask(1, "plan", 0, 2)
            W.run(3000)
            due()
            return ids
        end, run = function() end, after = function(ids)
            eq({ W.bills[ids[1]].paid, W.bills[ids[1]].plan, row().plan_left, row().plan_next }, { 3500, false, 0, 0 })
            eq({ money(), BillDebtors.of(1).plan }, { 500 })
        end,
    },
    {
        "a day that costs more", setup = function()
            local id = bill(9000, { minutes = 0 })
            W.run(70 * 1000)
            row().day, BillDebtors.of(1).day = 20261223, 20261223
            return { id }
        end, run = function() end, after = function(ids)
            eq({ W.bills[ids[1]].amount, W.bills[ids[1]].fee, row().days }, { 9450, 450, 1 })
        end,
    },
})
