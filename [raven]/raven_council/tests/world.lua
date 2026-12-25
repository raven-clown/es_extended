--@ A server in memory for the tests: threads, a clock, players who walk, drive, die and leave, and the two tables.
--@ W.crash() ends everything that is not saved, W.restart() only the resource, W.boot() starts it

local W = {}
_G.W = W

local realTime = os.time
local threads, nowMs = {}, 0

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

Citizen = { CreateThreadNow = function(fn)
    resume({ co = coroutine.create(fn) })
end }

--@ Lets ms pass
function W.run(ms)
    local stop = nowMs + (ms or 0)
    while true do
        local list, nextAt, ran = threads, nil, false
        threads = {}
        for _, thread in ipairs(list) do
            if not W.down and thread.wake <= nowMs then
                ran = true
                resume(thread)
            else
                threads[#threads + 1] = thread
                nextAt = nextAt and math.min(nextAt, thread.wake) or thread.wake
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

--@ Threads that would do something within ms
function W.busy(ms)
    local count = 0
    for _, thread in ipairs(threads) do
        count = count + (thread.wake <= nowMs + ms and 1 or 0)
    end
    return count
end

--@ Starts fn in a thread, job.out is what it returned
function W.start(fn, ...)
    local args, job = table.pack(...), {}
    CreateThread(function()
        job.out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    return job
end

function W.call(fn, ...)
    local job = W.start(fn, ...)
    for _ = 1, 1000 do
        W.run(1)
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

function W.fresh()
    W.users, W.services, W.log = {}, {}, {}
    W.crashAt, W.failAt, W.failHow, W.down, W.dead, W.steps, W.slow = nil, nil, nil, nil, nil, 0, nil
    W.errors, W.players, W.held, W.jailed, W.refuse = {}, {}, {}, {}, nil
    W.state = { raven_hold = "started", raven_police = "started" }
    W.hooks, W.change = nil, nil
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

local handlers = {}

function W.fire(name, ...)
    for _, fn in ipairs(copy(handlers[name] or {})) do
        fn(...)
    end
end

function W.handlers(name)
    return #(handlers[name] or {})
end

--@ Players

function W.character(identifier, options)
    options = options or {}
    W.users[identifier] = { job = options.job or "unemployed", grade = options.grade or 0, onDuty = options.onDuty ~= false, name = options.name or identifier }
end

function W.enter(id, identifier, x, y)
    if not W.users[identifier] then
        W.character(identifier)
    end
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords, live.health, live.bucket = id, identifier, vector3(x or 0.0, y or 0.0, 30.0), 200, 0
    W.players[id] = live
    W.fire("esx:playerLoaded", id, { source = id, identifier = identifier }, false)
    W.run(20)
    return live
end

function W.quit(id)
    W.players[id].dropping = true
    W.fire("esx:playerDropped", id, "left")
    W.run(20)
    W.players[id] = nil
end

function W.move(id, x, y, z)
    W.players[id].coords = vector3(x, y, z or 3.5)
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
function vec4(x, y, z, w)
    return setmetatable({ x = x, y = y, z = z, w = w }, V)
end

function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
    return { name = name, fn = fn }
end
function RemoveEventHandler(handle)
    for i, fn in ipairs(handlers[handle.name]) do
        if fn == handle.fn then
            table.remove(handlers[handle.name], i)
            return
        end
    end
end
function CancelEvent()
    W.cancelled = (W.cancelled or 0) + 1
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = copy(table.pack(...)) }
    W.fire(name, ...)
end
function TriggerClientEvent(name, id, ...)
    local args = copy(table.pack(...))
    W.sent[#W.sent + 1] = { name = name, to = id, args = args }
    --@ A client that does what it is told
    if name == "raven_council:bring" and W.players[id] and not W.players[id].stubborn then
        W.players[id].coords, W.players[id].car = vector3(args[1], args[2], args[3]), nil
    end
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
function GetVehiclePedIsIn(ped)
    return W.players[ped - 1000].car or 0
end
function ClearPedTasksImmediately(ped)
    W.players[ped - 1000].car = nil
end
function GetPlayerRoutingBucket(id)
    return W.players[tonumber(id)].bucket
end
function GetCurrentResourceName()
    return "raven_council"
end
function GetResourceState(name)
    return W.state[name] or "missing"
end

local Hold, Police = {}, {}
function Hold:forbid(id, on)
    W.held[id] = on or nil
end
function Police:isJailed(id)
    return W.jailed[id] == true
end

exports = setmetatable({ raven_hold = Hold, raven_police = Police }, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.onDuty }
    function self.name()
        return live.name
    end
    return self
end

local function framework()
    function Config.FrameworkPlayer(id)
        local live = id and W.players[id]
        return live and not live.dropping and reader(live) or nil
    end
    function Config.FrameworkPlayerOf(identifier)
        for id, live in pairs(W.players) do
            if live.identifier == identifier then
                return Config.FrameworkPlayer(id)
            end
        end
    end
    function Config.FrameworkExempt(id, ms)
        W.exempt[#W.exempt + 1] = { id = id, ms = ms, before = #W.sent }
    end
    function Config.FrameworkWorld(id)
        W.players[id].bucket = 0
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
                if entries > CouncilWire.AROUND or depth == 0 or not small(key, 0) or not small(entry, depth - 1) then
                    return false
                end
            end
            return true
        end
        W.events[name] = function(id, ...)
            local live = W.players[id]
            if not live or live.dropping or live.health <= 0 and not down then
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
    function Config.FrameworkLog(title, message, actor, fields)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = { title = title, message = message, actor = actor, fields = fields }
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
            local service, line = 0, 0
            for id in pairs(W.services) do
                service = math.max(service, id)
            end
            for id, row in pairs(W.log) do
                line, service = math.max(line, id), math.max(service, row.service)
            end
            return { service, line }
        end))
    end
    function Config.DatabaseOpen()
        return step(function()
            local out = {}
            for _, row in pairs(W.services) do
                if row.ended == 0 then
                    local entry = copy(row)
                    entry.ended, entry.by, entry.byName = nil, row.by or "", row.byName or ""
                    out[#out + 1] = entry
                end
            end
            table.sort(out, function(a, b)
                return a.id < b.id
            end)
            return out
        end)
    end
    function Config.DatabaseSave(row)
        step(function()
            if W.refuse == row.id then
                error("Data too long", 0)
            end
            local old = W.services[row.id]
            if not old or row.rev > old.rev then
                row = copy(row)
                row.playerId = nil
                W.services[row.id] = row
            end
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
                if line.at >= filter.from and (not filter.about or filter.about == line.about) and (not filter.before or id < filter.before) then
                    local row = copy(line)
                    row.by, row.byName = line.by or "", line.byName or ""
                    rows[#rows + 1] = row
                end
            end
            table.sort(rows, function(a, b)
                return a.id > b.id
            end)
            return table.move(rows, 1, math.min(#rows, filter.limit), 1, {})
        end)
    end
    function Config.DatabaseClean(before)
        return step(function()
            for id, row in pairs(copy(W.services)) do
                W.services[id] = not (row.ended > 0 and row.ended < before) and row or nil
            end
            for id, row in pairs(copy(W.log)) do
                W.log[id] = row.at >= before and row or nil
            end
            return false
        end)
    end
    function Config.DatabaseName(identifier)
        return step(function()
            return W.users[identifier] and W.users[identifier].name
        end)
    end
end

--@ Starting and ending

local SHARED <const> = { "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua" }
for _, name in ipairs({ "general", "locale", "events", "features", "council", "service", "places" }) do
    SHARED[#SHARED + 1] = ("raven_council/config/config.%s.lua"):format(name)
end

function W.boot(change)
    W.down, W.change = nil, change or W.change
    handlers = {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.console, W.exempt, W.cancelled = {}, {}, {}, {}, {}, {}, {}, {}, {}, 0
    Config = nil
    local function say(_, text, ...)
        W.console[#W.console + 1] = text:format(...)
    end
    Console = { error = say, warning = say, cheat = say, loaded = function() end }
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs({ "features", "settings", "rules", "book", "wire" }) do
        load_module(("raven_council/shared/domain/%s.lua"):format(name))
    end
    load_module("raven_council/config/functions/config.others.server.lua")
    load_module("raven_council/config/functions/config.functions.server.lua")
    framework()
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs({ "council", "writer", "services", "work", "orders", "desk", "exports", "main" }) do
        load_module(("raven_council/server/%s.lua"):format(name))
    end
    W.run(200)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.down, W.players, W.held = {}, nil, {}, {}
    W.crashAt, W.failAt, W.dead = nil, nil, nil
    W.boot()
end

--@ Only raven_council starts again, the players stay
function W.restart()
    W.fire("onResourceStop", "raven_council")
    --@ What the database has got already is still written
    W.run(10)
    threads, W.down, W.crashAt, W.failAt, W.held = {}, nil, nil, nil, {}
    W.boot()
end

--@ Looking at what happened

function W.last(name, id)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_council:" .. name and message.to == id then
            return message.args
        end
    end
end

function W.sentTo(name, id)
    local count = 0
    for _, message in ipairs(W.sent) do
        count = count + (message.name == "raven_council:" .. name and message.to == id and 1 or 0)
    end
    return count
end

--@ The last text a player was shown
function W.told(id)
    for i = #W.said, 1, -1 do
        if W.said[i].to == id then
            return W.said[i].key, W.said[i].args
        end
    end
end

--@ What the menu gets when it asks, false without an answer
function W.ask(id, name, ...)
    W.events["raven_council:ask"](id, 7, CouncilWire.ASK[name] or name, { ... })
    W.run(300)
    local answer = W.last("answer", id)
    return answer and answer[2]
end

--@ What came with each event of this name on the server
function W.heardAll(name)
    local out = {}
    for _, event in ipairs(W.heard) do
        if event.name == "raven_council:" .. name then
            out[#out + 1] = event.args
        end
    end
    return out
end

--@ The spot the server gave a player
function W.spot(id)
    local args = W.last("service", id)
    return { x = args[3], y = args[4], z = args[5] }, args[1], args[2]
end

--@ Walks to the spot in the time it takes
function W.walk(id)
    local spot, at = W.spot(id), W.players[id].coords
    W.run(math.ceil(math.sqrt((spot.x - at.x) ^ 2 + (spot.y - at.y) ^ 2) / 5 * 1000))
    W.move(id, spot.x, spot.y)
end

function W.press(id)
    W.events["raven_council:work"](id)
end

--@ One honest task
function W.task(id)
    W.walk(id)
    W.press(id)
    W.run(5100)
end

return W
