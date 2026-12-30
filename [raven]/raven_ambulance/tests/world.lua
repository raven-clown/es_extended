--@ A server in memory for the tests: threads, a clock, players with health and a place, the tables of raven_ambulance, bills, a bank and a
--@ gang. W.crash() ends everything that is not in the tables, W.restart() only the resource, W.boot() starts it

local W = {}
_G.W = W

local realTime = os.time
local threads, nowMs = {}, 0

W.epoch = realTime({ year = 2026, month = 12, day = 25, hour = 12 })
os.time = function(t)
    return t and realTime(t) or W.epoch + nowMs // 1000
end
local realDate = os.date
os.date = function(format, t)
    return realDate(format, t or os.time())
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
            nowMs = nextAt
        end
    end
end

function W.seconds(n)
    W.run(n * 1000)
end

--@ Runs fn in a thread and returns what it returned
function W.call(fn, ...)
    local args, out = table.pack(...), nil
    CreateThread(function()
        out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    for _ = 1, 100 do
        W.run(50)
        if out or W.down then
            break
        end
    end
    if out then
        return table.unpack(out, 1, out.n)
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

--@ What survives a crash

function W.fresh()
    W.users, W.downs, W.cases, W.bills, W.bank, W.refs = {}, {}, {}, {}, {}, {}
    W.crew, W.days, W.marked, W.kvp = {}, {}, {}, {}
    W.steps, W.crashAt, W.failAt, W.failHow, W.down, W.dead = 0, nil, nil, nil, nil, nil
    W.errors, W.players, W.leaving, W.gangs, W.gone = {}, {}, {}, {}, {}
    W.state = { raven_billing = "started", raven_banking = "started", raven_gangsystem = "started" }
    W.hooks, W.change = nil, nil
    threads = {}
end

--@ Every place where the power can go: before something is written and after it. failAt says that it did not work, failHow = "after" does
--@ that although it was written. W.dead makes everything fail
local function step(write)
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    Wait(1)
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

--@ Players. What they have is in memory, saving writes all of it together

function W.character(identifier, options)
    options = options or {}
    W.users[identifier] = { money = { money = options.cash or 0 }, items = options.items or {}, marks = {}, job = options.job or "none", grade = options.grade or 0 }
end

local function save(live)
    W.users[live.identifier] = { money = copy(live.money), items = copy(live.items), marks = copy(live.marks), job = live.job, grade = live.grade }
end

local handlers = {}

function W.fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end

function W.enter(id, identifier, x)
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords, live.duty, live.health, live.bag = id, identifier, vector3(x or 0.0, 0.0, 0.0), true, 200, {}
    live.status = { hunger = 50, thirst = 50 }
    W.players[id] = live
    W.fire("esx:playerLoaded", id, { source = id, identifier = identifier }, false)
    W.run(100)
    return live
end

function W.quit(id)
    local live = W.players[id]
    W.leaving[live.identifier] = live
    W.fire("esx:playerDropped", id)
    save(live)
    W.players[id], W.leaving[live.identifier] = nil, nil
    W.run(20)
end

--@ The game of a player says that they died, and the server sees no health
function W.kill(id, data)
    W.players[id].health = 0
    W.client(id, "esx:onPlayerDeath", data or {})
    W.run(50)
end

--@ An event from the game of a player only arrives where it was registered as one
function W.client(id, name, ...)
    if W.net[name] then
        source = id
        W.fire(name, ...)
    end
end

function W.duty(id, on)
    W.players[id].duty = on
    W.fire("esx:setDuty", id, on, {})
    W.run(20)
end

--@ Events and what the game would do

function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
function RegisterNetEvent(name, fn)
    W.net[name] = true
    if fn then
        AddEventHandler(name, fn)
    end
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.fire(name, ...)
end

--@ The client of a player who does what it is told, unless W.players[id].stubborn
local function client(id, name, health, _, place)
    local live = W.players[id]
    if not live or live.stubborn then
        return
    end
    if name == "raven_ambulance:up" then
        live.health = 100 + health
        if place then
            live.coords = vector3(place[1], place[2], place[3])
        end
    elseif name == "raven_ambulance:lie" or name == "raven_ambulance:down" and live.fresh then
        live.health = 0
    elseif name == "raven_ambulance:heal" then
        live.health = math.min(200, live.health + health)
    end
end

function TriggerClientEvent(name, id, ...)
    W.sent[#W.sent + 1] = { name = name, to = id, args = table.pack(...) }
    client(id, name, ...)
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
function vector4(x, y, z, w)
    return setmetatable({ x = x, y = y, z = z, w = w }, V)
end
vec3, vec4 = vector3, vector4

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
function GetEntityHealth(ped)
    return W.players[ped - 1000].health
end
function GetEntityMaxHealth()
    return 200
end
function GetEntityHeading()
    return 0.0
end
function GetPedCauseOfDeath()
    return 0
end
--@ hitBy is the ped 1000 + id or the car 5000 + id of a player
function GetPedSourceOfDeath(ped)
    return W.players[ped - 1000].hitBy or 0
end
function DoesEntityExist(entity)
    return entity > 1000
end
function GetEntityType(entity)
    return entity > 5000 and 2 or 1
end
function GetPedInVehicleSeat(vehicle)
    return vehicle - 4000
end
function IsPedAPlayer(ped)
    return ped < 5000
end
function NetworkGetEntityOwner(ped)
    return ped - 1000
end
function GetPlayerRoutingBucket(id)
    return W.players[tonumber(id)].bucket or 0
end
function GetCurrentResourceName()
    return "raven_ambulance"
end
function GetInvokingResource()
    return W.invoker
end
function GetResourceState(name)
    return W.state[name] or "missing"
end

local bagHandler
function AddStateBagChangeHandler(_, _, fn)
    bagHandler = fn
end
function Player(id)
    local state = { set = function(_, key, value)
        W.players[id].bag[key] = value
        bagHandler(("player:%d"):format(id), key, value)
    end }
    return { state = setmetatable(state, { __index = function(_, key)
        return W.players[id].bag[key]
    end }) }
end

--@ Other resources

local Billing, Banking, Gangs, Hold = {}, {}, {}, {}

function Billing:create(target, options)
    local ok, number = pcall(step, function()
        for id, bill in pairs(W.bills) do
            if bill.ref == options.ref then
                return id
            end
        end
        if W.noAgency then
            return false
        end
        W.bills[#W.bills + 1] = { to = target, amount = options.amount, ref = options.ref, agency = options.agency, reason = options.reason, paid = 0, state = "open" }
        if W.written then
            W.written(#W.bills)
        end
        return #W.bills
    end)
    if not ok then
        return false, "database"
    elseif not number then
        return false, "no_agency"
    end
    return true, number
end

function Billing:getBill(number)
    W.asked = (W.asked or 0) + 1
    Wait(1)
    if W.billsAway then
        return false, "not_ready"
    end
    local bill = W.bills[number]
    local shown = bill and { id = number, agency = bill.agency, amount = bill.amount, paid = bill.paid, state = bill.state } or nil
    Wait(W.slow or 0)
    return shown
end

--@ Something happens to a bill in raven_billing. quiet means raven_ambulance does not hear of it
function W.bill(number, paid, state, quiet)
    local bill = W.bills[number]
    bill.paid, bill.state = paid, state or bill.state
    if not quiet then
        W.fire("raven_billing:" .. (bill.state == "cancelled" and "cancelled" or "paid"), { id = number, agency = bill.agency, amount = bill.amount, paid = paid, state = bill.state })
    end
end

function SetResourceKvp(key, value)
    W.kvp[key] = value
end
function DeleteResourceKvp(key)
    W.kvp[key] = nil
end
function StartFindKvp(prefix)
    local keys = {}
    for key in pairs(W.kvp) do
        keys[#keys + 1] = key:sub(1, #prefix) == prefix and key or nil
    end
    return keys
end
function FindKvp(keys)
    return table.remove(keys)
end
function EndFindKvp()
end

function Banking:add(account, amount, options)
    local ok = pcall(step, function()
        if not W.refs[options.ref] then
            W.refs[options.ref] = true
            W.bank[account] = (W.bank[account] or 0) + amount
        end
    end)
    if not ok then
        return false, "database"
    end
    return true
end

function Gangs:getGang(id, kind)
    local gang = W.gangs[kind]
    return gang and gang[W.players[id].identifier] and { id = kind } or nil
end
function Gangs:getOnline(kind)
    local out = {}
    for id, live in pairs(W.players) do
        if W.gangs[kind][live.identifier] then
            out[#out + 1] = id
        end
    end
    return out
end

W.held = {}
function Hold:carry(id, target)
    W.held[target] = id
    return true
end
function Hold:release(id)
    for target, by in pairs(W.held) do
        if by == id then
            W.held[target] = nil
        end
    end
    return true
end
function Hold:isCarried(id)
    return W.held[id] ~= nil, W.held[id]
end

--@ W.work = { [playerId] = { bits, quiet } } what medics chose for the question of the queue
local Phone = {}
function Phone:getWork(id)
    return { queue = (W.work or {})[id] or { bits = 0, quiet = 0 } }
end
function Phone:getNumber()
end

exports = setmetatable({ raven_billing = Billing, raven_banking = Banking, raven_gangsystem = Gangs, raven_hold = Hold, raven_phone = Phone }, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.duty }
    function self.name()
        return live.name or live.identifier
    end
    function self.count(item)
        return live.items[item] or 0
    end
    function self.use(item, count)
        if self.count(item) < count or W.refuse == "use" then
            return false
        end
        live.items[item] = live.items[item] - count
        return true
    end
    function self.money(account)
        return live.money[account] or 0
    end
    function self.take(account, amount)
        live.money[account] = live.money[account] - amount
    end
    function self.give(account, amount)
        live.money[account] = live.money[account] + amount
    end
    function self.marks()
        return RavenMarks.read(live.marks)
    end
    function self.mark(marks)
        live.marks = copy(marks)
    end
    function self.card()
        return { name = live.identifier, job = live.job, sex = "f", height = 170 }
    end
    return self
end

local function framework()
    function Config.FrameworkPlayer(id)
        local live = W.players[id]
        return live and not W.leaving[live.identifier] and reader(live) or nil
    end
    function Config.FrameworkPlayerOf(identifier)
        for id, live in pairs(W.players) do
            if live.identifier == identifier then
                return Config.FrameworkPlayer(id)
            end
        end
    end
    function Config.FrameworkLeaving(identifier)
        return W.leaving[identifier] ~= nil
    end
    function Config.FrameworkSave(id)
        local live = W.players[id]
        pcall(step, function()
            if live and W.players[id] == live then
                save(live)
            end
        end)
    end
    function Config.FrameworkLeast(id, least)
        for name, percent in pairs(least) do
            W.players[id].status[name] = math.max(W.players[id].status[name], percent)
        end
    end
    function Config.FrameworkBelow(id, least)
        for name, percent in pairs(least) do
            if W.players[id].status[name] < percent then
                return true
            end
        end
        return false
    end
    function Config.FrameworkExempt(id, ms)
        W.exempt[#W.exempt + 1] = { id = id, ms = ms, sent = #W.sent }
    end
    function Config.FrameworkExemptCamera()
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
                if entries > 8 or depth == 0 or not small(key, 0) or not small(entry, depth - 1) then
                    return false
                end
            end
            return true
        end
        W.events[name] = function(id, ...)
            if not down and W.players[id].health <= 0 then
                return
            end
            for i = 1, select("#", ...) do
                if i > 4 or not small((select(i, ...)), 1) then
                    W.flags[#W.flags + 1] = { id = id, detail = "payload size" }
                    return
                end
            end
            run(id, ...)
        end
    end
    function Config.FrameworkFlag(id, detail)
        W.flags[#W.flags + 1] = { id = id, detail = detail }
    end
    function Config.FrameworkNotify(id, key, kind, ...)
        --@ A text of a hook has spaces or a large letter, a key never does
        assert(Config.Locale[key] or key:find("[%u ]"), "there is no text for " .. tostring(key))
        W.said[#W.said + 1] = { to = id, key = key, kind = kind, args = { ... } }
    end
    function Config.FrameworkLog(title)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = title
    end
    function Config.FrameworkMissing()
    end
end

--@ The tables. These do what the queries of config.database.lua do

--@ The row of a medic on a day
function W.sumOf(day, medic, name)
    local key = day .. " " .. medic
    W.days[key] = W.days[key] or { cases = 0, arrivals = 0, arrive = 0, finish = 0, fees = 0, skips = 0, duty = 0 }
    W.days[key].name = name
    return W.days[key]
end

local function database()
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    function Config.DatabaseCreate()
    end
    function Config.DatabaseLast()
        return step(function()
            local last = 0
            for id in pairs(W.cases) do
                last = math.max(last, id)
            end
            for _, row in pairs(W.downs) do
                last = math.max(last, row.id)
            end
            return last
        end)
    end
    function Config.DatabaseDown(down, now)
        step(function()
            W.downs[down.identifier] = {
                identifier = down.identifier, id = down.id, name = down.name, kind = down.kind, since = down.since, till = down.till, seen = now, here = true, away = 0, called = down.called,
                cause = down.cause, label = down.label, x = down.x, y = down.y, z = down.z,
            }
        end)
    end
    function Config.DatabaseDownOf(identifier)
        return step(function()
            return copy(W.downs[identifier])
        end)
    end
    local function change(down, now, here)
        step(function()
            local row = W.downs[down.identifier]
            if row and row.id == down.id then
                row.till, row.kind, row.called, row.away, row.seen, row.here = down.till, down.kind, down.called, down.away, now, here
            end
        end)
    end
    function Config.DatabaseDownChange(down, now)
        change(down, now, true)
    end
    function Config.DatabaseDownAway(down, now)
        change(down, now, false)
    end
    function Config.DatabaseDownsSeen(now)
        step(function()
            for _, row in pairs(W.downs) do
                row.seen = row.here and now or row.seen
            end
        end)
    end
    function Config.DatabaseDownsAway()
        step(function()
            for _, row in pairs(W.downs) do
                row.here = false
            end
        end)
    end
    local function insert(case, again)
        if W.cases[case.id] and not again then
            error("duplicate entry", 0)
        elseif not W.cases[case.id] then
            local row = {}
            for key, value in pairs(case) do
                if type(value) ~= "function" then
                    row[key] = value
                end
            end
            row.paid, row.bill, row.crew, row.changed = 0, 0, nil, case.changed or case.ended
            W.cases[case.id], W.crew[case.id] = row, {}
            for i, member in ipairs(case.crew or {}) do
                W.crew[case.id][i] = { medic = member.medic, name = member.name, role = member.role, taken = member.taken, arrived = member.arrived, counts = member.counts }
                if member.sums then
                    local sums = W.sumOf(case.day, member.medic, member.name)
                    for name, value in pairs(member.sums) do
                        sums[name] = sums[name] + value
                    end
                end
            end
        end
    end
    function Config.DatabaseHistory(filter)
        return step(function()
            local rows = {}
            for id, case in pairs(W.cases) do
                local crew, went, how = copy(W.crew[id] or {}), filter.medic == nil, filter.hows == nil
                for _, member in ipairs(crew) do
                    went = went or member.medic == filter.medic
                end
                for _, value in ipairs(filter.hows or {}) do
                    how = how or value == case.how
                end
                local before = not filter.ended or not filter.id or case.ended < filter.ended or case.ended == filter.ended and id < filter.id
                if went and how and before and ((case.called or 0) > 0 or (case.medic or "") ~= "") and (not filter.patient or case.patient == filter.patient)
                    and (not filter.zone or case.zone == filter.zone) and (not filter.from or case.ended >= filter.from) and (not filter.to or case.ended <= filter.to) then
                    local row = copy(case)
                    row.crew, row.medic, row.medicName, row.called = crew, row.medic or "", row.medicName or "", row.called or 0
                    rows[#rows + 1] = row
                end
            end
            table.sort(rows, function(a, b)
                return a.ended > b.ended or a.ended == b.ended and a.id > b.id
            end)
            return table.move(rows, 1, math.min(#rows, filter.limit), 1, {})
        end)
    end
    function Config.DatabaseSums(from, to, medic, limit)
        return step(function()
            local by, rows = {}, {}
            for key, day in pairs(W.days) do
                local at, who = key:match("^(%d+) (.*)$")
                if tonumber(at) >= from and tonumber(at) <= to and (not medic or medic == who) then
                    if not by[who] then
                        by[who] = { medic = who, name = day.name, cases = 0, arrivals = 0, arrive = 0, finish = 0, fees = 0, skips = 0, duty = 0 }
                        rows[#rows + 1] = by[who]
                    end
                    for name, value in pairs(day) do
                        by[who][name] = name ~= "name" and by[who][name] + value or day.name
                    end
                end
            end
            table.sort(rows, function(a, b)
                return a.cases > b.cases or a.cases == b.cases and a.medic < b.medic
            end)
            return table.move(rows, 1, math.min(#rows, limit or 500), 1, {})
        end)
    end
    function Config.DatabaseDay(day, from)
        return step(function()
            local out = { cases = 0, arrivals = 0, arrive = 0, finish = 0, fees = 0, skips = 0, duty = 0 }
            for key, entry in pairs(W.days) do
                for name in pairs(key:find("^" .. day .. " ") and out or {}) do
                    out[name] = out[name] + entry[name]
                end
            end
            out.cases = 0
            for _, case in pairs(W.cases) do
                out.cases = out.cases + (case.ended >= from and case.counts and (case.medic or "") ~= "" and 1 or 0)
            end
            return out
        end)
    end
    function Config.DatabaseCount(from, to, medic)
        return step(function()
            local by, rows = {}, {}
            for id, case in pairs(W.cases) do
                for _, member in ipairs(case.ended >= from and case.ended < to and W.crew[id] or {}) do
                    if member.counts and (not medic or medic == member.medic) then
                        local row = by[member.medic]
                        if not row then
                            row = { medic = member.medic, name = member.name, cases = 0, treated = 0 }
                            by[member.medic], rows[#rows + 1] = row, row
                        end
                        row.cases, row.treated = row.cases + 1, row.treated + (case.medic == member.medic and 1 or 0)
                    end
                end
            end
            table.sort(rows, function(a, b)
                return a.cases > b.cases or a.cases == b.cases and a.medic < b.medic
            end)
            return rows
        end)
    end
    function Config.DatabaseWork(since, to)
        return step(function()
            local rows = {}
            for id, case in pairs(W.cases) do
                for _, member in ipairs(case.changed >= since and case.changed < to and W.crew[id] or {}) do
                    if member.medic ~= case.patient and (member.arrived > 0 or member.medic == case.medic) then
                        rows[#rows + 1] = {
                            id = id, about = case.patient, at = case.ended, paid = case.step == 0 and case.paid or 0, member = member.medic, name = member.name, counts = member.counts and true or false,
                            taken = member.taken, arrived = member.arrived, role = member.role,
                        }
                    end
                end
            end
            table.sort(rows, function(a, b)
                for _, field in ipairs({ "id", "role", "taken", "member" }) do
                    if a[field] ~= b[field] then
                        return a[field] < b[field]
                    end
                end
                return false
            end)
            return rows
        end)
    end
    function Config.DatabaseDuty(day, medic)
        local row = step(function()
            return copy(W.days[day .. " " .. medic]) or { duty = 0, skips = 0 }
        end)
        return row.duty, row.skips
    end
    function Config.DatabaseDutySave(day, medic, name, duty, skips)
        step(function()
            local row = W.sumOf(day, medic, name)
            row.duty, row.skips = math.max(row.duty, duty), math.max(row.skips, skips)
        end)
    end
    function Config.DatabaseMarked()
        return step(function()
            local rows = {}
            for _, entry in pairs(W.marked) do
                rows[#rows + 1] = copy(entry)
            end
            return rows
        end)
    end
    function Config.DatabaseMark(entry)
        step(function()
            W.marked[entry.patient] = copy(entry)
        end)
    end
    function Config.DatabaseUnmark(patient)
        step(function()
            W.marked[patient] = nil
        end)
    end
    function Config.DatabaseUp(identifier, id, case, again)
        step(function()
            if case then
                insert(case, again)
            end
            if W.downs[identifier] and W.downs[identifier].id == id then
                W.downs[identifier] = nil
            end
        end)
    end
    function Config.DatabaseCase(case, again)
        step(function()
            insert(case, again)
        end)
    end
    function Config.DatabaseFee(id, from, to, paid, bill, now)
        return step(function()
            local row = W.cases[id]
            if not row or row.step ~= from then
                return false
            end
            row.step, row.paid, row.bill, row.changed = to, paid, bill, math.max(row.changed, now or 0)
            return true
        end)
    end
    function Config.DatabaseFeeOf(id)
        return step(function()
            return copy(W.cases[id])
        end)
    end
    function Config.DatabaseTouch(id, now)
        step(function()
            if W.cases[id] then
                W.cases[id].changed = math.max(W.cases[id].changed, now)
            end
        end)
    end
    function Config.DatabaseFeesOpen()
        return step(function()
            local out = {}
            for _, row in pairs(W.cases) do
                if row.step > 0 then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseBill(bill, fee, paid, now)
        step(function()
            for _, row in pairs(W.cases) do
                if row.bill == bill then
                    row.fee, row.paid, row.changed = fee, paid, math.max(row.changed, now or 0)
                end
            end
        end)
    end
    function Config.DatabaseBills(after, since, limit)
        return step(function()
            local rows = {}
            for id, row in pairs(W.cases) do
                if id > after and row.bill > 0 and (row.ended >= since or row.paid < row.fee) then
                    rows[#rows + 1] = { id = id, bill = row.bill, fee = row.fee, paid = row.paid }
                end
            end
            table.sort(rows, function(a, b)
                return a.id < b.id
            end)
            return table.move(rows, 1, math.min(#rows, limit), 1, {})
        end)
    end
    function Config.DatabaseClean()
        W.cleaned = (W.cleaned or 0) + 1
        return W.cleaned < (W.piles or 0)
    end
    function Config.DatabaseMarks(identifier)
        return step(function()
            return W.users[identifier] and copy(W.users[identifier].marks) or nil
        end)
    end
end

--@ Starting and ending

local SHARED = { "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/shared/domain/things.lua", "raven_lib/adapters/hooks.lua" }
for _, name in ipairs({ "general", "locale", "events", "features", "death", "treatments", "calls", "dispatch" }) do
    SHARED[#SHARED + 1] = ("raven_ambulance/config/config.%s.lua"):format(name)
end

function W.boot(change)
    W.down, W.change = nil, change or W.change
    handlers, W.net = {}, {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.exempt, W.console = {}, {}, {}, {}, {}, {}, {}, {}, {}
    Config = nil
    local function say(_, text, ...)
        W.console[#W.console + 1] = text:format(...)
    end
    Console = { error = say, warning = say, loaded = function() end }
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs({ "features", "zones", "queue", "settings", "wait", "mode", "wire", "book", "crew" }) do
        load_module(("raven_ambulance/shared/domain/%s.lua"):format(name))
    end
    for _, file in ipairs({ "shared/domain/marks.lua", "adapters/locks.lua", "adapters/wallet.lua" }) do
        load_module("raven_lib/" .. file)
    end
    load_module("raven_ambulance/config/functions/config.others.server.lua")
    load_module("raven_ambulance/config/functions/config.functions.server.lua")
    framework()
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs({ "medics", "fees", "cases", "modes", "down", "blacklist", "records", "quiet", "dispatch", "calls", "service", "treat", "desk", "board", "exports", "main" }) do
        load_module(("raven_ambulance/server/%s.lua"):format(name))
    end
    W.run(200)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.down, W.players, W.leaving = {}, nil, {}, {}
    W.crashAt, W.failAt, W.dead = nil, nil, nil
    W.boot()
end

--@ Only raven_ambulance starts again, the players stay. off is how many seconds it was away
function W.restart(off)
    W.fire("onResourceStop", "raven_ambulance")
    threads, W.down, W.crashAt, W.failAt = {}, nil, nil, nil
    W.run((off or 0) * 1000)
    W.boot()
end

--@ Looking at what happened

function W.last(name, id)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_ambulance:" .. name and message.to == id then
            return message.args
        end
    end
end

function W.count(name, id)
    local n = 0
    for _, message in ipairs(W.sent) do
        n = n + (message.name == "raven_ambulance:" .. name and (id == nil or message.to == id) and 1 or 0)
    end
    return n
end

--@ What the screen of a player shows
function W.screen(id)
    local args = W.last("down", id)
    return args and MedicWire.down.unpack(args[1]), args and args[2] and MedicMode.unpack(args[2]), args and args[3]
end

--@ The last message of a player, and the value in it
function W.told(id)
    for i = #W.said, 1, -1 do
        if W.said[i].to == id then
            return W.said[i].key
        end
    end
end

function W.value(id)
    for i = #W.said, 1, -1 do
        if W.said[i].to == id then
            return W.said[i].args[1]
        end
    end
end

function W.event(name)
    for i = #W.heard, 1, -1 do
        if W.heard[i].name == "raven_ambulance:" .. name then
            return table.unpack(W.heard[i].args, 1, W.heard[i].args.n)
        end
    end
end

function W.isDead(id)
    return W.players[id].bag.isDead == true
end

function W.case()
    local best
    for _, row in pairs(W.cases) do
        best = (not best or row.id > best.id) and row or best
    end
    return best
end

function W.size(list)
    local n = 0
    for _ in pairs(list) do
        n = n + 1
    end
    return n
end

--@ A button of the screen, by its name
function W.press(id, name, stamp)
    CreateThread(function()
        W.events["raven_ambulance:ask"](id, MedicWire.ASK[name] or name, stamp)
    end)
    W.run(50)
end

--@ The menu of a medic. Lets the time of the treatment pass
function W.treat(id, name, target, extra, seconds)
    W.events["raven_ambulance:do"](id, MedicWire.DOES[name] or name, target, extra)
    W.run((seconds or 6) * 1000)
end

return W
