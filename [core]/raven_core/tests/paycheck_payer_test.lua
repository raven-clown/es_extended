--@ Somebody else pays the paychecks: who is asked, when, and that nothing is paid twice

local thread, clock, exported, handlers, invoking, asked, fired, said, dirty, printed
local realTime, realPrint = os.time, print

local function player(id, identifier, metadata)
    local self = {
        source = id, identifier = identifier or "char" .. id, name = "Ada", money = {}, items = {}, paycheck = true,
        job = { name = "police", grade = 2, grade_salary = 100 }, metadata = metadata or {},
    }
    function self.addAccountMoney(account, amount)
        self.money[account] = (self.money[account] or 0) + amount
    end
    function self.showNotification()
        said[#said + 1] = id
    end
    function self.canCarryItem() return true end
    function self.addInventoryItem(name, count)
        self.items[name] = (self.items[name] or 0) + count
        return true
    end
    return self
end

local function boot(players, change)
    clock, exported, handlers, asked, fired, said, dirty, printed = 1000, {}, {}, {}, {}, {}, {}, {}
    invoking = "my_bank"
    Config = { Paycheck = { TickInterval = 60, Default = { interval = 2, account = "bank" }, Afk = { Enabled = false } } }
    if change then
        change(Config.Paycheck)
    end
    ESX = { Players = players, Math = { GroupDigits = tostring }, IsFunctionReference = function(v) return type(v) == "function" end }
    ESX.DiscordLog = function(_, _, _, text) printed[#printed + 1] = text end
    Core = { MarkPlayerDirty = function(id) dirty[id] = true end }
    TranslateCap = function(key) return key end
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    GetInvokingResource = function() return invoking end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    TriggerEvent = function(...) fired[#fired + 1] = { ... } end
    CreateThread = function(fn) thread = coroutine.create(fn) end
    Wait = function() coroutine.yield() end
    os.time = function() return clock end
    print = function(text) printed[#printed + 1] = text end
    load_module("raven_core/server/modules/paycheck.lua")
    coroutine.resume(thread)
end

local function rounds(count)
    for _ = 1, count do
        clock = clock + 60
        assert(coroutine.resume(thread))
    end
end

local function takeOver(answer, options)
    return exported.setPaycheckPayer(function(paycheck)
        asked[#asked + 1] = paycheck
        if type(answer) == "function" then
            return answer(paycheck)
        end
        return answer
    end, options)
end

local function case(name, run)
    test("paycheck payer: " .. name, function()
        local ok, problem = pcall(run)
        os.time, print = realTime, realPrint
        if not ok then
            error(problem, 0)
        end
    end)
end

case("without one the core pays as before", function()
    local ada = player(1)
    boot({ ada })
    rounds(3)
    eq(ada.money, { bank = 100 })
    eq(ada.metadata.paycheck.open, nil)
    eq(fired, { { "esx:onPaycheck", 1, 100, "police" } })
end)

case("it is asked with everything it needs and the core pays nothing", function()
    local ada = player(1)
    boot({ ada })
    eq(takeOver(true), true)
    rounds(3)
    eq(#asked, 1)
    eq(asked[1], { ticket = asked[1].ticket, playerId = 1, identifier = "char1", job = "police", grade = 2, amount = 100, account = "bank", since = 1120, at = 1180, again = false })
    eq(ada.money, {})
    eq(#fired, 0, "nobody hears about it before it is paid")
    eq(ada.metadata.paycheck.open, { { since = 1120, money = 100, job = "police", grade = 2, account = "bank", by = "my_bank", at = 1180 } })
end)

case("the answer tells the player what they got, once", function()
    local ada = player(1)
    boot({ ada }, function(settings) settings.Log = true end)
    takeOver(true)
    rounds(3)
    eq(exported.finishPaycheck(1, asked[1].ticket, 40), true)
    eq(exported.finishPaycheck(1, asked[1].ticket, 40), false)
    eq(ada.metadata.paycheck.open, nil)
    eq(dirty[1], true)
    eq(said, { 1 })
    eq(fired, { { "esx:onPaycheck", 1, 40, "police" } })
    rounds(1)
    eq(printed, { "1 players paid, 40 in total" })
end)

case("an answer of another resource or for an old ticket does nothing", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true)
    rounds(3)
    invoking = "other"
    eq(exported.finishPaycheck(1, asked[1].ticket, 100), false)
    invoking = "my_bank"
    eq(exported.finishPaycheck(1, asked[1].ticket + 1, 100), false)
    eq(exported.finishPaycheck(2, asked[1].ticket, 100), false)
    eq(ada.metadata.paycheck.open ~= nil, true)
end)

case("nothing was paid: no message, and no event without items", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true)
    rounds(3)
    eq(exported.finishPaycheck(1, asked[1].ticket, 0), true)
    eq({ #said, #fired }, { 0, 0 })
end)

case("items come from the core, and are told together with the money", function()
    local ada = player(1)
    boot({ ada }, function(settings) settings.Rules = { police = { default = { money = 70, items = { coin = 2 } } } } end)
    takeOver(true)
    rounds(3)
    eq({ ada.items, #fired }, { { coin = 2 }, 0 })
    exported.finishPaycheck(1, asked[1].ticket, 70)
    eq(fired, { { "esx:onPaycheck", 1, 70, "police", { coin = 2 } } })
end)

case("nil leaves it to the core, false has nobody pay", function()
    for _, row in ipairs({ { nil, { bank = 100 } }, { false, {} } }) do
        local ada = player(1)
        boot({ ada })
        takeOver(function() return row[1] end)
        rounds(3)
        eq(ada.money, row[2] or { bank = 100 })
        eq(ada.metadata.paycheck.open, nil)
    end
end)

case("an error of it pays nothing and is asked again later", function()
    local ada, broken = player(1), true
    boot({ ada }, function(settings) settings.Default.interval = 60 end)
    ada.metadata.paycheck = { job = "police", sec = 3590, since = 5 }
    takeOver(function()
        if broken then error("boom") end
        return true
    end)
    rounds(2)
    eq(ada.money, {})
    eq(#printed, 1)
    broken = false
    rounds(6)
    eq(#asked, 2)
    eq({ asked[2].since, asked[2].again }, { 5, true })
    eq(ada.money, {})
end)

case("several without an answer are all kept, and each is answered on its own", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true)
    rounds(7)
    eq({ #asked, #ada.metadata.paycheck.open, ada.money }, { 3, 3, {} })
    eq(exported.finishPaycheck(1, asked[2].ticket, 100), true)
    local open = ada.metadata.paycheck.open
    eq({ #open, open[1].since, open[2].since }, { 2, asked[1].since, asked[3].since })
    exported.finishPaycheck(1, asked[1].ticket, 100)
    exported.finishPaycheck(1, asked[3].ticket, 100)
    eq({ #fired, ada.metadata.paycheck.open }, { 3 })
end)

case("one that never answers gets no more after a hundred", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true)
    rounds(1 + 2 * 101)
    eq({ #ada.metadata.paycheck.open, ada.money, #printed }, { 100, { bank = 100 }, 1 })
end)

case("no answer: asked again after five minutes with the same since, not every round", function()
    local ada = player(1)
    boot({ ada }, function(settings) settings.Default.interval = 60 end)
    ada.metadata.paycheck = { job = "police", sec = 3590, since = 5 }
    takeOver(true)
    rounds(2)
    eq(#asked, 1)
    rounds(4)
    eq(#asked, 1)
    rounds(1)
    eq(#asked, 2)
    eq({ asked[2].since, asked[2].again, asked[2].amount }, { 5, true, 100 })
    eq(exported.finishPaycheck(1, asked[1].ticket, 100), false, "the first ticket is over")
    eq(exported.finishPaycheck(1, asked[2].ticket, 100), true)
end)

case("a player comes back after a crash with an open one: asked again for the job they had then", function()
    local ada = player(1, "char1", { paycheck = { job = "taxi", sec = 0, since = 900, open = { { since = 5, money = 80, job = "taxi", grade = 1, account = "bank", by = "my_bank" } } } })
    boot({ ada })
    takeOver(true)
    rounds(2)
    eq(#asked, 1)
    eq({ asked[1].job, asked[1].amount, asked[1].since, asked[1].again }, { "taxi", 80, 5, true })
    eq(ada.money, {})
end)

case("a crash before the player was saved asks with the same since", function()
    local first = player(1, "char1", { paycheck = { job = "police", sec = 100, since = 5 } })
    boot({ first })
    takeOver(true)
    rounds(2)
    local second = player(1, "char1", { paycheck = { job = "police", sec = 100, since = 5 } })
    local before = asked[1].since
    boot({ second })
    takeOver(true)
    rounds(2)
    eq(asked[1].since, before)
end)

case("the next paycheck has another since", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true)
    rounds(3)
    exported.finishPaycheck(1, asked[1].ticket, 100)
    rounds(2)
    eq(#asked, 2)
    eq(asked[2].since > asked[1].since, true)
end)

case("while it is stopped the core pays, or nobody does", function()
    for gone, money in pairs({ pay = { bank = 100 }, skip = {} }) do
        local ada = player(1)
        boot({ ada })
        takeOver(true, { gone = gone })
        handlers.onResourceStop("other")
        handlers.onResourceStop("my_bank")
        rounds(3)
        eq(#asked, 0)
        eq(ada.money, money, gone)
    end
end)

case("one it took and never answered is not paid by the core when it stops", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true)
    rounds(3)
    handlers.onResourceStop("my_bank")
    rounds(1)
    eq(ada.money, {})
    rounds(1)
    eq(ada.money, { bank = 100 }, "only the next one")
    takeOver(true)
    rounds(1)
    eq({ #asked, asked[2].again, asked[2].since }, { 2, true, asked[1].since })
end)

case("another resource is not asked for what the first one took", function()
    local ada = player(1, "char1", { paycheck = { job = "police", sec = 0, since = 900, open = { { since = 5, money = 80, job = "police", grade = 2, account = "bank", by = "old_bank" } } } })
    boot({ ada })
    takeOver(true)
    rounds(3)
    eq({ #asked, asked[1].since, asked[1].again }, { 1, 900, false })
    invoking = "old_bank"
    local again = {}
    eq(exported.setPaycheckPayer(function(paycheck)
        again[#again + 1] = paycheck
        return nil
    end, { finish = true }), true)
    rounds(1)
    eq({ #again, again[1].since, again[1].again, #asked }, { 1, 5, true, 1 })
    eq(ada.money, { bank = 80 }, "nil has the core pay it")
    eq(#ada.metadata.paycheck.open, 1, "the one of the other is still there")
end)

case("finish only: new ones stay with the core, and nobody else is kept out", function()
    local ada = player(1)
    boot({ ada })
    takeOver(true, { gone = "skip" })
    handlers.onResourceStop("my_bank")
    eq(takeOver(true, { finish = true }), true)
    rounds(3)
    eq({ #asked, ada.money }, { 0, { bank = 100 } })
    invoking = "other"
    eq(takeOver(true), true)
end)

case("without anybody the money comes before the items, like always", function()
    local ada = player(1)
    ada.addInventoryItem = function() error("boom") end
    boot({ ada }, function(settings) settings.Rules = { police = { default = { money = 70, items = { coin = 2 } } } } end)
    rounds(3)
    eq(ada.money, { bank = 70 })
end)

case("another character on the same id is not taken for the first one", function()
    local ada = player(1)
    local players = { ada }
    boot(players)
    takeOver(true)
    rounds(3)
    local other = player(1, "char1:b", { paycheck = { job = "police", sec = 0, since = 7 } })
    players[1] = other
    eq(exported.finishPaycheck(1, asked[1].ticket, 100), false)
    eq({ #said, other.metadata.paycheck.since }, { 0, 7 })
end)

case("only one at a time, and only functions", function()
    boot({})
    eq({ exported.setPaycheckPayer("pay") }, { false, "bad" })
    eq(takeOver(true), true)
    invoking = "other"
    eq({ takeOver(true) }, { false, "taken" })
    exported.setPaycheckPayer(nil)
    invoking = "third"
    eq({ takeOver(true) }, { false, "taken" }, "only its owner gives it back")
    invoking = "my_bank"
    eq(exported.setPaycheckPayer(nil), true)
    invoking = "other"
    eq(takeOver(true), true)
end)

case("switched off it is refused", function()
    local ada = player(1, "char1", { paycheck = { job = "police", sec = 0, since = 900, open = { { since = 5, money = 80, job = "police", grade = 2, account = "bank", by = "my_bank" } } } })
    boot({ ada }, function(settings) settings.OthersPay = false end)
    eq({ takeOver(true) }, { false, "off" })
    rounds(3)
    eq({ #asked, asked[1].since, ada.money }, { 1, 5, { bank = 100 } }, "it still answers for what it took")
    boot({}, function(settings) settings.Enabled = false end)
    eq({ takeOver(true) }, { false, "off" })
    eq(exported.finishPaycheck(1, 1, 1), false)
end)
