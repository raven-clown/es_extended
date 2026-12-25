--@ A server in memory for the tests: threads, a clock, players who are saved now and then, the table of raven_market, a gang system and a
--@ garage with tables of their own. W.crash() ends everything that is not in the tables, W.restart() only the resource, W.boot() starts it

local W = {}
_G.W = W

local realTime = os.time
local threads, nowMs = {}, 0

--@ Threads and time

W.epoch = realTime({ year = 2026, month = 12, day = 24, hour = 12 })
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

--@ What survives

function W.fresh()
    W.users, W.orders = {}, {}
    W.gangs, W.refs, W.cars, W.rewards, W.own, W.unready = {}, {}, {}, {}, {}, nil
    W.steps, W.crashAt, W.failAt, W.failHow, W.down = 0, nil, nil, nil, nil
    W.errors, W.players, W.leaving, W.state = {}, {}, {}, { raven_gangsystem = "started", raven_garage = "started" }
    W.limit, W.room, W.refuse, W.refuseName, W.locked, W.during, W.plates = nil, nil, nil, nil, nil, nil, 0
    threads = {}
end

--@ Every place where the power can go: before something is written and after it. failAt makes it say that it did not work, failHow =
--@ "after" does that although it was written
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

--@ Players. What they have is in memory, saving writes everything of them together

function W.character(identifier, cash, bank)
    W.users[identifier] = { money = { money = cash or 0, bank = bank or 0, black_money = 0 }, items = {}, weapons = {}, marks = {}, job = "none", grade = 0 }
end

local FIELDS = { "money", "items", "weapons", "marks", "job", "grade" }

local function save(live)
    local row = {}
    for _, field in ipairs(FIELDS) do
        row[field] = copy(live[field])
    end
    W.users[live.identifier] = row
end

function W.enter(playerId, identifier)
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords, live.duty = playerId, identifier, vector3(0.0, 0.0, 0.0), true
    W.players[playerId] = live
    W.fire("esx:playerLoaded", playerId)
end

--@ The player is gone, but the core is still trying to save them. W.landed writes it
function W.slowQuit(playerId)
    local live = W.players[playerId]
    W.leaving[live.identifier] = live
    W.fire("esx:playerDropped", playerId)
    W.players[playerId] = nil
end

---@param lost boolean|nil true: the core gave up saving them
function W.landed(identifier, lost)
    if not lost then
        save(W.leaving[identifier])
    end
    W.leaving[identifier] = nil
end

function W.quit(playerId)
    local identifier = W.players[playerId].identifier
    W.slowQuit(playerId)
    W.landed(identifier)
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
    return "raven_market"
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

--@ The gang system, as its exports are promised for 1.7.0

local Gangs = {}

local function gangOf(playerId, gangId)
    local live, gang = W.players[playerId], W.gangs[gangId]
    return live and gang and gang.members[live.identifier] and gang or nil, live
end

function Gangs:marketGangs(playerId)
    local out, live = {}, W.players[playerId]
    for id, gang in pairs(W.gangs) do
        local member = live and gang.members[live.identifier]
        if member then
            out[#out + 1] = {
                id = id, type = gang.type, name = gang.name, tag = gang.tag, color = "#cc3344", tier = 1, shop = gang.level, tickets = gang.tickets, on = copy(gang.on),
                may = { shop = member.shop == true, welfare = member.welfare == true, rewards = member.rewards == true },
            }
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end

local function told(gangId, what)
    W.fire("raven_gangsystem:market", gangId, what)
end

function Gangs:payTickets(playerId, gangId, price, thing, ref)
    local ok, done, why = pcall(step, function()
        local gang = gangOf(playerId, gangId)
        assert(type(thing) == "table" and thing.kind and thing.name and thing.count, "payTickets needs the thing")
        local was = W.refs[ref]
        if was then
            return { was.gang == gangId and not was.back, was.gang ~= gangId and "bad_ref" or was.back and "returned" or "counted" }
        elseif not gang or not gang.members[W.players[playerId].identifier].shop then
            return { false, "no_right" }
        elseif gang.tickets < price then
            return { false, "few_tickets" }
        end
        gang.tickets = gang.tickets - price
        W.refs[ref] = { gang = gangId, price = price }
        return { true }
    end)
    if not ok then
        return false, "failed"
    end
    told(gangId, "tickets")
    return done[1], done[2] or why
end

function Gangs:returnTickets(ref)
    local ok, done = pcall(step, function()
        local entry = W.refs[ref]
        if not entry or entry.back then
            return { entry ~= nil, entry and "counted" or "no_ref" }
        elseif not W.gangs[entry.gang] then
            return { false, "no_gang" }
        end
        entry.back = true
        W.gangs[entry.gang].tickets = W.gangs[entry.gang].tickets + entry.price
        return { true }
    end)
    if not ok then
        return false, "failed"
    end
    return done[1], done[2]
end

function Gangs:giveGangVehicle(playerId, gangId, model, opts)
    if not gangOf(playerId, gangId) then
        return false, "offline"
    elseif W.cars[opts.plate] then
        return false, "plate_taken"
    elseif W.full then
        return false, "cars_full"
    end
    local ok = pcall(step, function()
        W.cars[opts.plate] = { owner = "gang:" .. gangId, model = model, garage = opts.garage, type = opts.type }
    end)
    if not ok then
        return false, "failed"
    end
    return opts.plate
end

function Gangs:getWelfare(playerId, gangId)
    return copy(gangOf(playerId, gangId).welfare)
end

function Gangs:signWelfare(playerId, gangId)
    local gang, live = gangOf(playerId, gangId)
    if gang.welfare.mine then
        return false, "signed_already"
    end
    gang.welfare.mine, gang.welfare.signs = true, gang.welfare.signs + 1
    gang.welfare.names[#gang.welfare.names + 1] = { name = live.identifier, at = os.time() }
    told(gangId, "welfare")
    return true
end

function Gangs:takeWelfare(playerId, gangId, kind, name, count)
    local gang, live = gangOf(playerId, gangId)
    for _, row in ipairs(gang.welfare.store) do
        if row.kind == kind and row.name == name and row.count >= count then
            row.count = row.count - count
            live.items[name] = (live.items[name] or 0) + count
            told(gangId, "welfare")
            return true
        end
    end
    return false, "store_few"
end

--@ own are the ones of players without a gang
local function rewardsOf(playerId, gangId)
    if gangId then
        return gangOf(playerId, gangId) and W.rewards or nil
    end
    return W.own[playerId] or {}
end

function Gangs:getRewards(playerId, gangId)
    local rows = rewardsOf(playerId, gangId)
    if not rows then
        return false, "no_gang"
    end
    return { rows = copy(rows) }
end

function Gangs:takeReward(playerId, gangId, id)
    local rows = rewardsOf(playerId, gangId) or {}
    for i, row in ipairs(rows) do
        if row.id == id then
            if W.limit then
                return false, "no_space"
            end
            table.remove(rows, i)
            W.players[playerId].items[row.thing.name] = row.thing.count
            W.fire("raven_gangsystem:market", gangId or false, "rewards", not gangId and playerId or nil)
            return true
        end
    end
    return false, "reward_gone"
end

function Gangs:getTypes()
    return { { name = "gang", label = "Street gang" }, { name = "family", label = "Family" } }
end

function Gangs:isReady()
    return W.unready ~= true
end

function Gangs:takeOver(part)
    W.parts[#W.parts + 1] = part
    return true
end

--@ A garage

local Garage = {}

function Garage:newPlate()
    W.plates = W.plates + 1
    return ("MKT %03d"):format(W.plates)
end

function Garage:getVehicle(plate)
    return W.cars[plate] and { plate = plate, owner = W.cars[plate].owner } or nil
end

function Garage:addVehicle(identifier, plate, model, vtype, garage)
    if W.cars[plate] then
        return false
    end
    local ok = pcall(step, function()
        W.cars[plate] = { owner = identifier, model = model, garage = garage, type = vtype }
    end)
    return ok
end

W.out = {}
exports = setmetatable({ raven_gangsystem = Gangs, raven_garage = Garage }, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The framework

local function reader(live)
    local self = { source = live.source, identifier = live.identifier, job = live.job, grade = live.grade, duty = live.duty }
    function self.name()
        return live.identifier
    end
    function self.money(account)
        return live.money[account] and math.floor(live.money[account]) or nil
    end
    local function change(account, amount)
        live.money[account] = live.money[account] + amount
        W.fire(amount < 0 and "esx:removeAccountMoney" or "esx:addAccountMoney", live.source, account, math.abs(amount))
    end
    function self.take(account, amount)
        if W.refuse ~= "take" then
            change(account, -amount)
        end
    end
    function self.give(account, amount)
        change(account, amount)
    end
    function self.count(thing)
        if thing.kind == 2 then
            return self.money(thing.name) or 0
        end
        return thing.kind == 3 and (live.weapons[thing.name] and 1 or 0) or live.items[thing.name] or 0
    end
    --@ W.limit is how many of one item fit, W.room how many things all together
    function self.fits(things)
        local all, counts = 0, {}
        for _, thing in ipairs(things) do
            counts[thing.name] = (counts[thing.name] or 0) + thing.count
            if thing.kind == 1 then
                all = all + thing.count
                if W.limit and self.count(thing) + counts[thing.name] > W.limit or W.room and all > W.room then
                    return "no_space"
                end
            elseif thing.kind == 3 and (live.weapons[thing.name] or counts[thing.name] > 1) then
                return "have_weapon"
            end
        end
    end
    --@ W.refuseName: only for this thing
    function self.hand(thing, count)
        local how = (W.refuseName == nil or W.refuseName == thing.name) and W.refuse
        if how == "hand" then
            return
        elseif how == "half" then
            count = count // 2
        elseif how == "break" then
            error("the framework is broken")
        end
        if thing.kind == 1 then
            live.items[thing.name] = (live.items[thing.name] or 0) + count
        elseif thing.kind == 2 then
            change(thing.name, count)
        elseif count > 0 then
            live.weapons[thing.name] = { ammo = thing.ammo }
        end
    end
    function self.unhand(thing, count)
        if thing.kind == 3 then
            live.weapons[thing.name] = nil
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
    function Config.FrameworkIdentifier(id)
        return W.players[id] and W.players[id].identifier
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
    function Config.FrameworkEvent(name, run, down)
        W.events[name] = function(playerId, ...)
            if W.players[playerId].down and not down then
                return
            end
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
        assert(Config.Locale[key] or key:find("[%u ]"), "there is no text for " .. tostring(key))
        return key, kind, ...
    end
    function Config.FrameworkNotify(id, key, kind, ...)
        assert(Config.Locale[key], "there is no text for " .. tostring(key))
        W.said[#W.said + 1] = { to = id, key = key, kind = kind, args = { ... } }
    end
    function Config.FrameworkLog(title)
        assert(Config.Logs[title] ~= nil, "there is no log " .. title)
        W.logs[#W.logs + 1] = title
    end
end

--@ The table. The functions do what the queries of config.database.lua do

local OPEN = { [1] = true, [5] = true }

local function database()
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    function Config.DatabaseCreate()
    end
    function Config.DatabaseLast()
        return step(function()
            local last = 0
            for id in pairs(W.orders) do
                last = math.max(last, id)
            end
            return last
        end)
    end
    function Config.DatabaseBegin(order)
        return step(function()
            assert(not W.orders[order.id], "the number is there already")
            W.orders[order.id] = {
                id = order.id, state = 1, identifier = order.identifier, gang = order.gang, shop = order.shop, price = order.price, kind = order.kind, name = order.name, count = order.count,
                ammo = order.ammo or 0, plate = order.plate, forgang = order.forgang == true,
            }
            return true
        end)
    end
    function Config.DatabaseFinish(id, state)
        return step(function()
            local row = W.orders[id]
            if not row or not OPEN[row.state] then
                return false
            end
            row.state = state
            return true
        end)
    end
    function Config.DatabaseRefused(id)
        step(function()
            if W.orders[id].state == 1 then
                W.orders[id].state = 5
            end
        end)
    end
    function Config.DatabaseOpen()
        return step(function()
            local out = {}
            for _, row in pairs(W.orders) do
                if OPEN[row.state] then
                    out[#out + 1] = copy(row)
                    out[#out].refused = row.state == 5
                end
            end
            return out
        end)
    end
    function Config.DatabaseClean(before)
        for id, row in pairs(W.orders) do
            if not OPEN[row.state] and id < before then
                W.orders[id] = nil
            end
        end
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
    "raven_market/config/config.general.lua", "raven_market/config/config.locale.lua", "raven_market/config/config.events.lua", "raven_market/config/config.features.lua",
}
local DOMAIN = { "features", "price", "goods", "cart", "places", "wire", "book" }
local SERVER = {
    "raven_lib/shared/domain/marks.lua", "raven_lib/adapters/locks.lua", "raven_lib/adapters/wallet.lua", "raven_market/config/functions/config.calls.server.lua", "raven_market/config/functions/config.gangs.server.lua",
    "raven_market/config/functions/config.garage.server.lua", "raven_market/config/functions/config.functions.server.lua", "raven_market/shared/domain/order.lua",
}

--@ The shops of the tests. change(Config) runs before anything reads it
local function shops()
    Config.Shops, Config.GangShops = {}, {}
    AddShop("store", {
        label = "Store",
        categories = { { name = "food", label = "Food", icon = "food" } },
        goods = {
            { item = "bread", price = 15, category = "food" },
            { item = "bandage", count = 5, price = 101 },
            { weapon = "weapon_bat", price = 400 },
            { item = "badge", price = 10, jobs = { police = 2 } },
            { item = "phone", price = 100, max = 1 },
        },
    })
    AddGangShop("back", {
        label = "Back room",
        goods = {
            { item = "bandage", count = 10, price = 5 },
            { account = "black_money", count = 1000, price = 10 },
            { weapon = "WEAPON_PISTOL", ammo = 50, price = 60, level = 2 },
            { vehicle = "Burrito3", price = 40, to = "gang" },
            { vehicle = "baller2", price = 50, to = "both" },
        },
    })
    Config.Places = {
        { name = "store", popup = "shop", goods = "store", points = vector3(0.0, 0.0, 0.0) },
        { name = "police", popup = "shop", goods = "store", points = vector3(0.0, 0.0, 0.0), jobs = { police = 0 }, duty = true, pay = "bank", tax = 0 },
        { name = "back", popup = "gangshop", goods = "back", points = vector3(0.0, 0.0, 0.0), types = "gang" },
        { name = "sign", popup = "welfare", points = vector3(0.0, 0.0, 0.0) },
        { name = "prizes", popup = "rewards", points = vector3(0.0, 0.0, 0.0) },
    }
end

function W.boot(change)
    W.down, W.change = nil, change or W.change
    handlers = {}
    W.events, W.flags, W.said, W.sent, W.heard, W.logs, W.out = {}, {}, {}, {}, {}, {}, {}
    Config = nil
    Console = { error = function(_, text, ...)
        W.console[#W.console + 1] = text:format(...)
    end, warning = function(_, text, ...)
        W.console[#W.console + 1] = text:format(...)
    end, loaded = function() end }
    W.console, W.parts = {}, {}
    for _, file in ipairs(SHARED) do
        load_module(file)
    end
    shops()
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs(DOMAIN) do
        load_module(("raven_market/shared/domain/%s.lua"):format(name))
    end
    for _, file in ipairs(SERVER) do
        load_module(file)
    end
    framework()
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs({ "stock", "hands", "shop", "orders", "desk", "exports", "main" }) do
        load_module(("raven_market/server/%s.lua"):format(name))
    end
    W.run(500)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.down, W.players, W.leaving = {}, nil, {}, {}
    W.crashAt, W.failAt, W.during = nil, nil, nil
    W.boot()
end

--@ Only raven_market starts again, the players stay
function W.restart()
    threads, W.down, W.crashAt, W.failAt, W.during = {}, nil, nil, nil, nil
    W.boot()
end

function W.gang(id, tickets, members, level)
    W.gangs[id] = {
        type = "gang", name = "Vagos", tag = "LSV", tickets = tickets, level = level or 1, on = { shop = true, welfare = true, rewards = true }, members = {},
        welfare = {
            levels = { { signs = 2, open = true, goods = { { kind = 1, name = "bread", count = 50 } } }, { signs = 5, low = true, tier = "Cartel", goods = {} } }, signs = 1, names = { { name = "old", at = 5 } },
            store = { { kind = 1, name = "bread", count = 50 } },
        },
    }
    for _, identifier in ipairs(members) do
        W.gangs[id].members[identifier] = { shop = true, welfare = true, rewards = true }
    end
end

--@ What a player clicks. Answers what the page gets: ok, or false and the key of the text

local requests = 0

function W.open(playerId, name)
    local index
    for i, place in ipairs(Config.Places) do
        index = place.name == name and i or index
    end
    W.events["raven_market:open"](playerId, index)
    W.run(50)
end

local function lastOf(name, playerId)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_market:" .. name and message.to == playerId then
            return message
        end
    end
end
W.last = lastOf

function W.click(playerId, what, ...)
    requests = requests + 1
    local request = requests
    W.events["raven_market:do"](playerId, request, MarketWire.DOES[what], ...)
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

return W
