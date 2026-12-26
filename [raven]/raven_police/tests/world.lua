--@ A server in memory for the tests: threads, a clock, players and vehicles on a map, the three tables, and the resources raven_police asks.
--@ W.boot() starts it, W.restart() starts only the resource again, W.crash() loses everything that is not in the tables

local W = {}
_G.W = W

local realTime, realDate = os.time, os.date
local threads, nowMs = {}, 0

--@ A Friday
W.epoch = realTime({ year = 2026, month = 12, day = 25, hour = 12 })
os.time = function(t)
    return t and realTime(t) or W.epoch + nowMs // 1000
end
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
            if type(wake) == "table" and wake.done or type(wake) == "number" and wake <= nowMs then
                ran = true
                resume(thread)
            else
                threads[#threads + 1] = thread
                if type(wake) == "number" then
                    nextAt = nextAt and math.min(nextAt, wake) or wake
                end
            end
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

function W.minutes(n)
    W.run(n * 60000)
end

--@ How many threads are asleep, for finding a loop that never ends
function W.threads()
    return #threads
end

--@ Runs fn in a thread and answers what it returned
function W.call(fn, ...)
    local args, out = table.pack(...), nil
    CreateThread(function()
        out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    for _ = 1, 2000 do
        W.run(50)
        if out then
            return table.unpack(out, 1, out.n)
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
    return setmetatable(out, getmetatable(value))
end
W.copy = copy

function W.fresh()
    W.errors, W.players, W.cars, W.rows, W.bags = {}, {}, {}, { cases = {}, cuffs = {} }, {}
    W.dead, W.change, W.hooks, W.slow, W.writes = nil, nil, nil, nil, 0
    W.state = { raven_hold = "started", raven_garage = "started", raven_inventory = "started", raven_phone = "started", raven_gangsystem = "started", raven_ambulance = "started" }
    W.carried, W.garage, W.gangs, W.refuse = {}, {}, {}, nil
    W.impounded, W.searched, W.kicked, W.garageFails, W.names = nil, nil, nil, nil, nil
    threads, nowMs = {}, 0
end

local handlers, stateHandlers = {}, {}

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
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.fire(name, ...)
end

function TriggerClientEvent(name, id, ...)
    W.sent[#W.sent + 1] = { name = name, to = id, args = copy(table.pack(...)) }
    --@ The game of a player sits down when it is told to, unless the test says that it does not listen
    if name == "raven_police:seat" and not (W.players[id] and W.players[id].deaf) then
        local netId, inside = ...
        SetTimeout(100, function()
            if inside then
                W.sit(id, netId)
            else
                W.sit(id, nil)
            end
        end)
    end
end

function AddStateBagChangeHandler(key, _, fn)
    stateHandlers[key] = fn
end

function GetPlayerFromStateBagName(name)
    return tonumber(name:match("^player:(%d+)$")) or 0
end

function Player(id)
    W.bags[id] = W.bags[id] or {}
    local bag = W.bags[id]
    return { state = setmetatable({ set = function(_, key, value)
        W.bag(id, key, value)
    end }, { __index = bag }) }
end

--@ Also what a client can do with its own state
function W.bag(id, key, value)
    W.bags[id] = W.bags[id] or {}
    if stateHandlers[key] then
        stateHandlers[key]("player:" .. id, key, value)
    end
    W.bags[id][key] = value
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

--@ People: ped is 1000 + id. Vehicles: entity and network id are 5000 and more

---@param options table|nil { job, grade, onDuty, at, name, card, bucket }
function W.join(id, identifier, options)
    options = options or {}
    W.players[id] = {
        id = id, identifier = identifier, name = options.name or identifier, job = options.job or "unemployed", grade = options.grade or 0, onDuty = options.onDuty ~= false, coords = vector3(options.at or 0.0, 0.0, 0.0),
        card = options.card or {}, bucket = options.bucket or 0, hands = false, down = false,
    }
    W.bags[id] = {}
    W.fire("esx:playerLoaded", id)
    W.run(10)
    return W.players[id]
end

function W.officer(id, identifier, options)
    options = options or {}
    options.job, options.grade = options.job or "police", options.grade or 4
    return W.join(id, identifier, options)
end

function W.leave(id)
    W.fire("esx:playerDropped", id, "left")
    W.players[id], W.bags[id] = nil, nil
    W.run(10)
end

function W.setJob(id, job, grade, onDuty)
    local live = W.players[id]
    live.job, live.grade, live.onDuty = job, grade or 0, onDuty ~= false
    W.fire("esx:setJob", id)
    W.run(1)
end

function W.setDuty(id, on)
    W.players[id].onDuty = on
    W.fire("esx:setDuty", id, on)
    W.run(1)
end

function W.go(id, x, y)
    W.players[id].coords = vector3(x + 0.0, (y or 0) + 0.0, 0.0)
end

---@param options table|nil { at, locked, speed, bucket, plate }
function W.car(entity, options)
    options = options or {}
    W.cars[entity] = {
        coords = vector3(options.at or 0.0, 0.0, 0.0), plate = options.plate or "RAVEN 1", locked = options.locked == true, speed = options.speed or 0.0, bucket = options.bucket or 0, seats = {}, most = options.most or 2,
    }
    return W.cars[entity]
end

---@param seat integer|nil
function W.sit(id, entity, seat)
    for _, car in pairs(W.cars) do
        for index, who in pairs(car.seats) do
            if who == id then
                car.seats[index] = nil
            end
        end
    end
    if entity and W.cars[entity] then
        for index = seat or 1, W.cars[entity].most do
            if not W.cars[entity].seats[index] then
                W.cars[entity].seats[index] = id
                break
            end
        end
    end
end

local function alive(entity)
    return W.players[entity - 1000] or W.cars[entity]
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
function GetEntityCoords(entity)
    return alive(entity).coords
end
function GetEntityHeading()
    return 90.0
end
function GetPlayerRoutingBucket(id)
    return W.players[tonumber(id)].bucket
end
function GetEntityRoutingBucket(entity)
    return W.cars[entity].bucket
end
function GetVehiclePedIsIn(ped)
    for entity, car in pairs(W.cars) do
        for _, who in pairs(car.seats) do
            if who == ped - 1000 then
                return entity
            end
        end
    end
    return 0
end
function GetPedInVehicleSeat(entity, seat)
    local who = W.cars[entity].seats[seat]
    return who and 1000 + who or 0
end
function TaskLeaveVehicle(ped)
    W.kicked = (W.kicked or 0) + 1
    if not W.players[ped - 1000].deaf then
        W.sit(ped - 1000, nil)
    end
end
function NetworkGetEntityFromNetworkId(netId)
    return W.cars[netId] and netId or W.players[netId - 1000] and netId or 0
end
function NetworkGetNetworkIdFromEntity(entity)
    return entity
end
function NetworkGetEntityOwner(entity)
    return entity - 1000
end
function DoesEntityExist(entity)
    return alive(entity) ~= nil
end
function GetEntityType(entity)
    return W.cars[entity] and 2 or 1
end
function IsPedAPlayer(entity)
    return W.players[entity - 1000] ~= nil
end
function GetVehicleNumberPlateText(entity)
    return W.cars[entity].plate
end
function GetEntitySpeed(entity)
    return W.cars[entity].speed
end
function GetVehicleDoorLockStatus(entity)
    return W.cars[entity].locked and 2 or 1
end
function DeleteEntity(entity)
    W.cars[entity] = nil
end
function IsPedRagdoll(ped)
    return W.players[ped - 1000].fallen == true
end
function GetSelectedPedWeapon(ped)
    return W.players[ped - 1000].weapon or 0
end
function GetEntityHealth()
    return 200
end
function joaat(text)
    local hash = 0
    for i = 1, #text do
        hash = (hash * 31 + text:byte(i)) & 0x7fffffff
    end
    return hash
end
function GetCurrentResourceName()
    return "raven_police"
end
function GetResourceState(name)
    return W.state[name] or "missing"
end

--@ The other resources

local Hold, Garage, Bag, Phone, Gangs, Medics = {}, {}, {}, {}, {}, {}

function Hold:carry(officer, target, pose)
    if W.refuse then
        return false, W.refuse
    end
    W.carried[officer], W.pose = target, pose
    return true
end
function Hold:release(id)
    for officer, target in pairs(W.carried) do
        if officer == id or target == id then
            W.carried[officer] = nil
            return true
        end
    end
    return false
end
function Hold:getCarried(id)
    return W.carried[id]
end
function Hold:isCarried(id)
    for _, target in pairs(W.carried) do
        if target == id then
            return true
        end
    end
    return false
end
--@ W.garage = { [plate] = { owner, group, issued = entity, stored } }
function Garage:ownerOf(plate)
    Wait(5)
    return W.garage[plate] and W.garage[plate].owner or false
end
function Garage:groupOf(plate)
    return W.garage[plate] and W.garage[plate].group or nil
end
function Garage:getVehicle(plate)
    local row = W.garage[plate]
    return row and { plate = plate, owner = row.owner, stored = row.stored == true, props = { issued = row.issued } } or nil
end
function Garage:isIssued(entity, plate)
    return W.garage[plate].issued == entity
end
function Garage:impound(plate, reason)
    if W.garageFails then
        return false
    end
    W.impounded = { plate, reason }
    return true
end
function Bag:searchPlayer(officer, target)
    W.searched = { officer, target }
end
function Bag:isHandsUp(id)
    return W.players[id].hands
end
function Bag:setHandsUp(id, up)
    W.players[id].hands = up
end
function Phone:getNumber(identifier)
    return "081552" .. #identifier
end
function Phone:formatNumber(number)
    return number:sub(1, 3) .. " " .. number:sub(4)
end
function Gangs:getInfo(id)
    return W.gangs[id]
end
function Gangs:getGang(id, kind)
    for _, gang in pairs(W.gangs) do
        if gang.type == kind and gang.members[id] then
            return gang
        end
    end
end
function Medics:isDown(id)
    return W.players[id] ~= nil and W.players[id].down
end

exports = setmetatable({ raven_hold = Hold, raven_garage = Garage, raven_inventory = Bag, raven_phone = Phone, raven_gangsystem = Gangs, raven_ambulance = Medics }, { __call = function(_, name, fn)
    W.out[name] = fn
end })

local function framework()
    function Config.FrameworkPlayer(id)
        local live = id and W.players[id]
        if not live then
            return nil
        end
        return {
            source = id, identifier = live.identifier, job = { name = live.job, grade = live.grade, onDuty = live.onDuty },
            name = function()
                return live.name
            end,
            card = function()
                return { name = live.name, job = live.job, jobLabel = live.job:sub(1, 1):upper() .. live.job:sub(2), birth = live.card.birth, sex = live.card.sex, height = live.card.height }
            end,
        }
    end
    function Config.FrameworkPlayerOf(identifier)
        for id, live in pairs(W.players) do
            if live.identifier == identifier then
                return Config.FrameworkPlayer(id)
            end
        end
    end
    function Config.FrameworkExempt(id)
        W.exempt = id
    end
    function Config.FrameworkEvent(name, run, down)
        W.events[name] = function(id, ...)
            local live = W.players[id]
            if not live or live.down and not down then
                return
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

local function step(write)
    Wait(W.slow or 1)
    if W.dead then
        error("the database is away", 0)
    end
    W.writes = W.writes + 1
    return write and write()
end

local function database()
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    Config.DatabaseSilence = "no answer"
    function Config.DatabaseCreate()
        step()
    end
    function Config.DatabaseWrites()
        step()
    end
    function Config.DatabaseLast()
        return step(function()
            local last = 0
            for id in pairs(W.rows.cases) do
                last = math.max(last, id)
            end
            return last
        end)
    end
    function Config.DatabaseCuffs()
        return step(function()
            local out = {}
            for _, row in pairs(W.rows.cuffs) do
                out[#out + 1] = copy(row)
            end
            return out
        end)
    end
    function Config.DatabaseCuffsOn(row)
        step(function()
            W.rows.cuffs[row.identifier] = copy(row)
        end)
    end
    function Config.DatabaseCuffsOff(identifier)
        step(function()
            W.rows.cuffs[identifier] = nil
        end)
    end
    function Config.DatabaseCase(case)
        step(function()
            W.rows.cases[case.id] = W.rows.cases[case.id] or copy(case)
            W.rows.cases[case.id].changed = W.rows.cases[case.id].changed or case.ended
        end)
    end
    function Config.DatabaseHistory(filter)
        return step(function()
            local out = {}
            for _, row in pairs(W.rows.cases) do
                local member = not filter.member
                for _, who in ipairs(row.crew) do
                    member = member or who.member == filter.member
                end
                if member and (not filter.kind or row.kind == filter.kind) and (not filter.by or row.by == filter.by) and (not filter.result or row.result == filter.result)
                    and (not filter.from or row.ended >= filter.from) and (not filter.to or row.ended < filter.to)
                    and (not filter.ended or row.ended < filter.ended or row.ended == filter.ended and row.id < filter.id) then
                    out[#out + 1] = copy(row)
                end
            end
            table.sort(out, function(a, b)
                return a.ended > b.ended or a.ended == b.ended and a.id > b.id
            end)
            return table.move(out, 1, math.min(#out, filter.limit), 1, {})
        end)
    end
    function Config.DatabaseWork(from, to)
        return step(function()
            local out = {}
            for _, row in pairs(W.rows.cases) do
                if row.changed >= from and row.changed < to and row.taken > 0 then
                    out[#out + 1] = copy(row)
                end
            end
            table.sort(out, function(a, b)
                return a.id < b.id
            end)
            return out
        end)
    end
    function Config.DatabaseClean()
        return false
    end
    function Config.DatabaseName(identifier)
        return step(function()
            return W.names and W.names[identifier]
        end)
    end
end

local SHARED <const> = { "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua" }
for _, name in ipairs({ "general", "locale", "events", "features", "jobs", "cuffs", "actions", "board" }) do
    SHARED[#SHARED + 1] = ("raven_police/config/config.%s.lua"):format(name)
end
local DOMAIN <const> = { "features", "rights", "wire", "settings", "book" }
local SERVER <const> = { "writer", "officers", "people", "cuffs", "actions", "cases", "history", "board", "exports", "main" }

---@param change nil|fun(config: table)
function W.boot(change)
    W.change = change or W.change
    handlers, stateHandlers = {}, {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.console = {}, {}, {}, {}, {}, {}, {}, {}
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
    for _, name in ipairs(DOMAIN) do
        load_module(("raven_police/shared/domain/%s.lua"):format(name))
    end
    load_module("raven_lib/shared/domain/marks.lua")
    load_module("raven_police/config/functions/config.others.server.lua")
    load_module("raven_police/config/functions/config.functions.server.lua")
    load_module("raven_police/shared/domain/rules.lua")
    load_module("raven_police/shared/domain/pile.lua")
    framework()
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs(SERVER) do
        load_module(("raven_police/server/%s.lua"):format(name))
    end
    W.run(100)
end

--@ Only raven_police starts again, the players stay
function W.restart()
    W.fire("onResourceStop", "raven_police")
    W.run(50)
    threads = {}
    W.boot()
end

--@ The whole server is gone
function W.crash()
    threads, W.players, W.cars, W.bags, W.carried, W.dead = {}, {}, {}, {}, {}, nil
    W.boot()
end

--@ Looking at what happened

---@return table|nil args of the last message of this name to a player
function W.last(name, id)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_police:" .. name and message.to == id then
            return message.args
        end
    end
end

---@return integer how many messages of this name a player got
function W.count(name, id)
    local count = 0
    for _, message in ipairs(W.sent) do
        count = count + (message.name == "raven_police:" .. name and message.to == id and 1 or 0)
    end
    return count
end

--@ The key of the last text a player was shown
function W.told(id)
    for i = #W.said, 1, -1 do
        if W.said[i].to == id then
            return W.said[i].key, #W.said[i].args > 0 and W.said[i].args or nil
        end
    end
end

---@return table[] args of each own event of this name
function W.events_of(name)
    local out = {}
    for _, event in ipairs(W.heard) do
        if event.name == "raven_police:" .. name then
            out[#out + 1] = event.args
        end
    end
    return out
end

--@ An officer presses something in the menu, and the time it takes passes
function W.act(id, what, target, netId, ms)
    W.events["raven_police:do"](id, PoliceWire.DOES[what] or what, target, netId)
    W.run(ms or 12000)
end

function W.op(id, what, a, b)
    W.events["raven_police:op"](id, PoliceWire.OP[what] or what, a, b)
    W.run(100)
end

---@return table|false|nil
function W.page(id, options, code)
    W.events["raven_police:page"](id, 7, code or 1, options or {})
    W.run(200)
    local answer = W.last("paged", id)
    return answer and answer[2]
end

--@ Puts handcuffs on for a test that is about something else
function W.cuff(id)
    assert(W.out.setCuffed(id, true))
    W.run(20)
end

return W
