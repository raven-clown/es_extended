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
    W.errors, W.players, W.cars, W.rows, W.bags = {}, {}, {}, { cases = {}, cuffs = {}, records = {}, jail = {}, wanted = {} }, {}
    W.dead, W.change, W.hooks, W.slow, W.writes = nil, nil, nil, nil, 0
    W.halt, W.halted, W.lost = nil, nil, nil
    --@ What is saved of each player, the bills of raven_billing and the accounts of raven_banking. A crash leaves them
    W.saved, W.bills, W.accounts, W.refs, W.forbidden = {}, {}, { ["job:police"] = 0 }, {}, {}
    W.billFails, W.bankFails = nil, nil
    W.state = {
        raven_hold = "started", raven_garage = "started", raven_inventory = "started", raven_phone = "started", raven_gangsystem = "started", raven_ambulance = "started",
        raven_billing = "started", raven_banking = "started",
    }
    W.carried, W.garage, W.gangs, W.refuse = {}, {}, {}, nil
    --@ Who is in a match of raven_battleworld, and which resource calls an export
    W.matches, W.caller, W.open, W.searchWaits = {}, nil, nil, nil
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
        card = options.card or {}, bucket = options.bucket or 0, hands = false, down = false, skin = options.skin ~= false,
    }
    local saved = W.saved[identifier] or { cash = options.cash or 0, marks = {} }
    W.saved[identifier] = saved
    W.players[id].cash, W.players[id].marks = saved.cash, copy(saved.marks)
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

--@ Money and marks of a player go into their row together
function W.save(id)
    local live = W.players[id]
    W.saved[live.identifier] = { cash = live.cash, marks = copy(live.marks) }
end

function W.leave(id)
    source = id
    W.fire("playerDropped", "left")
    source = nil
    W.fire("esx:playerDropped", id, "left")
    W.save(id)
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
function SetPlayerRoutingBucket()
    error("only the framework changes the dimension of a player, or nobody hears of it")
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
function GetInvokingResource()
    return W.caller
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
--@ W.searchWaits are the ms a hook of raven_inventory takes, W.open is the page that is open: { searcher, target, robbing }
function Bag:searchPlayer(officer, target)
    if W.searchWaits then
        Wait(W.searchWaits)
    end
    W.searched, W.open = { officer, target }, { officer, target }
end
function Bag:isSearched(target)
    return W.open ~= nil and W.open[2] == target
end
function Bag:isRobbing(searcher)
    return W.open ~= nil and W.open[1] == searcher and W.open[3] == true
end
function Bag:endSearch(searcher)
    if W.open and W.open[1] == searcher then
        W.open = nil
    end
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
function Medics:revive(id, options)
    W.players[id].down = false
    W.go(id, options.at.x, options.at.y)
end
function Hold:forbid(id, on)
    W.forbidden[id] = on or nil
end

local Billing, Banking, Matches = {}, {}, {}

function Matches:isInMatch(id)
    return W.matches[id] == true
end

--@ Somebody goes into a match or comes out of it
function W.match(id, on)
    W.state.raven_battleworld = "started"
    W.matches[id] = on or nil
    W.fire("raven_battleworld:" .. (on and "entered" or "left"), id, "ABCD", on and 1 or nil)
    W.run(50)
end

--@ W.billFails is what it answers instead, or "throw"
function Billing:create(target, options)
    Wait(5)
    if W.billFails == "throw" then
        error("broken")
    elseif W.billFails then
        return false, W.billFails
    end
    for number, bill in pairs(W.bills) do
        if bill.ref == options.ref then
            return true, number
        end
    end
    local amount = 0
    for _, line in ipairs(options.reasons) do
        assert(line.amount >= 1 and line.label ~= "", "a line without an amount or a label")
        amount = amount + line.amount
    end
    assert(#options.reasons <= 20, "too many lines")
    W.bills[#W.bills + 1] = { id = #W.bills + 1, ref = options.ref, who = target, agency = options.agency, lines = options.reasons, amount = amount, paid = 0, owed = amount, state = "open" }
    return true, #W.bills
end
function Billing:getBill(number)
    if W.billFails then
        return false, W.billFails
    end
    return copy(W.bills[number])
end

--@ Pays some of a bill, cancels it, or gives it another amount
function W.pay(number, amount)
    local bill = W.bills[number]
    bill.paid, bill.owed = bill.paid + amount, bill.owed - amount
    bill.state = bill.owed == 0 and "paid" or "open"
    W.fire("raven_billing:paid", copy(bill), amount)
    W.run(100)
end
function W.cancel(number)
    local bill = W.bills[number]
    bill.state, bill.owed = "cancelled", 0
    W.fire("raven_billing:cancelled", copy(bill), "", bill.paid)
    W.run(100)
end

function Banking:add(account, amount, options)
    Wait(5)
    if W.bankFails then
        return false, W.bankFails
    elseif not W.accounts[account] then
        return false, "no_account"
    elseif not W.refs[options.ref] then
        W.refs[options.ref] = amount
        W.accounts[account] = W.accounts[account] + amount
    end
    return true
end

exports = setmetatable({
    raven_hold = Hold, raven_garage = Garage, raven_inventory = Bag, raven_phone = Phone, raven_gangsystem = Gangs, raven_ambulance = Medics, raven_billing = Billing, raven_banking = Banking,
    raven_battleworld = Matches,
}, { __call = function(_, name, fn)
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
            money = function()
                return live.cash
            end,
            take = function(_, amount)
                live.cash = live.cash - amount
            end,
            give = function(_, amount)
                live.cash = live.cash + amount
            end,
            marks = function()
                return copy(live.marks)
            end,
            mark = function(marks)
                live.marks = copy(marks)
            end,
            dress = function(clothes)
                if clothes and not live.skin then
                    return false
                end
                live.outfit = clothes
                return true
            end,
        }
    end
    function Config.FrameworkLeaving()
        return false
    end
    function Config.FrameworkSave(id)
        Wait(5)
        if W.players[id] and not W.dead then
            W.save(id)
        end
    end
    function Config.FrameworkDimension(id, bucket)
        W.players[id].bucket = bucket
    end
    function Config.FrameworkMove(id, place)
        W.moves[#W.moves + 1] = { id = id, x = place.x, y = place.y }
        if not W.players[id].deaf then
            W.go(id, place.x, place.y)
        end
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
    function Config.FrameworkEvent(name, run, options)
        options = options or {}
        W.events[name] = function(id, ...)
            local live = W.players[id]
            if not live or live.down and not options.down then
                return
            end
            local args = table.pack(...)
            for i = 1, args.n do
                local count = 0
                for _, value in pairs(type(args[i]) == "table" and args[i] or { args[i] }) do
                    count = count + 1
                    if type(value) == "table" or type(value) == "string" and #value > (options.bytes or 64) then
                        return
                    end
                end
                if count > 8 then
                    return
                end
            end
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
    function Config.FrameworkLog(title, message, actor, _, data)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = message
        W.about[#W.about + 1] = { title = title, actor = actor, data = data }
    end
end

--@ The tables. These do what the queries of config.database.lua do

--@ W.halt is the step at which the whole server goes down: W.halted is true then, and W.lost says that the step was still done
local function step(write)
    Wait(W.slow or 1)
    if W.dead then
        error("the database is away", 0)
    end
    W.writes = W.writes + 1
    if W.halt and W.writes >= W.halt then
        if W.lost and not W.halted and write then
            write()
        end
        W.halted = true
        Citizen.Await({})
    end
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
            for _, name in ipairs({ "cases", "records", "wanted" }) do
                for id in pairs(W.rows[name]) do
                    last = math.max(last, id)
                end
            end
            for _, row in pairs(W.rows.jail) do
                last = math.max(last, row.rev)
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

    ---@param fits fun(row: table): boolean
    local function records(fits)
        local out = {}
        for _, row in pairs(W.rows.records) do
            if fits(row) then
                out[#out + 1] = copy(row)
            end
        end
        table.sort(out, function(a, b)
            return a.id > b.id
        end)
        return out
    end
    function Config.DatabaseRecord(record, sentences)
        step(function()
            if record and not W.rows.records[record.id] then
                local row = copy(record)
                row.bill, row.paid, row.changed = 0, 0, record.at
                W.rows.records[record.id] = row
            end
            for _, row in ipairs(sentences) do
                local old = W.rows.jail[row.identifier]
                if not old or row.rev >= old.rev then
                    W.rows.jail[row.identifier] = copy(row)
                end
            end
        end)
    end
    function Config.DatabaseJailed()
        return step(function()
            local out = {}
            for _, row in pairs(W.rows.jail) do
                if row.inside then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseRecords(identifier, before, limit)
        return step(function()
            local out = records(function(row)
                return row.who == identifier and (not before or row.id < before)
            end)
            return table.move(out, 1, math.min(#out, limit), 1, {})
        end)
    end
    function Config.DatabaseTotals(list)
        return step(function()
            local out = {}
            for _, identifier in ipairs(list) do
                for _, row in pairs(W.rows.records) do
                    if row.who == identifier then
                        local sums = out[identifier] or { times = 0, jailed = 0, fines = 0, owed = 0 }
                        out[identifier] = sums
                        sums.times = sums.times + (row.kind == 1 and 1 or 0)
                        sums.jailed = sums.jailed + (row.kind == 1 and row.minutes > 0 and 1 or 0)
                        sums.fines, sums.owed = sums.fines + row.fine, sums.owed + row.owed
                    end
                end
            end
            return out
        end)
    end
    function Config.DatabaseLately(limit)
        return step(function()
            local out, seen = {}, {}
            for _, row in ipairs(records(function(row)
                return row.kind == 1
            end)) do
                if not seen[row.who] and #out < limit then
                    seen[row.who], out[#out + 1] = true, { identifier = row.who, name = row.name }
                end
            end
            return out
        end)
    end
    function Config.DatabaseSearch(text, limit)
        return step(function()
            local out = {}
            for identifier, name in pairs(W.names or {}) do
                if name:lower():find(text:lower(), 1, true) and #out < limit then
                    out[#out + 1] = { identifier = identifier, name = name }
                end
            end
            table.sort(out, function(a, b)
                return a.name < b.name
            end)
            return out
        end)
    end
    function Config.DatabasePerson(identifier)
        return step(function()
            return W.names and W.names[identifier] and { name = W.names[identifier], job = "unemployed", jobLabel = "Unemployed", sex = "f", birth = "1990-01-01" } or nil
        end)
    end
    function Config.DatabaseCharged(from, to)
        return step(function()
            local out = records(function(row)
                return row.kind == 1 and row.changed >= from and row.changed < to
            end)
            for _, row in ipairs(out) do
                row.crew = copy(W.rows.cases[row.case] and W.rows.cases[row.case].crew or {})
            end
            return out
        end)
    end
    function Config.DatabaseFine(id, from, to, bill, paid, owed, now)
        return step(function()
            local row = W.rows.records[id]
            if not row or row.step ~= from then
                return false
            end
            row.step, row.bill, row.paid, row.owed, row.changed = to, bill, paid, owed, now
            return true
        end)
    end
    function Config.DatabaseFineOf(id)
        return step(function()
            return copy(W.rows.records[id])
        end)
    end
    function Config.DatabaseFinesOpen()
        return step(function()
            return records(function(row)
                return row.step > 0
            end)
        end)
    end
    function Config.DatabaseUnpaid(after, limit)
        return step(function()
            local out = records(function(row)
                return row.id > after and row.bill > 0 and row.owed > 0
            end)
            table.sort(out, function(a, b)
                return a.id < b.id
            end)
            return table.move(out, 1, math.min(#out, limit), 1, {})
        end)
    end
    function Config.DatabaseBilled(bill, paid, owed, now)
        step(function()
            for _, row in pairs(W.rows.records) do
                if row.bill == bill and (row.paid ~= paid or row.owed ~= owed) then
                    row.paid, row.owed, row.changed = paid, owed, now
                end
            end
        end)
    end
    function Config.DatabaseMarks(identifier)
        return step(function()
            return W.saved[identifier] and copy(W.saved[identifier].marks)
        end)
    end
    function Config.DatabaseWanted(now)
        return step(function()
            local out = {}
            for _, row in pairs(W.rows.wanted) do
                if not row.ended and (row.till == 0 or row.till > now) then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseWantedOn(row)
        step(function()
            W.rows.wanted[row.id] = W.rows.wanted[row.id] or copy(row)
        end)
    end
    function Config.DatabaseWantedOff(id, now, by, byName)
        step(function()
            local row = W.rows.wanted[id]
            row.ended, row.endedBy, row.endedName = row.ended or now, row.endedBy or by, row.endedName or byName
        end)
    end
end

local SHARED <const> = { "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua" }
for _, name in ipairs({ "general", "locale", "events", "features", "jobs", "cuffs", "actions", "board", "charges", "jail", "records", "curfew" }) do
    SHARED[#SHARED + 1] = ("raven_police/config/config.%s.lua"):format(name)
end
local DOMAIN <const> = { "features", "rights", "wire", "settings", "book", "ring" }
local SERVER <const> = {
    "writer", "numbers", "officers", "people", "cuffs", "guard", "wanted", "actions", "cases", "history", "fees", "jail", "curfew", "charge", "records", "pages", "board", "exports", "main",
}

---@param change nil|fun(config: table)
function W.boot(change)
    W.change = change or W.change
    handlers, stateHandlers = {}, {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.about, W.out, W.console, W.moves = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    vector4 = function(x, y, z, w)
        return { x = x, y = y, z = z, w = w }
    end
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
    load_module("raven_lib/adapters/locks.lua")
    load_module("raven_lib/adapters/wallet.lua")
    load_module("raven_police/config/functions/config.others.server.lua")
    load_module("raven_police/config/functions/config.functions.server.lua")
    for _, name in ipairs({ "rules", "pile", "charges", "term", "bans" }) do
        load_module(("raven_police/shared/domain/%s.lua"):format(name))
    end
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
    W.halt, W.halted, W.lost, W.forbidden = nil, nil, nil, {}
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
