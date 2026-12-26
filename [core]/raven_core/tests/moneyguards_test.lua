local net, events, registered, resources, states, caller, clock, asked, told, moved, together, timers, hanging, printed

--@ Threads and promises of the server. A thread that waits is in hanging
local function threads()
    timers, hanging, printed = {}, {}, {}
    promise = { new = function()
        return { resolve = function(self, value)
            if self.done then return end
            self.done, self.value = true, value
            if self.thread then assert(coroutine.resume(self.thread)) end
        end }
    end }
    Citizen = {
        CreateThreadNow = function(run)
            local thread = coroutine.create(run)
            assert(coroutine.resume(thread))
            if coroutine.status(thread) ~= "dead" then hanging[#hanging + 1] = thread end
        end,
        Await = function(waiting)
            if not waiting.done then
                waiting.thread = coroutine.running()
                coroutine.yield()
            end
            return waiting.value
        end,
    }
    SetTimeout = function(ms, run) timers[#timers + 1] = { at = clock + ms, run = run } end
    Console = { warning = function(part, text, ...) printed[#printed + 1] = part .. " " .. text:format(...) end }
end

local function pass(ms)
    clock = clock + ms
    local due = timers
    timers = {}
    for _, timer in ipairs(due) do
        if timer.at <= clock then timer.run() else timers[#timers + 1] = timer end
    end
end

local function player(id, name, money)
    local self = { source = id, name = name, inventory = {} }
    local accounts = {
        money = { name = "money", label = "Cash", money = money },
        black_money = { name = "black_money", label = "Dirty cash", money = money },
        bank = { name = "bank", label = "Bank", money = money },
    }

    self.getAccount = function(account) return accounts[account] end
    self.removeAccountMoney = function(account, amount)
        if accounts[account].money < amount then return false end
        accounts[account].money = accounts[account].money - amount
        moved[#moved + 1] = { id, -amount }
        return true
    end
    self.addAccountMoney = function(account, amount)
        if self.full then return false end
        accounts[account].money = accounts[account].money + amount
        moved[#moved + 1] = { id, amount }
        return true
    end
    self.showNotification = function(text) told[#told + 1] = { id, text } end
    ESX.Players[id] = self
    return self
end

local function boot(guards)
    net, events, registered, resources, states, clock, asked, told, moved = {}, {}, {}, {}, {}, 0, {}, {}, {}
    Config = { RateLimits = {}, DistanceGive = 3.0, NonTransferableAccounts = { bank = true }, MoneyGuards = guards }
    together = {}
    Core = {
        SaveTogether = function(one, other) together[#together + 1] = { one, other } end,
        Limit = function() return true end,
        ItemGuarded = function() return false end,
        ToCount = function(value)
            value = tonumber(value)
            return value and value >= 1 and value <= 2147483647 and math.floor(value) or nil
        end,
        ToMoney = function(value)
            value = tonumber(value)
            return value and value > 0 and value <= 1e15 and value or nil
        end,
    }
    threads()
    ESX = { Players = {}, Math = { GroupDigits = tostring } }
    TranslateCap = function(key) return key end
    GetResourceState = function(name) return states[name] or "missing" end
    GetInvokingResource = function() return caller end
    GetGameTimer = function() return clock end
    GetPlayerPed = function(id) return id end
    GetPlayerRoutingBucket = function() return 0 end
    GetEntityCoords = function(ped)
        return setmetatable({ ped }, { __sub = function() return setmetatable({}, { __len = function() return 1.0 end }) end })
    end
    TriggerEvent = function(name, ...) events[#events + 1] = { name, ... } end
    AddEventHandler = function(name, fn) net[name] = fn end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    exports = setmetatable({}, {
        __index = function(_, name) return resources[name] or {} end,
        __call = function(_, name, fn) registered[name] = fn end,
    })
    load_module("raven_core/server/modules/moneyguards.lua")
    load_module("raven_core/server/modules/inventory.lua")
    player(1, "Ada", 1000)
    player(2, "May", 0)
end

local function guard(name, run)
    states[name] = "started"
    resources[name] = { keeps = function(_, ...)
        asked[#asked + 1] = { ... }
        return run(...)
    end }
    caller = name
    return registered.setMoneyGuard("keeps")
end

local function give(amount, account, target)
    source = 1
    net["esx:giveInventoryItem"](target or 2, "item_account", account or "money", amount)
end

local function drop(amount, account)
    source = 1
    net["esx:removeInventoryItem"]("item_account", account or "money", amount)
end

local function has(id, account)
    return ESX.Players[id].getAccount(account or "money").money
end

--@ Keeps 400 of the cash
local function keeps(playerId, account, amount)
    if account == "money" and has(playerId) - amount < 400 then
        return true, "bills first"
    end
    return false
end

test("without a guard nobody is asked and money moves as before", function()
    for _, guards in ipairs({ {}, "nil", false }) do
        boot(guards ~= "nil" and guards or nil)
        give(1000)
        eq({ has(1), has(2), #asked }, { 0, 1000, 0 })
        drop(5)
        eq(told[#told], { 1, "imp_invalid_amount" })
    end
end)

test("below and at the limit goes, above is refused with the text of the guard", function()
    boot({})
    eq(guard("bills", keeps), true)
    give(500)
    eq({ has(1), has(2) }, { 500, 500 })
    give(100)
    eq({ has(1), has(2) }, { 400, 600 })
    give(1)
    eq({ has(1), has(2), told[#told] }, { 400, 600, { 1, "bills first" } })
    drop(1)
    eq({ has(1), told[#told] }, { 400, { 1, "bills first" } })
    give(1000, "black_money")
    eq({ has(1, "black_money"), has(2, "black_money") }, { 0, 1000 })
end)

test("the guard hears who, which account, how much and for whom", function()
    boot({})
    guard("bills", function() return false end)
    give(7)
    drop(3)
    eq(asked, { { 1, "money", 7, 2 }, { 1, "money", 3 } })
end)

test("nobody is asked about something that is refused anyway", function()
    boot({})
    guard("bills", function() return false end)
    give(5000)
    give(5, "bank")
    give(5, "money", 9)
    give("x")
    drop(5000)
    drop(5, "bank")
    eq({ #asked, #moved }, { 0, 0 })
end)

test("a refusal without a text has one of the core", function()
    boot({})
    guard("bills", function() return true, 5 end)
    give(1)
    eq({ told[#told], has(1) }, { { 1, "money_guarded" }, 1000 })
end)

test("a guard that is stopped, missing or throws neither blocks nor moves anything twice", function()
    boot({ { resource = "gone", export = "keeps" }, "nonsense", { resource = "bills" } })
    guard("bills", function() error("boom") end)
    give(100)
    eq({ has(1), has(2), #asked }, { 900, 100, 1 })
    states.bills = "stopped"
    give(100)
    eq({ has(1), has(2), #asked }, { 800, 200, 1 })
    resources.bills, states.bills = nil, "started"
    give(100)
    eq({ has(1), has(2), #moved }, { 700, 300, 6 })
end)

test("one that throws does not hide the next one", function()
    boot({ { resource = "broken", export = "keeps" } })
    states.broken, resources.broken = "started", { keeps = function() error("boom") end }
    guard("bills", keeps)
    give(700)
    eq(has(1), 1000)
end)

test("the list in the config asks too, and false asks nobody", function()
    boot({ { resource = "bills", export = "keeps" } })
    states.bills, resources.bills = "started", { keeps = function(_, ...) return keeps(...) end }
    give(700)
    eq(has(1), 1000)
    boot(false)
    eq({ guard("bills", keeps) }, { false, "off" })
    give(700)
    eq({ has(1), #asked }, { 300, 0 })
end)

test("a resource is asked once, and can stop it", function()
    boot({})
    guard("bills", keeps)
    guard("bills", keeps)
    give(1)
    eq(#asked, 1)
    eq(registered.setMoneyGuard(nil), true)
    give(999)
    eq({ #asked, has(1) }, { 1, 0 })
    eq({ registered.setMoneyGuard(5) }, { false, "bad" })
    eq({ registered.setMoneyGuard("") }, { false, "bad" })
end)

--@ Gives in a thread, and what comes back lets the guard answer later
local function later(run)
    assert(coroutine.resume(coroutine.create(run)))
    local thread = hanging[#hanging]
    return function(...) assert(coroutine.resume(thread, ...)) end
end

test("while a guard waits the player moves no other money", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    local answer = later(function() give(600) end)
    give(600)
    drop(600)
    eq({ has(1), #asked }, { 1000, 1 })
    answer(false)
    eq({ has(1), has(2) }, { 400, 600 })
end)

test("after waiting the amount, the player and the other one are looked at again", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    local answer = later(function() give(600) end)
    ESX.Players[1].getAccount("money").money = 599
    answer(false)
    eq({ has(1), has(2), told[#told] }, { 599, 0, { 1, "imp_invalid_amount" } })

    answer = later(function() give(100) end)
    local may = ESX.Players[2]
    ESX.Players[2] = nil
    answer(false)
    eq({ has(1), may.getAccount("money").money }, { 599, 0 })

    answer = later(function() drop(100) end)
    local ada = ESX.Players[1]
    ESX.Players[1] = nil
    answer(false)
    eq({ ada.getAccount("money").money, #moved }, { 599, 0 })
end)

test("somebody who was locked while a guard waited keeps the money", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    for _, move in ipairs({ give, drop }) do
        Core.ItemGuarded = function() return false end
        local answer = later(function() move(600) end)
        Core.ItemGuarded = function() return true end
        answer(false)
        eq({ has(1), has(2), told[#told] }, { 1000, 0, { 1, "inventory_locked" } })
    end
end)

test("a guard that does not answer keeps the money, and its late answer moves nothing", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    local answer = later(function() give(600) end)
    pass(9999)
    give(100)
    eq({ has(1), told, #asked }, { 1000, { { 1, "money_guarded" } }, 1 })
    pass(1)
    eq({ has(1), told }, { 1000, { { 1, "money_guarded" }, { 1, "money_guarded" } } })
    answer(false)
    eq({ has(1), has(2) }, { 1000, 0 })
end)

--@ Tries so many times and nobody answers
local function silence(count)
    for _ = 1, count do
        later(function() give(600) end)
        pass(10000)
    end
end

test("three times in a row without an answer leaves a guard out for a minute, then it is asked again", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    silence(3)
    eq({ has(1), #asked, #printed }, { 1000, 3, 1 })
    give(100)
    eq({ has(1), has(2), #asked }, { 900, 100, 3 })
    pass(60000)
    silence(1)
    eq({ has(1), #asked, #printed }, { 900, 4, 2 })
end)

test("an answer in between starts the count again", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    silence(2)
    later(function() give(600) end)(true)
    silence(2)
    eq({ has(1), #asked, #printed }, { 1000, 5, 0 })
end)

test("each guard has its own time, a slow one costs the next one nothing", function()
    boot({})
    guard("slow", function() return coroutine.yield() end)
    guard("next", function() return coroutine.yield() end)
    local answer = later(function() give(600) end)
    pass(9000)
    answer(false)
    pass(1000)
    eq({ #told, #asked }, { 0, 2 })
    answer(false)
    eq({ has(1), has(2) }, { 400, 600 })
end)

test("a guard that starts again is asked again at once", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    silence(3)
    guard("bills", keeps)
    give(700)
    eq({ has(1), told[#told] }, { 1000, { 1, "bills first" } })
end)

test("an answer in time leaves nothing behind", function()
    boot({})
    guard("bills", function() return coroutine.yield() end)
    local answer = later(function() give(100) end)
    answer(false)
    pass(10000)
    eq({ has(1), #told, #printed }, { 900, 2, 0 })
end)

test("nobody is skipped when another guard registers again meanwhile", function()
    boot({})
    guard("first", function() return false end)
    guard("slow", function() return coroutine.yield() end)
    guard("last", function() return true, "no" end)
    local answer = later(function() give(600) end)
    caller = "first"
    registered.setMoneyGuard("keeps")
    answer(false)
    eq({ has(1), told[#told] }, { 1000, { 1, "no" } })
end)

test("a guard in the list that also asks for it itself is asked once", function()
    boot({ { resource = "bills", export = "keeps" } })
    guard("bills", function() return false end)
    give(1)
    eq({ #asked, has(1) }, { 1, 999 })
end)

test("nothing leaves or reaches somebody who is logging out", function()
    for _, leaving in ipairs({ 1, 2 }) do
        boot({})
        ESX.Players[leaving].dropping = true
        give(100)
        eq({ has(1), has(2) }, { 1000, 0 })
        boot({})
        guard("bills", function() return coroutine.yield() end)
        local answer = later(function() give(600) end)
        ESX.Players[leaving].dropping = true
        answer(false)
        eq({ has(1), has(2) }, { 1000, 0 })
    end
    boot({})
    guard("bills", function() return coroutine.yield() end)
    local answer = later(function() drop(600) end)
    ESX.Players[1].dropping = true
    answer(false)
    drop(5)
    eq(has(1), 1000)
end)

test("what an item guard changes is seen before the money moves", function()
    boot({})
    guard("bills", function() return false end)
    local count = 0
    Core.ItemGuarded = function()
        count = count + 1
        if count == 2 then ESX.Players[1].dropping = true end
        return false
    end
    give(600)
    eq({ has(1), has(2) }, { 1000, 0 })
end)

test("somebody who can not take it leaves the money with the giver", function()
    boot({})
    guard("bills", function() return false end)
    ESX.Players[2].full = true
    give(100)
    eq({ has(1), has(2) }, { 1000, 0 })
end)

test("the export answers for resources that move cash on their own", function()
    boot({})
    eq({ registered.isMoneyGuarded(1, "money", 1000) }, { false })
    guard("bills", keeps)
    eq({ registered.isMoneyGuarded(1, "money", 601) }, { true, "bills first" })
    eq({ registered.isMoneyGuarded(1, "money", 3000000000) }, { true, "bills first" })
    eq({ registered.isMoneyGuarded("1", "money", 600, 2) }, { false })
    eq({ registered.isMoneyGuarded(nil, "money", 600), registered.isMoneyGuarded(1, nil, 600), registered.isMoneyGuarded(1, "money", -5) }, { false, false, false })
end)

test("both are saved together after a give, and not after one that failed", function()
    boot({})
    give(100)
    eq(together, { { 1, 2 } })
    give(5000)
    ESX.Players[2].full = true
    give(100)
    eq(#together, 1)
end)
