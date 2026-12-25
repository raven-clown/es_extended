load_module("raven_billing/tests/steps.lua")

--@ Money that goes back to a player or on to an agency, see tests/steps.lua

local bill, ask, open, payout = H.bill, H.ask, H.open, H.payout
local HOUR <const> = 3600 * 1000

H.steps({
    {
        "cancelling with the money still here", setup = function()
            local id = bill(700, { agency = "police" })
            ask(1, "pay", id)
            W.run(3000)
            return { id }
        end, run = function(ids)
            CreateThread(function()
                W.out.cancel(ids[1], "Wrong person")
            end)
        end,
    },
    {
        "cancelling after the agency has it", setup = function()
            local id = bill(700, { agency = "police" })
            ask(1, "pay", id)
            W.run(3000)
            W.run(2 * HOUR)
            eq(W.bank["job:police"].balance, 700)
            open(1)
            return { id }
        end, run = function(ids)
            CreateThread(function()
                W.out.cancel(ids[1], "Wrong person")
            end)
        end,
    },
    {
        "money goes on to the agency", setup = function()
            local id = bill(700, { agency = "police" })
            ask(1, "pay", id)
            W.run(3000)
            for _, row in pairs(W.bills) do
                row.seen = row.seen - 2 * 3600
            end
            return { id }
        end, run = function()
            payout()
        end,
    },
})
