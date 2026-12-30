--@ A server in memory for the tests: threads, a clock, a core that saves players now and then, the farm clock of the real core and the
--@ table of the furnaces. W.crash() ends everything that is not saved, W.boot() starts the resource

local W = {}
_G.W = W

local realTime = os.time
local threads, nowMs = {}, 0

W.epoch = realTime({ year = 2026, month = 12, day = 29, hour = 12 })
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
W.copy = copy

--@ Every place where the power can go: before something is written and after it. failAt says that it did not work, failHow = "after" does
--@ that although it was written
local function step(write)
    W.steps = W.steps + 1
    if W.crashAt == W.steps then
        W.down = true
        Wait(0)
    end
    if W.during and W.during[1] == W.steps then
        W.during[2]()
    end
    Wait(1)
    local fails = W.failAt == W.steps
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

function W.fresh()
    W.users, W.rows = {}, {}
    W.steps, W.crashAt, W.failAt, W.failHow, W.down, W.during = 0, nil, nil, nil, nil, nil
    W.errors, W.players = {}, {}
    W.state = { raven_core = "started" }
    W.refuse, W.police, W.levels, W.xp, W.gangs, W.reports, W.logs, W.flags, W.noSave = nil, {}, nil, {}, {}, {}, {}, {}, nil
    W.game = nil
    threads = {}
end

W.ITEMS = {}
for name, weight in pairs({ rice = 1, flour = 1, bran = 1, iron = 2, parts = 1, wood = 1, hammer = 1, card = 0, gold = 1, stone = 1 }) do
    W.ITEMS[name] = { label = name, weight = weight, limit = name == "gold" and 5 or -1 }
end

function W.character(identifier, items, money)
    W.users[identifier] = { items = copy(items or {}), money = { money = money or 0, black_money = 0 }, meta = {}, job = "none", grade = 0, max = 200 }
end

local function save(live)
    W.users[live.identifier] = { items = copy(live.items), money = copy(live.money), meta = copy(live.meta), job = live.job, grade = live.grade, max = live.max }
    if W.onSave then
        W.onSave(live.identifier, W.users[live.identifier])
    end
end
W.step = step

local HERE = { x = 10.0, y = 10.0, z = 10.0 }

function W.enter(playerId, identifier)
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords, live.bucket = playerId, identifier, vector3(HERE.x, HERE.y, HERE.z), 0
    W.players[playerId] = live
    return live
end

---@param lost boolean|nil the core could not save them
function W.quit(playerId, lost)
    local live = W.players[playerId]
    live.dropping = true
    W.fire("esx:playerDropped", playerId)
    source = playerId
    W.fire("playerDropped")
    if not lost then
        save(live)
    end
    W.players[playerId] = nil
end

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
    W.sent[#W.sent + 1] = { name = name:gsub("^raven_process:", ""), to = playerId, args = table.pack(...) }
end

--@ The last thing of this name the player got
function W.got(name, playerId)
    for i = #W.sent, 1, -1 do
        if W.sent[i].name == name and (not playerId or W.sent[i].to == playerId) then
            return W.sent[i].args
        end
    end
end

function W.countOf(name)
    local count = 0
    for _, row in ipairs(W.sent) do
        count = count + (row.name == name and 1 or 0)
    end
    return count
end

--@ The key of the last message
function W.said(playerId)
    local args = W.got("notify", playerId)
    return args and (W.notice.key(args[1] // 4) or args[1]) or nil
end

function W.send(playerId, name, ...)
    W.events["raven_process:" .. name](playerId, ...)
    W.run(0)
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
function GetVehiclePedIsIn(ped)
    return W.players[ped - 1000].vehicle or 0
end
function GetPlayerRoutingBucket(id)
    local live = W.players[tonumber(id)]
    return live and live.bucket or 0
end
function GetPlayerName(id)
    return W.players[tonumber(id)] and W.players[tonumber(id)].identifier
end
function GetCurrentResourceName()
    return "raven_process"
end
function GetInvokingResource()
    return "raven_process"
end
function GetConvar(_, value)
    return value
end
function GetResourceState(name)
    return W.state[name] or "missing"
end
function Player(id)
    local live = W.players[tonumber(id)] or {}
    return { state = { isDead = live.dead, cuffed = live.cuffed } }
end

--@ The core

local Core = {}
local methods = {}

function methods.addInventoryItem(live, name, count, reason, force)
    local item, have = W.ITEMS[name], live.items[name] or 0
    if W.refuse == "give:" .. name and not force or not item or not force and item.limit >= 0 and have + count > item.limit then
        return false, "limit"
    end
    assert(math.type(count) == "integer" and count > 0, "bad count")
    live.items[name] = have + count
    return true
end
function methods.removeInventoryItem(live, name, count)
    if W.refuse == "take:" .. name or (live.items[name] or 0) < count then
        return false
    end
    assert(math.type(count) == "integer" and count > 0, "bad count")
    live.items[name] = live.items[name] > count and live.items[name] - count or nil
    return true
end
function methods.addAccountMoney(live, name, count)
    live.money[name] = live.money[name] + count
    return true
end
function methods.removeAccountMoney(live, name, count)
    live.money[name] = live.money[name] - count
    return true
end
function methods.getMeta(live)
    return copy(live.meta)
end
function methods.setMeta(live, key, value)
    live.meta[key] = copy(value)
end
function methods.clearMeta(live, key)
    live.meta[key] = nil
end

function Core:RunStaticPlayerMethod(playerId, method, ...)
    local live = W.players[playerId]
    if live then
        return methods[method](live, ...)
    end
end
function Core:getFields(playerId, list)
    W.reads = (W.reads or 0) + 1
    local live = W.players[playerId]
    if not live then
        return nil
    end
    local weight = 0
    for name, count in pairs(live.items) do
        weight = weight + W.ITEMS[name].weight * count
    end
    local all = { identifier = live.identifier, job = { name = live.job, grade = live.grade }, dropping = live.dropping == true, weight = weight, maxWeight = live.max }
    local out = {}
    for _, key in ipairs(list) do
        out[key] = all[key]
    end
    return out
end
function Core:getItemCount(playerId, name)
    return W.players[playerId] and (W.players[playerId].items[name] or 0)
end
function Core:getMoney(playerId, name)
    return W.players[playerId] and W.players[playerId].money[name]
end
function Core:getName(playerId)
    return W.players[playerId] and W.players[playerId].identifier
end
function Core:getJob(playerId)
    return { name = "police", onDuty = W.police[playerId] }
end
function Core:meetsRequirement(playerId, require)
    return W.players[playerId].vip == require.vip
end
function Core:isItemGuarded(playerId)
    return W.players[playerId] ~= nil and W.players[playerId].guarded == true
end
function Core:isReady()
    return true
end
function Core:report(playerId, reason, detail)
    W.reports[#W.reports + 1] = { playerId, reason, detail }
    return true
end
function Core:SavePlayer(playerId, cb)
    step(function()
        if W.players[playerId] and not W.noSave then
            save(W.players[playerId])
        end
    end)
    cb(true)
end
function Core:secureEvent(name, opts, handler)
    W.events[name] = function(playerId, ...)
        if select("#", ...) > opts.payload.args or not W.players[playerId] then
            return
        end
        for _, value in ipairs({ ... }) do
            if type(value) == "table" and next(value) ~= nil or type(value) == "string" and #value > 0 then
                return
            end
        end
        handler(playerId, ...)
    end
    return true
end
function Core:getSharedObject()
    return {
        GetPlayerIdFromIdentifier = function(identifier)
            for id, live in pairs(W.players) do
                if live.identifier == identifier then
                    return id
                end
            end
        end,
        GetExtendedPlayers = function()
            local out = {}
            for id in pairs(W.police) do
                out[#out + 1] = id
            end
            return out
        end,
        GetItems = function()
            return W.ITEMS
        end,
        GetConfig = function()
            return { { name = "money" }, { name = "black_money" } }
        end,
        DiscordLog = function(_, title, _, message, actor)
            W.logs[#W.logs + 1] = { title = title, message = message, actor = actor }
        end,
    }
end

W.out = {}
exports = setmetatable({
    raven_core = Core,
    raven_alljob = {
        getLevel = function(_, _, name)
            return W.levels and W.levels[name]
        end,
        addXp = function(_, _, name, amount)
            W.xp[name] = (W.xp[name] or 0) + amount
        end,
    },
    raven_gangsystem = {
        getGang = function(_, playerId, kind)
            local gang = W.gangs[playerId]
            return gang and (not kind or gang.type == kind) and gang or nil
        end,
    },
    raven_minigames = {
        start = function(_, playerId)
            W.asked = (W.asked or 0) + 1
            local waiting = promise.new()
            W.game = { player = playerId, over = function(won)
                waiting:resolve({ won = won })
            end }
            return Citizen.Await(waiting).won
        end,
        stop = function()
            if W.game then
                W.game.over(false)
            end
        end,
    },
}, { __call = function(_, name, fn)
    W.out[name] = fn
end })

MySQL = { ready = function(run)
    CreateThread(run)
end }

--@ The farm clock is the real one of the core
do
    local mine = Config
    Config, _G.Core = {}, { Flag = function(playerId, check, detail)
        W.flags[#W.flags + 1] = { playerId, check, detail }
    end }
    W.out = setmetatable({}, { __newindex = function(_, name, fn)
        Core[name] = function(_, ...)
            return fn(...)
        end
    end })
    load_module("raven_core/server/modules/farm.lua")
    Config, _G.Core, W.out = mine, nil, {}
end
local coreHandlers = handlers

--@ The table of the furnaces as the queries of config.database.lua leave it behind
local function database()
    local F = ProcessFurnace
    local function find(id)
        for i, row in ipairs(W.rows) do
            if row.id == id then
                return row, i
            end
        end
    end
    Config.DatabaseReady = CreateThread
    Config.DatabaseCreate = function()
    end
    Config.DatabaseThere = function()
        return #W.rows > 0
    end
    Config.DatabasePlaces = function()
        local out, at = {}, {}
        for _, row in ipairs(W.rows) do
            if not at[row.place] then
                at[row.place] = { place = row.place, count = 0 }
                out[#out + 1] = at[row.place]
            end
            at[row.place].count = at[row.place].count + 1
        end
        return out
    end
    Config.DatabaseLast = function()
        local most = 0
        for _, row in ipairs(W.rows) do
            most = math.max(most, row.id, row.turn)
        end
        return most
    end
    Config.DatabaseFurnaces = function(identifier)
        Wait(1)
        local out = {}
        for _, row in ipairs(W.rows) do
            if row.identifier == identifier then
                out[#out + 1] = copy(row)
            end
        end
        return out
    end
    Config.DatabaseFill = function(row)
        return step(function()
            for _, other in ipairs(W.rows) do
                if other.id == row.id or other.identifier == row.identifier and other.place == row.place and other.slot == row.slot then
                    error("duplicate", 0)
                end
            end
            W.rows[#W.rows + 1] = copy(row)
            return true
        end)
    end
    Config.DatabaseBurn = function(id)
        return step(function()
            local row = find(id)
            if row and row.state == F.BEGUN then
                row.state = F.BURNS
            end
        end)
    end
    Config.DatabaseDrop = function(id)
        return step(function()
            local row, i = find(id)
            if row and row.state == F.BEGUN then
                table.remove(W.rows, i)
            end
        end)
    end
    Config.DatabaseOwe = function(row, turn, upto, ends)
        return step(function()
            local mine = find(row.id)
            if not mine or mine.state ~= F.BURNS or mine.taken ~= row.taken then
                return false
            end
            mine.state, mine.turn, mine.upto, mine.ends = F.OWED, turn, upto, ends and 1 or 0
            return true
        end)
    end
    Config.DatabaseBack = function(id, turn)
        return step(function()
            local row = find(id)
            if row and row.state == F.OWED and row.turn == turn then
                row.state, row.turn, row.upto, row.ends = F.BURNS, 0, 0, 0
            end
        end)
    end
    Config.DatabaseClose = function(id, turn, ends)
        return step(function()
            local row, i = find(id)
            if row and row.state == F.OWED and row.turn == turn then
                if ends then
                    table.remove(W.rows, i)
                else
                    row.state, row.taken, row.turn, row.upto = F.BURNS, row.upto, 0, 0
                end
            end
        end)
    end
    Config.DatabaseMarks = function(identifier)
        Wait(1)
        local user = W.users[identifier]
        return user and RavenMarks.read(user.meta.raven_process) or nil
    end
end

--@ A run against a real database puts its own in place of this one, and hears of every save with W.onSave
W.database = database

local LIB <const> = { "shared/domain/notice.lua", "adapters/hooks.lua", "shared/domain/things.lua", "shared/domain/marks.lua", "adapters/wallet.lua", "adapters/locks.lua", "adapters/nearby.lua" }
local FILES <const> = {
    "shared/domain/book.lua", "shared/domain/rules.lua", "shared/domain/furnace.lua", "shared/domain/output.lua", "config/config.database.lua",
    "config/functions/config.framework.server.lua", "config/functions/config.functions.server.lua",
}
local SERVER <const> = { "clock", "gate", "trade", "ledger", "work", "furnace", "main" }

--@ A point everybody stands at, more are { at(20) }
function W.at(offset)
    return vector3(HERE.x + (offset or 0), HERE.y, HERE.z)
end

---@param change fun(config: table)|nil changes the config before the resource reads it
function W.boot(places, change)
    handlers = {}
    for name, list in pairs(coreHandlers) do
        handlers[name] = { table.unpack(list) }
    end
    W.events, W.sent, W.heard, W.down, W.out = {}, {}, {}, nil, {}
    threads = {}
    Config = nil
    for _, name in ipairs({ "general", "features", "effects", "locale", "events", "extensions" }) do
        load_module(("raven_process/config/config.%s.lua"):format(name))
    end
    for _, file in ipairs(LIB) do
        load_module("raven_lib/" .. file)
    end
    W.notice = RavenNotice.new(Config.Locale)
    Config.Places = copy(places)
    if change then
        change(Config)
    end
    for _, file in ipairs(FILES) do
        load_module("raven_process/" .. file)
    end
    W.database()
    W.places = places
    for _, file in ipairs(SERVER) do
        load_module("raven_process/server/" .. file .. ".lua")
    end
    W.run(10)
end

--@ The power is back: players come in with what was saved
function W.again(change)
    W.crashAt, W.failAt, W.failHow, W.during, W.noSave = nil, nil, nil, nil, nil
    W.players = {}
    W.boot(W.places, change)
end

return W
