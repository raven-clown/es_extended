--@ A server in memory for the tests: threads, a clock, players who are saved now and then, the tables of raven_rewards, a garage and a
--@ script with points. W.crash() ends everything that is not in the tables, W.restart() only the resource, W.boot() starts it

local W = {}
_G.W = W

local realTime, realDate = os.time, os.date
local threads, nowMs = {}, 0

--@ Threads and time. W.skew are seconds the clock of the computer is wrong

W.epoch, W.skew = 1798459200, 0
os.time = function(t)
    return t and realTime(t) or W.epoch + W.skew + nowMs // 1000
end
os.date = function(form, at)
    return realDate(form, at or os.time())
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

--@ Runs until nothing is left to do for ms
function W.run(ms)
    local stop = nowMs + (ms or 0)
    while true do
        local list, next_at, ran = threads, nil, false
        threads = {}
        for _, thread in ipairs(list) do
            local wake = thread.wake
            if not W.down and (type(wake) == "table" and wake.done or type(wake) == "number" and wake <= nowMs) then
                ran = true
                resume(thread)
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
            nowMs = math.max(nowMs + (next_at <= nowMs and 1 or 0), next_at)
        end
    end
end

function W.hours(count)
    W.run(math.floor(count * 3600000))
end

--@ Runs fn in a thread to its end and returns what it returned
function W.call(fn, ...)
    local args, out = table.pack(...), nil
    CreateThread(function()
        out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    for _ = 1, 600 do
        W.run(100)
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
W.copy = copy

--@ What survives

function W.fresh()
    W.users, W.people, W.days, W.claims, W.cars, W.points = {}, {}, {}, {}, {}, {}
    W.steps, W.crashAt, W.failAt, W.failHow, W.down, W.skew = 0, nil, nil, nil, nil, 0
    W.errors, W.players, W.state = {}, {}, { raven_garage = "started", raven_gameshop = "started" }
    W.limit, W.refuse, W.locked, W.during, W.plates, W.unknown, W.lost = nil, nil, nil, nil, 0, nil, nil
    W.queries = 0
    --@ Every test begins with a new day, Monday 2026-12-28
    W.epoch = 1798416000 - nowMs // 1000
    threads = {}
end

--@ Every place where the power can go: before something is written and after it. failAt makes it say that it did not work, failHow =
--@ "after" does that although it was written
local function step(write)
    W.queries = W.queries + 1
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    if W.during and W.during[1] == W.steps then
        W.during[2]()
    end
    Wait(1)
    local fails = W.failAt == W.steps or W.away
    if fails and (W.failHow or "before") == "before" then
        error("the database is away", 0)
    end
    local result = write and write()
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    if W.during and W.during[1] == W.steps then
        W.during[2]()
    end
    Wait(1)
    if fails then
        error("the answer got lost", 0)
    end
    return result
end

--@ Players. What they have is in memory, saving writes everything of them together. An identifier is char1:anna, its owner anna

function W.character(identifier)
    W.users[identifier] = { money = { money = 0, bank = 0 }, items = {}, weapons = {}, marks = {}, group = "user" }
end

local FIELDS = { "money", "items", "weapons", "marks", "group" }

local function save(live)
    local row = {}
    for _, field in ipairs(FIELDS) do
        row[field] = copy(live[field])
    end
    W.users[live.identifier] = row
end

function W.enter(playerId, identifier)
    if not W.users[identifier] then
        W.character(identifier)
    end
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords = playerId, identifier, vector3(0.0, 0.0, 0.0)
    W.players[playerId] = live
    W.fire("esx:playerLoaded", playerId)
    return live
end

function W.quit(playerId)
    local live = W.players[playerId]
    W.fire("esx:playerDropped", playerId)
    W.players[playerId] = nil
    if not W.lost then
        save(live)
    end
end

--@ Events and what the game would do

local handlers = {}
function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
function RegisterNetEvent(name, fn)
    AddEventHandler(name, fn)
end
function W.fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.fire(name, ...)
end
function TriggerClientEvent(name, playerId, ...)
    W.sent[#W.sent + 1] = { name = name, to = playerId, args = table.pack(...) }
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
function GetEntityHealth()
    return 200
end
function GetCurrentResourceName()
    return "raven_rewards"
end
function GetConvar(_, value)
    return value
end
function GetResourceState(name)
    return W.state[name] or "missing"
end
function Player(id)
    return { state = { isDead = W.players[id] and W.players[id].dead } }
end

--@ A garage

local Garage = {}

function Garage:newPlate()
    W.plates = W.plates + 1
    return ("RWD %03d"):format(W.plates)
end

function Garage:getVehicle(plate)
    return W.cars[plate] and { plate = plate, owner = W.cars[plate].owner } or nil
end

function Garage:addVehicle(identifier, plate, model, vtype, garage, opts)
    if W.cars[plate] then
        return false
    end
    return (pcall(step, function()
        W.cars[plate] = { owner = identifier, model = model, garage = garage, type = vtype, expires = opts.expires }
    end))
end

--@ A script with points. It remembers nothing, so asking it twice gives twice

local Points = {}

function Points:addPoints(playerId, count)
    if W.refuse == "points" then
        return false
    end
    step(function()
        local owner = W.players[playerId].identifier
        W.points[owner] = (W.points[owner] or 0) + count
    end)
    return true
end

W.out = {}
exports = setmetatable({ raven_garage = Garage, raven_gameshop = Points }, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier }
    self.owner = Config.Owner == "character" and live.identifier or live.identifier:gsub("^char%d+:", "")
    function self.name()
        return live.identifier
    end
    function self.group()
        return live.group
    end
    function self.count(thing)
        if thing.kind == "account" then
            return live.money[thing.name] or 0
        end
        return thing.kind == "weapon" and (live.weapons[thing.name] and 1 or 0) or live.items[thing.name] or 0
    end
    --@ W.limit is how many of one item fit
    function self.fits(things)
        local counts = {}
        for _, thing in ipairs(things) do
            counts[thing.name] = (counts[thing.name] or 0) + thing.count
            if thing.kind == "item" and W.limit and self.count(thing) + counts[thing.name] > W.limit then
                return "no_space"
            elseif thing.kind == "weapon" and (live.weapons[thing.name] or counts[thing.name] > 1) then
                return "have_weapon"
            end
        end
    end
    function self.hand(thing, count)
        if W.refuse == "hand" and thing.kind == "item" then
            count = count // 2
        elseif W.refuse == "break" then
            error("the framework is broken")
        end
        if thing.kind == "item" then
            live.items[thing.name] = (live.items[thing.name] or 0) + count
        elseif thing.kind == "account" then
            live.money[thing.name] = live.money[thing.name] + count
        else
            live.weapons[thing.name] = { ammo = thing.ammo }
        end
    end
    function self.unhand(thing, count)
        if thing.kind == "weapon" then
            live.weapons[thing.name] = nil
        elseif thing.kind == "account" then
            live.money[thing.name] = live.money[thing.name] - count
        else
            live.items[thing.name] = live.items[thing.name] - count
        end
    end
    function self.marks()
        return RavenMarks.read(live.marks)
    end
    function self.mark(marks)
        live.marks = copy(marks)
    end
    return self
end

local function framework()
    local premium = Config.FrameworkPremium
    function Config.FrameworkPlayer(id)
        return W.players[id] and reader(W.players[id]) or nil
    end
    function Config.FrameworkPlayerOf(identifier)
        for id, live in pairs(W.players) do
            if live.identifier == identifier then
                return Config.FrameworkPlayer(id)
            end
        end
    end
    Config.FrameworkPremium = premium or function(player)
        return player.group() == "vip"
    end
    function Config.FrameworkSave(id)
        local live = W.players[id]
        pcall(step, function()
            if live and W.players[id] == live then
                save(live)
            end
        end)
    end
    function Config.FrameworkLocked()
        return W.locked == true
    end
    function Config.FrameworkOnItems(run)
        run()
    end
    function Config.FrameworkUnknown(things)
        local out = {}
        for _, thing in ipairs(things) do
            if W.unknown and W.unknown[thing.name] then
                out[thing] = true
            end
        end
        return out
    end
    function Config.FrameworkEvent(name, run)
        W.events[name] = function(playerId, ...)
            local args = table.pack(...)
            CreateThread(function()
                run(playerId, table.unpack(args, 1, args.n))
            end)
        end
    end
    function Config.FrameworkFlag(id, detail)
        W.flags[#W.flags + 1] = { id = id, detail = detail }
    end
    --@ A text of a hook has spaces or a large letter, a key never does
    function Config.FrameworkMessage(key, kind)
        assert(Config.Locale[key] or key:find("[%u ]"), "there is no text for " .. tostring(key))
        return key, kind
    end
    function Config.FrameworkNotify(id, key, kind)
        assert(Config.Locale[key], "there is no text for " .. tostring(key))
        W.said[#W.said + 1] = { to = id, key = key, kind = kind }
    end
    function Config.FrameworkLog(title)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = title
    end
end

--@ The tables. The functions do what the queries of config.database.lua do

local function database()
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    function Config.DatabaseCreate()
        step()
    end
    function Config.DatabaseLast()
        local last = 0
        for id in pairs(W.claims) do
            last = math.max(last, id)
        end
        return last
    end
    function Config.DatabasePerson(owner)
        return step(function()
            return copy(W.people[owner])
        end)
    end
    function Config.DatabaseDays(owner, from)
        return step(function()
            local out = {}
            for day, seconds in pairs(W.days[owner] or {}) do
                out[day] = day >= from and seconds or nil
            end
            return out
        end)
    end
    function Config.DatabaseClaims(owner, from)
        return step(function()
            local out = {}
            for _, row in pairs(W.claims) do
                if row.owner == owner and (row.period >= from or row.state == 1) then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseSaveDays(rows)
        return step(function()
            for _, row in ipairs(rows) do
                W.days[row[1]] = W.days[row[1]] or {}
                W.days[row[1]][row[2]] = math.max(W.days[row[1]][row[2]] or 0, row[3])
            end
        end)
    end
    function Config.DatabaseSavePeople(rows)
        return step(function()
            for _, row in ipairs(rows) do
                local was = W.people[row[1]] or { premium = 0 }
                W.people[row[1]] = { start = row[2], last = row[3], count = row[4], premium = was.premium }
            end
        end)
    end
    function Config.DatabasePremium(owner, till)
        return step(function()
            W.people[owner] = W.people[owner] or { start = 0, last = -1, count = 0 }
            W.people[owner].premium = till
        end)
    end
    function Config.DatabaseBegin(row)
        return step(function()
            for _, other in pairs(W.claims) do
                if other.id == row.id or other.owner == row.owner and other.kind == row.kind and other.period == row.period and other.slot == row.slot and other.track == row.track then
                    return false
                end
            end
            W.claims[row.id] = {
                id = row.id, owner = row.owner, kind = row.kind, period = row.period, slot = row.slot, track = row.track, identifier = row.identifier, state = 1, step = 0, things = copy(row.things),
            }
            return true
        end)
    end
    local function change(id, field, value)
        step(function()
            if W.claims[id] and W.claims[id].state == 1 then
                W.claims[id][field] = value
            end
        end)
    end
    function Config.DatabaseStep(id, value)
        change(id, "step", value)
    end
    function Config.DatabaseThings(id, things)
        change(id, "things", copy(things))
    end
    function Config.DatabaseDone(id)
        change(id, "state", 3)
    end
    function Config.DatabaseCancel(id)
        step(function()
            local row = W.claims[id]
            if row and row.state == 1 and row.step == 0 then
                W.claims[id] = nil
            end
        end)
    end
    function Config.DatabaseClean(before)
        W.cleaned = before
    end
    function Config.DatabaseMarks(identifier)
        return step(function()
            return W.users[identifier] and copy(W.users[identifier].marks) or nil
        end)
    end
end

--@ Starting and ending

local SHARED = {
    "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/shared/domain/things.lua", "raven_lib/adapters/hooks.lua",
    "raven_rewards/config/config.general.lua", "raven_rewards/config/config.locale.lua", "raven_rewards/config/config.events.lua", "raven_rewards/config/config.features.lua",
    "raven_rewards/config/config.rewards.lua",
}
local DOMAIN = { "days", "features", "book", "rules", "wire", "claim" }
local SERVER = {
    "raven_lib/shared/domain/marks.lua", "raven_lib/adapters/locks.lua", "raven_lib/adapters/wallet.lua", "raven_rewards/config/functions/config.garage.server.lua",
    "raven_rewards/config/functions/config.custom.server.lua", "raven_rewards/config/functions/config.functions.server.lua",
}

local function rewards()
    Config.Day = { zone = "+00:00" }
    Config.Today = {
        { hours = 1, give = { item = "bread", count = 4 } },
        { hours = 2, give = { { item = "bread", count = 2 }, { account = "money", count = 100 }, { weapon = "weapon_bat" }, { vehicle = "sultan", days = 7 }, { custom = "points", count = 50 } } },
        { hours = 3, give = { item = "bread", count = 1 }, premium = true },
        { hours = 4, give = { vehicle = "blista" } },
        { hours = 5, give = { custom = "points", count = 10 } },
    }
    Config.Calendar = {
        normal = { { give = { item = "bread", count = 1 } }, { give = { account = "bank", count = 10 } }, { hours = 6, give = { account = "bank", count = 1000 } } },
        premium = { { give = { account = "bank", count = 77 } } },
    }
    Config.Streak = { steps = { { days = 2, give = { account = "bank", count = 5 } }, { days = 3, give = { account = "bank", count = 7 } } } }
end

function W.boot(change)
    W.down, W.change = nil, change or W.change
    handlers = {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.console = {}, {}, {}, {}, {}, {}, {}, {}
    Config = nil
    local function line(_, text, ...)
        W.console[#W.console + 1] = select("#", ...) > 0 and text:format(...) or text
    end
    Console = { error = line, warning = line, loaded = function() end }
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    rewards()
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs(DOMAIN) do
        load_module(("raven_rewards/shared/domain/%s.lua"):format(name))
    end
    for _, file in ipairs(SERVER) do
        load_module(file)
    end
    framework()
    database()
    if W.setup then
        W.setup()
    end
    for _, name in ipairs({ "people", "hands", "claims", "desk", "exports", "main" }) do
        load_module(("raven_rewards/server/%s.lua"):format(name))
    end
    W.run(500)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.down, W.players = {}, nil, {}
    W.crashAt, W.failAt, W.during, W.away = nil, nil, nil, nil
    W.boot()
end

--@ Only raven_rewards starts again, the players stay
function W.restart()
    W.fire("onResourceStop", "raven_rewards")
    W.run(50)
    threads, W.down, W.crashAt, W.failAt, W.during = {}, nil, nil, nil, nil
    W.boot()
end

--@ What a player clicks. Answers ok, the page, and the key of the text when it was refused

local requests = 0

function W.send(playerId, what, ...)
    requests = requests + 1
    W.events["raven_rewards:do"](playerId, requests, RewardWire.DOES[what] or what, ...)
    return requests
end

function W.answer(request)
    for _, message in ipairs(W.sent) do
        if message.name == "raven_rewards:answer" and message.args[1] == request then
            return message.args[2], message.args[3] and RewardWire.page.unpack(message.args[3]), message.args[4]
        end
    end
end

function W.click(playerId, what, ...)
    local request = W.send(playerId, what, ...)
    for _ = 1, 900 do
        W.run(50)
        if W.down then
            return nil
        end
        local ok, page, why = W.answer(request)
        if ok ~= nil then
            return ok, page, why
        end
    end
end

return W
