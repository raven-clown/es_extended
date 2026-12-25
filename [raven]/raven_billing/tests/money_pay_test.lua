load_module("raven_billing/tests/steps.lua")

--@ Money that is paid on bills, see tests/steps.lua

local bill, ask = H.bill, H.ask

H.steps({
    {
        "paying a bill from cash", setup = function()
            return { bill(700) }
        end, run = function(ids)
            ask(1, "pay", ids[1], nil, 1)
        end,
    },
    {
        "paying a part from the main account", setup = function()
            return { bill(700) }
        end, run = function(ids)
            ask(1, "pay", ids[1], 300, 2)
        end,
    },
    {
        "paying three bills from everywhere", setup = function()
            return { bill(700), bill(900), bill(1200) }
        end, run = function()
            ask(1, "payAll")
        end,
    },
    {
        "paying from savings", setup = function()
            return { bill(700) }
        end, run = function(ids)
            ask(1, "pay", ids[1], nil, "1101")
        end,
    },
    {
        "the server collects", setup = function()
            return {}
        end, run = function()
            CreateThread(function()
                W.out.create(1, { amount = 3500, reason = "Test", minutes = 0 })
            end)
        end,
    },
})
