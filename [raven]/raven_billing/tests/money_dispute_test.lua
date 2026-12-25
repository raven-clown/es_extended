load_module("raven_billing/tests/steps.lua")

--@ The money of disputed bills, see tests/steps.lua

local bill, ask, open = H.bill, H.ask, H.open

local function judge(id, verdict, amount)
    CreateThread(function()
        W.out.judge(id, verdict, amount, "Looked at it")
    end)
end

local function disputed(id)
    ask(1, "dispute", id, "I was not there")
    W.run(3000)
    eq(W.disputes[id].state, BillDispute.OPEN)
end

local function ended(id, state, amount, paid, sara, police)
    eq({ W.bills[id].state, W.bills[id].amount, W.bills[id].paid }, { state, amount, paid })
    eq({ W.players[1].cash + W.players[1].bank, W.bank["job:police"].balance }, { sara, police })
    assert(W.disputes[id].state ~= BillDispute.OPEN, "somebody decided")
end

H.steps({
    {
        "a disputed bill costs less, the money still here", setup = function()
            local id = bill(700, { agency = "police", kind = "fine" })
            ask(1, "pay", id, 300)
            W.run(3000)
            ask(1, "pay", id, 200)
            W.run(3000)
            disputed(id)
            return { id }
        end, run = function(ids)
            judge(ids[1], "lower", 250)
        end, after = function(ids)
            ended(ids[1], BillBill.PAID, 250, 250, 3750, 0)
        end,
    },
    {
        "a disputed bill costs less after the agency has it", setup = function()
            local id = bill(700, { agency = "police", kind = "fine", minutes = 600 })
            ask(1, "pay", id, 400)
            W.run(3000)
            W.bills[id].seen = W.bills[id].seen - 2 * 3600
            W.run(310 * 1000)
            eq(W.bank["job:police"].balance, 400)
            ask(1, "pay", id, 300)
            W.run(3000)
            W.disputes[id] = { bill = id, agency = "police", state = BillDispute.OPEN, passed = false, text = "No", judge = 0, answer = "", asked = os.time(), closed = 0 }
            return { id }
        end, run = function(ids)
            judge(ids[1], "lower", 100)
        end, after = function(ids)
            ended(ids[1], BillBill.PAID, 100, 100, 3900, 100)
        end,
    },
    {
        "a disputed bill that is not paid costs less", setup = function()
            local id = bill(700, { agency = "police", kind = "fine" })
            disputed(id)
            return { id }
        end, run = function(ids)
            judge(ids[1], "lower", 100)
        end, after = function(ids)
            ended(ids[1], BillBill.OPEN, 100, 0, 4000, 0)
        end,
    },
    {
        "a disputed bill is cancelled", setup = function()
            local id = bill(700, { agency = "police", kind = "fine" })
            ask(1, "pay", id)
            W.run(3000)
            open(1)
            disputed(id)
            return { id }
        end, run = function(ids)
            judge(ids[1], "cancel")
        end, after = function(ids)
            ended(ids[1], BillBill.CANCELLED, 700, 700, 4000, 0)
        end,
    },
})
