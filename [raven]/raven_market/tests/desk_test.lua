load_module("raven_market/tests/world.lua")

local CASH, BANK = 1, 2

local function start(change, hooks)
    W.fresh()
    W.hooks, W.unknown = hooks, nil
    W.character("anna", 1000, 1000)
    W.gang(7, 500, { "anna" }, 3)
    W.boot(change or function() end)
    W.enter(1, "anna")
end

local function shop(...)
    start(...)
    W.open(1, "store")
end

local function anna()
    return W.players[1]
end

local function said()
    return W.said[#W.said] and W.said[#W.said].key
end

test("cash pays without tax", function()
    shop()
    eq({ W.click(1, "buy", 1, 4, CASH) }, { true })
    eq(anna().items.bread, 4)
    eq(anna().money.money, 940)
    eq(anna().money.bank, 1000)
    eq(W.logs, { "Bought" })
end)

test("the bank costs the tax, rounded up to whole money", function()
    shop()
    eq({ W.click(1, "buy", 2, 1, BANK) }, { true })
    eq(anna().items.bandage, 5)
    eq(anna().money.bank, 1000 - 101 - 6)
    eq(anna().money.money, 1000)
end)

test("an account with cents still pays", function()
    shop()
    anna().money.bank = 107.4
    eq({ W.click(1, "buy", 2, 1, BANK) }, { true })
    eq(math.floor(anna().money.bank * 10 + 0.5), 4)
end)

test("a weapon comes once", function()
    shop()
    eq({ W.click(1, "buy", 3, 1, CASH) }, { true })
    eq(anna().weapons.WEAPON_BAT, { ammo = 0 })
    eq({ W.click(1, "buy", 3, 1, CASH) }, { false, "have_weapon", "error" })
    eq(anna().money.money, 600)
end)

test("every refusal of the shop says why and takes nothing", function()
    local function refused(want, n, times, way, prepare, extra)
        shop()
        if prepare then
            prepare()
        end
        local before = { anna().money.money, anna().money.bank }
        local answer = { W.click(1, "buy", n, times, way) }
        eq({ answer[1], answer[2], answer[4] }, { false, want, extra })
        eq({ anna().money.money, anna().money.bank }, before)
        eq(anna().items, {})
    end
    refused("no_cash", 1, 100, CASH, nil, 500)
    refused("no_bank", 1, 100, BANK, nil, 575)
    refused("bad_amount", 1, 101, CASH)
    refused("bad_amount", 1, -1, CASH)
    refused("bad_amount", 5, 2, CASH)
    refused("no_goods", 99, 1, CASH)
    refused("no_pay", 1, 1, 3)
    refused("no_pay", 1, 1, nil)
    refused("not_for_job", 4, 1, CASH)
    refused("no_space", 1, 1, CASH, function()
        W.limit = 0
    end)
    refused("locked", 1, 1, CASH, function()
        W.locked = true
    end)
    refused("dead", 1, 1, CASH, function()
        anna().dead = true
    end)
    refused("too_far", 1, 1, CASH, function()
        anna().coords = vector3(3.6, 0.0, 0.0)
    end)
    refused("failed", 1, 1, CASH, function()
        W.refuse = "take"
    end)
    for _, how in ipairs({ "hand", "half", "break" }) do
        shop()
        W.refuse = how
        eq({ W.click(1, "buy", 1, 2, CASH) }, { false, "not_handed", "error" })
        eq(anna().money.money, 1000)
        eq(anna().items.bread or 0, 0)
    end
end)

test("a player who is leaving buys nothing", function()
    shop()
    W.leaving.anna = anna()
    eq({ W.click(1, "buy", 1, 1, CASH) }, { false, "offline", "error" })
    eq(anna().money.money, 1000)
end)

test("job, duty, pay and tax of a place", function()
    start()
    W.open(1, "police")
    eq(said(), "not_your_job")
    eq(W.last("window", 1), nil)
    anna().job, anna().grade, anna().duty = "police", 1, false
    W.open(1, "police")
    eq(said(), "off_duty")
    anna().duty = true
    W.open(1, "police")
    eq({ W.click(1, "buy", 1, 1, CASH) }, { false, "no_pay", "error" })
    eq({ W.click(1, "buy", 1, 2, BANK) }, { true })
    eq(anna().money.bank, 970)
    eq({ W.click(1, "buy", 4, 1, BANK) }, { false, "not_for_job", "error" })
    anna().grade = 2
    eq({ W.click(1, "buy", 4, 1, BANK) }, { true })
end)

test("losing the job closes the popup, and the server refuses on its own", function()
    start()
    anna().job = "police"
    W.open(1, "police")
    anna().job = "none"
    eq({ W.click(1, "buy", 1, 1, BANK) }, { false, "not_your_job", "error" })
    W.fire("esx:setJob", 1)
    eq(W.last("shut", 1) ~= nil, true)
    eq(W.out.isOpen(1), false)
end)

test("nothing works without an open popup or in the wrong one", function()
    start()
    W.events["raven_market:do"](1, 1, 1, 1, 1, CASH)
    W.run(100)
    eq(W.last("shut", 1) ~= nil, true)
    eq(anna().items, {})
    W.open(1, "store")
    eq({ W.click(1, "gangbuy", 1, 1) }, { false, "no_goods", "error" })
    eq({ W.click(1, "sign") }, { false, "refused", "error" })
    eq({ W.click(1, "take", 1, "bread", 1) }, { false, "refused", "error" })
    eq({ W.click(1, "reward", 1) }, { false, "refused", "error" })
    eq({ W.click(1, "gang", 7) }, { false, "refused", "error" })
end)

test("values the page never sends are reported", function()
    shop()
    for _, args in ipairs({ { "x" }, { 1, 77 }, { 1, {} } }) do
        local before = #W.flags
        W.events["raven_market:do"](1, table.unpack(args))
        W.run(10)
        eq(#W.flags, before + 1)
    end
    W.events["raven_market:open"](1, 99)
    W.run(10)
    eq(W.flags[#W.flags].detail, "open: 99")
end)

test("a popup only opens close to it", function()
    start()
    anna().coords = vector3(20.0, 0.0, 0.0)
    W.open(1, "store")
    eq(said(), "too_far")
    eq(W.last("denied", 1) ~= nil, true)
end)

test("the page hears about money that changes, once", function()
    shop()
    W.click(1, "buy", 1, 1, CASH)
    W.run(200)
    eq(W.last("money", 1).args, { 985, 1000, n = 2 })
    local before = #W.sent
    W.fire("esx:addAccountMoney", 1)
    W.fire("esx:addAccountMoney", 2)
    W.run(200)
    eq(#W.sent, before)
end)

test("goods the server does not have are left out and refused", function()
    W.fresh()
    W.hooks, W.unknown = nil, { bread = true }
    W.character("anna", 1000, 1000)
    W.boot(function() end)
    W.enter(1, "anna")
    W.open(1, "store")
    eq(W.last("window", 1).args[2][3], { 1 })
    eq({ W.click(1, "buy", 1, 1, CASH) }, { false, "no_goods", "error" })
    eq(#W.console, 1)
    W.unknown = nil
end)

test("hooks can refuse with a reason and hear about it afterwards", function()
    local heard
    shop(nil, function(hooks)
        hooks.WillBuy = function(playerId, what)
            if what.name == "bread" then
                return false, "Not today"
            end
        end
        hooks.Bought = function(playerId, what)
            heard = what
        end
    end)
    eq({ W.click(1, "buy", 1, 1, CASH) }, { false, "Not today", "error" })
    eq({ heard, anna().money.money }, { nil, 1000 })
    eq({ W.click(1, "buy", 2, 2, BANK) }, { true })
    eq(heard, { popup = "shop", place = "store", shop = "store", kind = "item", name = "bandage", count = 10, price = 213, tax = 11, account = "bank" })
end)

test("what is off is refused", function()
    start(function(config)
        config.Features.shop = { bank = false, amount = false }
        config.Features.welfare = { sign = false, take = false }
        config.Features.rewards = false
    end)
    W.open(1, "store")
    eq({ W.click(1, "buy", 1, 1, BANK) }, { false, "no_pay", "error" })
    eq({ W.click(1, "buy", 1, 2, CASH) }, { false, "bad_amount", "error" })
    W.open(1, "sign")
    eq({ W.click(1, "sign") }, { false, "not_here", "error" })
    eq({ W.click(1, "take", 1, "bread", 1) }, { false, "not_here", "error" })
    W.open(1, "prizes")
    eq(W.flags[#W.flags].detail, "open: 5")
end)

test("a gang popup needs a gang, one of the right kind, and the switch there", function()
    start()
    W.gangs[7].members.anna = nil
    W.open(1, "back")
    eq(said(), "no_gang")
    W.gangs[7].members.anna = { shop = true }
    W.gangs[7].type = "family"
    W.open(1, "back")
    eq(said(), "not_your_gang")
    W.gangs[7].on.welfare = false
    W.open(1, "sign")
    eq(said(), "welfare_off")
    W.state.raven_gangsystem = nil
    W.open(1, "sign")
    eq(said(), "gangs_off")
end)

test("signing once, and the page is new right after", function()
    start()
    W.open(1, "sign")
    local page = W.last("window", 1).args[2][3]
    eq({ page.signs, page.mine, #page.names, #page.levels }, { 1, false, 1, 2 })
    eq({ W.click(1, "sign") }, { true })
    W.run(300)
    page = W.last("gangs", 1).args[3]
    eq({ page.signs, page.mine }, { 2, true })
    eq({ W.click(1, "sign") }, { false, "signed_already", "error" })
end)

test("names stay on the server when they are turned off", function()
    start(function(config)
        config.Features.welfare = { names = false }
    end)
    W.open(1, "sign")
    eq(W.last("window", 1).args[2][3].names, {})
end)

test("taking out of the store needs the right", function()
    start()
    W.open(1, "sign")
    eq({ W.click(1, "take", 1, "bread", 20) }, { true })
    eq(anna().items.bread, 20)
    eq({ W.click(1, "take", 1, "bread", 31) }, { false, "store_few", "error" })
    W.gangs[7].members.anna.welfare = false
    eq({ W.click(1, "take", 1, "bread", 1) }, { false, "no_right", "error" })
    local flags = #W.flags
    eq({ W.click(1, "take", 4, "sultan", 1) }, { false, "bad_amount", "error" })
    eq({ W.click(1, "take", 1, "bread", -1) }, { false, "bad_amount", "error" })
    eq(#W.flags, flags + 2)
end)

test("a reward that does not fit waits", function()
    start()
    W.rewards = { { id = 4, thing = { kind = 1, name = "medal", count = 1 }, month = "2026-11", board = "Kills", place = 1, why = "Most kills", at = 1, till = 9 } }
    W.open(1, "prizes")
    eq(MarketWire.rewards.unpack(W.last("window", 1).args[2][3][1]).name, "medal")
    W.limit = 0
    eq({ W.click(1, "reward", 4) }, { false, "reward_waits", "info" })
    W.limit = nil
    eq({ W.click(1, "reward", 4) }, { true })
    W.run(300)
    eq(W.last("gangs", 1).args[3], {})
    eq({ W.click(1, "reward", 4) }, { false, "reward_gone", "error" })
end)

test("somebody with two gangs changes between them, never into one that is not theirs", function()
    start()
    W.gang(8, 20, { "anna" })
    W.gang(9, 90, { "bob" })
    W.open(1, "back")
    eq(W.last("window", 1).args[2][2], 7)
    eq({ W.click(1, "gang", 8) }, { true })
    eq(W.last("gangs", 1).args[2], 8)
    eq({ W.click(1, "gangbuy", 1, 1) }, { true })
    eq({ W.gangs[7].tickets, W.gangs[8].tickets }, { 500, 15 })
    eq({ W.click(1, "gang", 9) }, { false, "not_your_gang", "error" })
end)

test("who is thrown out of the gang loses the popup", function()
    start()
    W.open(1, "back")
    W.gangs[7].members.anna = nil
    W.fire("raven_gangsystem:market", 7, "tickets")
    W.run(300)
    eq(W.last("shut", 1) ~= nil, true)
end)

test("exports open from anywhere and buy like a player", function()
    start()
    anna().coords = vector3(500.0, 0.0, 0.0)
    eq({ W.call(W.out.open, 1, "store") }, { true })
    eq(W.out.isOpen(1), "store")
    eq({ W.click(1, "buy", 1, 1, CASH) }, { true })
    eq(W.out.close(1), true)
    eq({ W.call(W.out.open, 1, "police") }, { false, "not_your_job" })
    eq({ W.call(W.out.open, 1, "nope") }, { false, "not_here" })
    eq({ W.call(W.out.buy, 1, "store", 1, 2, { pay = "bank" }) }, { true })
    eq(anna().items.bread, 3)
    eq({ W.call(W.out.buy, 1, "store", 1, 90) }, { false, "no_cash" })
    eq({ W.call(W.out.buy, 1, "back", 1, 1, { gang = 9 }) }, { false, "not_your_gang" })
    eq({ W.call(W.out.buy, 1, "back", 5, 1, { to = "buyer" }) }, { true })
    eq({ W.call(W.out.mayUse, 1, "back") }, { true })
    eq({ W.call(W.out.mayUse, 1, "police") }, { false, "not_your_job" })
    eq(#W.out.getPlaces(), 5)
    eq(W.out.getGoods("sign"), nil)
    eq(#W.out.getGoods("back"), 5)
end)
