--@ A server in memory for the tests: threads, a clock, players who are saved now and then, and the tables of the bank.
--@ W.crash() ends everything that is not in the tables, W.boot() starts the resource again on what is left

local W = {}
_G.W = W

local realTime, realDate = os.time, os.date
local threads, nowMs, tick = {}, 0, 0
local M

--@ Threads and time

os.time = function(t)
    if t then
        return realTime(t)
    end
    return W.epoch + nowMs // 1000
end
W.epoch = realTime({ year = 2026, month = 12, day = 24, hour = 12 })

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
        tick = tick + 1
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
    W.users, W.accounts, W.moves, W.history, W.people, W.places = {}, {}, {}, {}, {}, {}
    W.members, W.grades, W.deeds = {}, {}, {}
    W.envelopes, W.parts = {}, {}
    W.approvals, W.payrolls, W.wages, W.schedules = {}, {}, {}, {}
    W.favorites, W.slips = {}, {}
    W.nextId = 1
    W.steps, W.crashAt, W.failAt, W.failHow = 0, nil, nil, nil
    W.errors = {}
    W.players, W.leaving = {}, {}
    threads = {}
end

--@ Every place where the power can go: before something is written and after it. failAt makes the database say that it did not work,
--@ failHow = "after" does that although it was written
local function step(write)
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

--@ Players. What they have is in memory, saving writes the money and the marks together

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

function W.character(identifier, cash, bank)
    W.users[identifier] = { cash = cash, bank = bank, marks = {} }
end

local function save(identifier, live)
    W.users[identifier] = { cash = live.cash, bank = live.bank, marks = copy(live.marks), job = live.job, grade = live.grade, meta = copy(live.meta) }
end

function W.enter(playerId, identifier)
    local row = W.users[identifier]
    W.players[playerId] = {
        source = playerId, identifier = identifier, cash = row.cash, bank = row.bank, marks = copy(row.marks),
        coords = vector3(0.0, 0.0, 0.0), job = row.job or "none", grade = row.grade or 0, items = {}, meta = copy(row.meta or {}),
    }
    W.fire("esx:playerLoaded", playerId)
end

--@ unsaved = true: the server could not save them
function W.quit(playerId, unsaved)
    local live = W.players[playerId]
    W.fire("esx:playerDropped", playerId)
    W.players[playerId] = nil
    if not unsaved then
        save(live.identifier, live)
    end
end

--@ The player is gone, but the core is still trying to save them. W.landed writes it
function W.slowQuit(playerId)
    local live = W.players[playerId]
    W.leaving[live.identifier] = live
    W.fire("esx:playerDropped", playerId)
    W.players[playerId] = nil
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

--@ Events other scripts can hear. W.cancels makes them say that they show it themselves
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.fire(name, ...)
end
function WasEventCanceled()
    return W.cancels == true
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
    return "raven_banking"
end
--@ Like the game: only known until the export waits for the first time
function GetInvokingResource()
    return W.exporting == W.turn and W.invoking or nil
end
function GetResourceState(name)
    return W.running[name] and "started" or "missing"
end
function Player(id)
    return { state = { isDead = W.players[id] and W.players[id].dead } }
end
function IsPlayerAceAllowed(id, ace)
    return W.aces[id] == ace
end
--@ Another job, like the core does it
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
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.duty }
    local function key(cash)
        return cash and "cash" or "bank"
    end
    local function change(cash, amount, reason)
        live[key(cash)] = live[key(cash)] + amount
        W.fire(amount < 0 and "esx:removeAccountMoney" or "esx:addAccountMoney", live.source, cash and "money" or "bank", math.abs(amount), reason)
        return true
    end
    function self.name()
        return live.name or ("%s Berg"):format(live.identifier)
    end
    function self.money(cash)
        return live[key(cash)]
    end
    function self.take(cash, amount, reason)
        if W.refuse == "take" then
            return false
        end
        return change(cash, -amount, reason)
    end
    function self.give(cash, amount, reason)
        if W.refuse == "give" then
            return false
        end
        return change(cash, amount, reason)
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
    function Config.FrameworkMain(id)
        return W.players[id] and W.players[id].bank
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
    function Config.FrameworkGrades(job)
        if job == "police" or job == "ambulance" or job == "council" or job == "mechanic" then
            local out = {}
            for grade = 0, 4 do
                out[#out + 1] = { grade = grade, label = "Grade " .. grade }
            end
            return out
        end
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
    --@ salary_test.lua puts the module of the core here
    function Config.FrameworkPaychecks()
        return true
    end
    function Config.FrameworkPaid() end
    function Config.FrameworkAllowed()
        return W.allowed ~= false
    end
    function Config.FrameworkHas(id, items)
        for _, name in ipairs(items) do
            if (W.players[id].items[name] or 0) > 0 then
                return true
            end
        end
        return false
    end
    function Config.FrameworkCount(id, item)
        return W.players[id].items[item] or 0
    end
    function Config.FrameworkGiveItem(id, item)
        if W.full then
            return false
        end
        W.players[id].items[item] = (W.players[id].items[item] or 0) + 1
        return true
    end
    function Config.FrameworkUsable(item, run)
        if W.noItem then
            return false
        end
        W.usable[item] = run
        return true
    end
    function Config.FrameworkEvent(name, run)
        W.events[name] = function(playerId, ...)
            local args = table.pack(...)
            CreateThread(function()
                run(playerId, table.unpack(args, 1, args.n))
            end)
        end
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
        W.said[#W.said + 1] = { to = id, key = key, kind = kind, args = { ... } }
    end
    function Config.FrameworkTrace(number, cash, amount)
        W.traced[#W.traced + 1] = { number, cash, amount }
    end
    function Config.FrameworkLog(title)
        W.logs[#W.logs + 1] = title
    end
end

--@ The tables. The functions do what the queries of config.database.lua do

local function find(list, field, value)
    for _, row in pairs(list) do
        if row[field] == value then
            return row
        end
    end
end

local function person(identifier)
    return find(W.people, "identifier", identifier)
end

local function record(account, id, kind, amount, after, move, other)
    W.history[#W.history + 1] = {
        account = account, id = id, kind = kind, amount = amount, after = after, uid = move.uid, other = other, channel = move.channel or 0, place = move.place or "",
        x = move.x or 0, y = move.y or 0, note = move.note or "", move = move.id,
    }
end

--@ A transaction: true when it was written, false when it was not or nobody knows
local function try(write)
    local ok, result = pcall(step, write)
    return ok and result ~= false
end

function W.database()
    function Config.DatabaseReady(run)
        CreateThread(run)
    end
    function Config.DatabaseCreate() end
    function Config.DatabaseUpgrade() end
    function Config.DatabaseLast()
        local last = 0
        for _, list in ipairs({ W.moves, W.history, W.deeds, W.envelopes, W.approvals, W.payrolls, W.schedules }) do
            for _, row in pairs(list) do
                last = math.max(last, row.id)
            end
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
            if not person(identifier) then
                W.people[#W.people + 1] = { uid = #W.people + 1, identifier = identifier, name = name }
            end
        end)
        return copy(person(identifier))
    end
    function Config.DatabaseNamePerson(uid, name)
        W.people[uid].name = name
    end
    function Config.DatabasePersonOf(uid)
        return step(function()
            return copy(W.people[uid])
        end)
    end
    function Config.DatabasePrivacy(uid, asks, envelope)
        step(function()
            W.people[uid].ask, W.people[uid].envelope = asks, envelope
        end)
    end
    function Config.DatabaseKnown(who, other)
        return step(function()
            for _, row in ipairs(W.history) do
                local a, o = find(W.accounts, "id", row.account), row.other and find(W.accounts, "id", row.other)
                if o and a.owner == who.identifier and o.owner == other.identifier and row.uid == who.uid and row.kind == M.KIND.transfer and row.amount < 0 then
                    return true
                end
            end
            for _, row in ipairs(W.favorites) do
                if row.uid == who.uid and find(W.accounts, "id", row.account).owner == other.identifier then
                    return true
                end
            end
            local function inside(account, one)
                if account.owner == one.identifier then
                    return true
                end
                for _, row in ipairs(W.members) do
                    if row.account == account.id and row.uid == one.uid and row.state == BankRights.MEMBER then
                        return true
                    end
                end
                return false
            end
            for _, account in ipairs(W.accounts) do
                if account.state == M.OPEN and inside(account, who) and inside(account, other) then
                    return true
                end
            end
            return false
        end)
    end
    function Config.DatabaseFavorites(uid)
        return step(function()
            local out = {}
            for _, row in ipairs(W.favorites) do
                local account = find(W.accounts, "id", row.account)
                if row.uid == uid and account.state == M.OPEN then
                    out[#out + 1] = {
                        number = account.number, owner = account.owner, title = account.name, person = person(account.owner) and person(account.owner).name, name = row.name, nameless = row.nameless,
                    }
                end
            end
            return out
        end)
    end
    local function pinned(uid, account)
        for i, row in ipairs(W.favorites) do
            if row.uid == uid and row.account == account then
                return row, i
            end
        end
    end
    function Config.DatabaseSetFavorite(uid, account, name, nameless, at)
        step(function()
            local row = pinned(uid, account)
            if row then
                row.name, row.nameless = name, row.nameless and nameless
            else
                W.favorites[#W.favorites + 1] = { uid = uid, account = account, name = name, nameless = nameless, at = at }
            end
        end)
    end
    function Config.DatabaseDropFavorite(uid, account)
        step(function()
            local _, place = pinned(uid, account)
            table.remove(W.favorites, place)
        end)
    end
    local function slipsOf(uid)
        local out = {}
        for _, row in ipairs(W.slips) do
            if row.uid == uid and row.made > 0 then
                out[#out + 1] = row
            end
        end
        table.sort(out, function(a, b)
            return a.at > b.at or a.at == b.at and a.id > b.id
        end)
        return out
    end
    local function dropSlip(id)
        for i, row in ipairs(W.slips) do
            if row.id == id then
                table.remove(W.slips, i)
                return
            end
        end
    end
    function Config.DatabaseAddSlip(uid, row, at)
        return step(function()
            W.lastSlip = (W.lastSlip or 0) + 1
            W.slips[#W.slips + 1] = { id = W.lastSlip, uid = uid, row = row, made = 0, at = at }
            return W.lastSlip
        end)
    end
    function Config.DatabaseHandSlip(id, at)
        step(function()
            find(W.slips, "id", id).made = at
        end)
    end
    function Config.DatabaseDropSlip(id)
        step(function()
            dropSlip(id)
        end)
    end
    function Config.DatabaseSlips(uid, since, most)
        return step(function()
            local out = {}
            for _, row in ipairs(slipsOf(uid)) do
                if row.made > since and #out < most then
                    out[#out + 1] = row.row
                end
            end
            return out
        end)
    end
    function Config.DatabaseGiveSlips(from, to, count, at)
        step(function()
            for i, row in ipairs(slipsOf(from)) do
                if i <= count then
                    row.uid, row.at = to, at
                end
            end
        end)
    end
    function Config.DatabaseTrimSlips(uid, most)
        step(function()
            for i, row in ipairs(slipsOf(uid)) do
                if i > most then
                    dropSlip(row.id)
                end
            end
        end)
    end
    function Config.DatabaseCleanSlips()
        return 0
    end
    function Config.DatabaseMarks(identifier)
        return step(function()
            return W.users[identifier] and copy(W.users[identifier].marks)
        end)
    end
    function Config.DatabaseNoted(identifier, since)
        return step(function()
            local meta = W.users[identifier] and W.users[identifier].meta or {}
            for _, open in ipairs(meta.paycheck and meta.paycheck.open or {}) do
                if open.since == since then
                    return true
                end
            end
            return "no"
        end) == true
    end
    function Config.DatabaseKnows(identifier)
        return W.users[identifier] ~= nil
    end
    function Config.DatabaseAccounts(owner)
        return step(function()
            local out = {}
            for _, row in ipairs(W.accounts) do
                if row.owner == owner and row.state == M.OPEN then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseAccount(number)
        return step(function()
            local row = copy(find(W.accounts, "number", number))
            if row and row.state == M.OPEN then
                local who = person(row.owner)
                row.uid, row.person = who and who.uid, who and who.name
                return row
            end
        end)
    end
    local function forStaff(row)
        row = copy(row)
        local who = person(row.owner)
        row.uid, row.person, row.created = who and who.uid, who and who.name, row.created or os.time()
        return row
    end
    function Config.DatabaseSeen(number)
        return step(function()
            local row = find(W.accounts, "number", number)
            return row and row.state ~= M.PENDING and forStaff(row) or nil
        end)
    end
    function Config.DatabaseFind(want, kinds, most)
        return step(function()
            local out, known = {}, {}
            for _, kind in ipairs(kinds) do
                known[kind] = true
            end
            local function has(text, part)
                return text and text:lower():find(part:lower(), 1, true) ~= nil
            end
            for _, plain in ipairs(W.accounts) do
                local row = forStaff(plain)
                local fits = not want and row.frozen > 0 and row.state == M.OPEN
                if want then
                    fits = has(row.person, want.text) or has(row.name, want.text) or row.owner == want.text or want.owner == row.owner
                        or want.digits and has(tostring(row.number), want.digits)
                    for _, owner in ipairs(want.owners or {}) do
                        fits = fits or row.owner == owner
                    end
                end
                if fits and known[row.kind] and row.state ~= M.PENDING then
                    row.first = want and (row.number == want.number and 2 or row.owner == (want.owner or want.text) and 1) or 0
                    out[#out + 1] = row
                end
            end
            table.sort(out, function(a, b)
                if a.first ~= b.first then
                    return a.first > b.first
                end
                return a.id < b.id
            end)
            for i = most + 1, #out do
                out[i] = nil
            end
            return out
        end)
    end
    function Config.DatabaseMoney(identifiers)
        return step(function()
            local out = {}
            for _, identifier in ipairs(identifiers) do
                out[identifier] = W.users[identifier] and W.users[identifier].bank
            end
            return out
        end)
    end
    function Config.DatabaseAccountOf(id)
        return step(function()
            local row = find(W.accounts, "id", id)
            return row and row.state == M.OPEN and copy(row) or nil
        end)
    end
    function Config.DatabaseOwnerOf(id)
        local row = step(function()
            return copy(find(W.accounts, "id", id))
        end)
        if row then
            return row.owner, row.asker
        end
    end
    function Config.DatabaseOfKind(kind, after, most)
        return step(function()
            local out = {}
            for _, row in ipairs(W.accounts) do
                if row.kind == kind and row.id > after and row.state == M.OPEN and #out < most then
                    out[#out + 1] = forStaff(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseRows(ids)
        return step(function()
            local out = {}
            for _, row in ipairs(W.history) do
                for _, id in pairs(ids) do
                    if row.id == id then
                        local line, a = copy(row), find(W.accounts, "id", row.account)
                        local other, who = row.other and find(W.accounts, "id", row.other), row.uid and W.people[row.uid]
                        line.account_id, line.account, line.account_kind, line.account_name, line.holder = a.id, a.number, a.kind, a.name or "", a.owner
                        line.holder_person, line.who = person(a.owner) and person(a.owner).name, who and who.name
                        local move = row.move and W.moves[row.move]
                        line.fee = move and row.amount < 0 and row.kind == move.kind and move.amount > 0 and move.fee or 0
                        line.number, line.owner, line.title = other and other.number, other and other.owner, other and other.name
                        line.person = other and person(other.owner) and person(other.owner).name
                        out[#out + 1] = line
                    end
                end
            end
            return out
        end)
    end
    function Config.DatabaseRowOf(account, move)
        return step(function()
            local found
            for _, row in ipairs(W.history) do
                if row.account == account and row.move == move and (not found or row.id < found) then
                    found = row.id
                end
            end
            return found
        end)
    end
    local function part(id, place)
        for _, row in ipairs(W.parts) do
            if row.envelope == id and row.place == place then
                return row
            end
        end
    end
    function Config.DatabaseAddEnvelope(envelope, parts)
        return try(function()
            assert(not envelope.ref or not find(W.envelopes, "ref", envelope.ref), "the reference is taken")
            local row = copy(envelope)
            row.state, row.wish, row.design, row.own, row.random = BankEnvelope.NEW, row.wish or "", row.design or "", row.own == true, row.random == true
            W.envelopes[row.id] = row
            for i, amount in ipairs(parts) do
                W.parts[#W.parts + 1] = { envelope = row.id, place = i, amount = amount, state = 0, at = 0 }
            end
        end)
    end
    function Config.DatabaseEnvelope(id)
        return step(function()
            local row = copy(W.envelopes[id])
            if row then
                row.person = W.people[row.uid].name
            end
            return row
        end)
    end
    function Config.DatabaseEnvelopeOf(ref)
        return step(function()
            return copy(find(W.envelopes, "ref", ref))
        end)
    end
    function Config.DatabaseEnvelopeState(id, state)
        step(function()
            W.envelopes[id].state = state
        end)
    end
    function Config.DatabaseDropEnvelope(id)
        step(function()
            if W.envelopes[id] and W.envelopes[id].state == BankEnvelope.NEW then
                W.envelopes[id] = nil
                for i = #W.parts, 1, -1 do
                    if W.parts[i].envelope == id then
                        table.remove(W.parts, i)
                    end
                end
            end
        end)
    end
    function Config.DatabaseCountEnvelopes(uid, from)
        return step(function()
            local count = 0
            for id, row in pairs(W.envelopes) do
                count = count + (row.uid == uid and id >= from and 1 or 0)
            end
            return count
        end)
    end
    function Config.DatabaseParts(id)
        return step(function()
            local out = {}
            for _, row in ipairs(W.parts) do
                if row.envelope == id then
                    local line = copy(row)
                    line.person = row.uid and W.people[row.uid].name
                    out[#out + 1] = line
                end
            end
            return out
        end)
    end
    function Config.DatabaseTakePart(id, place, uid, at)
        return step(function()
            for _, row in ipairs(W.parts) do
                assert(row.envelope ~= id or row.uid ~= uid, "twice")
            end
            local row = part(id, place)
            if row.state ~= BankEnvelope.FREE then
                return false
            end
            row.state, row.uid, row.at = BankEnvelope.TAKEN, uid, at
            return true
        end)
    end
    function Config.DatabasePaidPart(id, place)
        step(function()
            part(id, place).state = BankEnvelope.PAID
        end)
    end
    function Config.DatabaseWaitingEnvelopes(now)
        return step(function()
            local out, seen = {}, {}
            for id, row in pairs(W.envelopes) do
                seen[id] = row.state == BankEnvelope.NEW or row.state == BankEnvelope.BACK or row.state == BankEnvelope.OPEN and row.till <= now or nil
            end
            for _, row in ipairs(W.parts) do
                seen[row.envelope] = seen[row.envelope] or row.state == BankEnvelope.TAKEN or nil
            end
            for id in pairs(seen) do
                out[#out + 1] = id
            end
            table.sort(out)
            return out
        end)
    end
    function Config.DatabaseCleanEnvelopes()
        return 0
    end
    function Config.DatabaseMain(owner)
        return step(function()
            for _, row in ipairs(W.accounts) do
                if row.owner == owner and row.kind == "main" then
                    return copy(row)
                end
            end
        end)
    end
    function Config.DatabaseNumber(number)
        return step(function()
            return copy(find(W.accounts, "number", number))
        end)
    end
    function Config.DatabaseCountAccounts(owner, kind)
        return step(function()
            local count = 0
            for _, row in ipairs(W.accounts) do
                count = count + (row.owner == owner and row.kind == kind and row.state ~= M.CLOSED and 1 or 0)
            end
            return count
        end)
    end
    function Config.DatabaseAddAccount(account)
        return step(function()
            assert(not find(W.accounts, "number", account.number), "taken")
            local row = copy(account)
            row.id, row.balance, row.created = W.nextId, 0, os.time()
            W.nextId = W.nextId + 1
            W.accounts[#W.accounts + 1] = row
            return row.id
        end)
    end
    function Config.DatabaseSettings(id, name, color, notice)
        step(function()
            local row = find(W.accounts, "id", id)
            row.name, row.color, row.notice = name, color, notice
        end)
    end
    function Config.DatabaseGoal(id, goal)
        step(function()
            find(W.accounts, "id", id).goal = goal
        end)
    end
    function Config.DatabaseFreeze(id, at, reason)
        step(function()
            local row = find(W.accounts, "id", id)
            row.frozen, row.reason = at, reason or ""
        end)
    end
    function Config.DatabaseAsk(id, uid, at)
        step(function()
            local row = find(W.accounts, "id", id)
            row.asker, row.asked = uid, at
        end)
    end

    local function memberRow(account, uid)
        for i, row in ipairs(W.members) do
            if row.account == account and row.uid == uid then
                return row, i
            end
        end
    end
    local function reached(row, who)
        row = copy(row)
        local owner = person(row.owner)
        row.uid, row.person = owner and owner.uid, owner and owner.name
        row.member = copy(memberRow(row.id, who.uid))
        for _, grade in ipairs(W.grades) do
            if grade.account == row.id and grade.grade == who.grade and row.owner == who.jobOwner then
                row.grade = copy(grade)
            end
        end
        return row
    end
    function Config.DatabaseReach(who, gangs)
        return step(function()
            local out, theirs = {}, {}
            for _, owner in ipairs(gangs) do
                theirs[owner] = true
            end
            for _, row in ipairs(W.accounts) do
                local member = memberRow(row.id, who.uid)
                if row.state == M.OPEN and (row.owner == who.identifier or row.owner == who.jobOwner or theirs[row.owner] or member and member.state == BankRights.MEMBER) then
                    out[#out + 1] = reached(row, who)
                end
            end
            return out
        end)
    end
    function Config.DatabaseAccess(number, who)
        return step(function()
            local row = find(W.accounts, "number", number)
            return row and row.state == M.OPEN and reached(row, who) or nil
        end)
    end
    function Config.DatabaseMembers(account)
        return step(function()
            local out = {}
            for _, row in ipairs(W.members) do
                if row.account == account then
                    local line = copy(row)
                    line.identifier, line.person = W.people[row.uid].identifier, W.people[row.uid].name
                    out[#out + 1] = line
                end
            end
            table.sort(out, function(a, b)
                return a.state < b.state or a.state == b.state and a.uid < b.uid
            end)
            return out
        end)
    end
    function Config.DatabaseMember(account, uid)
        return step(function()
            return copy((memberRow(account, uid)))
        end)
    end
    function Config.DatabaseSetMember(account, row)
        step(function()
            local _, place = memberRow(account, row.uid)
            W.members[place or #W.members + 1] = {
                account = account, uid = row.uid, state = row.state, rights = row.rights, once = row.once or 0, day = row.day or 0, till = row.till or 0,
                bound = row.bound == true, giver = row.giver or 0, since = row.since,
            }
        end)
    end
    function Config.DatabaseRemoveMember(account, uid)
        return step(function()
            local _, place = memberRow(account, uid)
            if place then
                table.remove(W.members, place)
            end
            return place ~= nil
        end)
    end
    function Config.DatabaseInvites(uid, since)
        return step(function()
            local out = {}
            for _, row in ipairs(W.members) do
                local account = find(W.accounts, "id", row.account)
                if row.uid == uid and row.state == BankRights.INVITED and row.since > since and account.state == M.OPEN then
                    local line = copy(account)
                    line.person, line.rights, line.since = person(account.owner) and person(account.owner).name, row.rights, row.since
                    out[#out + 1] = line
                end
            end
            return out
        end)
    end
    function Config.DatabaseCountJoined(identifier, uid, kind)
        return step(function()
            local count = 0
            for _, row in ipairs(W.accounts) do
                local member = memberRow(row.id, uid)
                if row.kind == kind and row.state ~= M.CLOSED and (row.owner == identifier or member and member.state == BankRights.MEMBER) then
                    count = count + 1
                end
            end
            return count
        end)
    end
    local function without(list, keep)
        local out = {}
        for _, row in ipairs(list) do
            if keep(row) then
                out[#out + 1] = row
            end
        end
        return out
    end
    function Config.DatabaseUnbind(uid, jobOwner)
        step(function()
            W.members = without(W.members, function(row)
                return row.uid ~= uid or not row.bound or find(W.accounts, "id", row.account).owner == jobOwner
            end)
        end)
    end
    function Config.DatabaseForget(account)
        step(function()
            local function other(row)
                return row.account ~= account
            end
            W.members, W.grades, W.favorites = without(W.members, other), without(W.grades, other), without(W.favorites, other)
        end)
    end
    function Config.DatabaseHandOver(id, from, to)
        return step(function()
            local row = find(W.accounts, "id", id)
            row.owner, row.asker, row.asked = to.identifier, 0, 0
            local _, place = memberRow(id, to.uid)
            table.remove(W.members, place)
            W.members[#W.members + 1] = {
                account = id, uid = from.uid, state = BankRights.MEMBER, rights = BankRights.ALL, once = 0, day = 0, till = 0, bound = false, giver = to.uid, since = os.time(),
            }
            return true
        end)
    end
    function Config.DatabaseGrades(account)
        return copy(without(W.grades, function(row)
            return row.account == account
        end))
    end
    function Config.DatabaseSetGrade(account, grade, row)
        step(function()
            W.grades = without(W.grades, function(old)
                return old.account ~= account or old.grade ~= grade
            end)
            W.grades[#W.grades + 1] = { account = account, grade = grade, rights = row.rights, once = row.once or 0, day = row.day or 0 }
        end)
    end
    function Config.DatabaseAddLog(account, entry)
        step(function()
            W.deeds[#W.deeds + 1] = { account = account, id = entry.id, kind = entry.kind, uid = entry.uid or 0, about = entry.person or 0, rights = entry.rights or 0, text = entry.text or "" }
        end)
    end
    function Config.DatabaseLogs(account, count)
        local out = {}
        for i = #W.deeds, 1, -1 do
            local row = copy(W.deeds[i])
            if row.account == account and #out < count then
                row.who, row.person = W.people[row.uid] and W.people[row.uid].name, W.people[row.about] and W.people[row.about].name
                out[#out + 1] = row
            end
        end
        return out
    end
    function Config.DatabaseShares(account, from)
        local out = {}
        for _, row in ipairs(W.history) do
            if row.account == account and row.id >= from and row.uid then
                local share = out[row.uid] or { into = 0, out = 0, person = W.people[row.uid].name }
                share.into, share.out = share.into + math.max(0, row.amount), share.out + math.max(0, -row.amount)
                out[row.uid] = share
            end
        end
        return out
    end
    local function owed(by, account, value)
        local sum = 0
        for _, wage in ipairs(W.wages) do
            local row = W.payrolls[wage.payroll]
            sum = sum + (row and wage.state == BankOffice.UNPAID and row.state == BankOffice.ON and row.account == account and row[by] == value and row.amount or 0)
        end
        return sum
    end
    function Config.DatabaseTook(account, uid, from)
        local sum = owed("uid", account, uid)
        for _, row in ipairs(W.history) do
            if row.account == account and row.id >= from and row.uid == uid and row.amount < 0 and row.kind ~= M.KIND.fee then
                sum = sum - row.amount
            end
        end
        return sum
    end
    function Config.DatabaseComing(id)
        for _, move in pairs(W.moves) do
            if move.target == id and move.state == M.BEGUN then
                return true
            end
        end
        return false
    end
    local function begun(id)
        for _, move in pairs(W.moves) do
            if move.target == id and move.state == M.BEGUN then
                return true
            end
        end
        return false
    end
    local function usable(id)
        local row = find(W.accounts, "id", id)
        return row ~= nil and row.state ~= M.CLOSED
    end
    local function drop(row)
        for i, other in ipairs(W.accounts) do
            if other == row then
                table.remove(W.accounts, i)
                return
            end
        end
    end
    function Config.DatabaseClose(id)
        return step(function()
            local row = find(W.accounts, "id", id)
            if row.state ~= M.OPEN or row.balance ~= 0 or begun(id) then
                return false
            end
            row.state = M.CLOSED
            return true
        end)
    end
    function Config.DatabaseDropPending(id, before)
        step(function()
            for _, row in ipairs(copy(W.accounts)) do
                if row.state == M.PENDING and (id and row.id == id or not id and row.created < before) and not begun(row.id) then
                    drop(find(W.accounts, "id", row.id))
                end
            end
        end)
    end

    local function put(move, state)
        assert(not W.moves[move.id], "the number is taken")
        assert(not move.ref or not find(W.moves, "ref", move.ref), "the reference is taken")
        local row = copy(move)
        row.state, row.whole = state, nil
        W.moves[move.id] = row
        return row
    end
    local function credit(row)
        local target = find(W.accounts, "id", row.target)
        target.balance = target.balance + row.amount
        if target.state == M.PENDING then
            target.state = M.OPEN
        end
        return target
    end

    function Config.DatabaseBegin(move)
        return step(function()
            local target = move.target and find(W.accounts, "id", move.target)
            if move.target and (not target or target.state == M.CLOSED) then
                return false
            end
            put(move, M.BEGUN)
            return true
        end)
    end
    function Config.DatabaseSend(move, stamps)
        return try(function()
            local inside = move.target and not move.payee
            local source, target = move.source and find(W.accounts, "id", move.source), inside and find(W.accounts, "id", move.target)
            local whole = move.amount + move.fee
            if move.source and (not source or source.state ~= M.OPEN or source.balance < whole or move.whole and (source.balance ~= move.amount or begun(source.id))) then
                return
            end
            if inside and (not target or target.state ~= M.OPEN) then
                return
            end
            local row = put(move, move.payee and M.OWED or M.DONE)
            if source then
                source.balance = source.balance - whole
                record(source.id, stamps.source, move.kind, -move.amount, source.balance + move.fee, move, move.target)
                if move.fee > 0 then
                    record(source.id, stamps.fee, M.KIND.fee, -move.fee, source.balance, move, move.target)
                end
                if move.whole and source.balance == 0 then
                    source.state = M.CLOSED
                end
            end
            if inside then
                record(credit(row).id, stamps.target, move.kind, move.amount, target.balance, move, move.source)
            end
        end)
    end
    function Config.DatabaseTaken(move, stamps, after)
        return try(function()
            local row = W.moves[move.id]
            if not row or row.state ~= M.BEGUN or row.target and not usable(row.target) then
                return
            end
            if row.source and not row.payer_cash then
                if row.amount > 0 then
                    record(row.source, stamps.source, row.kind, -row.amount, after and after + row.fee, row, row.target)
                end
                if row.fee > 0 then
                    record(row.source, stamps.fee, row.amount > 0 and M.KIND.fee or row.kind, -row.fee, after, row, row.target)
                end
            end
            if row.target and not row.payee then
                local target = credit(row)
                if row.amount > 0 then
                    record(target.id, stamps.target, row.kind, row.amount, target.balance, row, row.source)
                end
            end
            row.state = row.payee and M.OWED or M.DONE
        end)
    end
    function Config.DatabaseGiven(move, stamps, after)
        return try(function()
            local row = W.moves[move.id]
            if not row or row.state ~= M.OWED then
                return
            end
            if row.target and not row.payee_cash then
                record(row.target, stamps.target, row.kind, row.amount, after, row, row.source)
            end
            row.state = M.DONE
        end)
    end
    function Config.DatabaseCancel(id)
        return try(function()
            local row = W.moves[id]
            if row and row.state == M.BEGUN then
                row.state, row.ref = M.CANCELLED, nil
                local target = row.target and find(W.accounts, "id", row.target)
                if target and target.state == M.PENDING then
                    drop(target)
                end
            end
        end)
    end
    function Config.DatabaseReturn(id)
        return step(function()
            local row = W.moves[id]
            if not row or row.state ~= M.BEGUN or usable(row.target) then
                return false
            end
            row.state, row.payee, row.payee_cash, row.amount, row.fee, row.target = M.OWED, row.payer, row.payer_cash, row.amount + row.fee, 0, row.source
            return true
        end)
    end
    function Config.DatabaseMove(id)
        return step(function()
            return copy(W.moves[id])
        end)
    end
    function Config.DatabaseMoveOf(ref)
        return step(function()
            return copy(find(W.moves, "ref", ref))
        end)
    end
    function Config.DatabaseUnfinishedOf(uid)
        return step(function()
            local out = {}
            for id, row in pairs(W.moves) do
                if row.payer == uid and row.state == M.BEGUN or row.payee == uid and row.state == M.OWED then
                    out[#out + 1] = id
                end
            end
            table.sort(out)
            return out
        end)
    end
    function Config.DatabaseUnfinished(before)
        return step(function()
            local out = {}
            for id, row in pairs(W.moves) do
                if row.state == M.BEGUN and id < before then
                    out[#out + 1] = id
                end
            end
            table.sort(out)
            return out
        end)
    end
    function Config.DatabaseWriteHistory(rows)
        step(function()
            for _, r in ipairs(rows) do
                local there = false
                for _, row in ipairs(W.history) do
                    there = there or row.account == r[1] and row.id == r[2]
                end
                if not there then
                    W.history[#W.history + 1] = {
                        account = r[1], id = r[2], kind = r[3], amount = r[4], after = r[5], uid = r[6] ~= 0 and r[6] or nil, other = r[7] ~= 0 and r[7] or nil,
                        channel = r[8], place = r[9], x = r[10], y = r[11], note = r[12],
                    }
                end
            end
        end)
    end
    function Config.DatabaseHistory(account, before, count, uid)
        return step(function()
            local out = {}
            for _, row in ipairs(W.history) do
                if row.account == account and row.id < (before or math.maxinteger) and (not uid or row.uid == uid) then
                    local line = copy(row)
                    local other, who = row.other and find(W.accounts, "id", row.other), row.uid and W.people[row.uid]
                    line.number, line.owner, line.who = other and other.number, other and other.owner, who and who.name
                    line.person, line.title = other and person(other.owner) and person(other.owner).name, other and other.name
                    out[#out + 1] = line
                end
            end
            table.sort(out, function(a, b)
                return a.id > b.id
            end)
            return { table.unpack(out, 1, count) }
        end)
    end
    function Config.DatabaseDays(account, from, to, long)
        local days, out = {}, {}
        for _, row in ipairs(W.history) do
            if row.account == account and row.id >= from and row.id <= to then
                local day = (row.id - from) // long
                days[day] = days[day] or { 0, 0 }
                days[day][1], days[day][2] = days[day][1] + math.max(0, row.amount), days[day][2] + math.max(0, -row.amount)
            end
        end
        for day = 0, 100 do
            if days[day] then
                table.move({ day, days[day][1], days[day][2] }, 1, 3, #out + 1, out)
            end
        end
        return out
    end
    function Config.DatabaseUsed(account, kind, channel, from)
        local sum = kind == M.KIND.transfer and owed("channel", account, channel) or 0
        for _, row in ipairs(W.history) do
            if row.account == account and row.id >= from and (row.kind == kind or kind == M.KIND.transfer and (row.kind == M.KIND.envelope or row.kind == M.KIND.wage)) and row.channel == channel and (row.amount < 0 or kind == M.KIND.deposit) then
                sum = sum + math.abs(row.amount)
            end
        end
        return sum
    end
    function Config.DatabaseRecent(accounts, owner, most)
        local out, seen = {}, {}
        for i = #W.history, 1, -1 do
            local row = W.history[i]
            for _, id in ipairs(accounts) do
                local other = row.account == id and row.kind == M.KIND.transfer and row.amount < 0 and row.other and find(W.accounts, "id", row.other)
                if other and other.owner ~= owner and not seen[other.id] and #out < most then
                    seen[other.id] = true
                    out[#out + 1] = { number = other.number, owner = other.owner, title = other.name, person = person(other.owner) and person(other.owner).name }
                end
            end
        end
        return out
    end
    function Config.DatabaseCleanHistory()
        return 0
    end
    function Config.DatabaseCleanMoves()
        return 0
    end
    function Config.DatabaseCleanLog()
        return 0
    end
    function Config.DatabaseCleanMembers() end
    function Config.DatabaseWrong()
        return {}, nil
    end
    function Config.DatabasePlaces()
        return copy(W.places)
    end
    function Config.DatabaseAddPlace(place, x, y, z, _, heading, model)
        return step(function()
            W.lastPlace = (W.lastPlace or 0) + 1
            W.places[#W.places + 1] = { id = W.lastPlace, place = place, x = x, y = y, z = z, heading = heading or 0, model = model or "" }
            return W.lastPlace
        end)
    end
    function Config.DatabaseRemovePlace(id)
        return step(function()
            for i, row in ipairs(W.places) do
                if row.id == id then
                    table.remove(W.places, i)
                    return true
                end
            end
            return false
        end)
    end

    function Config.DatabasePin(id)
        return step(function()
            local row = find(W.accounts, "id", id)
            return row and { pin = row.pin or "", tries = row.tries or 0, locked = row.locked or 0 }
        end)
    end
    function Config.DatabaseSavePin(id, pin)
        step(function()
            local row = find(W.accounts, "id", id)
            row.pin, row.coded, row.tries, row.locked = pin, pin ~= "", 0, 0
        end)
    end
    function Config.DatabaseSaveTries(id, tries, locked)
        step(function()
            local row = find(W.accounts, "id", id)
            row.tries, row.locked = tries, locked
        end)
    end

    function Config.DatabaseJobOf(identifier)
        return step(function()
            local row = W.users[identifier]
            return row and { job = row.job or "none", grade = row.grade or 0 }
        end)
    end
    function Config.DatabaseWorkers(job, most)
        local names, out = {}, {}
        for identifier, row in pairs(W.users) do
            if row.job == job then
                names[#names + 1] = identifier
            end
        end
        table.sort(names)
        for i = 1, math.min(most, #names) do
            out[i] = { uid = Config.DatabaseAddPerson(names[i], "").uid, identifier = names[i] }
        end
        return out
    end

    local O <const> = BankOffice
    local function goal(line, target)
        local to = find(W.accounts, "number", target)
        line.to_kind, line.to_owner, line.to_name, line.to_person = to and to.kind, to and to.owner, to and to.name, to and person(to.owner) and person(to.owner).name
        return line
    end
    function Config.DatabaseAddApproval(row)
        step(function()
            assert(not row.ref or not find(W.approvals, "ref", row.ref), "the reference is taken")
            local line = copy(row)
            line.state, line.target, line.about, line.note, line.channel, line.place, line.judge = O.WAITING, row.target or 0, row.about or 0, row.note or "", row.channel or "", row.place or "", 0
            W.approvals[row.id] = line
        end)
    end
    function Config.DatabaseApproval(id)
        return step(function()
            return copy(W.approvals[id])
        end)
    end
    function Config.DatabaseApprovalOf(ref)
        return step(function()
            return copy(find(W.approvals, "ref", ref))
        end)
    end
    function Config.DatabaseApprovals(accounts, now, most)
        return step(function()
            local out = {}
            for _, row in pairs(W.approvals) do
                for _, id in ipairs(accounts) do
                    if row.account == id and row.state == O.WAITING and row.till > now and #out < most then
                        local line = goal(copy(row), row.target)
                        line.number, line.asker = find(W.accounts, "id", id).number, W.people[row.uid].name
                        line.every = W.schedules[row.about] and W.schedules[row.about].every
                        out[#out + 1] = line
                    end
                end
            end
            table.sort(out, function(a, b)
                return a.id < b.id
            end)
            return out
        end)
    end
    function Config.DatabaseCountApprovals(account, uid, now)
        return step(function()
            local count = 0
            for _, row in pairs(W.approvals) do
                count = count + (row.account == account and row.uid == uid and row.state == O.WAITING and row.till > now and 1 or 0)
            end
            return count
        end)
    end
    function Config.DatabaseJudge(id, state, uid)
        return step(function()
            local row = W.approvals[id]
            if row.state ~= O.WAITING then
                return false
            end
            row.state, row.judge = state, uid
            return true
        end)
    end

    function Config.DatabaseAddPayroll(row, people)
        return try(function()
            local line = copy(row)
            line.note = row.note or ""
            W.payrolls[row.id] = line
            for _, uid in ipairs(people) do
                W.wages[#W.wages + 1] = { payroll = row.id, uid = uid, state = O.UNPAID }
            end
        end)
    end
    function Config.DatabasePayroll(id)
        return step(function()
            return copy(W.payrolls[id])
        end)
    end
    function Config.DatabaseWages(id)
        return step(function()
            local out = {}
            for _, row in ipairs(W.wages) do
                if row.payroll == id then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseWage(id, uid, state)
        step(function()
            for _, row in ipairs(W.wages) do
                if row.payroll == id and row.uid == uid then
                    row.state = state
                end
            end
        end)
    end
    local function turn(list, id, from, to)
        return step(function()
            if list[id].state ~= from then
                return false
            end
            list[id].state = to
            return true
        end)
    end
    function Config.DatabasePayrollState(id, from, to)
        return turn(W.payrolls, id, from, to)
    end
    function Config.DatabasePayrolls()
        return step(function()
            local out = {}
            for id, row in pairs(W.payrolls) do
                if row.state == O.ON then
                    out[#out + 1] = id
                end
            end
            table.sort(out)
            return out
        end)
    end

    function Config.DatabaseAddSchedule(row)
        step(function()
            local line = copy(row)
            line.note, line.misses, line.away = row.note or "", 0, 0
            W.schedules[row.id] = line
        end)
    end
    function Config.DatabaseSchedule(id)
        return step(function()
            return copy(W.schedules[id])
        end)
    end
    function Config.DatabaseSchedules(account)
        return step(function()
            local out = {}
            for _, row in pairs(W.schedules) do
                if row.account == account and row.state == O.ON then
                    local line = goal(copy(row), row.target)
                    line.maker = W.people[row.uid].name
                    out[#out + 1] = line
                end
            end
            table.sort(out, function(a, b)
                return a.due < b.due or a.due == b.due and a.id < b.id
            end)
            return out
        end)
    end
    function Config.DatabaseCountSchedules(uid, since)
        return step(function()
            local count = 0
            for _, row in pairs(W.schedules) do
                count = count + (row.uid == uid and (row.state == O.ON or row.state == O.ASKED and row.first > since) and 1 or 0)
            end
            return count
        end)
    end
    function Config.DatabaseSumSchedules(account, uid, before)
        return step(function()
            local sum = 0
            for _, row in pairs(W.schedules) do
                sum = sum + (row.account == account and row.uid == uid and row.state == O.ON and row.due < (before or math.huge) and row.amount or 0)
            end
            return sum
        end)
    end
    function Config.DatabaseDue(now, after, most)
        return step(function()
            local out = {}
            for _, row in pairs(W.schedules) do
                if row.state == O.ON and row.away == 0 and row.due <= now and (row.due > after.due or row.due == after.due and row.id > after.id) then
                    out[#out + 1] = { id = row.id, due = row.due }
                end
            end
            table.sort(out, function(a, b)
                return a.due < b.due or a.due == b.due and a.id < b.id
            end)
            return { table.unpack(out, 1, most) }
        end)
    end
    function Config.DatabaseTurnSchedule(id, was, new)
        return step(function()
            local row = W.schedules[id]
            if row.state ~= O.ON or row.due ~= was then
                return false
            end
            row.state, row.due, row.times, row.misses = new.state, new.due, new.times, new.misses
            return true
        end)
    end
    function Config.DatabaseScheduleState(id, from, to)
        return turn(W.schedules, id, from, to)
    end
    function Config.DatabaseAway(uid, id)
        step(function()
            for _, row in pairs(W.schedules) do
                if id and row.id == id then
                    row.away = 1
                elseif not id and row.uid == uid then
                    row.away = 0
                end
            end
        end)
    end
    function Config.DatabaseCleanOffice()
        return 0
    end
end

--@ How many jobs of the config get an account on this server
function W.agencies()
    local count = 0
    for job in pairs(Config.Accounts.agency.jobs) do
        count = count + (Config.FrameworkGrades(job) and 1 or 0)
    end
    return count
end

--@ All the money there is, on whoever and wherever it is. begun = true counts what is on the way of a player who paid already
function W.total()
    local sum = 0
    for _, row in ipairs(W.accounts) do
        if row.kind ~= "main" then
            sum = sum + row.balance
        end
    end
    local live = {}
    for _, player in pairs(W.players) do
        live[player.identifier] = player
    end
    for identifier, row in pairs(W.users) do
        local now = live[identifier] or row
        sum = sum + now.cash + now.bank
        for id, move in pairs(W.moves) do
            if move.state == M.BEGUN and W.people[move.payer].identifier == identifier and M.has(now.marks, id) then
                sum = sum + move.amount + move.fee
            elseif move.state == M.OWED and W.people[move.payee].identifier == identifier and not M.has(now.marks, M.given(id)) then
                sum = sum + move.amount
            end
        end
    end
    return sum
end

--@ What fees and prices took out of the world
function W.fees()
    local sum = 0
    for _, move in pairs(W.moves) do
        if move.state == M.OWED or move.state == M.DONE then
            sum = sum + move.fee
        end
    end
    return sum
end

--@ Accounts whose rows do not add up
function W.wrong()
    local out = {}
    for _, account in ipairs(W.accounts) do
        if account.kind ~= "main" then
            local sum = 0
            for _, row in ipairs(W.history) do
                sum = sum + (row.account == account.id and row.amount or 0)
            end
            if sum ~= account.balance or account.balance < 0 then
                out[#out + 1] = ("%d has %d, the history says %d"):format(account.number, account.balance, sum)
            end
        end
    end
    return out
end

function W.unfinished()
    local count = 0
    for _, move in pairs(W.moves) do
        count = count + ((move.state == M.BEGUN or move.state == M.OWED) and 1 or 0)
    end
    return count
end

--@ Starts the resource on what the tables have

local FILES <const> = {
    "shared/domain/number", "shared/domain/limits", "shared/domain/move", "shared/domain/office", "shared/domain/wire", "shared/domain/envelope", "shared/domain/features", "shared/domain/rights",
    "shared/domain/book", "shared/domain/search",
}
local SERVER <const> = { "locks", "people", "accounts", "history", "members", "changes", "main_account", "moves", "places", "main", "remote", "bills", "gangs", "envelopes", "pin", "confirm", "goals", "favorites", "privacy", "slips", "approvals", "payroll", "schedules", "salaries", "sharing", "closing", "freeze", "admin", "exports", "clean" }

function W.boot(change)
    handlers, threads = {}, {}
    W.down, W.players, W.leaving = false, {}, {}
    W.events, W.sent, W.said, W.flags, W.logs, W.commands, W.decoys, W.out, W.aces, W.traced = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    W.heard, W.cancels, W.usable, W.noItem, W.full = {}, nil, {}, nil, nil
    W.running = { raven_phone = true }
    W.crashAt, W.failAt, W.failHow, W.failRate, W.refuse, W.noSave, W.steps = nil, nil, nil, nil, nil, nil, 0
    GlobalState = {}
    exports = setmetatable({}, { __call = function(_, name, fn)
        W.out[name] = function(...)
            W.exporting = W.turn
            return fn(...)
        end
    end })
    Config = nil
    load_module("raven_lib/shared/domain/things.lua")
    load_module("raven_lib/shared/domain/row.lua")
    load_module("raven_lib/adapters/hooks.lua")
    load_module("raven_banking/config/config.general.lua")
    load_module("raven_banking/config/config.locale.lua")
    load_module("raven_banking/config/config.events.lua")
    load_module("raven_banking/config/config.features.lua")
    load_module("raven_banking/config/config.rights.lua")
    load_module("raven_banking/config/config.accounts.lua")
    load_module("raven_banking/config/config.channels.lua")
    Config.Places = {
        { name = "atm", channel = "atm", points = { vector3(0.0, 0.0, 0.0), vector3(100.0, 0.0, 0.0) }, models = { "prop_atm_01" } },
        { name = "bank", channel = "branch", label = "The bank", points = vector3(0.0, 0.0, 0.0) },
    }
    if change then
        change(Config)
    end
    for _, file in ipairs(FILES) do
        load_module("raven_banking/" .. file .. ".lua")
    end
    M = BankMove
    W.framework()
    W.database()
    load_module("raven_banking/config/functions/config.functions.server.lua")
    load_module("raven_banking/config/functions/config.gangs.server.lua")
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, file in ipairs(SERVER) do
        load_module("raven_banking/server/" .. file .. ".lua")
    end
    W.run(10)
end

return W
