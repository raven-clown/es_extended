load_module("raven_banking/tests/world.lua")

--@ What the money history hears about the account on the other side

local request = 0
local function ask(action, ...)
    request = request + 1
    W.events["raven_banking:move"](1, request, BankWire.DOES[action], ...)
    W.run(5000)
end

local function start(change)
    W.fresh()
    W.character("sara", 10000, 50000)
    W.character("omar", 3000, 8000)
    W.boot(function(config)
        config.Channels.branch.transfer = { fee = { flat = 7 } }
        if change then
            change(config)
        end
    end)
    W.enter(1, "sara")
    W.enter(2, "omar")
    W.run(1000)
    assert(W.call(W.out.create, "sara", "personal", { name = "Boat" }))
    local mine, theirs = W.call(W.out.getAccounts, 1), W.call(W.out.getAccounts, 2)
    assert(W.call(W.out.add, mine[2].number, 5000))
    W.events["raven_banking:use"](1, 2, 1)
    W.run(100)
    W.traced = {}
    return { main = mine[1].number, own = mine[2].number, theirs = theirs[1].number }
end

test("cash into savings and back names the account, with cash and the amount", function()
    local n = start()
    ask("deposit", n.own, 500)
    eq(W.traced, { { n.own, true, 500 } })
    ask("withdraw", n.own, 200)
    eq(W.traced[2], { n.own, true, -200 })
end)

test("between two players each side names the account of the other one, and the fee is gone from there", function()
    local n = start()
    ask("transfer", n.main, 500, tostring(n.theirs), "rent")
    eq(W.traced, { { n.theirs, false, 507 }, { n.theirs, false, -7 }, { n.main, false, -500 } })
end)

test("money that waits for somebody who is away names the account it came from when they get it", function()
    local n = start()
    W.quit(2)
    W.run(1000)
    ask("transfer", n.main, 500, tostring(n.theirs), "rent")
    eq(W.traced, { { n.theirs, false, 507 }, { n.theirs, false, -7 } })
    W.enter(2, "omar")
    W.run(200000)
    eq(W.traced[3], { n.main, false, -500 })
    eq(#W.traced, 3)
end)

test("the price of an account is not in the account", function()
    local n = start()
    local before, couple = W.call(W.out.getBalance, n.main), nil
    for i, kind in ipairs(BankBook.new(Config).kinds) do
        couple = kind.name == "couple" and i or couple
    end
    ask("open", couple, 1, "Us")
    eq({ before - W.call(W.out.getBalance, n.main), W.traced }, { 5000, {} })
end)

test("what a script puts into an account of the table or takes from it is told, nobody else has it", function()
    local n = start()
    assert(W.call(W.out.add, n.own, 300))
    assert(W.call(W.out.remove, n.own, 100))
    eq(W.traced, { { n.own, false, 300 }, { n.own, false, -100 } })
end)

test("an error in the history changes nothing for the player", function()
    local n = start()
    Config.FrameworkTrace = function() error("odd", 0) end
    ask("deposit", n.own, 500)
    eq(W.call(W.out.getBalance, n.own), 5500)
    eq(W.unfinished(), 0)
end)

test("own cash and own main account need nothing, and neither do two accounts of the table", function()
    local n = start()
    ask("deposit", n.main, 500)
    ask("withdraw", n.main, 500)
    eq(W.traced, {})
end)

test("a script that pays or takes names no account that is not there", function()
    local n = start()
    assert(W.call(W.out.add, n.main, 300))
    assert(W.call(W.out.remove, n.main, 100))
    eq(W.traced, {})
end)

test("it can be turned off, and an older framework file works", function()
    local n = start(function(config) config.Trace = false end)
    ask("deposit", n.own, 500)
    eq(W.traced, {})
    n = start()
    Config.FrameworkTrace = nil
    ask("deposit", n.own, 500)
    eq(W.call(W.out.getBalance, n.own), 5500)
end)
