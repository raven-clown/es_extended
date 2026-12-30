--@ A server in memory for the tests: threads, a clock, players who are saved now and then, vehicles and dimensions. W.crash() forgets
--@ everything that was not saved, W.boot() starts raven_travel

local W = {}
_G.W = W

local realTime, realDate = os.time, os.date
local threads, nowMs = {}, 0

W.epoch = 1798459200
os.time = function(t)
    return t and realTime(t) or W.epoch + nowMs // 1000
end
os.date = function(form, at)
    return realDate(form, at or os.time())
end

function GetGameTimer()
    return nowMs
end
function CreateThread(fn)
    threads[#threads + 1] = { co = coroutine.create(fn), wake = nowMs }
end
function Wait(ms)
    coroutine.yield(nowMs + (ms or 0))
end
Citizen = { CreateThreadNow = CreateThread }

--@ W.each runs at every moment something happens, for a crash or somebody leaving in the middle
function W.run(ms)
    local stop = nowMs + (ms or 0)
    while true do
        local list, next_at, ran = threads, nil, false
        threads = {}
        for _, thread in ipairs(list) do
            if thread.wake <= nowMs then
                ran = true
                local ok, wake = coroutine.resume(thread.co)
                if not ok then
                    W.errors[#W.errors + 1] = tostring(wake)
                elseif coroutine.status(thread.co) ~= "dead" then
                    threads[#threads + 1] = { co = thread.co, wake = wake }
                end
            else
                threads[#threads + 1] = thread
            end
        end
        for _, thread in ipairs(threads) do
            next_at = math.min(next_at or thread.wake, thread.wake)
        end
        if ran and W.each then
            W.each(nowMs)
        end
        if not ran then
            if not next_at or next_at > stop then
                nowMs = stop
                return
            end
            nowMs = next_at
        end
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

local HOME <const> = { x = 0.0, y = 0.0, z = 30.0 }

function W.fresh()
    threads, W.each = {}, nil
    --@ Every test begins with a full second
    nowMs = (nowMs // 1000 + 1) * 1000
    W.epoch = 1798459200 - nowMs // 1000
    W.users, W.players, W.cars, W.states = {}, {}, {}, {}
    W.errors, W.stuck, W.refuse, W.locked, W.unknown, W.lag = {}, nil, nil, nil, nil, 0
end

--@ Players. What they have is in memory, saving writes everything of them together

function W.save(playerId)
    local live = W.players[playerId]
    W.users[live.identifier] = { money = copy(live.money), items = copy(live.items), meta = copy(live.meta), at = copy(live.at) }
end

function W.enter(playerId, identifier, more)
    local row = copy(W.users[identifier]) or { money = { money = 1000, bank = 1000 }, items = {}, meta = {}, at = copy(HOME) }
    local live = { source = playerId, identifier = identifier, health = 200, bucket = 0, job = "unemployed", grade = 0, duty = true, levels = {}, gangs = {} }
    for key, value in pairs(row) do
        live[key] = value
    end
    for key, value in pairs(more or {}) do
        live[key] = value
    end
    W.players[playerId] = live
    W.fire("esx:playerLoaded", playerId)
    return live
end

function W.quit(playerId)
    local live = W.players[playerId]
    live.dropping = true
    W.fire("esx:playerDropped", playerId)
    W.save(playerId)
    W.players[playerId] = nil
end

--@ people[1] is at the wheel
function W.car(people)
    local car = { people = people }
    for _, id in ipairs(people) do
        W.players[id].car = car
    end
    return car
end

--@ Events

local handlers = {}
function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
function W.fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = table.pack(name, ...)
end
function TriggerClientEvent(name, playerId, ...)
    W.sent[#W.sent + 1] = { name = name:gsub("^raven_travel:", ""), to = playerId, args = table.pack(...) }
end
function GetPlayers()
    local out = {}
    for id in pairs(W.players) do
        out[#out + 1] = tostring(id)
    end
    table.sort(out)
    return out
end
function GetCurrentResourceName()
    return "raven_travel"
end
function GetInvokingResource()
    return W.caller
end

W.out = {}
exports = setmetatable({}, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier }
    function self.name()
        return live.identifier
    end
    function self.job()
        return live.job, live.grade, live.duty
    end
    function self.money(account)
        return live.money[account] or 0
    end
    function self.item(name)
        return live.items[name] or 0
    end
    function self.take(kind, name, count)
        local list = kind == "item" and live.items or live.money
        if W.refuse == kind or (list[name] or 0) < count then
            return false
        end
        list[name] = list[name] - count
        return true
    end
    function self.give(kind, name, count)
        local list = kind == "item" and live.items or live.money
        if W.refuse == "give" and kind == "item" then
            return false
        end
        list[name] = (list[name] or 0) + count
        return true
    end
    function self.marked()
        return live.meta.travel
    end
    function self.mark(paid)
        live.meta.travel = paid and #paid > 0 and copy(paid) or nil
    end
    return self
end

local function framework()
    function Config.FrameworkPlayer(id)
        local live = W.players[id]
        return live and not live.dropping and reader(live) or nil
    end
    function Config.FrameworkPlace(id)
        local live = W.players[id]
        return live and { x = live.at.x, y = live.at.y, z = live.at.z, health = live.health } or nil
    end
    function Config.FrameworkSeat(id)
        local car = W.players[id] and W.players[id].car
        if not car then
            return nil
        end
        local riders = {}
        for _, other in ipairs(car.people) do
            if other ~= id then
                riders[#riders + 1] = other
            end
        end
        return { vehicle = car, driver = car.people[1] == id, riders = riders }
    end
    --@ W.stuck: the client never gets there. W.lag: it takes a while, and does what it was told in that order
    function W.lands(live, to)
        if not W.stuck then
            CreateThread(function()
                Wait(live.lag or W.lag)
                live.at = { x = to.x, y = to.y, z = to.z }
            end)
        end
    end
    function Config.FrameworkMove(id, to, place, seat)
        if W.refuse == "break" then
            error("the framework is broken")
        elseif W.refuse == "move" then
            return false, "full"
        end
        local people = { id }
        for _, rider in ipairs(seat and seat.riders or {}) do
            people[#people + 1] = rider
        end
        for _, one in ipairs(people) do
            local live = W.players[one]
            live.bucket = place.dimension or live.bucket
            live.exempt = true
            W.lands(live, to)
        end
        return true
    end
    function Config.FrameworkBack(people, before, at)
        for _, id in ipairs(people) do
            local live = W.players[id]
            live.bucket, live.exempt = before.bucket, at ~= nil
            if at then
                W.lands(live, at)
            end
        end
    end
    function Config.FrameworkArrived(id)
        W.players[id].exempt = false
    end
    function Config.FrameworkDimension(id)
        return { bucket = W.players[id].bucket }
    end
    function Config.FrameworkHits(run)
        W.hit = run
    end
    function Config.FrameworkLocked()
        return W.locked == true
    end
    function Config.FrameworkOnReady(run)
        run()
    end
    function Config.FrameworkUnknown(things)
        W.asked = things
        local out = {}
        for _, thing in ipairs(things) do
            local wrong = W.unknown and W.unknown[thing.name]
            out[thing] = wrong and (wrong ~= "room" or not thing.room) and wrong or nil
        end
        return out
    end
    function Config.FrameworkEvent(name, run)
        W.events[name] = run
    end
    function Config.FrameworkFlag(id, detail)
        W.flags[#W.flags + 1] = { id, detail }
    end
    function Config.FrameworkMessage(key, kind, value)
        assert(Config.Locale[key] or key:find("[%u ]"), "there is no text for " .. tostring(key))
        assert(not Config.Locale[key] or (Config.Locale[key]:find("%%s") ~= nil) == (value ~= nil), "the value for " .. tostring(key))
        return key, value
    end
    function Config.FrameworkNotify(id, key)
        assert(Config.Locale[key], "there is no text for " .. tostring(key))
        W.said[#W.said + 1] = { id, key }
    end
    function Config.FrameworkLog(title)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = title
    end
    for _, name in ipairs({ "dead", "cuffed", "jailed", "carried", "activity", "wanted" }) do
        Config.State[name] = function(id)
            if W.states[name] == "broken" then
                error("the other script is broken")
            end
            return W.states[name] ~= nil and W.states[name][id] == true
        end
    end
    Config.State.gangs = function(id)
        return W.players[id].gangs
    end
    Config.State.level = function(id, name)
        return W.players[id].levels[name] or 0
    end
end

local function at(x, w)
    return { x = x + 0.0, y = 0.0, z = 30.0, w = w or 0.0 }
end

--@ A point at 0 and one at 500 that only knows the second zone
local function places()
    Config.Points = { { name = "all", points = at(0) }, { name = "far", points = { at(500), at(600) }, zones = { "second" }, radius = 5 } }
    Config.Zones = {
        { name = "first", list = {
            { name = "square", label = "Square", to = { at(1000), at(1010), at(1020) }, price = 100, wait = 60 },
            { name = "arena", label = "Arena", to = at(2000), price = 5000 },
            { name = "farm", label = "Farm", to = at(3000), cars = at(3100, 90), price = 200, vehicle = "with", item = { name = "ticket", take = true } },
        } },
        { name = "second", list = {
            { name = "station", label = "Station", to = at(4000), jobs = { police = 2 }, hidden = true },
            { name = "club", label = "Club", to = at(5000), dimension = "club", countdown = 0 },
        } },
    }
end

local SHARED = {
    "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/things.lua", "raven_lib/adapters/hooks.lua", "raven_travel/config/config.general.lua",
    "raven_travel/config/config.locale.lua", "raven_travel/config/config.events.lua", "raven_travel/config/config.features.lua",
}

function W.boot(change)
    threads, handlers = {}, {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.console, W.caller = {}, {}, {}, {}, {}, {}, {}, {}, nil
    Config, W.hit = nil, nil
    local function line(_, text, ...)
        W.console[#W.console + 1] = select("#", ...) > 0 and text:format(...) or text
    end
    Console = { error = line, warning = line, loaded = function() end }
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    places()
    W.change = change or W.change
    if change then
        change(Config)
    end
    for _, name in ipairs({ "features", "book", "rules", "wire" }) do
        load_module(("raven_travel/shared/domain/%s.lua"):format(name))
    end
    Config.State = {}
    load_module("raven_travel/config/functions/config.functions.server.lua")
    framework()
    if W.setup then
        W.setup()
    end
    for _, name in ipairs({ "trips", "desk", "exports", "main" }) do
        load_module(("raven_travel/server/%s.lua"):format(name))
    end
    W.run(0)
end

--@ The whole server is gone, only what was saved is left
function W.crash()
    W.players, W.cars, W.each = {}, {}, nil
    W.boot(W.change)
end

local requests = 0

--@ What a player clicks: ok and the values of the answer, or false, the key of the text and its value
function W.click(playerId, what, value)
    requests = requests + 1
    local request = requests
    CreateThread(function()
        W.events["raven_travel:do"](playerId, request, TravelWire.DOES[what] or what, value)
    end)
    W.run(0)
    for _, message in ipairs(W.sent) do
        if message.name == "answer" and message.args[1] == request then
            return table.unpack(message.args, 2, message.args.n)
        end
    end
end

function W.got(playerId, name)
    local out = {}
    for _, message in ipairs(W.sent) do
        if message.to == playerId and message.name == name then
            out[#out + 1] = message.args
        end
    end
    return out
end

return W
