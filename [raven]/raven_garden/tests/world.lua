--@ A server in memory for the tests: threads, a clock, players who are saved now and then, the tables of raven_garden and its neighbours.
--@ W.crash() ends everything that is not in the tables, W.restart() only the resource, W.boot() starts it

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

--@ Runs for ms, and jumps over times in which nobody does anything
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

function W.minutes(count)
    W.run(count * 60000)
end

--@ The server was off for a while
function W.sleep(seconds)
    nowMs = nowMs + seconds * 1000
end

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

local handlers = {}

--@ What survives, and what a test can set
function W.fresh()
    W.users, W.plants, W.rains, W.row = {}, {}, {}, { skipped = 0, beat = 0, ids = 0 }
    W.steps, W.crashAt, W.failAt, W.failHow, W.down, W.away, W.during = 0, nil, nil, nil, nil, nil, nil
    W.players, W.leaving, W.state = {}, {}, {}
    W.vehicle, W.bucket, W.dead, W.guarded, W.match, W.cuffed, W.locked = {}, {}, {}, {}, {}, {}, {}
    W.levels, W.xp, W.game, W.weather, W.may, W.change, W.queries = {}, {}, nil, nil, {}, nil, 0
    W.noSave, W.known, W.frozen, W.uses = nil, nil, nil, nil
    W.items.weight, W.items.limit = {}, {}
    threads = {}
    W.clear()
end

function W.clear()
    W.errors, W.sent, W.heard, W.logs, W.flags, W.console = {}, {}, {}, {}, {}, {}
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
    local fails = W.failAt == W.steps
    if W.away or fails and (W.failHow or "before") == "before" then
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

--@ The items of the server: weight and limit
local ITEMS <const> = { weight = {}, limit = {} }
W.items = ITEMS

function W.character(identifier, bag)
    W.users[identifier] = { bag = bag or {}, meta = {}, group = "user" }
end

local function save(live)
    if W.keep then
        W.keep(live)
    elseif not W.noSave then
        W.users[live.identifier] = { bag = copy(live.bag), meta = copy(live.meta), group = live.group }
    end
end

function W.enter(playerId, identifier, x, y, z)
    local live = copy(W.users[identifier])
    live.source, live.identifier, live.coords = playerId, identifier, vector3(x or 0.0, y or 0.0, z or 1.0)
    live.most = 1000
    W.players[playerId] = live
    W.fire("esx:playerLoaded", playerId)
    return live
end

--@ The player is gone, but the core is still trying to save them. W.landed writes it
function W.slowQuit(playerId)
    local live = W.players[playerId]
    live.gone = true
    W.leaving[live.identifier] = live
    W.players[playerId] = nil
    W.fire("esx:playerLogout", playerId)
    _G.source = playerId
    W.fire("playerDropped", "left")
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

function W.count(playerId, item)
    return W.players[playerId].bag[item] or 0
end

function W.saveAll()
    for _, live in pairs(W.players) do
        save(live)
    end
end

function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
RegisterNetEvent = AddEventHandler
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
msgpack = { pack_args = function(...)
    return setmetatable({ args = table.pack(...) }, { __len = function() return 1 end })
end }
function TriggerClientEventInternal(name, playerId, payload)
    W.sent[#W.sent + 1] = { name = name, to = playerId, args = payload.args }
end
function RegisterCommand(name, fn)
    W.command = { name = name, run = fn }
end

function vector3(x, y, z)
    return { x = x, y = y, z = z }
end

function GetPlayerPed(id)
    return W.players[tonumber(id)] and 1000 + tonumber(id) or 0
end
function GetPlayerName(id)
    return "player " .. id
end
function GetEntityCoords(ped)
    return W.players[ped - 1000].coords
end
function GetEntityHealth(ped)
    return W.dead[ped - 1000] and 0 or 200
end
function GetVehiclePedIsIn(ped)
    return W.vehicle[ped - 1000] and 77 or 0
end
function GetPlayerRoutingBucket(id)
    return W.bucket[id] or 0
end
function GetCurrentResourceName()
    return "raven_garden"
end
function GetInvokingResource()
    return "another_resource"
end
function GetResourceState(name)
    return W.state[name] or "missing"
end

--@ The core

local function xPlayerOf(live)
    local self = { source = live.source, identifier = live.identifier, dropping = live.gone }
    function self.getName()
        return "Name of " .. live.identifier
    end
    function self.getInventoryItem(item)
        return { name = item, count = live.bag[item] or 0, weight = ITEMS.weight[item] or 1, limit = ITEMS.limit[item] or -1 }
    end
    function self.getWeight()
        local weight = 0
        for item, count in pairs(live.bag) do
            weight = weight + count * (ITEMS.weight[item] or 1)
        end
        return weight
    end
    function self.getMaxWeight()
        return live.most
    end
    function self.removeInventoryItem(item, count)
        if (live.bag[item] or 0) >= count and W.change ~= "stuck" then
            live.bag[item] = live.bag[item] - count
        end
    end
    function self.addInventoryItem(item, count, _, force)
        if W.change ~= "stuck" and (force or W.change ~= "full") then
            live.bag[item] = (live.bag[item] or 0) + count
        end
    end
    function self.getMeta()
        return live.meta
    end
    function self.setMeta(name, value)
        live.meta[name] = copy(value)
    end
    function self.clearMeta(name)
        live.meta[name] = nil
    end
    function self.getGroup()
        return live.group
    end
    return self
end

local ESX = { usable = {} }
W.ESX = ESX
function ESX.GetPlayerFromId(playerId, how)
    local live = W.players[playerId]
    if not live and how then
        for _, other in pairs(W.leaving) do
            live = live or other.source == playerId and other
        end
    end
    return live and xPlayerOf(live) or nil
end
function ESX.GetPlayerIdFromIdentifier(identifier)
    for id, live in pairs(W.players) do
        if live.identifier == identifier then
            return id
        end
    end
    return W.leaving[identifier] and W.leaving[identifier].source or nil
end
function ESX.RegisterUsableItem(item, run)
    ESX.usable[item] = run
end
function ESX.GetItems()
    return W.known or setmetatable({}, { __index = function() return {} end })
end
function ESX.DiscordLog(_, title, _, message, actor)
    W.logs[#W.logs + 1] = { title = title, message = message, actor = actor }
end

local core, farms = {}, {}
function core:getSharedObject()
    return ESX
end
function core:isReady()
    return true
end
function core:SavePlayer(playerId, done)
    CreateThread(function()
        local live = W.players[playerId]
        local function write()
            if live and not live.gone then
                save(live)
            end
        end
        if W.keep then
            pcall(write)
        else
            pcall(step, write)
        end
        done()
    end)
end
function core:secureEvent(name, options, fn)
    AddEventHandler("net " .. name, function(playerId, ...)
        if W.players[playerId] and not (options.alive and W.dead[playerId]) and not (options.notFrozen and W.frozen == playerId) then
            fn(playerId, ...)
        end
    end)
    return true
end
function core:startFarm(playerId, name, options)
    farms[playerId] = { name = name, options = options, at = nowMs }
    return true
end
function core:claimFarm(playerId, name)
    local farm = farms[playerId]
    if not farm or farm.name ~= name then
        return false, "none"
    elseif nowMs - farm.at < farm.options.duration - 300 then
        W.flags[#W.flags + 1] = "early"
        return false, "early"
    end
    farms[playerId] = nil
    local live, at = W.players[playerId], farm.options.coords
    local dx, dy = live.coords.x - at.x, live.coords.y - at.y
    if math.sqrt(dx * dx + dy * dy) > farm.options.radius then
        return false, "far"
    end
    return true
end
function core:cancelFarm(playerId)
    farms[playerId] = nil
end
function core:report(_, _, detail)
    W.flags[#W.flags + 1] = detail
    return true
end
--@ Items whose uses the core counts: W.uses = { tool_can = 5 }. nil is a core from before, which has none of these exports
local function counted(name)
    assert(W.uses, "No such export in resource raven_core")
    local base, left = tostring(name):match("^(.+)__0_(%d+)$")
    base = base or name
    return W.uses[base] and { base = base, name = name, left = tonumber(left) or W.uses[base], max = W.uses[base] } or nil
end
function core:describeItem(name)
    return counted(name)
end
function core:getItemPieces(playerId, name)
    local out = {}
    for item, count in pairs(W.players[playerId].bag) do
        local piece = counted(item)
        if piece and piece.base == name and count > 0 then
            piece.count = count
            out[#out + 1] = piece
        end
    end
    return out
end
function core:setItemLeft(playerId, name, left)
    local bag, piece = W.players[playerId].bag, counted(name)
    if W.change == "stuck" or not piece or (bag[name] or 0) < 1 then
        return false, "none"
    end
    local new = ("%s__0_%d"):format(piece.base, left)
    bag[name] = bag[name] - 1
    bag[new] = (bag[new] or 0) + 1
    return true, left, new
end
function core:isItemGuarded(playerId)
    return W.guarded[playerId] == true
end

local neighbours = {
    raven_core = core,
    raven_police = { isCuffed = function(_, id) return W.cuffed[id] == true end },
    raven_inventory = { isLocked = function(_, id) return W.locked[id] == true end },
    raven_battleworld = { isInMatch = function(_, id) return W.match[id] == true end },
    raven_ambulance = { isDown = function(_, id) return W.dead[id] == true end },
    raven_alljob = {
        getLevel = function(_, id) return W.levels[id] end,
        addXp = function(_, id, track, amount) W.xp[#W.xp + 1] = { id, track, amount } end,
    },
    raven_minigames = {
        start = function(_, id, name)
            W.playing = { id = id, name = name, answer = promise.new() }
            if W.game == "broken" then
                return nil
            elseif W.game ~= nil then
                return W.game
            end
            return Citizen.Await(W.playing.answer)
        end,
        stop = function() W.playing.answer:resolve(false) end,
    },
    raven_admin = { can = function(_, id, permission) return W.may[id] == permission end },
    raven_logs = { log = function(_, entry) W.logs[#W.logs + 1] = entry end },
}

W.exports = {}
exports = setmetatable({}, {
    __call = function(_, name, fn)
        W.exports[name] = fn
    end,
    __index = function(_, name)
        if name ~= "raven_core" and W.state[name] ~= "started" then
            error("No such export in resource " .. name, 0)
        end
        return neighbours[name]
    end,
})

GlobalState = setmetatable({}, { __index = function(_, name)
    return name == "raven_weather" and W.weather and { weather = W.weather } or nil
end })

local function said(category)
    return function(part, text, ...)
        W.console[#W.console + 1] = category .. " " .. part .. ": " .. text:format(...)
    end
end
local function loadConsole()
    Console = { error = said("error"), warning = said("warning"), cheat = said("cheat"), each = function(category, part, text, ...)
        said(category)(part, text, ...)
    end, reply = function(text) W.console[#W.console + 1] = text end, loaded = function(count) W.loaded = count end }
end

--@ The tables, one function for each one of config.database.lua

local function rowOf(id)
    return W.plants[id]
end

local function sorted(fits, before)
    local out = {}
    for _, row in pairs(W.plants) do
        if fits(row) then
            local one = copy(row)
            one.x, one.y, one.z = one.x / 100, one.y / 100, one.z / 100
            out[#out + 1] = one
        end
    end
    table.sort(out, before)
    return out
end

local function write(rows)
    for _, new in ipairs(rows) do
        local row = rowOf(new.id)
        if row then
            row.at, row.grown, row.water = new.at, new.grown, new.water
        end
    end
end

local function first(list, most)
    return table.move(list, 1, math.min(#list, most), 1, {})
end

local function database()
    function Config.DatabaseReady(start) start() end
    function Config.DatabaseCreate() step() end
    function Config.DatabaseState() return step(function() return copy(W.row) end) end
    function Config.DatabaseClock(skipped, beat) step(function() W.row.skipped, W.row.beat = skipped, beat end) end
    function Config.DatabaseIds(ids) step(function() W.row.ids = math.max(W.row.ids, ids) end) end
    function Config.DatabaseRains()
        return step(function()
            local out = {}
            for from, till in pairs(W.rains) do
                out[#out + 1] = { from = from, till = till }
            end
            table.sort(out, function(a, b) return a.from < b.from end)
            return out
        end)
    end
    function Config.DatabaseRain(from, till) step(function() W.rains[from] = till end) end
    function Config.DatabaseRainClean(before)
        step(function()
            for from, till in pairs(W.rains) do
                if till < before then
                    W.rains[from] = nil
                end
            end
        end)
    end
    function Config.DatabasePlants(after, most)
        return step(function()
            return first(sorted(function(row) return row.gone == 0 and row.id > after end, function(a, b) return a.id < b.id end), most)
        end)
    end
    function Config.DatabaseGone(most)
        return step(function()
            return first(sorted(function(row) return row.gone > 0 end, function(a, b) return a.id > b.id end), most)
        end)
    end
    function Config.DatabaseInsert(plant, op, mover)
        return step(function()
            local row = copy(plant)
            row.op, row.mover, row.arg, row.gone, row.gone_by = op, mover, "", 0, ""
            W.plants[plant.id] = row
            return true
        end)
    end
    function Config.DatabaseBegin(id, op, mover, arg, at, grown, water)
        return step(function()
            local row = rowOf(id)
            if not row or row.op ~= 0 or row.gone ~= 0 then
                return false
            end
            row.op, row.mover, row.arg, row.at, row.grown, row.water = op, mover, arg, at, grown, water
            return true
        end)
    end
    function Config.DatabaseClose(id, food)
        step(function()
            local row = rowOf(id)
            if row then
                row.op, row.mover, row.arg, row.food = 0, "", "", food or row.food
            end
        end)
    end
    function Config.DatabaseFeed(id, food, at, grown, water)
        step(function()
            local row = rowOf(id)
            if row then
                row.food, row.at, row.grown, row.water = food, at, grown, water
            end
        end)
    end
    function Config.DatabaseDelete(id) step(function() W.plants[id] = nil end) end
    function Config.DatabaseSave(rows)
        W.saved = (W.saved or 0) + #rows
        step(function() write(rows) end)
    end
    Config.DatabaseSaveNow = write
    function Config.DatabaseStopNow(skipped, beat, rain)
        W.row.skipped, W.row.beat = skipped, beat
        if rain then
            W.rains[rain.from] = rain.till
        end
    end
    function Config.DatabaseRemove(rows, when, by)
        step(function()
            write(rows)
            for _, new in ipairs(rows) do
                W.plants[new.id].gone, W.plants[new.id].gone_by = when, by
            end
        end)
    end
    function Config.DatabaseRestore(id, at)
        return step(function()
            local row = rowOf(id)
            if not row or row.gone == 0 then
                return false
            end
            row.gone, row.gone_by, row.at = 0, "", at
            return true
        end)
    end
    function Config.DatabaseClean(before)
        return step(function()
            local count = 0
            for id, row in pairs(W.plants) do
                if row.gone > 0 and row.gone < before then
                    W.plants[id], count = nil, count + 1
                end
            end
            return count
        end)
    end
    function Config.DatabaseMarks(identifiers)
        return step(function()
            local out = {}
            for _, identifier in ipairs(identifiers) do
                if W.users[identifier] then
                    out[identifier] = RavenMarks.read(W.users[identifier].meta.raven_garden)
                end
            end
            return out
        end)
    end
end

--@ The files the manifest names, in its order

local function files()
    local text, out = __read("raven_garden/fxmanifest.lua"), {}
    for _, part in ipairs({ "shared_scripts", "server_scripts" }) do
        for name in text:match(part .. " (%b{})"):gmatch('"([^"]+)"') do
            out[#out + 1] = name
        end
    end
    return out
end

local FILES <const> = files()

---@param change fun(config: table)|nil what the owner wrote into the config
function W.boot(change, wait)
    handlers, farms, W.exports, W.command, ESX.usable = {}, {}, {}, nil, {}
    loadConsole()
    for _, name in ipairs(FILES) do
        if name == "config/config.database.lua" then
            --@ A test with a real database brings its own
            (W.database or database)()
            if change then
                change(Config)
            end
        elseif name:sub(1, 10) == "@raven_lib" then
            load_module(name:sub(2))
        elseif name:sub(1, 1) ~= "@" then
            load_module("raven_garden/" .. name)
        end
    end
    W.run(wait or 2000)
end

--@ Only the resource ends, the way the server ends it, and comes back after some seconds
function W.restart(change, seconds)
    W.fire("onResourceStop", "raven_garden")
    threads = {}
    W.sleep(seconds or 0)
    W.boot(change)
end

--@ The power goes. Who was here comes back with what was saved
function W.crash(change, seconds)
    local here = W.players
    threads, W.players, W.leaving, W.down, W.crashAt, W.failAt = {}, {}, {}, nil, nil, nil
    W.sleep(seconds or 60)
    W.boot(change, 0)
    return here
end

--@ What a client sends
function W.send(playerId, name, ...)
    W.fire("net raven_garden:" .. name, playerId, ...)
end

--@ What a player was told last
function W.told(playerId)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_garden:notify" and message.to == playerId then
            return select(3, RavenNotice.new(Config.Locale).read(table.unpack(message.args, 1, message.args.n)))
        end
    end
end

function W.last(playerId, name)
    for i = #W.sent, 1, -1 do
        if W.sent[i].name == "raven_garden:" .. name and W.sent[i].to == playerId then
            return W.sent[i].args
        end
    end
end

--@ Does a work from the first request to the last and returns what the player was told
function W.work(playerId, action, ...)
    W.sent = {}
    W.send(playerId, "begin", GardenWire[action], ...)
    W.run(50)
    local work = W.last(playerId, "work")
    if not work or work[1] == 0 then
        return W.told(playerId)
    end
    W.run(work[3])
    W.send(playerId, "done", work[1])
    W.run(100)
    return W.told(playerId)
end

W.GRASS = 1333033863
local kinds = { cabbage = 1, corn = 2, pumpkin = 3 }

function W.plant(playerId, x, y, kind)
    return W.work(playerId, "PLANT", kinds[kind or "cabbage"], math.floor(x * 100), math.floor(y * 100), 0, W.GRASS)
end

--@ The only plant there is
function W.only()
    local id, plant = next(GardenStore.plants)
    assert(id and next(GardenStore.plants, id) == nil, "there is not exactly one plant")
    return id, plant
end

--@ An export that may wait for the database
function W.export(name, ...)
    return W.call(W.exports[name], ...)
end

--@ How many plants the table has
function W.rows()
    local count = 0
    for _ in pairs(W.plants) do
        count = count + 1
    end
    return count
end

return W
