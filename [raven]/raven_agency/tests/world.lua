--@ A server in memory for the tests: threads, a clock, characters that load and save slowly, the two tables, a bank and a phone.
--@ W.crash() ends everything that is not saved, W.restart() only the resource, W.boot() starts it

local W = {}
_G.W = W

local realTime = os.time
local threads, nowMs = {}, 0

--@ A Friday
W.epoch = realTime({ year = 2026, month = 12, day = 25, hour = 12 })
os.time = function(t)
    return t and realTime(t) or W.epoch + nowMs // 1000
end

function GetGameTimer()
    return nowMs
end

local function resume(thread)
    local ok, wake = coroutine.resume(thread.co)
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

--@ Lets ms pass
function W.run(ms)
    local stop = nowMs + (ms or 0)
    while true do
        local list, nextAt, ran = threads, nil, false
        threads = {}
        for _, thread in ipairs(list) do
            local wake = thread.wake
            if not W.down and (type(wake) == "table" and wake.done or type(wake) == "number" and wake <= nowMs) then
                ran = true
                resume(thread)
            else
                threads[#threads + 1] = thread
                if type(wake) == "number" then
                    nextAt = nextAt and math.min(nextAt, wake) or wake
                end
            end
        end
        if W.down then
            threads = {}
            return
        end
        if not ran and #threads == #list then
            if not nextAt or nextAt > stop then
                nowMs = stop
                return
            end
            nowMs = math.max(nowMs, nextAt)
        end
    end
end

function W.seconds(n)
    W.run(n * 1000)
end

--@ Starts fn in a thread, W.done(job) is what it returned
function W.start(fn, ...)
    local args, job = table.pack(...), {}
    CreateThread(function()
        job.out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    return job
end

function W.call(fn, ...)
    local job = W.start(fn, ...)
    for _ = 1, 2000 do
        W.run(50)
        if job.out or W.down then
            break
        end
    end
    if job.out then
        return table.unpack(job.out, 1, job.out.n)
    end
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

local GRADES <const> = { "Cadet", "Officer", "Sergeant", "Captain", "Chief" }

function W.fresh()
    W.users, W.shifts, W.log = {}, {}, {}
    W.crashAt, W.failAt, W.failHow, W.down, W.dead, W.steps = nil, nil, nil, nil, nil, 0
    W.errors, W.players, W.loading, W.holds, W.late = {}, {}, {}, {}, nil
    W.loadMs, W.saveMs = 40, 40
    W.state = { raven_banking = "started", raven_phone = "started", raven_ambulance = "started" }
    W.jobs = { unemployed = { [0] = "Unemployed" }, police = {}, ambulance = {}, council = {}, taxi = { [0] = "Driver" } }
    for i, label in ipairs(GRADES) do
        W.jobs.police[i - 1], W.jobs.ambulance[i - 1], W.jobs.council[i - 1] = label, label, label
    end
    W.duty = { police = true, ambulance = true }
    W.hooks, W.change, W.slow = nil, nil, nil
    W.pay, W.runs, W.extras, W.counted = {}, {}, {}, {}
    --@ The bank and what the members did survive everything as well
    W.bank, W.work, W.workDown, W.bankDown = { ["job:police"] = 1284500, ["job:ambulance"] = 100000 }, {}, nil, nil
    W.strangers, W.workError = {}, nil
    W.refs = {}
    threads, nowMs = {}, 0
end

--@ Every place where the power can go: before something is written and after it. failAt says that it did not work, failHow = "after" does
--@ that although it was written. W.dead makes everything fail
local function step(write)
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    Wait(W.slow or 1)
    local fails = W.failAt == W.steps
    if W.dead or fails and (W.failHow or "before") == "before" then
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

--@ Characters

function W.character(identifier, options)
    options = options or {}
    W.users[identifier] = { job = options.job or "unemployed", grade = options.grade or 0, items = options.items or {}, meta = {}, onDuty = options.onDuty == true, name = options.name or identifier }
end

local handlers = {}

function W.fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end

local function held(identifier)
    local hold = W.holds[identifier]
    return hold and hold.till > nowMs and hold or nil
end

--@ Joins as slowly as W.loadMs says. The row is read in the middle of it, and nobody is loaded while they are held
function W.join(id, identifier, at)
    CreateThread(function()
        while held(identifier) or W.playerOf(identifier) do
            Wait(5)
        end
        W.loading[identifier] = true
        Wait(W.loadMs // 2)
        local live = copy(W.users[identifier])
        Wait(W.loadMs - W.loadMs // 2)
        live.source, live.identifier, live.coords = id, identifier, vector3(at or 0.0, 0.0, 0.0)
        --@ Nobody comes into the game on duty
        live.onDuty = not W.duty[live.job]
        W.players[id], W.loading[identifier] = live, nil
        W.fire("esx:playerLoaded", id, { source = id, identifier = identifier }, false)
    end)
end

function W.enter(id, identifier, at)
    W.join(id, identifier, at)
    W.run(W.loadMs + 60)
    return W.players[id]
end

local function save(live)
    W.users[live.identifier] = { job = live.job, grade = live.grade, items = copy(live.items), meta = copy(live.meta), onDuty = live.onDuty, name = live.name }
end

--@ Leaves and is saved as slowly as W.saveMs says
function W.leave(id)
    local live = W.players[id]
    live.dropping = true
    W.fire("esx:playerDropped", id, "left")
    CreateThread(function()
        Wait(W.saveMs)
        save(live)
        W.players[id] = nil
    end)
end

function W.quit(id)
    W.leave(id)
    W.run(W.saveMs + 20)
end

function W.playerOf(identifier)
    for id, live in pairs(W.players) do
        if live.identifier == identifier then
            return id, live
        end
    end
end

--@ Who gives somebody a job without raven_agency, for example an admin
function W.setJob(id, name, grade, onDuty)
    local live = W.players[id]
    if not W.jobs[name] or not W.jobs[name][grade] then
        return
    end
    local before, was = live.job, live.onDuty
    if not W.duty[name] then
        onDuty = true
    elseif onDuty == nil then
        onDuty = before == name and was
    end
    live.job, live.grade, live.onDuty = name, grade, onDuty
    W.fire("esx:setJob", id, {}, {})
    if before ~= name or was ~= onDuty then
        W.fire("esx:setDuty", id, onDuty, {})
    end
end

function W.setDuty(id, on)
    local live = W.players[id]
    if not W.duty[live.job] or live.onDuty == on then
        return false
    end
    W.setJob(id, live.job, live.grade, on)
    return true
end

function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.fire(name, ...)
end
function TriggerClientEvent(name, id, ...)
    W.sent[#W.sent + 1] = { name = name, to = id, args = copy(table.pack(...)) }
end

local V = {}
V.__index = V
V.__sub = function(a, b)
    return vector3(a.x - b.x, a.y - b.y, a.z - b.z)
end
V.__len = function(v)
    return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end
vec3 = vector3

function GetPlayers()
    local out = {}
    for id in pairs(W.players) do
        out[#out + 1] = tostring(id)
    end
    table.sort(out)
    return out
end
function GetPlayerPed(id)
    return id and W.players[tonumber(id)] and 1000 + tonumber(id) or 0
end
function GetPlayerName(id)
    return W.players[id] and W.players[id].identifier or nil
end
function GetEntityCoords(ped)
    return W.players[ped - 1000].coords
end
function GetPlayerRoutingBucket(id)
    return W.players[tonumber(id)].bucket or 0
end
function GetCurrentResourceName()
    return "raven_agency"
end
function GetResourceState(name)
    return W.state[name] or "missing"
end

local Banking, Phone = {}, {}

function Banking:can(id, account, right)
    W.asked[#W.asked + 1] = { id, account, right }
    return not W.noAccount
end
function Banking:getAccount(account)
    if W.bankDown then
        return false, "not_ready"
    end
    return W.bank[account] and { balance = W.bank[account] } or nil
end
function Banking:getBalance(account)
    Wait(5)
    if W.bankDown then
        return false, "not_ready"
    end
    return W.bank[account]
end
--@ All of it is written or nothing, and the same reference counts once
function Banking:transfer(from, to, amount, options)
    if W.bankDown then
        return false, "not_ready"
    end
    local ok, done, why = pcall(step, function()
        local before = W.refs[options.ref]
        if before then
            return { before.to == to and before.amount == amount, "ref_used" }
        elseif not W.users[to:sub(6)] or W.strangers[to:sub(6)] then
            return { false, "bad_number" }
        elseif W.bank[from] < amount then
            return { false, "no_money" }
        end
        W.refs[options.ref] = { to = to, amount = amount }
        W.bank[from], W.bank[to] = W.bank[from] - amount, (W.bank[to] or 0) + amount
        return { true, 1 }
    end)
    if not ok then
        return false, "database"
    end
    return table.unpack(done)
end

local Ambulance = {}
function Ambulance:getWork(since, to)
    if W.workError then
        error(W.workError, 0)
    end
    if W.workDown then
        return nil, "database"
    end
    return step(function()
        local out = {}
        for _, entry in ipairs(W.work) do
            local at = entry.changed or entry.at
            if at >= since and at < to or entry.at >= since and entry.at < to then
                out[#out + 1] = copy(entry)
            end
        end
        return out
    end)
end
function Banking:open(id)
    W.opened = id
    return true
end
function Phone:getNumber(identifier)
    Wait(W.phoneMs or 0)
    return W.users[identifier] and "0815520" .. #identifier
end
function Phone:formatNumber(number)
    return number:sub(1, 3) .. " " .. number:sub(4)
end

exports = setmetatable({ raven_banking = Banking, raven_phone = Phone, raven_ambulance = Ambulance }, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.onDuty }
    function self.name()
        return live.name
    end
    function self.setJob(name, grade)
        W.setJob(live.source, name, grade)
    end
    function self.setDuty(on)
        return W.setDuty(live.source, on)
    end
    function self.count(item)
        return live.items[item] or 0
    end
    function self.give(item, count)
        count = math.min(count, W.room or count)
        live.items[item] = (live.items[item] or 0) + count
        return count
    end
    function self.take(item, count)
        live.items[item] = live.items[item] - count
        return count
    end
    function self.owed()
        return copy(live.meta.gear or {})
    end
    function self.setOwed(value)
        live.meta.gear = next(value) and copy(value) or nil
    end
    return self
end

local tokens = 0

local function framework()
    function Config.FrameworkPlayer(id, leaving)
        local live = id and W.players[id]
        return live and (leaving or not live.dropping) and reader(live) or nil
    end
    function Config.FrameworkPlayerOf(identifier)
        return Config.FrameworkPlayer((W.playerOf(identifier)))
    end
    function Config.FrameworkSave(id)
        local live = W.players[id]
        Wait(W.saveMs)
        if live and W.players[id] == live and not live.dropping then
            save(live)
        end
    end
    function Config.FrameworkHold(identifier, ms)
        if type(identifier) ~= "string" or ms > 60000 then
            return "bad"
        elseif W.playerOf(identifier) then
            return "online"
        elseif W.loading[identifier] then
            return "loading"
        elseif held(identifier) then
            return "busy"
        end
        tokens = tokens + 1
        W.holds[identifier] = { token = tokens, till = nowMs + ms }
        return tokens
    end
    function Config.FrameworkRenew(identifier, token, ms)
        local hold = held(identifier)
        if not hold or hold.token ~= token then
            return false
        end
        hold.till = nowMs + ms
        return true
    end
    function Config.FrameworkRelease(identifier, token)
        if W.holds[identifier] and W.holds[identifier].token == token then
            W.holds[identifier] = nil
        end
    end
    function Config.FrameworkReady()
    end
    function Config.FrameworkJobs(names)
        local out = {}
        for _, name in ipairs(names) do
            if W.jobs[name] then
                local grades = {}
                for grade, label in pairs(W.jobs[name]) do
                    grades[#grades + 1] = { grade = grade, label = label }
                end
                table.sort(grades, function(a, b)
                    return a.grade < b.grade
                end)
                out[name] = { label = name:sub(1, 1):upper() .. name:sub(2), duty = W.duty[name] == true, grades = grades }
            end
        end
        return out
    end
    function Config.FrameworkHasJob(name, grade)
        return W.jobs[name] ~= nil and W.jobs[name][grade] ~= nil
    end
    function Config.FrameworkHasItem(name)
        return name ~= "armbnad"
    end
    function Config.FrameworkEvent(name, run, down, longest)
        --@ The same limits as in config.framework.server.lua
        local function small(value, depth)
            if type(value) == "string" then
                return #value <= (longest or 64)
            elseif type(value) ~= "table" then
                return true
            end
            local entries = 0
            for key, entry in pairs(value) do
                entries = entries + 1
                if entries > 6 or depth == 0 or not small(key, 0) or not small(entry, depth - 1) then
                    return false
                end
            end
            return true
        end
        W.events[name] = function(id, ...)
            if not W.players[id] or W.players[id].dropping or W.players[id].down and not down then
                return
            end
            for i = 1, select("#", ...) do
                if i > 3 or not small((select(i, ...)), 1) then
                    W.flags[#W.flags + 1] = { id = id, detail = "payload size" }
                    return
                end
            end
            local args = table.pack(...)
            CreateThread(function()
                run(id, table.unpack(args, 1, args.n))
            end)
        end
    end
    function Config.FrameworkFlag(id, detail)
        W.flags[#W.flags + 1] = { id = id, detail = detail }
    end
    function Config.FrameworkNotify(id, key, kind, ...)
        --@ A text of a hook has spaces or a large letter, a key never does
        assert(Config.Locale[key] or key:find("[%u ]"), "there is no text for " .. tostring(key))
        local text = Config.Locale[key]
        assert(not text or pcall(string.format, text, ...), "the text does not fit its values: " .. key)
        W.said[#W.said + 1] = { to = id, key = key, kind = kind, args = { ... } }
    end
    function Config.FrameworkLog(title, message)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = message
    end
end

--@ The tables. These do what the queries of config.database.lua do

local function database()
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    function Config.DatabaseCreate()
        step()
    end
    function Config.DatabaseLast()
        return table.unpack(step(function()
            local shift, line = 0, 0
            for id in pairs(W.shifts) do
                shift = math.max(shift, id)
            end
            for id in pairs(W.log) do
                line = math.max(line, id)
            end
            return { shift, line }
        end))
    end
    function Config.DatabaseShiftsClose()
        step(function()
            for _, row in pairs(W.shifts) do
                row.open = false
            end
        end)
    end
    function Config.DatabaseShiftOpen(line)
        step(function()
            W.shifts[line.id] = W.shifts[line.id] or { id = line.id, shift = line.shift, agency = line.agency, identifier = line.identifier, grade = line.grade, started = line.from, ended = line.from, open = true }
        end)
    end
    function Config.DatabaseShiftEnd(id, till)
        step(function()
            local row = W.shifts[id]
            if row then
                row.ended, row.open = math.max(row.started, till), false
            end
        end)
    end
    function Config.DatabaseShiftsSeen(now)
        step(function()
            for _, row in pairs(W.shifts) do
                row.ended = row.open and math.max(row.ended, now) or row.ended
            end
        end)
    end
    function Config.DatabaseHours(filter, spans, skip)
        return step(function()
            local out, without = {}, {}
            for _, id in ipairs(skip) do
                without[id] = true
            end
            for id, row in pairs(W.shifts) do
                if not without[id] and (not filter.agency or filter.agency == row.agency) and (not filter.identifier or filter.identifier == row.identifier) then
                    local seconds = out[row.identifier] or {}
                    for i, span in ipairs(spans) do
                        seconds[i] = (seconds[i] or 0) + math.max(0, math.min(row.ended, span[2]) - math.max(row.started, span[1]))
                    end
                    out[row.identifier] = seconds
                end
            end
            return out
        end)
    end
    function Config.DatabaseWorked(agency, from, to, skip)
        return step(function()
            local without, sums, out = {}, {}, {}
            for _, id in ipairs(skip) do
                without[id] = true
            end
            for id, row in pairs(W.shifts) do
                if not without[id] and row.agency == agency and row.ended > from and row.started < to then
                    local key = row.identifier .. row.grade
                    if not sums[key] then
                        sums[key] = { member = row.identifier, grade = row.grade, seconds = 0 }
                        out[#out + 1] = sums[key]
                    end
                    sums[key].seconds = sums[key].seconds + math.min(row.ended, to) - math.max(row.started, from)
                end
            end
            return out
        end)
    end
    function Config.DatabasePayBegin(names, now)
        return table.unpack(step(function()
            local paid, run, extra = {}, 0, 0
            for _, name in ipairs(names) do
                paid[name] = true
            end
            for name, row in pairs(W.pay) do
                row.off = row.off or not paid[name]
            end
            for name in pairs(paid) do
                W.pay[name] = W.pay[name] or { since = now, rules = "" }
                if W.pay[name].off then
                    W.pay[name].since, W.pay[name].off = math.max(W.pay[name].since, now), nil
                end
                paid[name] = copy(W.pay[name])
            end
            for _, row in ipairs(W.runs) do
                run = math.max(run, row.id)
            end
            for id in pairs(W.extras) do
                extra = math.max(extra, id)
            end
            return { paid, run, extra }
        end))
    end
    function Config.DatabasePayRules(agency, coming)
        step(function()
            W.pay[agency].coming = coming
        end)
    end
    function Config.DatabasePayWork(agency, ids)
        return step(function()
            local out = {}
            for _, id in ipairs(ids) do
                out[id] = copy(W.counted[agency .. id])
            end
            return out
        end)
    end
    function Config.DatabasePayExtras(agency, run, identifier)
        return step(function()
            local out = {}
            for _, row in pairs(W.extras) do
                if row.agency == agency and row.run == run and (not identifier or row.member == identifier) then
                    out[#out + 1] = copy(row)
                end
            end
            table.sort(out, function(a, b)
                return a.id > b.id
            end)
            return out
        end)
    end
    function Config.DatabasePayGiven(agency, identifier, from, less)
        return step(function()
            local sum = 0
            for _, row in pairs(W.extras) do
                if row.agency == agency and row.member == identifier and (row.at >= from or row.run == 0) and (row.amount < 0) == less then
                    sum = sum + math.abs(row.amount)
                end
            end
            return sum
        end)
    end
    function Config.DatabasePayExtra(line)
        step(function()
            if not W.extras[line.id] then
                W.extras[line.id] = copy(line)
                W.extras[line.id].run = 0
            end
        end)
    end
    function Config.DatabasePayRun(agency)
        return step(function()
            local last = nil
            for _, run in ipairs(W.runs) do
                last = run.agency == agency and (not last or run.started > last.started) and run or last
            end
            return copy(last)
        end)
    end
    local function saveRun(run)
        for _, row in ipairs(W.runs) do
            if row.id == run.id or row.agency == run.agency and row.started == run.started then
                return false
            end
        end
        W.runs[#W.runs + 1] = copy(run)
        for _, work in ipairs(run.work) do
            W.counted[run.agency .. work.id] = { paid = work.paid, shared = work.shared, taker = work.taker, at = work.at }
        end
        for _, id in ipairs(run.extras) do
            W.extras[id].run = run.id
        end
        local state = W.pay[run.agency]
        state.since, state.rules, state.coming = run.ended, state.coming or state.rules, nil
        return true
    end
    function Config.DatabasePaySave(run)
        run = copy(run)
        if W.late then
            local late = W.late
            W.late = nil
            SetTimeout(late, function()
                saveRun(run)
            end)
            Wait(20000)
            return false
        end
        local ok, done = pcall(step, function()
            return saveRun(run)
        end)
        return ok and done
    end
    function Config.DatabasePayLine(id, line, state, before)
        step(function()
            for _, run in ipairs(W.runs) do
                for _, entry in ipairs(run.id == id and run.lines or {}) do
                    if entry.line == line and entry.state == before then
                        entry.state = state
                    end
                end
            end
        end)
    end
    function Config.DatabasePayOver(id, at)
        step(function()
            for _, run in ipairs(W.runs) do
                run.over = run.id == id and run.over == 0 and at or run.over
            end
        end)
    end
    function Config.DatabasePayClean(_, work)
        for key, row in pairs(W.counted) do
            if row.at < work then
                W.counted[key] = nil
            end
        end
        return false
    end
    function Config.DatabaseSeen(agency)
        return step(function()
            local out = {}
            for _, row in pairs(W.shifts) do
                if row.agency == agency then
                    out[row.identifier] = math.max(out[row.identifier] or 0, row.ended)
                end
            end
            return out
        end)
    end
    function Config.DatabaseLog(line)
        step(function()
            W.log[line.id] = W.log[line.id] or copy(line)
        end)
    end
    function Config.DatabaseHistory(filter)
        return step(function()
            local rows = {}
            for id, line in pairs(W.log) do
                local kind = not filter.kinds
                for _, value in ipairs(filter.kinds or {}) do
                    kind = kind or value == line.kind
                end
                if kind and line.agency == filter.agency and line.at >= filter.from and (not filter.about or filter.about == line.about) and (not filter.before or id < filter.before) then
                    rows[#rows + 1] = copy(line)
                end
            end
            table.sort(rows, function(a, b)
                return a.id > b.id
            end)
            return table.move(rows, 1, math.min(#rows, filter.limit), 1, {})
        end)
    end
    function Config.DatabaseDates(agency, identifier, joined, rank)
        return table.unpack(step(function()
            local out = {}
            for _, line in pairs(W.log) do
                if line.agency == agency and line.about == identifier then
                    out[line.kind] = math.max(out[line.kind] or 0, line.at)
                end
            end
            return { out[joined], out[rank], n = 2 }
        end), 1, 2)
    end
    function Config.DatabaseClean()
        return false
    end
    function Config.DatabaseMembers(job)
        return step(function()
            local rows = {}
            for identifier, row in pairs(W.users) do
                if row.job == job then
                    rows[#rows + 1] = { identifier = identifier, name = row.name, grade = row.grade }
                end
            end
            table.sort(rows, function(a, b)
                return a.identifier < b.identifier
            end)
            return rows
        end)
    end
    function Config.DatabaseMember(identifier)
        return step(function()
            local row = W.users[identifier]
            return row and { identifier = identifier, name = row.name, job = row.job, grade = row.grade }
        end)
    end
    function Config.DatabaseJob(identifier, before, job, grade, inTheEnd)
        local function write()
            local row = W.users[identifier]
            if not row or row.job ~= before.job or row.grade ~= before.grade then
                return false
            end
            row.job, row.grade = job, grade
            return true
        end
        --@ The database takes longer than anybody waits, and writes it in the end
        if W.late then
            local late = W.late
            W.late = nil
            --@ With less than what is waited for only the answer is late
            SetTimeout(late, function()
                local changed = write()
                Wait(math.max(0, 21000 - late))
                if inTheEnd then
                    inTheEnd(changed)
                end
            end)
            Wait(20000)
            error("the database did not answer", 0)
        end
        return step(write)
    end
end

--@ Starting and ending

local SHARED <const> = { "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua" }
local SERVER <const> = { "writer", "people", "history", "shifts", "idle", "gear", "roster", "jobs", "duty", "invites", "payroll", "board", "paydesk", "exports", "main" }
for _, name in ipairs({ "general", "locale", "events", "features", "agencies", "duty", "members", "pay" }) do
    SHARED[#SHARED + 1] = ("raven_agency/config/config.%s.lua"):format(name)
end

function W.boot(change)
    W.down, W.change = nil, change or W.change
    handlers = {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.asked, W.console = {}, {}, {}, {}, {}, {}, {}, {}, {}
    Config, GlobalState = nil, {}
    local function say(_, text, ...)
        W.console[#W.console + 1] = text:format(...)
    end
    Console = { error = say, warning = say, cheat = say, loaded = function() end }
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    Config.Agencies.police.points = { { coords = vec3(0.0, 0.0, 0.0), radius = 2.0 } }
    Config.Agencies.ambulance.points = { { coords = vec3(500.0, 0.0, 0.0), radius = 2.0 } }
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs({ "features", "settings", "book", "wire", "pay", "rules", "span" }) do
        load_module(("raven_agency/shared/domain/%s.lua"):format(name))
    end
    load_module("raven_lib/adapters/locks.lua")
    load_module("raven_agency/config/functions/config.others.server.lua")
    load_module("raven_agency/config/functions/config.functions.server.lua")
    framework()
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs(SERVER) do
        load_module(("raven_agency/server/%s.lua"):format(name))
    end
    W.run(200)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.down, W.players, W.loading, W.holds = {}, nil, {}, {}, {}
    W.crashAt, W.failAt, W.dead, W.late = nil, nil, nil, nil
    W.boot()
end

--@ Only raven_agency starts again, the players stay
function W.restart()
    W.fire("onResourceStop", "raven_agency")
    W.run(20)
    threads, W.down, W.crashAt, W.failAt = {}, nil, nil, nil
    W.boot()
end

--@ Looking at what happened

function W.last(name, id)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_agency:" .. name and message.to == id then
            return message.args
        end
    end
end

--@ The last text a player was shown
function W.told(id)
    for i = #W.said, 1, -1 do
        if W.said[i].to == id then
            return W.said[i].key
        end
    end
end

--@ What the window of a player gets when it asks, false without an answer
function W.ask(id, name, options, ms)
    W.events["raven_agency:ask"](id, 7, AgencyWire.ASK[name] or name, options or {})
    W.run(ms or 300)
    local answer = W.last("answer", id)
    return answer and answer[2]
end

--@ What came with each event of this name raven_agency sent on the server
function W.told_all(name)
    local out = {}
    for _, event in ipairs(W.heard) do
        if event.name == "raven_agency:" .. name then
            out[#out + 1] = event.args
        end
    end
    return out
end

--@ The seconds in the table for one character
function W.saved(identifier)
    local sum = 0
    for _, row in pairs(W.shifts) do
        sum = sum + (row.identifier == identifier and row.ended - row.started or 0)
    end
    return sum
end

return W
