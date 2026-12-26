--@ A server in memory for the tests: threads, a clock, players whose money and note are saved in one row and whose clothes in another write.
--@ W.crash() ends everything that is not in the tables, W.boot() starts the resource

local W = {}
_G.W = W

local realTime = os.time
local threads, nowMs = {}, 0

--@ Threads and time

W.epoch = realTime({ year = 2026, month = 12, day = 26, hour = 12 })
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
    W.users, W.outfits, W.locks, W.lastId = {}, {}, {}, 0
    W.steps, W.crashAt, W.failAt, W.failHow, W.down, W.dead, W.during = 0, nil, nil, nil, nil, nil, nil
    W.errors, W.players, W.leaving = {}, {}, {}
    W.refuse, W.locked, W.hooks, W.change, W.admin = nil, nil, nil, nil, nil
    threads = {}
end

--@ Every place where the power can go: before something is written and after it. failAt makes it say that it did not work, failHow =
--@ "after" does that although it was written, W.dead makes every one of them fail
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
    local fails = W.dead or W.failAt == W.steps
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

--@ Players

function W.character(identifier, cash, bank, skin)
    W.users[identifier] = { money = { money = cash or 0, bank = bank or 0 }, note = {}, items = {}, ranks = {}, gangs = {}, job = "none", grade = 0, skin = skin or { sex = 0, torso_1 = 1, torso_2 = 0, helmet_1 = -1 } }
end

local FIELDS = { "money", "note", "items", "ranks", "gangs", "job", "grade" }

local function save(live)
    local row = W.users[live.identifier]
    for _, field in ipairs(FIELDS) do
        row[field] = copy(live[field])
    end
end

function W.enter(playerId, identifier)
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords, live.duty, live.bucket = playerId, identifier, vector3(0.0, 0.0, 0.0), true, 0
    live.isNew = live.skin == false
    live.skin = live.skin or { sex = 0 }
    W.players[playerId] = live
    W.fire("esx:playerLoaded", playerId)
    return live
end

function W.quit(playerId)
    local live = W.players[playerId]
    W.fire("esx:playerDropped", playerId)
    W.players[playerId] = nil
    save(live)
end

--@ Events and what the game would do

local handlers, cancelled = {}, false
function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
function RegisterNetEvent(name, fn)
    AddEventHandler(name, fn)
end
function CancelEvent()
    cancelled = true
end
function W.fire(name, ...)
    cancelled = false
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
    return cancelled
end
function TriggerEvent(name, ...)
    W.heard[#W.heard + 1] = { name = name, args = table.pack(...) }
    W.fire(name, ...)
end
function TriggerClientEvent(name, playerId, ...)
    W.sent[#W.sent + 1] = { name = name, to = playerId, args = table.pack(...) }
end
function RegisterCommand(name, fn)
    W.commands[name] = fn
end

local vector = {
    __len = function(v)
        return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
    end,
}
function vector.__sub(a, b)
    return vector3(a.x - b.x, a.y - b.y, a.z - b.z)
end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, vector)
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
function GetPlayerName(id)
    return W.players[tonumber(id)] and "Name " .. W.players[tonumber(id)].identifier or nil
end
function GetEntityCoords(ped)
    return W.players[ped - 1000].coords
end
function GetPlayerRoutingBucket(id)
    return W.players[id].bucket
end
function GetEntityHealth()
    return 200
end
function GetCurrentResourceName()
    return "raven_skin"
end
function GetInvokingResource()
    return nil
end
function GetConvar(_, value)
    return value
end
function GetResourceState()
    return "missing"
end
function Player(id)
    return { state = { isDead = W.players[id] and W.players[id].dead } }
end

W.out = {}
exports = setmetatable({}, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.duty }
    function self.name()
        return "Name " .. live.identifier
    end
    function self.group()
        return live.group or "user"
    end
    function self.money(account)
        return live.money[account]
    end
    local function change(account, amount)
        live.money[account] = live.money[account] + amount
        W.fire(amount < 0 and "esx:removeAccountMoney" or "esx:addAccountMoney", live.source, account, math.abs(amount))
    end
    function self.take(account, amount)
        if W.refuse == "half" then
            amount = amount // 2
        end
        if W.refuse ~= "take" then
            change(account, -amount)
        end
    end
    function self.give(account, amount)
        change(account, amount)
    end
    function self.gangs()
        return live.gangs
    end
    function self.rank(name)
        return live.ranks[name] or 0
    end
    function self.item(name)
        return live.items[name] or 0
    end
    function self.note()
        return copy(live.note)
    end
    function self.setNote(note)
        if W.refuse == "note" and next(note) then
            error("no metadata")
        end
        live.note = copy(note)
    end
    return self
end

local function framework()
    function Config.FrameworkPlayer(id)
        return id and W.players[id] and reader(W.players[id]) or nil
    end
    function Config.FrameworkPlayerOf(identifier)
        for id, live in pairs(W.players) do
            if live.identifier == identifier then
                return Config.FrameworkPlayer(id)
            end
        end
    end
    function Config.FrameworkIdentifier(id)
        return W.players[id] and W.players[id].identifier
    end
    function Config.FrameworkSave(id)
        local live = W.players[id]
        step(function()
            if live and W.players[id] == live then
                save(live)
            end
        end)
    end
    function Config.FrameworkSkin(id)
        return W.players[id] and copy(W.players[id].skin)
    end
    function Config.FrameworkAppearance(id)
        local skin = W.players[id] and copy(W.players[id].skin)
        for key, value in pairs(skin and W.players[id].top or {}) do
            skin[key] = value
        end
        return skin
    end
    function Config.FrameworkWear(id, changes)
        local live = W.players[id]
        if not live or W.refuse == "wear" then
            return false
        end
        for key, value in pairs(changes) do
            live.skin[key] = value
        end
        return true
    end
    function Config.FrameworkSaveSkin(id)
        local live = W.players[id]
        local ok = pcall(step, function()
            W.users[live.identifier].skin = copy(live.skin)
        end)
        return ok
    end
    function Config.FrameworkOpenSkin(id, seconds)
        W.core[id] = { seconds = seconds }
        return true
    end
    function Config.FrameworkCloseSkin(id)
        W.core[id] = nil
    end
    function Config.FrameworkEditor(id)
        W.core[id] = { sliders = true }
    end
    function Config.FrameworkTakeOff(id)
        W.tookOff[#W.tookOff + 1] = id
    end
    function Config.FrameworkLocked()
        return W.locked == true
    end
    function Config.FrameworkCan(id, right, target)
        local rights = W.admin and W.admin[id]
        return rights ~= nil and rights ~= false and (rights == true or rights[right] == true) and (target == nil or target ~= W.boss)
    end
    function Config.FrameworkLists()
        return { { "police", "Police", { { 0, "Cadet" }, { 2, "Officer" } } } }, { { 12, "Hawks (HWK)" } }, { { "vip", "VIP", 3 } }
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
    function Config.FrameworkMessage(key, kind, ...)
        assert(type(Config.Locale[key]) == "string" or key:find("[%u ]"), "there is no text for " .. tostring(key))
        return key, kind, ...
    end
    function Config.FrameworkNotify(id, key, kind, ...)
        assert(type(Config.Locale[key]) == "string" or key:find("[%u ]"), "there is no text for " .. tostring(key))
        W.said[#W.said + 1] = { to = id, key = key, kind = kind, args = { ... } }
    end
    function Config.FrameworkLog(title)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = title
    end
end

--@ The tables. The functions do what the queries of config.database.lua do

local function database()
    local function number()
        W.lastId = W.lastId + 1
        return W.lastId
    end
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    function Config.DatabaseCreate()
        if W.dead then
            error("the database is away", 0)
        end
    end
    function Config.DatabaseNote(identifier)
        return step(function()
            return W.users[identifier] and copy(W.users[identifier].note) or nil
        end)
    end
    function Config.DatabaseOutfits(identifier)
        return step(function()
            local out = {}
            for _, row in ipairs(W.outfits) do
                if row.identifier == identifier then
                    out[#out + 1] = { id = row.id, name = row.name, sex = row.sex, clothes = copy(row.clothes) }
                end
            end
            return out
        end)
    end
    function Config.DatabaseOutfitAdd(identifier, outfit)
        return step(function()
            local id = number()
            W.outfits[#W.outfits + 1] = { id = id, identifier = identifier, name = outfit.name, sex = outfit.sex, clothes = copy(outfit.clothes) }
            return id
        end)
    end
    local function each(identifier, id, run)
        step(function()
            for i, row in ipairs(W.outfits) do
                if row.id == id and row.identifier == identifier then
                    return run(row, i)
                end
            end
        end)
    end
    function Config.DatabaseOutfitName(identifier, id, name)
        each(identifier, id, function(row)
            row.name = name
        end)
    end
    function Config.DatabaseOutfitDrop(identifier, id)
        each(identifier, id, function(_, i)
            table.remove(W.outfits, i)
        end)
    end
    function Config.DatabaseLocks()
        return copy(W.locks)
    end
    function Config.DatabaseLockPut(lock)
        return step(function()
            for _, row in ipairs(W.locks) do
                if row.sex == lock.sex and row.part == lock.part and row.piece == lock.piece and row.colour == lock.colour then
                    row.who, row.by, row.at = copy(lock.who), lock.by, lock.at
                    return row.id
                end
            end
            local row = copy(lock)
            row.id = number()
            W.locks[#W.locks + 1] = row
            return row.id
        end)
    end
    function Config.DatabaseLockDrop(id)
        step(function()
            for i, row in ipairs(W.locks) do
                if row.id == id then
                    return table.remove(W.locks, i)
                end
            end
        end)
    end
end

--@ Starting and ending

local SHARED = { "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua" }
W.CONFIG = { "general", "locale", "events", "features", "prices", "shops", "wardrobe", "locks", "staff", "pieces" }
W.DOMAIN = { "parts", "who", "locks", "features", "wire", "book" }

local ORIGIN = vector3(0.0, 0.0, 0.0)

function W.boot(change)
    W.down, W.change = nil, change or W.change
    handlers = {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out, W.core, W.tookOff, W.commands = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
    Config = nil
    W.console = {}
    local function say(_, text, ...)
        W.console[#W.console + 1] = text:format(...)
    end
    Console = { error = say, warning = say, loaded = function() end }
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    for _, name in ipairs(W.CONFIG) do
        load_module(("raven_skin/config/config.%s.lua"):format(name))
    end
    Config.Prices = { every = 100, torso = 150, hair = 120, arms = 0 }
    Config.Shops = {
        clothes = { parts = { "torso", "tshirt", "arms", "pants" }, points = ORIGIN },
        barber = { parts = { "hair" }, points = ORIGIN, prices = { once = 50 }, pay = "bank", wardrobe = false },
        police = { parts = { "torso" }, points = ORIGIN, who = { jobs = { police = 2 }, duty = true } },
        far = { parts = { "torso" }, points = vector3(500.0, 0.0, 0.0) },
        body = { parts = { "sex", "torso" }, points = ORIGIN },
    }
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs(W.DOMAIN) do
        load_module(("raven_skin/shared/domain/%s.lua"):format(name))
    end
    load_module("raven_lib/adapters/locks.lua")
    load_module("raven_skin/config/functions/config.functions.server.lua")
    framework()
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs({ "stock", "closet", "shop", "wardrobe", "staff", "desk", "exports", "main" }) do
        load_module(("raven_skin/server/%s.lua"):format(name))
    end
    W.run(500)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.down, W.players = {}, nil, {}
    W.crashAt, W.failAt, W.during, W.dead = nil, nil, nil, nil
    W.boot()
end

--@ What a player clicks

local requests = 0

function W.index(name)
    return SkinStock.book.byName[name].index
end

function W.open(playerId, name)
    W.events["raven_skin:open"](playerId, W.index(name))
    W.run(100)
end

local function lastOf(name, playerId)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_skin:" .. name and message.to == playerId then
            return message
        end
    end
end
W.last = lastOf

--@ The client closes a panel, the last one it got when no number is given
function W.shut(playerId, number)
    W.events["raven_skin:close"](playerId, number or lastOf("window", playerId).args[2])
end

function W.count(name, playerId)
    local count = 0
    for _, message in ipairs(W.sent) do
        if message.name == "raven_skin:" .. name and message.to == playerId then
            count = count + 1
        end
    end
    return count
end

--@ Answers what the page gets: ok and what comes with it, or false and the key of the text
function W.click(playerId, what, ...)
    requests = requests + 1
    local request = requests
    W.events["raven_skin:do"](playerId, request, SkinWire.DOES[what], ...)
    for _ = 1, 600 do
        W.run(100)
        if W.down then
            return nil
        end
        local answer = lastOf("answer", playerId)
        if answer and answer.args[1] == request then
            return table.unpack(answer.args, 2, answer.args.n)
        end
    end
end

function W.buy(playerId, changes, way)
    return W.click(playerId, "buy", SkinParts.pack(changes), way or SkinWire.CASH)
end

return W
