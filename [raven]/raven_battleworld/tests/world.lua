--@ A server in memory for the tests: threads, a clock, players with a body, gangs, medics and the tables of raven_battleworld.
--@ W.crash() ends everything that is not in the tables, W.boot() starts the resource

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
        W.errors[#W.errors + 1] = debug.traceback(thread.co, tostring(wake))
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
            nowMs = nextAt
        end
    end
end

function W.seconds(n)
    W.run(math.floor(n * 1000))
end

--@ Runs fn in a thread and returns what it returned
function W.call(fn, ...)
    local args, out = table.pack(...), nil
    CreateThread(function()
        out = table.pack(fn(table.unpack(args, 1, args.n)))
    end)
    for _ = 1, 100 do
        W.run(20)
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
    return out
end
W.copy = copy

function joaat(name)
    local hash = 5381
    for i = 1, #name do
        hash = (hash * 33 + name:byte(i)) & 0xFFFFFFFF
    end
    --@ The game answers with a sign
    return hash >= 0x80000000 and hash - 0x100000000 or hash
end

--@ { [item] = weight }
W.items = { bread = 1, anvil = 60 }

json = { encode = function(value)
    return value
end, decode = function(value)
    return value
end }

function W.fresh()
    W.matches, W.people, W.kills, W.arms, W.inside, W.sets, W.log, W.reports = {}, {}, {}, {}, {}, {}, {}, {}
    W.errors, W.players, W.gangs, W.stories, W.points, W.refs, W.scores = {}, {}, {}, {}, {}, {}, {}
    W.fixes, W.extra, W.asked, W.rows, W.plans, W.planned, W.prizes = {}, {}, 0, {}, {}, 0, {}
    W.unsaved, W.greedy, W.deaf = nil, nil, nil
    W.state = { raven_gangsystem = "started", raven_ambulance = "started", raven_vault = "started", raven_hold = "started", raven_inventory = "started" }
    W.dead, W.change, W.hooks, W.refuse, W.lag, W.apart, W.loading, W.slow = nil, nil, nil, nil, nil, nil, nil, nil
    threads = {}
end

--@ The database. W.dead makes everything fail, W.lost = n loses the answer of the next n writes although they were done
local function step(write)
    Wait(W.slow or 2)
    if W.dead then
        error("the database is away", 0)
    end
    local result = write()
    if W.lost and W.lost > 0 then
        W.lost = W.lost - 1
        error("the answer got lost", 0)
    end
    return result
end

local handlers = {}

function W.fire(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end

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
function CancelEvent()
    W.cancelled = true
end

--@ Players

--@ The server sees somebody at a new place, W.lag ms after it was said
local function place(live, x, y, z)
    if not W.lag then
        live.coords = vector3(x, y, z)
        return
    end
    SetTimeout(W.lag, function()
        live.coords = vector3(x, y, z)
    end)
end

--@ Their own game says that they stand in the world
function W.land(id)
    source = id
    W.fire("esx:onPlayerSpawn")
end

---@param options table|nil { gang, job, grade, group, admin, at, health, armour, login = ms until the core has put them where they were }
function W.enter(id, identifier, options)
    options = options or {}
    local at = options.at or { 100.0 + id, 200.0, 30.0 }
    W.players[id] = {
        source = id, identifier = identifier or "char" .. id, coords = vector3(at[1], at[2], at[3]), heading = 90.0, health = options.health or 200, armour = options.armour or 0, bucket = 0,
        money = {}, bag = {}, room = options.room or 100, hand = joaat("WEAPON_UNARMED"), job = options.job or "none", grade = options.grade or 0, group = options.group or "user", admin = options.admin, gang = options.gang, down = false,
        mode = nil, held = {}, locks = {}, arms = options.arms or {}, leader = options.leader, meta = {}, shots = {},
    }
    --@ What was saved of them counts, not what a test starts them with
    local row = W.rows[W.players[id].identifier]
    if row then
        W.players[id].arms, W.players[id].meta = copy(row.arms), copy(row.meta)
        W.players[id].money, W.players[id].bag = copy(row.money or {}), copy(row.bag or {})
    end
    W.fire("esx:playerLoaded", id, {}, false)
    local live = W.players[id]
    if options.login then
        SetTimeout(options.login, function()
            if W.players[id] == live then
                live.coords, live.health = vector3(at[1], at[2], at[3]), 200
                W.land(id)
            end
        end)
    else
        W.land(id)
    end
    return live
end

--@ The core saves weapons and metadata of somebody in one row
function W.save(id)
    W.rows[W.players[id].identifier] = copy({ arms = W.players[id].arms, meta = W.players[id].meta, money = W.players[id].money, bag = W.players[id].bag })
end

function W.quit(id)
    W.players[id].dropping = true
    W.fire("esx:playerDropped", id)
    W.save(id)
    W.players[id] = nil
    W.run(20)
end

--@ An event of the game of a player goes through the checks of the core
function W.client(id, name, ...)
    local event = W.events["raven_battleworld:" .. name]
    if event then
        event(id, ...)
    elseif W.net[name] then
        source = id
        W.fire(name, ...)
    end
end

function W.act(id, action, ...)
    W.client(id, "do", BattleWire.DO[action], ...)
    W.run(30)
end

--@ The council puts something right. name is one of Wire.LOG
function W.fix(id, code, name, target, value, reason)
    W.client(id, "fix", code, BattleWire.LOG[name], target, value, reason)
    W.run(100)
end

--@ They hold a weapon now, their game says so and the server sees it a moment later
function W.arm(id, weapon, silent)
    local hash = joaat(weapon or "WEAPON_UNARMED")
    if not silent then
        W.client(id, "hand", hash)
    end
    local live = W.players[id]
    SetTimeout(silent and 0 or 100, function()
        --@ Their game emptied the hand again
        if live.emptied ~= hash or silent then
            live.hand = hash
        end
        live.emptied = nil
    end)
end

--@ One hit. The event comes before the damage
---@return boolean landed
function W.hit(id, victim, damage, weapon, component)
    W.cancelled = false
    --@ Whoever hits stands next to them, unless a test puts them apart
    if not W.apart then
        W.players[id].coords = W.players[victim].coords
    end
    W.fire("weaponDamageEvent", id, {
        damageType = 3, weaponType = joaat(weapon or "WEAPON_WRENCH"), hitGlobalId = 1000 + victim, hitGlobalIds = { 1000 + victim }, hitComponent = component or 0,
    })
    if W.cancelled then
        return false
    end
    local live = W.players[victim]
    SetTimeout(50, function()
        W.wound(live, damage or 25)
    end)
    return true
end

--@ percent of the health, the armour goes first
function W.wound(live, percent)
    local plate = math.min(live.armour, percent)
    live.armour = live.armour - plate
    live.health = math.max(100, live.health - (percent - plate))
    if live.health <= 100 and not live.down then
        live.health = 0
        W.fall(live)
    end
end

function W.fall(live)
    live.health, live.down = 0, true
    if W.state.raven_ambulance == "started" then
        W.fire("raven_ambulance:downed", live.source, {})
    end
end

--@ What the game of a player does with a message, unless W.players[id].stubborn
local function obey(id, name, ...)
    local live, args = W.players[id], { ... }
    if not live or live.stubborn then
        return
    end
    if name == "raven_battleworld:go" or name == "raven_battleworld:left" then
        place(live, args[1], args[2], args[3])
        if name == "raven_battleworld:left" then
            live.health, live.armour = 100 + args[5], args[6]
        end
    elseif name == "raven_battleworld:up" then
        live.health, live.down = 100 + args[1], false
        if args[2] then
            live.coords = vector3(args[2].x, args[2].y, args[2].z)
        end
    elseif name == "raven_battleworld:hurt" then
        W.wound(live, args[1])
    elseif name == "raven_battleworld:fit" then
        live.health, live.armour = 100 + args[1], args[2] or live.armour
    elseif name == "raven_battleworld:drop" and not live.down then
        W.fall(live)
    elseif name == "raven_battleworld:empty" then
        live.hand = joaat("WEAPON_UNARMED")
    elseif name == "raven_battleworld:hand" then
        live.emptied, live.hand = joaat(BattleBook.weaponName(args[1])), joaat("WEAPON_UNARMED")
    end
end

function TriggerClientEvent(name, id, ...)
    W.traffic = W.traffic + 1
    if W.keep ~= false then
        W.sent[#W.sent + 1] = { name = name, to = id, args = table.pack(...), at = nowMs }
    end
    obey(id, name, ...)
end

function TriggerLatentClientEvent(name, id, _, ...)
    TriggerClientEvent(name, id, ...)
end

local V = {}
V.__index = V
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
    return W.players[tonumber(id)] and 1000 + tonumber(id) or 0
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
function GetEntityHeading(ped)
    return W.players[ped - 1000].heading
end
function GetPedArmour(ped)
    return W.players[ped - 1000].armour
end
function SetPedAmmo(ped, hash, ammo)
    W.players[ped - 1000].shots[hash] = ammo
end
function GetSelectedPedWeapon(ped)
    return W.players[ped - 1000].hand
end
function NetworkGetEntityFromNetworkId(id)
    return id
end
function DoesEntityExist(entity)
    return W.players[entity - 1000] ~= nil
end
function IsPedAPlayer()
    return true
end
function NetworkGetEntityOwner(ped)
    return ped - 1000
end
function GetVehiclePedIsIn(ped)
    return W.players[ped - 1000].vehicle or 0
end
function GetPlayerRoutingBucket(id)
    return W.players[tonumber(id)].bucket
end
function GetCurrentResourceName()
    return "raven_battleworld"
end
function GetInvokingResource()
    return W.invoker
end
function GetResourceState(name)
    return W.state[name] or "missing"
end

--@ Other resources

local Core, Gangs, Medics, Vault, Hold, Bag, Police = {}, {}, {}, {}, {}, {}, {}

function Core:getPlayerAppearance()
    return { sex = 1, mom = 0, helmet_1 = 0, ears_1 = -1, torso_1 = 12, torso_2 = 0 }
end
function Core:getSharedObject()
    return {
        Skin = { Slots = { { id = 0, drawable = "helmet_1", texture = "helmet_2", prop = true }, { id = 2, drawable = "ears_1", texture = "ears_2", prop = true }, { id = 11, drawable = "torso_1", texture = "torso_2" } } },
        GetPlayerFromId = function(id)
            local live = W.players[id]
            if not live then
                return nil
            end
            return {
                source = id, identifier = live.identifier, dropping = live.dropping, job = { name = live.job, grade = live.grade, onDuty = live.duty },
                getName = function()
                    return live.name or live.identifier
                end,
                getGroup = function()
                    return live.group
                end,
                --@ Other resources only ever get copies of what the core has
                getLoadout = function()
                    return copy(live.arms)
                end,
                hasWeapon = function(name)
                    for _, weapon in ipairs(live.arms) do
                        if weapon.name == name then
                            return true
                        end
                    end
                    return false
                end,
                loadout = copy(live.arms),
                addWeapon = function(name, ammo)
                    assert(not W.weapon(id, name), "they have it already")
                    live.arms[#live.arms + 1] = { name = name, ammo = ammo, tintIndex = 0, components = {} }
                end,
                removeWeapon = function(name)
                    for i, weapon in ipairs(live.arms) do
                        if weapon.name == name and name ~= W.stuck then
                            return table.remove(live.arms, i)
                        end
                    end
                end,
                updateWeaponAmmo = function(name, ammo)
                    W.weapon(id, name).ammo = ammo
                end,
                setWeaponTint = function(name, tint)
                    W.weapon(id, name).tintIndex = tint
                end,
                addWeaponComponent = function(name, component)
                    table.insert(W.weapon(id, name).components, component)
                end,
                removeWeaponComponent = function(name, component)
                    local list = W.weapon(id, name).components
                    for i = #list, 1, -1 do
                        if list[i] == component then
                            table.remove(list, i)
                        end
                    end
                end,
                getAccount = function(name)
                    return (name == "money" or name == "bank") and { money = live.money[name] or 0 } or nil
                end,
                addAccountMoney = function(name, count)
                    live.money[name] = (live.money[name] or 0) + count
                end,
                removeAccountMoney = function(name, count)
                    live.money[name] = (live.money[name] or 0) - count
                end,
                getInventoryItem = function(name)
                    return W.items[name] and { count = live.bag[name] or 0, weight = W.items[name], limit = -1 } or nil
                end,
                --@ W.greedy: the framework takes only one of it
                addInventoryItem = function(name, count)
                    live.bag[name] = (live.bag[name] or 0) + (W.greedy == name and 1 or count)
                end,
                removeInventoryItem = function(name, count)
                    live.bag[name] = (live.bag[name] or 0) - count
                end,
                getWeight = function()
                    local sum = 0
                    for name, count in pairs(live.bag) do
                        sum = sum + W.items[name] * count
                    end
                    return sum
                end,
                getMaxWeight = function()
                    return live.room
                end,
                getMeta = function()
                    return copy(live.meta)
                end,
                setMeta = function(key, value)
                    live.meta[key] = copy(value)
                end,
                clearMeta = function(key)
                    live.meta[key] = nil
                end,
            }
        end,
        GetItems = function()
            return W.items
        end,
        GetConfig = function()
            return { { name = "money" }, { name = "bank" } }
        end,
        GetWeapon = function(name)
            return 1, { throwable = name == "WEAPON_GRENADE" }
        end,
        GetPlayerFromIdentifier = function(identifier)
            for id, live in pairs(W.players) do
                if live.identifier == identifier then
                    return { source = id, identifier = identifier, dropping = live.dropping }
                end
            end
        end,
        DiscordLog = function(_, title)
            W.logs[#W.logs + 1] = title
        end,
    }
end
function Core:isReady()
    return true
end
--@ W.unsaved: the row does not arrive in the database
function Core:SavePlayer(id, done)
    SetTimeout(20, function()
        if W.players[id] and not W.unsaved and not W.dead then
            W.save(id)
        end
        done(true)
    end)
end
function Core:isAdmin(id)
    return W.players[id] ~= nil and W.players[id].admin == true
end
function Core:setAntiCheatExempt(id, ms, what)
    W.exempt[#W.exempt + 1] = { id = id, ms = ms, what = what }
end
function Core:setDimension(id, bucket, options)
    local live = W.players[id]
    if not live then
        return false
    end
    live.bucket = bucket
    place(live, options.coords.x, options.coords.y, options.coords.z)
    return true
end
function Core:report(id, name, detail)
    W.flags[#W.flags + 1] = { id = id, detail = detail }
    assert(name == "battleworld")
end
function Core:secureEvent(name, options, run)
    local limits = options.payload
    local function small(value, depth)
        if type(value) == "string" then
            return #value <= limits.string
        elseif type(value) ~= "table" then
            return true
        elseif depth == 0 then
            return false
        end
        local entries = 0
        for key, entry in pairs(value) do
            entries = entries + 1
            if entries > limits.entries or not small(key, 0) or not small(entry, depth - 1) then
                return false
            end
        end
        return true
    end
    W.events[name] = function(id, ...)
        local args = table.pack(...)
        for i = 1, args.n do
            if i > limits.args or not small(args[i], limits.depth) then
                W.flags[#W.flags + 1] = { id = id, detail = "payload size" }
                return
            end
        end
        run(id, ...)
    end
    return true
end

---@param id integer
function W.gang(id, name, kind)
    W.gangs[id] = { id = id, name = name, tag = name:sub(1, 3):upper(), type = kind or "gang", color = "ff0000", logo = nil }
end

function Gangs:getGang(id, kind)
    local live = W.players[id]
    for _, other in pairs(type(id) == "string" and W.players or {}) do
        live = other.identifier == id and other or live
    end
    local gang = not W.loading and live and W.gangs[live.gang]
    if not gang or gang.type ~= kind then
        return nil
    end
    local out = copy(gang)
    out.isLeader = live.leader == true
    return out
end
function Gangs:getMembers(id)
    local out = {}
    for _, live in pairs(W.players) do
        if live.gang == id then
            out[#out + 1] = { identifier = live.identifier }
        end
    end
    return out
end
function Gangs:getStory(id)
    for _, story in ipairs(W.stories) do
        if story.id == id then
            return story
        end
    end
end
function Gangs:isReady()
    return not W.loading
end
function Gangs:getInfo(id)
    return W.gangs[id]
end
function Gangs:getGangs()
    local out = {}
    for _, gang in pairs(W.gangs) do
        out[#out + 1] = gang
    end
    return out
end
function Gangs:getOnline(id)
    local out = {}
    for player, live in pairs(W.players) do
        if live.gang == id then
            out[#out + 1] = player
        end
    end
    return out
end
function Gangs:getStories()
    return W.stories
end
local function once(ref, run)
    if W.refuse then
        return false, "failed"
    end
    if not W.refs[ref] then
        W.refs[ref] = true
        run()
    end
    return true
end
function Gangs:addPoints(gang, amount, group, _, ref)
    assert(group == "event")
    return once("gang" .. gang .. ref, function()
        W.points[gang] = (W.points[gang] or 0) + amount
    end)
end
--@ Never more than there are, and the answer says how many
local function take(who, amount, ref)
    if W.refuse then
        return false, "failed"
    elseif W.refs[ref] then
        return true, "counted"
    end
    local by = math.min(W.points[who] or 0, amount)
    if by == 0 then
        return false, "no_points"
    end
    W.refs[ref], W.points[who] = true, W.points[who] - by
    return -by
end
function Gangs:removePoints(gang, amount, _, _, ref)
    return take(gang, amount, "gang" .. gang .. ref)
end
function Gangs:removeCitizenPoints(who, amount, _, _, ref)
    return take(who, amount, who .. ref)
end
function Gangs:setScores(story, given, ref)
    local need = (Gangs:getStory(story) or {}).need
    for _, score in pairs(given) do
        if need and score > need then
            return false, "bad_score"
        end
    end
    return once("story" .. story .. ref, function()
        for gang, score in pairs(given) do
            W.scores[gang] = score
        end
    end)
end
function Gangs:addCitizenPoints(who, amount, _, _, ref)
    return once(who .. ref, function()
        W.points[who] = (W.points[who] or 0) + amount
    end)
end
function Gangs:addScore(story, given, ref)
    return once("story" .. story .. ref, function()
        for gang, amount in pairs(given) do
            W.scores[gang] = (W.scores[gang] or 0) + amount
        end
    end)
end

function Medics:isDown(id)
    return W.players[id] ~= nil and W.players[id].down
end
function Medics:revive(id, options)
    local live = W.players[id]
    if not live.down then
        return false
    end
    live.down = false
    SetTimeout(60, function()
        live.health = 100 + options.health
        if options.at then
            live.coords = vector3(options.at.x, options.at.y, options.at.z)
        end
    end)
    W.fire("raven_ambulance:revived", id, "script", options.by, {})
    return true
end
function Medics:setMode(id, mode)
    W.players[id].mode = mode
    return true
end
function Medics:clearMode(id)
    if W.players[id] then
        W.players[id].mode = nil
    end
    return true
end
function Vault:openVault(id, key)
    W.vaults[id] = key
end
function Vault:closeVault(id)
    W.vaults[id] = nil
end
function Hold:forbid(id, on)
    W.held[id] = on or nil
end
--@ Not running unless a test starts it
function Police:isCuffed(id)
    Wait(W.slow or 0)
    return W.cuffed[id] == true
end
function Police:isJailed(id)
    return W.jailed[id] == true
end
function Bag:forbidRob(id, on)
    W.robs[id] = on or nil
end

exports = setmetatable({
    raven_core = Core, raven_gangsystem = Gangs, raven_ambulance = Medics, raven_vault = Vault, raven_hold = Hold, raven_inventory = Bag, raven_police = Police,
}, { __call = function(_, name, fn)
    W.out[name] = fn
end })

--@ The tables. These do what the queries of config.database.lua do
local function database()
    function Config.DatabaseReady(start)
        CreateThread(start)
    end
    function Config.DatabaseCreate()
    end
    function Config.DatabaseLost(now)
        return step(function()
            local count = 0
            for _, row in ipairs(W.matches) do
                if row.state == 1 then
                    row.state, row.ended, count = 4, now, count + 1
                end
            end
            return count
        end)
    end
    function Config.DatabaseCode(code)
        return step(function()
            for _, row in ipairs(W.matches) do
                if row.code == code then
                    return true
                end
            end
            return false
        end)
    end
    function Config.DatabaseBegin(match)
        return step(function()
            local row = copy(match)
            row.id, row.state, row.step = #W.matches + 1, 1, 0
            W.matches[row.id] = row
            return row.id
        end)
    end
    function Config.DatabaseCancel(id, now)
        step(function()
            if W.matches[id].state == 1 then
                W.matches[id].state, W.matches[id].ended = 3, now
            end
        end)
    end
    function Config.DatabaseState(id)
        return step(function()
            return W.matches[id].state
        end)
    end
    function Config.DatabaseFinish(match, people, arms, kills)
        step(function()
            --@ The keys of the tables
            assert(not W.people[match.id], "duplicate entry")
            local row = W.matches[match.id]
            for key, value in pairs(match) do
                row[key] = copy(value)
            end
            row.prizes = nil
            for _, prize in ipairs(match.prizes and match.prizes.rows or {}) do
                local count = 0
                for _, other in ipairs(W.prizes) do
                    count = count + (other.identifier == prize.identifier and other.made >= match.prizes.since and 1 or 0)
                end
                if match.prizes.most == 0 or count < match.prizes.most then
                    W.prizes[#W.prizes + 1] = { id = #W.prizes + 1, match = match.id, code = match.code, identifier = prize.identifier, things = copy(prize.things), state = 2, made = match.ended, given = 0 }
                end
            end
            row.state, W.people[match.id], W.arms[match.id], W.kills[match.id] = 2, copy(people), copy(arms), copy(kills)
        end)
    end
    function Config.DatabasePrizes(identifier)
        return step(function()
            local out = {}
            for _, row in ipairs(W.prizes) do
                if row.identifier == identifier and row.state == 2 then
                    out[#out + 1] = { id = row.id, code = row.code, things = BattlePrizes.things(copy(row.things)), made = row.made }
                end
            end
            return out
        end)
    end
    function Config.DatabasePrizesLeft()
        return step(function()
            for _, row in ipairs(W.prizes) do
                if row.state == 2 then
                    return true
                end
            end
            return false
        end)
    end
    function Config.DatabasePrizeGiven(id, now)
        step(function()
            if W.prizes[id].state == 2 then
                W.prizes[id].state, W.prizes[id].given = 3, now
            end
        end)
    end
    function Config.DatabaseMarks(identifier)
        return step(function()
            local row = W.rows[identifier]
            return row and RavenMarks.read(row.meta.raven_battleworld) or nil
        end)
    end
    function Config.DatabaseOwed()
        return step(function()
            local out = {}
            for _, row in ipairs(W.matches) do
                if row.step == 1 then
                    out[#out + 1] = copy(row)
                end
            end
            return out
        end)
    end
    function Config.DatabaseOwedPeople(id)
        return step(function()
            local out = {}
            for _, row in ipairs(W.people[id]) do
                if row.points > 0 then
                    out[#out + 1] = { identifier = row.identifier, points = row.points, side = row.side }
                end
            end
            return out
        end)
    end
    function Config.DatabasePaid(id)
        step(function()
            W.matches[id].step = 0
        end)
    end
    function Config.DatabasePair(a, b, since)
        return step(function()
            local count = 0
            for _, row in ipairs(W.matches) do
                count = count + (row.ranked and row.ended >= since and (row.a == a and row.b == b or row.a == b and row.b == a) and 1 or 0)
            end
            return count
        end)
    end
    function Config.DatabaseMeetings()
        return step(function()
            return {}
        end)
    end
    function Config.DatabaseRates()
        return step(function()
            return {}
        end)
    end
    function Config.DatabaseInside(rows)
        step(function()
            for _, row in ipairs(rows) do
                W.inside[row.identifier] = copy(row)
            end
        end)
    end
    function Config.DatabaseInsideOf(identifier)
        return step(function()
            return copy(W.inside[identifier])
        end)
    end
    function Config.DatabaseOutside(identifier, code)
        step(function()
            if W.inside[identifier] and W.inside[identifier].code == code then
                W.inside[identifier] = nil
            end
        end)
    end
    function Config.DatabaseSets()
        return step(function()
            return copy(W.sets)
        end)
    end
    function Config.DatabaseSetSave(name, limits, by)
        return step(function()
            W.sets[#W.sets + 1] = { id = #W.sets + 1, name = name, limits = copy(limits), by = by }
            return #W.sets
        end)
    end
    function Config.DatabaseSetDrop(id)
        step(function()
            for i = #W.sets, 1, -1 do
                if W.sets[i].id == id then
                    table.remove(W.sets, i)
                end
            end
        end)
    end
    function Config.DatabasePlans()
        return step(function()
            return copy(W.plans)
        end)
    end
    function Config.DatabasePlanSave(row)
        return step(function()
            W.planned = (W.planned or 0) + 1
            local kept = copy(row)
            kept.id = W.planned
            W.plans[#W.plans + 1] = kept
            return kept.id
        end)
    end
    function Config.DatabasePlanDrop(id)
        step(function()
            for i = #W.plans, 1, -1 do
                if W.plans[i].id == id then
                    table.remove(W.plans, i)
                end
            end
        end)
    end
    function Config.DatabaseLog(rows)
        step(function()
            for _, row in ipairs(rows) do
                W.log[#W.log + 1] = copy(row)
            end
        end)
    end
    function Config.DatabaseReport(row)
        return step(function()
            local id = row.id or #W.reports + 1
            local kept = copy(W.reports[id] or row)
            kept.id, kept.round, kept.state, kept.by, kept.lines = id, row.round, row.state, row.by, copy(row.lines)
            W.reports[id] = kept
            return id
        end)
    end
    function Config.DatabaseLogs()
        return step(function()
            return {}
        end)
    end
    function Config.DatabaseClean()
        return false
    end
    load_module("raven_battleworld/tests/tables.lua")(W, step)
end

--@ Starting and ending

function W.boot(change)
    W.change = change or W.change
    handlers, W.net = {}, {}
    W.events, W.flags, W.sent, W.heard, W.logs, W.out, W.exempt, W.console = {}, {}, {}, {}, {}, {}, {}, {}
    W.vaults, W.held, W.robs, W.cuffed, W.jailed, W.traffic = {}, {}, {}, {}, {}, 0
    Config = nil
    local function say(_, text, ...)
        W.console[#W.console + 1] = select("#", ...) > 0 and text:format(...) or text
    end
    Console = { error = say, warning = say, cheat = say, loaded = function() end }
    for _, name in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/marks", "adapters/hooks", "adapters/wallet" }) do
        load_module("raven_lib/" .. name .. ".lua")
    end
    for _, name in ipairs({ "general", "locale", "events", "features", "room", "match", "council", "history", "weapons", "arenas", "kits", "schedule", "challenge", "spectate", "prizes", "screen" }) do
        load_module(("raven_battleworld/config/config.%s.lua"):format(name))
    end
    for _, buff in pairs(Config.Buffs) do
        buff.items = {}
    end
    if W.change then
        W.change(Config)
    end
    for _, name in ipairs({ "framework", "others", "functions" }) do
        load_module(("raven_battleworld/config/functions/config.%s.server.lua"):format(name))
    end
    database()
    if W.hooks then
        W.hooks(Config.Hooks)
    end
    for _, name in ipairs({ "read", "features", "arena", "weapons", "kits", "calendar", "boards", "play", "tape", "prizes", "settings", "rules", "wire", "code", "flow", "limits", "tally", "reports" }) do
        load_module(("raven_battleworld/shared/domain/%s.lua"):format(name))
    end
    for _, name in ipairs({
        "book", "records", "points", "rewards", "lookup", "extra", "state", "sides", "bodies", "live", "gear", "buffs", "replay", "news", "match", "fight", "council", "chat", "stands", "rooms", "schedule", "challenge", "ranking", "archive", "window", "pages",
        "exports", "main",
    }) do
        load_module(("raven_battleworld/server/%s.lua"):format(name))
    end
    W.run(200)
end

--@ The whole server is gone, only the tables are left
function W.crash()
    threads, W.players = {}, {}
    W.boot()
end

--@ Only raven_battleworld starts again, the players stay
function W.restart()
    W.fire("onResourceStop", "raven_battleworld")
    threads = {}
    W.boot()
end

--@ Looking at what happened

function W.last(name, id)
    for i = #W.sent, 1, -1 do
        local message = W.sent[i]
        if message.name == "raven_battleworld:" .. name and (id == nil or message.to == id) then
            return message.args
        end
    end
end

function W.count(name, id)
    local n = 0
    for _, message in ipairs(W.sent) do
        n = n + (message.name == "raven_battleworld:" .. name and (id == nil or message.to == id) and 1 or 0)
    end
    return n
end

--@ The last text somebody was shown, as its key
function W.said(id)
    local args = W.last("notify", id)
    return args and select(3, RavenNotice.new(Config.Locale).read(args[1], args[2], args[3]))
end

--@ A room of an open match with size people a side: players 1 to size and 101 to 100 + size. Nobody joined yet
---@param options table|nil more of the terms
---@return string code
function W.room(size, options)
    local terms = { mode = 3, arena = 1, size = size, need = 2, time = 300, field = 10, base = 10, final = 10, call = false }
    for key, value in pairs(options or {}) do
        terms[key] = value
    end
    if not W.players[900] then
        W.enter(900, "council", { job = "council" })
    end
    W.client(900, "create", terms)
    W.run(100)
    local args = W.last("created", 900)
    return args and args[1]
end

--@ The same with everybody in it, up to the first round
function W.fight(size, options)
    local code = W.room(size, options)
    for i = 1, size do
        for side = 0, 1 do
            local id = side * 100 + i
            if not W.players[id] then
                W.enter(id, "char" .. id, options and options.gangs and { gang = options.gangs[side + 1] } or nil)
            end
            W.act(id, "join", code, side + 1, options and options.password)
        end
    end
    W.till(code, BattleFlow.PHASE.fight)
    return BattleState.rooms[code], code
end

--@ Lets time pass until the match is in that phase
function W.till(code, phase, most)
    for _ = 1, (most or 120) * 10 do
        local room = BattleState.rooms[code]
        if room and room.flow and room.flow.phase == phase then
            return true
        end
        W.run(100)
    end
    error(("the match never came to phase %d"):format(phase), 2)
end

---@return table|nil the weapon as the core knows it
function W.weapon(id, name)
    for _, weapon in ipairs(W.players[id].arms) do
        if weapon.name == name then
            return weapon
        end
    end
end

--@ Kills somebody the usual way
function W.kill(id, victim, weapon)
    weapon = weapon or "WEAPON_KNIFE"
    if W.players[id].hand ~= joaat(weapon) then
        W.arm(id, weapon)
        W.run(150)
    end
    for _ = 1, 4 do
        W.hit(id, victim, 34, weapon)
        W.run(100)
    end
    W.run(250)
end

return W
