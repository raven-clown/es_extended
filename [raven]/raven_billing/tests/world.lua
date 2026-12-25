--@ A server in memory for the tests: threads, a clock, players who are saved now and then, the tables of raven_billing and a bank.
--@ W.crash() ends everything that is not in the tables, W.boot() starts the resource again on what is left

local W = {}
_G.W = W

local realTime, realDate = os.time, os.date
local threads, nowMs = {}, 0
local M, B, D

--@ Threads and time

W.epoch = realTime({ year = 2026, month = 12, day = 24, hour = 12 })
os.time = function(t)
    if t then
        return realTime(t)
    end
    return W.epoch + nowMs // 1000
end

os.date = function(format, t)
    return realDate(format, t or os.time())
end

function GetGameTimer()
    return nowMs
end

local function resume(thread, ...)
    W.turn = (W.turn or 0) + 1
    local ok, wake = coroutine.resume(thread.co, ...)
    if not ok then
        W.errors[#W.errors + 1] = tostring(wake)
        return
    end
    if coroutine.status(thread.co) ~= "dead" then
        thread.wake = wake
        threads[#threads + 1] = thread
    end
end

function CreateThread(fn)
    threads[#threads + 1] = { co = coroutine.create(fn), wake = nowMs }
end

function Wait(ms)
    coroutine.yield(nowMs + (ms or 0))
end

function SetTimeout(ms, fn)
    CreateThread(function()
        Wait(ms)
        fn()
    end)
end

promise = {}
function promise.new()
    local self = {}
    function self:resolve(value)
        if not self.done then
            self.done, self.value = true, value
        end
    end
    return self
end

Citizen = { CreateThreadNow = function(fn)
    resume({ co = coroutine.create(fn) })
end }
function Citizen.Await(waiting)
    while not waiting.done do
        coroutine.yield(waiting)
    end
    return waiting.value
end

--@ Runs until nothing is left to do for ms
function W.run(ms)
    local stop = nowMs + (ms or 0)
    while true do
        local list, next_at, ran = threads, nil, false
        threads = {}
        for _, thread in ipairs(list) do
            local wake = thread.wake
            if type(wake) == "table" and wake.done or type(wake) == "number" and wake <= nowMs then
                if not W.down then
                    ran = true
                    resume(thread)
                end
            else
                threads[#threads + 1] = thread
                if type(wake) == "number" then
                    next_at = next_at and math.min(next_at, wake) or wake
                end
            end
        end
        if W.down then
            threads = {}
            return
        end
        if not ran and #threads == #list then
            if not next_at or next_at > stop then
                nowMs = stop
                return
            end
            nowMs = next_at
        end
    end
end

--@ Runs fn in a thread to its end and returns what it returned
function W.call(fn, ...)
    local args, out = table.pack(...), nil
    CreateThread(function()
        out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    for _ = 1, 400 do
        W.run(100)
        if out or W.down then
            break
        end
    end
    if out then
        return table.unpack(out, 1, out.n)
    end
end

--@ What survives

function W.fresh()
    W.users, W.people, W.bills, W.payments, W.parts, W.disputes = {}, {}, {}, {}, {}, {}
    --@ The bank next door has its own tables: { [number] = { owner, kind, balance } } and the references it knows
    W.bank, W.refs = {}, {}
    W.nextBill = 1
    W.steps, W.crashAt, W.failAt, W.failHow = 0, nil, nil, nil
    W.errors, W.queries = {}, 0
    W.players, W.leaving, W.bankGone = {}, {}, nil
    threads = {}
end

--@ Every place where the power can go: before something is written and after it. failAt makes the database say that it did not work,
--@ failHow = "after" does that although it was written
local function step(write)
    W.queries = W.queries + 1
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    Wait(1)
    local fails = W.failAt == W.steps or W.failRate and math.random() < W.failRate
    if fails and (W.failHow or "before") == "before" then
        error("the database is away", 0)
    end
    local result = write and write()
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    Wait(1)
    if fails then
        error("the answer got lost", 0)
    end
    return result
end

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end
W.copy = copy

--@ Players. What they have is in memory, saving writes the money and the marks together

function W.character(identifier, cash, bank)
    W.users[identifier] = { cash = cash, bank = bank, marks = {} }
end

local function save(identifier, live)
    W.users[identifier] = { cash = live.cash, bank = live.bank, marks = copy(live.marks), job = live.job, grade = live.grade }
end

function W.enter(playerId, identifier)
    local row = W.users[identifier]
    W.players[playerId] = {
        source = playerId, identifier = identifier, cash = row.cash, bank = row.bank, marks = copy(row.marks),
        coords = vector3(0.0, 0.0, 0.0), job = row.job or "none", grade = row.grade or 0, items = {},
    }
    W.fire("esx:playerLoaded", playerId)
end

--@ unsaved = true: the server could not save them
function W.quit(playerId, unsaved)
    local live = W.players[playerId]
    W.players[playerId] = nil
    W.fire("esx:playerDropped", playerId)
    if not unsaved then
        save(live.identifier, live)
    end
end

--@ The player is gone, but the core is still trying to save them. W.landed writes it
function W.slowQuit(playerId)
    local live = W.players[playerId]
    W.leaving[live.identifier] = live
    W.players[playerId] = nil
    W.fire("esx:playerDropped", playerId)
end

function W.landed(identifier)
    save(identifier, W.leaving[identifier])
    W.leaving[identifier] = nil
end

function W.saveAll()
    for _, live in pairs(W.players) do
        save(live.identifier, live)
    end
end

--@ Money from a job or a sale
function W.earn(playerId, account, amount)
    local live = W.players[playerId]
    live[account == "money" and "cash" or "bank"] = live[account == "money" and "cash" or "bank"] + amount
    W.fire("esx:addAccountMoney", playerId, account, amount, "work")
end

--@ Events and what the game would do

local handlers = {}
function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
function RegisterNetEvent(name, fn)
    if fn then
        AddEventHandler(name, fn)
    end
end
function W.fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.lastEvent = name
    W.fire(name, ...)
end

--@ W.takes[name] = true: another script shows the message for it
function WasEventCanceled()
    return W.takes ~= nil and W.takes[W.lastEvent] == true
end

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, {
        __sub = function(a, b)
            return vector3(a.x - b.x, a.y - b.y, a.z - b.z)
        end,
        __len = function(v)
            return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
        end,
    })
end

function GetPlayers()
    local out = {}
    for id in pairs(W.players) do
        out[#out + 1] = tostring(id)
    end
    table.sort(out)
    return out
end
function GetPlayerPed(id)
    return W.players[tonumber(id)] and 1000 + tonumber(id) or 0
end
function GetEntityCoords(ped)
    return W.players[ped - 1000].coords
end
function GetPlayerRoutingBucket(id)
    return W.players[tonumber(id)].bucket or 0
end
function GetPlayerName(id)
    return "nick" .. id
end
function GetEntityHealth()
    return 200
end
function GetCurrentResourceName()
    return "raven_billing"
end
--@ Like the game: only known until the export waits for the first time
function GetInvokingResource()
    return W.exporting == W.turn and W.invoking or nil
end
function GetResourceState()
    return "missing"
end
function Player(id)
    return { state = { isDead = W.players[id] and W.players[id].dead } }
end
function IsPlayerAceAllowed(id, ace)
    return W.aces[tonumber(id)] == ace
end
function W.hire(playerId, job, grade, duty)
    local live = W.players[playerId]
    live.job, live.grade, live.duty = job, grade, duty
    W.fire("esx:setJob", playerId)
end
function RegisterCommand(name, fn)
    W.commands[name] = fn
end
function TriggerClientEvent(name, playerId, ...)
    W.sent[#W.sent + 1] = { name = name, to = playerId, args = table.pack(...) }
end

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.duty ~= false }
    local function key(account)
        return account == "money" and "cash" or "bank"
    end
    local function change(account, amount, reason)
        live[key(account)] = live[key(account)] + amount
        W.fire(amount < 0 and "esx:removeAccountMoney" or "esx:addAccountMoney", live.source, account, math.abs(amount), reason)
        return true
    end
    function self.name()
        return live.name or ("%s Berg"):format(live.identifier)
    end
    function self.money(account)
        return live[key(account)]
    end
    function self.take(account, amount, reason)
        if W.refuse == "take" or W.refuse == account then
            return false
        end
        return change(account, -amount, reason)
    end
    function self.give(account, amount, reason)
        if W.refuse == "give" then
            return false
        end
        return change(account, amount, reason)
    end
    function self.marks()
        return M.read(live.marks)
    end
    function self.mark(marks)
        live.marks = copy(marks)
    end
    return self
end

function W.framework()
    function Config.FrameworkPlayer(id)
        return W.players[id] and reader(W.players[id]) or nil
    end
    function Config.FrameworkPlayerOf(identifier)
        for _, live in pairs(W.players) do
            if live.identifier == identifier then
                return reader(live)
            end
        end
    end
    function Config.FrameworkLeaving(identifier)
        return W.leaving[identifier] ~= nil
    end
    function Config.FrameworkSave(id)
        local live = W.players[id]
        pcall(step, function()
            if live and W.players[id] == live and not W.noSave then
                save(live.identifier, live)
            end
        end)
    end
    function Config.FrameworkHas(id, items)
        for _, name in ipairs(items) do
            if (W.players[id].items[name] or 0) > 0 then
                return true
            end
        end
        return false
    end
    function Config.FrameworkAtJob(job)
        local out = {}
        for id, live in pairs(W.players) do
            if live.job == job then
                out[#out + 1] = id
            end
        end
        table.sort(out)
        return out
    end
    function Config.FrameworkUsable(name, run)
        W.usable[name] = run
    end
    function Config.FrameworkEvent(name, run)
        W.events[name] = function(playerId, ...)
            local args = table.pack(...)
            CreateThread(function()
                run(playerId, table.unpack(args, 1, args.n))
            end)
        end
    end
    function Config.FrameworkGuard(export)
        W.guard = export
    end
    function Config.FrameworkDecoy(name)
        W.decoys[name] = true
    end
    function Config.FrameworkFlag(id, detail)
        W.flags[#W.flags + 1] = { id = id, detail = detail }
    end
    function Config.FrameworkMessage(key, kind, ...)
        return key, kind, ...
    end
    function Config.FrameworkNotify(id, key, kind, ...)
        assert(Config.Locale[key], "there is no text for " .. tostring(key))
        W.said[#W.said + 1] = { to = id, key = key, kind = kind, args = { ... } }
    end
    function Config.FrameworkLog(title)
        W.logs[#W.logs + 1] = title
    end
end

--@ The tables. The functions do what the queries of config.database.lua do

local function person(identifier)
    for _, row in ipairs(W.people) do
        if row.identifier == identifier then
            return row
        end
    end
end

--@ A transaction: true when it was written, false when it was not or nobody knows
local function try(write)
    local ok, result = pcall(step, write)
    return ok and result ~= false
end

local function partsOf(field, id)
    local out = {}
    for _, part in ipairs(W.parts) do
        if part[field] == id then
            out[#out + 1] = part
        end
    end
    return out
end

local function move(id, from, to)
    local payment = W.payments[id]
    if payment and payment.state == from then
        payment.state = to
        return true
    end
    return false
end

local function heldOf(id)
    local sum = 0
    for _, part in ipairs(partsOf("bill", id)) do
        if W.payments[part.payment].state == M.BEGUN then
            sum = sum + part.amount
        end
    end
    return sum
end

local function billRow(bill)
    local out = copy(bill)
    out.held = heldOf(bill.id)
    out.issuer_name = W.people[bill.issuer] and W.people[bill.issuer].name
    local dispute = W.disputes[bill.id]
    out.fight, out.verdict = dispute and dispute.state or 0, dispute and dispute.answer or nil
    return out
end

--@ The dispute of a bill is over
local function close(id, state, judge, answer, now)
    local dispute = W.disputes[id]
    if not dispute or dispute.state ~= D.OPEN then
        return false
    end
    dispute.state, dispute.judge, dispute.answer, dispute.closed = state, judge, answer, now
    return true
end

local function unsettled(id)
    return W.disputes[id] ~= nil and W.disputes[id].state == D.OPEN
end

local function sorted(list, down)
    table.sort(list, function(a, b)
        if down then
            return a.id > b.id
        end
        return a.id < b.id
    end)
    return list
end

local function drop(list, keep)
    for i = #list, 1, -1 do
        if not keep(list[i]) then
            table.remove(list, i)
        end
    end
end

local function add(payment)
    assert(not W.payments[payment.id], "a number was used twice")
    for _, row in pairs(W.payments) do
        assert(not payment.ref or row.ref ~= payment.ref, "duplicate ref")
    end
    W.payments[payment.id] = {
        ref = payment.ref,
        id = payment.id, kind = payment.kind, state = payment.state, uid = payment.uid or 0, bill = payment.bill or 0, how = payment.how or 0, money = payment.money or 0,
        bank = payment.bank or 0, account = payment.account or "",
    }
end

local function release(to, agency, before)
    for _, part in ipairs(W.parts) do
        local bill = W.bills[part.bill]
        if part.released == B.HELD and W.payments[part.payment].state == M.DONE and bill.agency == agency and bill.seen > 0 and bill.seen <= before and bill.state ~= B.TURNING
            and not unsettled(bill.id) then
            part.released = to
        end
    end
end

function W.database()
    function Config.DatabaseReady(run)
        CreateThread(run)
    end
    function Config.DatabaseCreate() end
    function Config.DatabaseLast()
        local last = 0
        for id in pairs(W.payments) do
            last = math.max(last, id)
        end
        return last
    end
    function Config.DatabasePerson(identifier)
        return step(function()
            return copy(person(identifier))
        end)
    end
    function Config.DatabaseAddPerson(identifier, name)
        step(function()
            local row = person(identifier)
            if not row then
                W.people[#W.people + 1] = { uid = #W.people + 1, identifier = identifier, name = name, days = 0, day = 0, plan_left = 0, plan_next = 0 }
            elseif name ~= "" then
                row.name = name
            end
        end)
        return copy(person(identifier))
    end
    function Config.DatabasePersonOf(uid)
        return step(function()
            return copy(W.people[uid])
        end)
    end
    function Config.DatabaseKnows(identifier)
        return W.users[identifier] ~= nil
    end
    function Config.DatabaseMarks(identifier)
        return step(function()
            return W.users[identifier] and copy(W.users[identifier].marks)
        end)
    end
    function Config.DatabaseAddBill(bill)
        return step(function()
            for _, row in pairs(W.bills) do
                assert(not bill.ref or row.ref ~= bill.ref, "duplicate ref")
            end
            local id = W.nextBill
            W.nextBill = id + 1
            W.bills[id] = {
                id = id, kind = bill.kind, agency = bill.agency, uid = bill.uid, issuer = bill.issuer, amount = bill.amount, paid = 0, state = bill.state, back = 0, left = bill.left,
                lines = copy(bill.lines), note = bill.note, x = bill.x, y = bill.y, created = bill.created, seen = bill.seen, closed = 0, how = 0, judge = 0, why = "", ref = bill.ref,
                fee = 0, plan = false, turn = 0,
            }
            return id
        end)
    end
    function Config.DatabaseBill(id)
        return step(function()
            return W.bills[id] and billRow(W.bills[id])
        end)
    end
    function Config.DatabaseBillOf(ref)
        return step(function()
            for _, bill in pairs(W.bills) do
                if bill.ref == ref then
                    return billRow(bill)
                end
            end
        end)
    end
    function Config.DatabaseOpenBills(identifiers)
        return step(function()
            local out = {}
            for _, identifier in ipairs(identifiers) do
                local who = person(identifier)
                for _, bill in pairs(W.bills) do
                    if who and bill.uid == who.uid and (bill.state == B.ASKED or bill.state == B.OPEN or bill.state == B.TURNING) then
                        local row = billRow(bill)
                        row.identifier, row.owner_name = identifier, who.name
                        row.days, row.day, row.plan_left, row.plan_next = who.days, who.day, who.plan_left, who.plan_next
                        out[#out + 1] = row
                    end
                end
            end
            return sorted(out)
        end)
    end
    function Config.DatabaseHistory(uid, before, most)
        return step(function()
            local out = {}
            for _, bill in pairs(W.bills) do
                if bill.uid == uid and (bill.state == B.PAID or bill.state == B.CANCELLED or bill.state == B.DECLINED) and (before == 0 or bill.id < before) then
                    out[#out + 1] = billRow(bill)
                end
            end
            sorted(out, true)
            for i = #out, most + 1, -1 do
                out[i] = nil
            end
            return out
        end)
    end
    function Config.DatabaseRecent(issuer, uid, since)
        return step(function()
            local out = {}
            for _, bill in pairs(W.bills) do
                if bill.created >= since and (issuer > 0 and bill.issuer == issuer or bill.uid == uid) then
                    out[#out + 1] = copy(bill)
                end
            end
            return out
        end)
    end
    function Config.DatabaseAnswer(id, state, now)
        return step(function()
            local bill = W.bills[id]
            if bill.state ~= B.ASKED then
                return false
            end
            bill.state, bill.closed = state, state == B.DECLINED and now or 0
            return true
        end)
    end
    function Config.DatabaseSeen(ids, now)
        step(function()
            for _, id in ipairs(ids) do
                W.bills[id].seen = W.bills[id].seen == 0 and now or W.bills[id].seen
            end
        end)
    end
    function Config.DatabaseLeft(list)
        step(function()
            for _, entry in ipairs(list) do
                W.bills[entry[1]].left = entry[2]
            end
        end)
    end
    function Config.DatabaseDebt(identifier)
        return step(function()
            local who, sum = person(identifier), 0
            for _, bill in pairs(W.bills) do
                sum = sum + (who and bill.uid == who.uid and bill.state == B.OPEN and bill.amount - bill.paid or 0)
            end
            return sum
        end)
    end

    function Config.DatabaseBegin(payment, parts)
        return try(function()
            for _, part in ipairs(parts) do
                local bill = W.bills[part.bill]
                if not bill or bill.state ~= B.OPEN or bill.amount - bill.paid < part.amount then
                    return false
                end
            end
            add(payment)
            for _, part in ipairs(parts) do
                W.parts[#W.parts + 1] = { payment = payment.id, bill = part.bill, amount = part.amount, released = B.HELD }
            end
        end)
    end
    function Config.DatabasePayment(id)
        return step(function()
            return copy(W.payments[id])
        end)
    end
    function Config.DatabasePaymentOf(ref)
        return step(function()
            for _, payment in pairs(W.payments) do
                if payment.ref == ref then
                    return copy(payment)
                end
            end
        end)
    end
    function Config.DatabaseOwed(bill)
        return step(function()
            local out, seen = {}, {}
            for _, payment in pairs(W.payments) do
                if payment.state == M.OWED and payment.bill == bill and not seen[payment.uid] then
                    seen[payment.uid], out[#out + 1] = true, payment.uid
                end
            end
            table.sort(out)
            return out
        end)
    end
    function Config.DatabaseTaken(id, now)
        return try(function()
            if not move(id, M.BEGUN, M.DONE) then
                return
            end
            for _, part in ipairs(partsOf("payment", id)) do
                local bill = W.bills[part.bill]
                bill.paid, bill.how = bill.paid + part.amount, W.payments[id].how
                local over = bill.state == B.OPEN and bill.paid >= bill.amount
                bill.seen = bill.seen == 0 and (over or bill.uid == W.payments[id].uid) and now or bill.seen
                if over then
                    bill.state, bill.closed = B.PAID, now
                end
            end
        end)
    end
    function Config.DatabaseCancel(id)
        return try(function()
            move(id, M.BEGUN, M.CANCELLED)
            if W.payments[id] and W.payments[id].state == M.CANCELLED then
                W.payments[id].ref = nil
                drop(W.parts, function(part)
                    return part.payment ~= id
                end)
            end
        end)
    end
    function Config.DatabaseGiven(id)
        return try(function()
            move(id, M.OWED, M.DONE)
        end)
    end
    function Config.DatabaseUnfinishedOf(identifiers)
        return step(function()
            local out = {}
            for _, identifier in ipairs(identifiers) do
                local who = person(identifier)
                for id, payment in pairs(W.payments) do
                    if who and payment.uid == who.uid and (payment.state == M.BEGUN or payment.state == M.OWED) then
                        out[#out + 1] = { id = id, kind = payment.kind, identifier = identifier }
                    end
                end
            end
            return sorted(out)
        end)
    end
    function Config.DatabaseUnfinished(before)
        return step(function()
            local out = {}
            for id, payment in pairs(W.payments) do
                if payment.state == M.BEGUN and id < before then
                    out[#out + 1] = id
                end
            end
            table.sort(out)
            return out
        end)
    end

    function Config.DatabasePartsOf(id)
        return step(function()
            local out = {}
            for i, part in ipairs(partsOf("payment", id)) do
                out[i] = { bill = part.bill, amount = part.amount }
            end
            return out
        end)
    end
    function Config.DatabaseHeld(before, agencies)
        return step(function()
            local sums, out, asked = {}, {}, {}
            for _, agency in ipairs(agencies) do
                asked[agency] = true
            end
            for _, part in ipairs(W.parts) do
                local bill = W.bills[part.bill]
                if asked[bill.agency] and part.released == B.HELD and W.payments[part.payment].state == M.DONE and bill.seen > 0 and bill.seen <= before and bill.state ~= B.TURNING
                    and not unsettled(bill.id) then
                    sums[bill.agency] = (sums[bill.agency] or 0) + part.amount
                end
            end
            for agency, amount in pairs(sums) do
                out[#out + 1] = { agency = agency, amount = amount }
            end
            return out
        end)
    end
    function Config.DatabasePayout(payout, agency, before)
        return try(function()
            add({ id = payout.id, kind = B.PAYOUT, state = M.BEGUN, account = payout.account })
            release(payout.id, agency, before)
            local sum = 0
            for _, part in ipairs(partsOf("released", payout.id)) do
                sum = sum + part.amount
            end
            W.payments[payout.id].money = sum
            if sum == 0 then
                W.payments[payout.id] = nil
            end
        end)
    end
    function Config.DatabaseVanish(agency, before)
        return try(function()
            release(B.GONE, agency, before)
        end)
    end
    function Config.DatabaseFinish(id)
        return try(function()
            move(id, M.BEGUN, M.DONE)
        end)
    end
    function Config.DatabaseUnpay(id)
        return try(function()
            move(id, M.BEGUN, M.CANCELLED)
            if W.payments[id].state == M.CANCELLED then
                for _, part in ipairs(partsOf("released", id)) do
                    part.released = B.HELD
                end
            end
        end)
    end
    function Config.DatabaseParts(bill)
        return step(function()
            local out = {}
            for i, part in ipairs(partsOf("bill", bill)) do
                local payout = part.released > B.GONE and W.payments[part.released]
                out[i] = {
                    payment = part.payment, uid = W.payments[part.payment].uid, state = W.payments[part.payment].state, amount = part.amount, released = part.released, payout = payout and payout.state or 0,
                    account = payout and payout.account or "",
                }
            end
            return out
        end)
    end
    --@ Without this the number of the bill is null, and the database refuses all of it
    local function same(bill, held)
        local row, waits = W.bills[bill.id], 0
        for _, part in ipairs(partsOf("bill", bill.id)) do
            waits = waits + (part.released == B.HELD and part.amount or 0)
        end
        assert(row.state == bill.state and row.amount == bill.amount and row.paid == bill.paid and waits == held, "bill can not be null")
        return row
    end
    local function owe(refunds, bill)
        for _, refund in ipairs(refunds) do
            assert(refund.sum > 0 or #refunds == 1, "only a single one can be empty")
            if refund.sum > 0 then
                add({ id = refund.id, kind = B.REFUND, state = M.OWED, uid = refund.uid, bill = bill.id, bank = refund.sum })
            end
        end
    end
    function Config.DatabaseClaw(claw, bill, held, why)
        return try(function()
            local row = same(bill, held)
            row.wasJudge, row.wasWhy = row.judge, row.why
            row.back, row.state, row.judge, row.why, row.turn = row.state, B.TURNING, why.judge, why.text, why.to or 0
            add({ id = claw.id, kind = B.CLAW, state = M.BEGUN, bill = bill.id, money = claw.money, account = claw.account })
        end)
    end
    function Config.DatabaseUnclaw(id, billId)
        return try(function()
            move(id, M.BEGUN, M.CANCELLED)
            local bill = W.bills[billId]
            if W.payments[id].state == M.CANCELLED and bill.state == B.TURNING then
                bill.state, bill.judge, bill.why, bill.turn = bill.back, bill.wasJudge, bill.wasWhy, 0
            end
        end)
    end
    function Config.DatabaseRefund(bill, refunds, held, claw, why, now)
        return try(function()
            local row = same(bill, held)
            if why then
                row.judge, row.why = why.judge, why.text
            end
            owe(refunds, row)
            for _, part in ipairs(partsOf("bill", row.id)) do
                part.released = B.BACK
            end
            row.state, row.closed = B.CANCELLED, now
            close(row.id, D.CANCELLED, row.judge, row.why, now)
            if claw then
                move(claw, M.BEGUN, M.DONE)
            end
        end)
    end

    function Config.DatabaseLower(bill, to, refunds, cuts, held, claw, why, now)
        return try(function()
            local row = same(bill, held)
            owe(refunds, row)
            for _, cut in ipairs(cuts) do
                drop(W.parts, function(part)
                    if part.payment == cut.payment and part.bill == bill.id then
                        part.amount = part.amount - cut.amount
                        assert(part.amount >= 0 and (part.amount == 0) == cut.all, "a part is not what it was")
                        return not cut.all
                    end
                    return true
                end)
            end
            if why then
                row.judge, row.why = why.judge, why.text
            end
            row.paid = math.min(bill.paid, to)
            row.state = row.paid >= to and B.PAID or B.OPEN
            row.closed = row.state == B.PAID and (row.closed == 0 and now or row.closed) or 0
            row.amount, row.fee, row.turn = to, 0, 0
            close(bill.id, D.LOWERED, row.judge, row.why, now)
            if claw then
                move(claw, M.BEGUN, M.DONE)
            end
        end)
    end
    function Config.DatabaseDispute(id, text, passed, now)
        return step(function()
            local bill = W.bills[id]
            if W.disputes[id] or not bill or bill.state ~= B.OPEN and bill.state ~= B.PAID then
                return false
            end
            W.disputes[id] = { bill = id, agency = bill.agency, state = D.OPEN, passed = passed, text = text, judge = 0, answer = "", asked = now, closed = 0 }
            return true
        end)
    end
    function Config.DatabaseDisputeOf(id)
        return step(function()
            return copy(W.disputes[id])
        end)
    end
    function Config.DatabaseKeep(id, judge, text, now)
        return step(function()
            return close(id, D.KEPT, judge, text, now)
        end)
    end
    function Config.DatabasePassed(before, most)
        return step(function()
            local out = {}
            for id, dispute in pairs(W.disputes) do
                if dispute.state == D.OPEN and not dispute.passed and dispute.asked <= before and #out < most then
                    out[#out + 1], dispute.passed = id, true
                end
            end
            table.sort(out)
            return out
        end)
    end
    function Config.DatabaseDisputes(agency, most)
        return step(function()
            local out = {}
            for id, dispute in pairs(W.disputes) do
                if dispute.state == D.OPEN and (agency and dispute.agency == agency or not agency and dispute.passed) then
                    local row = billRow(W.bills[id])
                    row.name, row.text, row.passed, row.asked = W.people[row.uid].name, dispute.text, dispute.passed, dispute.asked
                    out[#out + 1] = row
                end
            end
            table.sort(out, function(a, b)
                if a.passed ~= b.passed then
                    return b.passed
                elseif a.asked ~= b.asked then
                    return a.asked < b.asked
                end
                return a.id < b.id
            end)
            return table.move(out, 1, math.min(#out, most), 1, {})
        end)
    end
    function Config.DatabasePlan(uid, ids, left, next)
        return try(function()
            for _, id in ipairs(ids) do
                W.bills[id].plan = W.bills[id].plan or W.bills[id].uid == uid and W.bills[id].state == B.OPEN
            end
            W.people[uid].plan_left, W.people[uid].plan_next = left, next
        end)
    end
    function Config.DatabasePlanStep(uid, left, next)
        return try(function()
            W.people[uid].plan_left, W.people[uid].plan_next = left, next
        end)
    end
    function Config.DatabasePlanEnd(uid)
        return try(function()
            for _, bill in pairs(W.bills) do
                if bill.uid == uid and bill.state == B.OPEN and bill.plan then
                    bill.plan, bill.left = false, 0
                end
            end
            W.people[uid].plan_left, W.people[uid].plan_next = 0, 0
        end)
    end
    function Config.DatabaseDay(uid, today, fees)
        return try(function()
            local who = W.people[uid]
            for _, entry in ipairs(fees) do
                local bill = W.bills[entry.bill]
                if who.day > 0 and who.day ~= today and bill.uid == uid and bill.state == B.OPEN and bill.amount == entry.amount then
                    bill.amount, bill.fee = bill.amount + entry.fee, bill.fee + entry.fee
                end
            end
            if who.day ~= today then
                who.days, who.day = who.days + (who.day > 0 and 1 or 0), today
            end
        end)
    end
    function Config.DatabaseDayOver(uid)
        step(function()
            W.people[uid].days, W.people[uid].day = 0, 0
        end)
    end
    function Config.DatabaseFresh(uid)
        step(function()
            for _, bill in pairs(W.bills) do
                if bill.uid == uid and (bill.state == B.OPEN or bill.state == B.TURNING) then
                    return
                end
            end
            local who = W.people[uid]
            who.days, who.day, who.plan_left, who.plan_next = 0, 0, 0, 0
        end)
    end
    function Config.DatabaseDebtors(agency, days, amount, from, most)
        return step(function()
            local byUid, out = {}, {}
            for _, bill in pairs(W.bills) do
                local who = W.people[bill.uid]
                if bill.agency == agency and bill.state == B.OPEN and not bill.plan and who.day > 0 and who.days >= days then
                    local row = byUid[bill.uid] or { uid = bill.uid, id = bill.uid, name = who.name, days = who.days, count = 0, owed = 0, since = bill.created }
                    byUid[bill.uid] = row
                    row.count, row.owed, row.since = row.count + 1, row.owed + bill.amount - bill.paid, math.min(row.since, bill.created)
                end
            end
            for _, row in pairs(byUid) do
                if row.owed >= math.max(1, amount) then
                    out[#out + 1] = row
                end
            end
            table.sort(out, function(a, b)
                return a.owed > b.owed or a.owed == b.owed and a.uid < b.uid
            end)
            return table.move(out, from + 1, math.min(#out, from + most), 1, {})
        end)
    end
    function Config.DatabaseIncome(agency, since, piece)
        return step(function()
            local out = {}
            for _, part in ipairs(W.parts) do
                local at = M.at(part.payment)
                if W.bills[part.bill].agency == agency and part.released ~= B.BACK and W.payments[part.payment].state == M.DONE and at >= since then
                    local place = (at - since) // piece
                    out[place] = (out[place] or 0) + part.amount
                end
            end
            return out
        end)
    end
    function Config.DatabaseWaiting(agency)
        return table.unpack(step(function()
            local held, left = 0, 0
            for _, bill in pairs(W.bills) do
                left = left + (bill.agency == agency and bill.state == B.OPEN and bill.amount - bill.paid or 0)
            end
            for _, part in ipairs(W.parts) do
                held = held + (W.bills[part.bill].agency == agency and part.released == B.HELD and W.payments[part.payment].state == M.DONE and part.amount or 0)
            end
            return { held, left }
        end))
    end
    function Config.DatabaseWriters(agencies, since, most)
        return step(function()
            local wanted, byUid, out = {}, {}, {}
            for _, name in ipairs(agencies) do
                wanted[name] = true
            end
            for id, bill in pairs(W.bills) do
                local who = W.people[bill.issuer]
                if who and wanted[bill.agency] and bill.created >= since then
                    local key = who.uid .. "/" .. bill.agency
                    local row = byUid[key] or { id = who.uid, name = who.name, agency = bill.agency, count = 0, sum = 0, cancelled = 0, lowered = 0 }
                    if not byUid[key] then
                        byUid[key], out[#out + 1] = row, row
                    end
                    row.count, row.sum = row.count + 1, row.sum + bill.amount
                    row.cancelled = row.cancelled + (bill.state == B.CANCELLED and 1 or 0)
                    row.lowered = row.lowered + (W.disputes[id] and W.disputes[id].state == D.LOWERED and 1 or 0)
                end
            end
            table.sort(out, function(a, b)
                if a.count ~= b.count then
                    return a.count > b.count
                end
                return a.id < b.id or a.id == b.id and a.agency < b.agency
            end)
            return table.move(out, 1, math.min(#out, most), 1, {})
        end)
    end
    function Config.DatabaseFind(text, exact, most)
        return step(function()
            local first, out = {}, {}
            for _, identifier in ipairs(exact) do
                first[identifier] = true
            end
            for uid, who in pairs(W.people) do
                if first[who.identifier] or text and who.name:lower():find(text:lower(), 1, true) then
                    local row = { uid = uid, identifier = who.identifier, name = who.name, count = 0, owed = 0 }
                    for _, bill in pairs(W.bills) do
                        if bill.uid == uid and bill.state == B.OPEN then
                            row.count, row.owed = row.count + 1, row.owed + bill.amount - bill.paid
                        end
                    end
                    out[#out + 1] = row
                end
            end
            table.sort(out, function(a, b)
                local one, two = first[a.identifier] or false, first[b.identifier] or false
                if one ~= two then
                    return one
                end
                return a.name < b.name or a.name == b.name and a.uid < b.uid
            end)
            return table.move(out, 1, math.min(#out, most), 1, {})
        end)
    end
    function Config.DatabaseNames(uids)
        return step(function()
            local out = {}
            for _, uid in ipairs(uids) do
                out[uid] = W.people[uid] and W.people[uid].name
            end
            return out
        end)
    end
    function Config.DatabaseRaise(bill, to, why)
        return step(function()
            local known = W.bills[bill.id]
            if known.state ~= B.OPEN or known.amount ~= bill.amount then
                return false
            end
            known.amount, known.judge, known.why = to, why.judge, why.text
            return true
        end)
    end
    function Config.DatabaseCleanBills()
        return 0
    end
    function Config.DatabaseCleanPayments()
        return 0
    end
end

--@ The bank next door. The same reference does nothing the second time
function W.bankOf()
    Config.Bank.accounts = function(playerId, kinds)
        return step(function()
            local out = {}
            for number, account in pairs(W.bank) do
                if W.players[playerId] and account.owner == W.players[playerId].identifier and kinds[account.kind] then
                    out[#out + 1] = { number = number, name = "Boat", balance = account.balance }
                end
            end
            return out
        end)
    end
    Config.Bank.has = function(account)
        return W.bank[account] ~= nil
    end
    --@ Like raven_banking: the account first, then the reference, then the money
    Config.Bank.change = function(number, amount, ref, _, again)
        if W.bankGone then
            return nil
        end
        local ok, answer = pcall(step, function()
            local account = W.bank[tonumber(number) or number]
            if not account then
                if again then
                    return nil
                end
                return false
            end
            if W.refs[ref] then
                return true
            end
            if account.balance + amount < 0 then
                return false
            end
            account.balance = account.balance + amount
            W.refs[ref] = true
            return true
        end)
        if not ok then
            return nil
        end
        return answer
    end
end

--@ Counting

--@ All the money there is: with players, in the bank, held here, and on its way between them
function W.total()
    local sum, live = 0, {}
    for _, player in pairs(W.players) do
        live[player.identifier] = player
    end
    local function has(uid, mark)
        local identifier = W.people[uid].identifier
        return M.has((live[identifier] or W.leaving[identifier] or W.users[identifier]).marks, mark)
    end
    for identifier, row in pairs(W.users) do
        local now = live[identifier] or W.leaving[identifier] or row
        sum = sum + now.cash + now.bank
    end
    for _, account in pairs(W.bank) do
        sum = sum + account.balance
    end
    for id, payment in pairs(W.payments) do
        if payment.kind == B.TAKE and payment.state == M.BEGUN and has(payment.uid, id) then
            sum = sum + payment.money + payment.bank
        elseif payment.kind == B.ACCOUNT and payment.state == M.BEGUN and W.refs["pay:" .. id] then
            sum = sum + payment.bank
        elseif payment.kind == B.REFUND and payment.state == M.OWED and not has(payment.uid, -id) then
            sum = sum + payment.bank
        elseif payment.kind == B.CLAW and payment.state == M.BEGUN and W.refs["claw:" .. id] then
            sum = sum + payment.money
        end
    end
    for _, part in ipairs(W.parts) do
        if W.payments[part.payment].state == M.DONE then
            local payout = part.released > B.GONE and W.payments[part.released]
            if part.released == B.HELD or part.released == B.GONE or payout and payout.state == M.BEGUN and not W.refs["payout:" .. payout.id] then
                sum = sum + part.amount
            end
        end
    end
    return sum
end

--@ Bills that got more or less than what was paid on them
function W.wrong()
    local out = {}
    for id, bill in pairs(W.bills) do
        local sum = 0
        for _, part in ipairs(partsOf("bill", id)) do
            sum = sum + (W.payments[part.payment].state == M.DONE and part.amount or 0)
        end
        if sum ~= bill.paid or bill.paid > bill.amount then
            out[#out + 1] = ("bill %d over %d has %d, its payments say %d"):format(id, bill.amount, bill.paid, sum)
        end
        if (bill.state == B.PAID) ~= (bill.paid >= bill.amount) and bill.state ~= B.CANCELLED then
            out[#out + 1] = ("bill %d is %s with %d of %d"):format(id, B.STATES[bill.state], bill.paid, bill.amount)
        end
    end
    return out
end

function W.unfinished()
    local count = 0
    for _, payment in pairs(W.payments) do
        count = count + ((payment.state == M.BEGUN or payment.state == M.OWED) and 1 or 0)
    end
    return count
end

--@ Starts the resource on what the tables have

local FILES <const> = { "bill", "split", "grace", "issue", "dispute", "plan", "penalty", "features", "wire", "book", "channels", "search" }
local SERVER <const> = {
    "people", "bank", "payments", "debtors", "collect", "payout", "cancel", "issue", "dispute", "days", "office", "desk", "admin", "commands", "remote", "exports", "clean", "main",
}

function W.boot(change)
    handlers, threads = {}, {}
    W.down, W.players, W.leaving = false, {}, {}
    W.guard = nil
    W.events, W.sent, W.said, W.flags, W.logs, W.commands, W.decoys, W.out, W.aces, W.usable = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    W.heard = {}
    W.crashAt, W.failAt, W.failHow, W.failRate, W.refuse, W.noSave, W.steps = nil, nil, nil, nil, nil, nil, 0
    exports = setmetatable({}, { __call = function(_, name, fn)
        W.out[name] = function(...)
            W.exporting = W.turn
            return fn(...)
        end
    end })
    Config = nil
    for _, file in ipairs({ "shared/domain/things", "shared/domain/row", "shared/domain/marks", "adapters/hooks", "adapters/locks", "adapters/wallet" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, name in ipairs({ "general", "locale", "events", "features", "agencies", "collect", "places", "channels" }) do
        load_module("raven_billing/config/config." .. name .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs(FILES) do
        load_module("raven_billing/shared/domain/" .. file .. ".lua")
    end
    M, B, D = RavenMarks, BillBill, BillDispute
    W.framework()
    if W.oldFramework then
        Config.FrameworkGuard = nil
    end
    W.database()
    load_module("raven_billing/config/functions/config.functions.server.lua")
    W.bankOf()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, file in ipairs(SERVER) do
        load_module("raven_billing/server/" .. file .. ".lua")
    end
    W.run(10)
end

return W
