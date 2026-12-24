load_module("raven_banking/tests/world.lua")

--@ Salaries from the account of the job, with the module of the core that counts the time

local NAMES <const> = { "sara", "omar", "kim" }
local SARA <const>, OMAR <const>, KIM <const> = 1, 2, 3
local MINUTE <const> = 60000
local WAGE <const> = 1000
local M, told, asked, old, shop, account

local function out(name, ...)
    return W.call(W.out[name], ...)
end

--@ The players as the core has them. What is counted is saved in the same row as the money
local function core()
    told, asked = {}, {}
    Config.Paycheck = {
        TickInterval = 60, Notify = false, Afk = { Enabled = false }, Default = { interval = 3, account = account or "bank" },
        Rules = { police = { default = { money = WAGE } }, taxi = { default = { money = 70 } } },
    }
    local function player(id)
        local live = W.players[id]
        return live and {
            source = id, identifier = live.identifier, name = live.identifier, metadata = live.meta, paycheck = true,
            job = live.job ~= "none" and { name = live.job, grade = live.grade } or nil,
            addAccountMoney = function(name, amount, reason)
                Config.FrameworkPlayer(id).give(name == "money", amount, reason)
            end,
        } or nil
    end
    ESX = {
        Players = setmetatable({}, { __index = function(_, id) return player(id) end, __pairs = function() return pairs(W.players) end }),
        IsFunctionReference = function(value) return type(value) == "function" end,
        Math = { GroupDigits = tostring },
    }
    Core = { MarkPlayerDirty = function() end }
    AddEventHandler("esx:onPaycheck", function(id, money, job)
        told[#told + 1] = { id, money, job }
    end)
    W.invoking = "raven_banking"
    load_module("raven_core/server/modules/paycheck.lua")
    function Config.FrameworkPaychecks(run, options)
        if old then
            return false, "it needs raven_core 3.9.0 or newer"
        end
        return W.out.setPaycheckPayer(function(paycheck)
            asked[#asked + 1] = paycheck
            return run(paycheck)
        end, { gone = options.skip and "skip" or "pay", finish = options.finish })
    end
    function Config.FrameworkPaid(...)
        W.out.finishPaycheck(...)
    end
end

local function boot(salary, change)
    W.hooks = core
    W.boot(function(config)
        config.Features.salary = salary
        if change then
            change(config)
        end
    end)
    W.hooks = nil
    M = BankMove
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(500)
end

local function balance()
    return out("getBalance", shop)
end

--@ sara and omar are with the police, which has an account. kim drives a taxi, which has none
local function start(salary, money, change)
    W.fresh()
    for _, name in ipairs(NAMES) do
        W.character(name, 0, 0)
    end
    boot(salary, change)
    W.hire(SARA, "police", 4, true)
    W.hire(OMAR, "police", 0, true)
    W.hire(KIM, "taxi", 0, true)
    shop = (out("getAccount", "job:police") or {}).number
    if money ~= 0 then
        assert(out("add", shop, money or 10000))
    end
    W.run(2 * MINUTE)
    W.saveAll()
end

local function banks()
    return { W.players[SARA].bank, W.players[OMAR].bank, W.players[KIM].bank }
end

local function clean()
    W.run(3 * MINUTE)
    eq({ W.wrong(), W.errors, W.unfinished() }, { {}, {}, 0 })
end

local function wages()
    local list = {}
    for _, move in pairs(W.moves) do
        if move.ref and move.ref:sub(1, 7) == "salary:" and move.state ~= M.CANCELLED then
            list[#list + 1] = move
        end
    end
    return list
end

test("salary: off, everybody is paid as before and nothing leaves the account", function()
    start(false)
    W.run(3 * MINUTE)
    eq({ banks(), balance(), #asked, #wages() }, { { WAGE, WAGE, 70 }, 10000, 0, 0 })
    eq(BankPayroll ~= nil, true)
end)

test("salary: the job with an account pays its people, the others are paid as before", function()
    start(true)
    local before = W.total()
    W.run(3 * MINUTE)
    eq({ banks(), balance() }, { { WAGE, WAGE, 70 }, 10000 - 2 * WAGE })
    eq(W.total(), before + 70, "only the taxi gets new money")
    eq(#told, 3)
    local rows = out("getHistory", shop)
    eq({ rows[1].kind, rows[1].amount }, { "wage", -WAGE })
    clean()
end)

test("salary: the next one is paid too, each once", function()
    start(true)
    W.run(9 * MINUTE)
    eq({ banks(), balance(), #wages() }, { { 3 * WAGE, 3 * WAGE, 210 }, 10000 - 6 * WAGE, 6 })
end)

test("salary: too little money, for each choice", function()
    for short, want in pairs({
        core = { { WAGE, WAGE, 70 }, 500 },
        none = { { WAGE, 0, 70 }, 500 },
        part = { { WAGE, 500, 70 }, 0 },
    }) do
        start({ short = short }, 1500)
        W.run(3 * MINUTE)
        local got = banks()
        table.sort(got, function(a, b) return a > b end)
        local expected = W.copy(want[1])
        table.sort(expected, function(a, b) return a > b end)
        eq({ got, balance() }, { expected, want[2] }, short)
        for _, row in ipairs(told) do
            eq(row[2] > 0, true, "nobody hears about nothing")
        end
        W.run(1000)
        eq({ W.wrong(), W.errors }, { {}, {} })
    end
end)

test("salary: a frozen account gives nothing, for each choice", function()
    for short, money in pairs({ core = WAGE, none = 0, part = 0 }) do
        start({ short = short })
        assert(out("freeze", shop, "Tax"))
        W.run(3 * MINUTE)
        eq({ banks(), balance() }, { { money, money, 70 }, 10000 }, short)
    end
end)

test("salary: an empty account and no job here", function()
    start({ short = "part" }, 0)
    W.run(3 * MINUTE)
    eq({ banks(), balance(), #wages() }, { { 0, 0, 70 }, 0, 0 })
    clean()
end)

test("salary: only the jobs in the list", function()
    start({ jobs = { "ambulance" } })
    W.run(3 * MINUTE)
    eq({ banks(), balance(), #asked }, { { WAGE, WAGE, 70 }, 10000, 3 })
end)

test("salary: without accounts of jobs nothing changes", function()
    start(true, 0, function(config) config.Features.agency = false end)
    W.run(3 * MINUTE)
    eq(banks(), { WAGE, WAGE, 70 })
end)

test("salary: paid in cash when the core pays cash", function()
    account = "money"
    start(true)
    W.run(3 * MINUTE)
    account = nil
    eq({ banks(), W.players[SARA].cash, balance() }, { { 0, 0, 0 }, WAGE, 10000 - 2 * WAGE })
    clean()
end)

test("salary: an account the bank does not know stays with the core", function()
    account = "coins"
    start(true)
    W.run(3 * MINUTE)
    account = nil
    eq({ balance(), #wages() }, { 10000, 0 })
end)

test("salary: an older core pays as before", function()
    old = true
    start(true)
    W.run(3 * MINUTE)
    old = nil
    eq({ banks(), balance() }, { { WAGE, WAGE, 70 }, 10000 })
end)

test("salary: somebody who leaves before it is their turn gets it when they come back, once", function()
    start(true)
    W.run(2 * MINUTE - 2000)
    eq(#asked, 0)
    for _ = 1, 4000 do
        W.run(1)
        if #asked > 0 then
            break
        end
    end
    for _, id in ipairs({ SARA, OMAR }) do
        source = id
        W.fire("playerDropped")
        W.quit(id)
    end
    W.run(MINUTE)
    eq(balance(), 10000 - 2 * WAGE)
    W.enter(SARA, "sara")
    W.enter(OMAR, "omar")
    W.run(2 * MINUTE)
    eq({ W.players[SARA].bank, W.players[OMAR].bank, balance() }, { WAGE, WAGE, 10000 - 2 * WAGE })
    eq({ W.players[SARA].meta.paycheck.open, W.players[OMAR].meta.paycheck.open }, {}, "answered")
    clean()
end)

--@ One that the core has written down for sara, for asking the bank by hand
local function one()
    local open = { since = 5, money = 300, job = "police", account = "bank", by = "somebody", at = os.time() }
    W.players[SARA].meta.paycheck.open = { open }
    return { ticket = 90, playerId = SARA, identifier = "sara", job = "police", amount = 300, account = "bank", since = 5, at = open.at }
end

test("salary: the same one asked twice before it is paid is one payment", function()
    start(true)
    local paycheck = one()
    BankSalaries.ask(W.copy(paycheck))
    paycheck.ticket, paycheck.again = 91, true
    BankSalaries.ask(paycheck)
    W.run(1000)
    BankSalaries.ask(paycheck)
    W.run(1000)
    eq({ #wages(), W.players[SARA].bank, balance() }, { 1, 300, 9700 })
end)

test("salary: asked again with another amount, or when the account is empty by then, it stays the first one", function()
    start({ short = "core" }, 300)
    local paycheck = one()
    BankSalaries.ask(W.copy(paycheck))
    W.run(1000)
    paycheck.amount, paycheck.again = 900, true
    BankSalaries.ask(paycheck)
    W.run(1000)
    paycheck.job = "taxi"
    BankSalaries.ask(paycheck)
    W.run(1000)
    eq({ #wages(), W.players[SARA].bank, balance() }, { 1, 300, 0 })
end)

test("salary: no money moves before the player is saved with it", function()
    start(true)
    W.noSave = true
    W.run(3 * MINUTE)
    eq({ balance(), #wages(), W.players[SARA].bank }, { 10000, 0, 0 })
    W.noSave = nil
    W.run(6 * MINUTE)
    eq({ banks(), balance() }, { { 3 * WAGE, 3 * WAGE, 210 }, 10000 - 6 * WAGE }, "late, and none is lost")
    clean()
end)

test("salary: turned off, or off for this job, after a crash in the middle: each one once and none lost", function()
    for name, after in pairs({ off = false, others = { short = "none", jobs = { "ambulance" } } }) do
        local over = false
        for at = 1, 200 do
            start({ short = "none" }, 10000)
            local before = { W.users.sara.meta.paycheck.since, W.users.omar.meta.paycheck.since }
            W.run(2 * MINUTE - 2000)
            W.crashAt = W.steps + at
            W.run(4000)
            local down = W.down
            if not down then
                W.saveAll()
            end
            --@ What the saved row says they earned, and the three minutes that are counted after the restart
            local earned = {}
            for id, who in ipairs({ "sara", "omar" }) do
                local row = W.users[who].meta.paycheck
                earned[id] = (row.since ~= before[id] and 1 or 0) + (row.sec + 180) // 180
            end
            boot(after)
            W.run(4 * MINUTE + 30000)
            for _, id in ipairs({ SARA, OMAR }) do
                local live = W.players[id]
                eq(live.bank, earned[id] * WAGE, ("%s step %d, %d"):format(name, at, id))
                eq(live.meta.paycheck.open, nil)
            end
            clean()
            if not down then
                over = true
                break
            end
        end
        eq(over, true, "it never came through")
    end
end)

test("salary: turned off while one was not paid yet, it is still paid, and not from the account", function()
    start({ short = "none" })
    W.failRate = 1
    W.run(3 * MINUTE)
    W.failRate = nil
    W.saveAll()
    eq(#W.players[SARA].meta.paycheck.open, 1)
    boot(false)
    W.run(2 * MINUTE + 30000)
    eq({ banks(), balance() }, { { WAGE, WAGE, 70 }, 10000 })
    clean()
end)

test("salary: nobody can look it up any more after a month, so it is not paid again", function()
    start(true)
    local paycheck = one()
    BankSalaries.ask(W.copy(paycheck))
    W.run(1000)
    eq(W.players[SARA].bank, 300)
    for id, move in pairs(W.moves) do
        W.moves[id] = move.state ~= M.DONE and move or nil
    end
    paycheck.at, paycheck.again = os.time() - 40 * 86400, true
    BankSalaries.ask(paycheck)
    W.run(1000)
    eq({ W.players[SARA].bank, balance() }, { 300, 9700 })
end)

test("salary: a long time without the database loses none of them", function()
    for _, short in ipairs({ "core", "none" }) do
        start({ short = short }, 100000)
        W.failRate = 1
        W.run(30 * MINUTE)
        eq(W.players[SARA].bank, 0)
        W.failRate = nil
        W.run(15 * MINUTE)
        eq({ banks(), balance() }, { { 15 * WAGE, 15 * WAGE, 15 * 70 }, 100000 - 30 * WAGE }, short)
        eq(W.players[SARA].meta.paycheck.open, nil)
        eq({ W.wrong(), W.unfinished() }, { {}, 0 })
    end
end)

test("salary: one that comes while the last ones are paid does not stay behind", function()
    start(true, 100000)
    local paid = {}
    function Config.FrameworkPaid(_, ticket)
        paid[ticket] = true
    end
    local open = {}
    W.players[SARA].meta.paycheck.open = open
    local function add(since)
        open[#open + 1] = { since = since, by = "somebody" }
        BankSalaries.ask({ ticket = since, playerId = SARA, identifier = "sara", job = "police", amount = 1, account = "bank", since = since, at = os.time() })
    end
    for round = 0, 5 do
        for i = 1, 40 do
            add(round * 100 + i)
        end
        W.run(500 + round * 137)
        add(round * 100 + 50)
        W.run(10000)
        eq({ paid[round * 100 + 40], paid[round * 100 + 50] }, { true, true }, "round " .. round)
    end
end)

test("salary: the power goes at any moment, and everybody has each one once", function()
    for _, short in ipairs({ "none", "core" }) do
        local over = false
        for at = 1, 200 do
            start({ short = short }, 1500)
            W.run(2 * MINUTE - 2000)
            eq(#asked, 0)
            W.crashAt = W.steps + at
            W.run(4000)
            local down = W.down
            boot({ short = short })
            W.run(4 * MINUTE)
            local paid = { sara = 0, omar = 0 }
            local first = { sara = false, omar = false }
            local since = nil
            for _, move in ipairs(wages()) do
                local name, number = move.ref:match("^salary:(%a+):(%d+)$")
                paid[name] = paid[name] + move.amount
                since = math.min(since or math.huge, tonumber(number))
            end
            for _, move in ipairs(wages()) do
                local name, number = move.ref:match("^salary:(%a+):(%d+)$")
                first[name] = first[name] or tonumber(number) == since
            end
            eq({ W.players[SARA].bank, W.players[OMAR].bank }, { paid.sara, paid.omar }, short .. " step " .. at)
            local left = 0
            for _, move in ipairs(wages()) do
                left = left + (move.source and move.amount or 0)
            end
            eq(balance(), 1500 - left, short .. " step " .. at)
            if short == "core" then
                eq(first, { sara = true, omar = true }, "nobody lost one, step " .. at)
            end
            eq(#wages() <= 4, true, "nobody has more than they worked for, step " .. at)
            clean()
            if not down then
                over = true
                break
            end
        end
        eq(over, true, "it never came through")
    end
end)

test("salary: the database fails now and then", function()
    math.randomseed(11)
    for how = 1, 2 do
        start({ short = "none" }, 100000)
        W.failRate, W.failHow = 0.1, how == 1 and "before" or "after"
        W.run(40 * MINUTE)
        W.failRate = nil
        W.run(15 * MINUTE)
        local paid = 0
        for _, move in ipairs(wages()) do
            paid = paid + move.amount
        end
        eq(W.players[SARA].bank + W.players[OMAR].bank, paid)
        eq(balance(), 100000 - paid)
        eq(#wages(), 36)
        eq({ W.wrong(), W.errors }, { {}, {} })
    end
end)

test("salary: many at once are paid one after the other", function()
    W.fresh()
    for i = 1, 300 do
        W.character("p" .. i, 0, 0)
        W.users["p" .. i].job, W.users["p" .. i].grade = "police", 0
    end
    NAMES[1], NAMES[2], NAMES[3] = "p1", "p2", "p3"
    boot({ short = "none" })
    for i = 4, 300 do
        W.enter(i, "p" .. i)
    end
    shop = out("getAccount", "job:police").number
    assert(out("add", shop, 300 * WAGE))
    W.run(5 * MINUTE)
    NAMES[1], NAMES[2], NAMES[3] = "sara", "omar", "kim"
    local got = 0
    for i = 1, 300 do
        got = got + W.players[i].bank
    end
    eq({ got, balance(), #wages() }, { 300 * WAGE, 0, 300 })
end)
