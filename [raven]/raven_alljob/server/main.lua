local Logic, Wire, Store, Trunk = AllJobLogic, AllJobWire, AllJobStore, AllJobTrunk

local REACH <const> = (tonumber(Config.Reach) or 2.0) + (tonumber(Config.Slack) or 1.5)
local SLACK <const> = tonumber(Config.Slack) or 1.5
local HEIGHT <const> = tonumber(Config.Height) or 25.0
local GRACE <const> = tonumber(Config.Grace) or 300
local LATE <const> = tonumber(Config.Late) or 8000
local GAP <const> = tonumber(Config.Gap) or 300

local catalog = AllJobCatalog.build(Config)
local jobs, tracks = catalog.jobs, catalog.tracks
local levelOf, perksOf, durationOf, trackLabel = catalog.levelOf, catalog.perksOf, catalog.durationOf, catalog.trackLabel

local players = {}
local pending = {}
local recent = {}
local seq = 0

local log = Config.FrameworkLog

--@ A refusal: the number of a text, or what a hook said
local function refusal(why)
    return Config.FrameworkMessage(Config.Locale["err_" .. tostring(why)] and "err_" .. why or why, "error")
end

local LEVELS <const> = catalog.levels

local function levels(data)
    if not LEVELS then
        return false
    end
    local out = {}
    for id in pairs(tracks) do
        local row = data[id]
        out[id] = (levelOf(row and row.xp or 0))
    end
    return out
end

local function hasVip(player)
    return RavenHooks.ask("HasVip", false, player) == true
end

local function holds(player)
    return function(name)
        return player.count(name) > 0
    end
end

local function gateCtx(player, data, vip)
    return { vip = vip, levels = levels(data), has = holds(player) }
end

local function lockedBy(job, reasons)
    return Wire.packReasons(catalog, job, reasons)
end

local function stateOf(src)
    local s = players[src]
    if not s then
        s = { cool = {} }
        players[src] = s
    end
    return s
end

local function vehicleCtx(player, job, vip, level)
    return { player = player, job = job.id, vip = vip, level = level }
end

local function trunkStatus(src, player, s, job, vip, level)
    s.trunkVehicle = nil
    if not Trunk.available(job) then
        return { state = "off", final = true }
    end
    local v, why = Trunk.current(src, player, job, s, vehicleCtx(player, job, vip, level))
    local info = { vip = vip, level = level, plate = v and v.plate, model = v and v.model, where = v and v.where }
    if not Logic.canTrunk(Config.Hooks.CanUseTrunk, player, job.id, info) then
        return { state = "off" }
    end
    if not v or not Trunk.link(src, v) then
        if s.linked then
            Trunk.unlink(src, s.linked)
            s.linked = nil
        end
        return why and { state = "wrong", why = tostring(why) } or { state = "none" }
    end
    s.linked = v.plate
    local usage = Trunk.usage(v)
    if not usage or (usage.capacity or 0) <= 0 then
        return { state = "none" }
    end
    s.trunkVehicle = v
    local status = Logic.trunkStatus("linked", usage, v.plate)
    status.where = v.where
    return status, usage
end

local function garageCars(player, job, owned, ctx)
    local cars = Trunk.garageCars(job, owned, ctx)
    local usage = Trunk.usageMany(cars)
    local out = {}
    for i = 1, #cars do
        local v = cars[i]
        local u = usage[v.plate]
        out[i] = {
            plate = v.plate,
            name = v.name,
            model = v.model,
            garage = v.garage,
            used = u and u.used or 0,
            capacity = u and u.capacity or 0,
            mode = u and u.mode or "count",
        }
    end
    return out
end

local function endSession(src, reason)
    local s = players[src]
    if not s or not s.job then
        return
    end
    pending[src] = nil
    local stats = s.stats
    if stats and stats.count > 0 then
        local minutes = math.floor((GetGameTimer() - stats.since) / 60000)
        log("Gathered", ("%s [%d] gathered %dx %s (%d into a trunk) and %d XP at %s in %d min, %s level %d to %d%s"):format(
            stats.name, src, stats.items, stats.item, stats.trunk, stats.xp, jobs[s.job].label, minutes,
            trackLabel(jobs[s.job].track), stats.from, stats.to, reason and (" (" .. reason .. ")") or ""), src)
    end
    Trunk.unlink(src, s.linked)
    s.job, s.stats, s.linked, s.vehicle, s.vehicleWhy, s.trunkVehicle = nil, nil, nil, nil, nil, nil
end

local function remember(src, identifier)
    if Config.FrameworkIdentifier(src) ~= identifier then
        local old = players[src]
        if old and old.identifier == identifier then
            endSession(src, "moved")
            Trunk.dropPicks(identifier)
            old.identifier = nil
        end
        Store.forget(identifier)
        return nil
    end
    local s = stateOf(src)
    if s.identifier and s.identifier ~= identifier then
        endSession(src, "moved")
        Store.forget(s.identifier)
        Trunk.dropPicks(s.identifier)
    end
    s.identifier = identifier
    return s
end

local function inArea(src, job)
    local ped = GetPlayerPed(src)
    if ped == 0 then
        return false
    end
    local pos = GetEntityCoords(ped)
    return Logic.within2d(pos, job.coords, job.radius + SLACK) and math.abs(pos.z - job.coords.z) <= HEIGHT, pos, ped
end

local function suspicious(src, what)
    log("Suspicious", ("%s [%d] %s"):format(GetPlayerName(src) or "?", src, what), src)
end

--@ { place, reasons, cars, picked }, see View.board on the client
local function boardRow(job, player, data, ctx, running, garage)
    local open, reasons = Logic.gate(job, ctx)
    if not open and job.secret then
        return nil
    end
    local out = { job.order, not open and lockedBy(job, reasons) or false }
    local setup = running and Trunk.setup(job)
    if setup and setup.garage then
        local row = data[job.track]
        local level = (levelOf(row and row.xp or 0))
        out[3] = Wire.car.packAll(garageCars(player, job, garage(), vehicleCtx(player, job, ctx.vip, level)))
        out[4] = Trunk.picked(player.identifier, job.id) or false
    end
    return out
end

local LIMITED <const> = 1

Config.FrameworkAnswer("raven_alljob:board", function(src, cb)
    if Logic.limited(recent, "b" .. src, GetGameTimer(), 800) then
        return cb(LIMITED)
    end
    local player = Config.FrameworkPlayer(src)
    local data = player and Store.get(player.identifier)
    if not data then
        return cb(nil)
    end
    if not remember(src, player.identifier) then
        return cb(nil)
    end
    local vip = hasVip(player)
    local ctx = gateCtx(player, data, vip)
    local running = Trunk.running()
    local owned
    local function garage()
        owned = owned or Trunk.owned(player.identifier)
        return owned
    end
    local rows = {}
    for i = 1, #Config.Jobs do
        rows[#rows + 1] = boardRow(Config.Jobs[i], player, data, ctx, running, garage)
    end
    local xp = {}
    for i = 1, #catalog.order do
        local row = data[catalog.order[i]]
        xp[i * 2 - 1], xp[i * 2] = row and row.xp or 0, row and row.gathered or 0
    end
    local s = players[src]
    cb({ jobs = rows, xp = xp, vip = vip, trunk = running, current = s and s.job and jobs[s.job].order or nil })
end)

--@ Spots that still grow back, as { spot, wait, spot, wait }. The client knows the others from the level
local function waitsFor(s, job, level, from)
    local now = GetGameTimer()
    local out = {}
    for i = 1, #job.points do
        local pt = job.points[i]
        if Logic.unlockedPoint(pt, level) and (not from or pt.level > from) then
            local at = s.cool[job.id][i]
            if at and at > now then
                out[#out + 1] = i
                out[#out + 1] = at - now
            end
        end
    end
    return out
end

local RETRY <const>, SLOW <const> = 1, 2

Config.FrameworkAnswer("raven_alljob:enter", function(src, cb, id)
    local job = type(id) == "string" and jobs[id]
    if not job then
        return cb(nil)
    end
    if Logic.limited(recent, "e" .. src, GetGameTimer(), 1000) or not inArea(src, job) then
        return cb(RETRY)
    end
    local player = Config.FrameworkPlayer(src)
    if not player then
        return cb(RETRY)
    end
    local data = Store.get(player.identifier)
    if not data then
        return cb(SLOW)
    end
    local s = remember(src, player.identifier)
    if not s then
        return cb(nil)
    end
    if s.job and s.job ~= id then
        endSession(src, "moved")
    end
    local vip = hasVip(player)
    local open, reasons = Logic.gate(job, gateCtx(player, data, vip))
    if not open then
        s.job = nil
        return cb({ locked = lockedBy(job, reasons) })
    end
    local row = Store.row(player.identifier, job.track)
    local level = (levelOf(row.xp))
    if s.job ~= id then
        s.job = id
        s.identifier = player.identifier
        s.stats = { name = player.name(), item = job.item, count = 0, items = 0, trunk = 0, xp = 0, from = level, to = level, since = GetGameTimer() }
    end
    s.cool[id] = s.cool[id] or {}
    cb({
        xp = row.xp,
        gathered = row.gathered,
        waits = waitsFor(s, job, level),
        trunk = Wire.trunk.pack((trunkStatus(src, player, s, job, vip, level))),
    })
end)

RegisterNetEvent("raven_alljob:leave", function()
    endSession(source)
end)

RegisterNetEvent("raven_alljob:vehicle", function(netIds)
    local src = source
    local s = players[src]
    if not s or not s.job or Logic.limited(recent, "v" .. src, GetGameTimer(), 1500) then
        return
    end
    local job = jobs[s.job]
    local player = Config.FrameworkPlayer(src)
    if not job or not player or player.identifier ~= s.identifier then
        return
    end
    local row = Store.row(player.identifier, job.track)
    local level = (levelOf(row and row.xp or 0))
    local vip = hasVip(player)
    local v, why
    if Trunk.available(job) then
        v, why = Trunk.pick(src, player, job, netIds, vehicleCtx(player, job, vip, level))
    end
    s.vehicle, s.vehicleWhy = v, not v and why or nil
    TriggerClientEvent("raven_alljob:trunk", src, Wire.trunk.pack((trunkStatus(src, player, s, job, vip, level))))
end)

local function sendTrunk(src, player, s, job)
    local row = Store.row(player.identifier, job.track)
    local level = (levelOf(row and row.xp or 0))
    TriggerClientEvent("raven_alljob:trunk", src, Wire.trunk.pack((trunkStatus(src, player, s, job, hasVip(player), level))))
end

Config.FrameworkAnswer("raven_alljob:pick", function(src, cb, id, plate)
    local job = type(id) == "string" and jobs[id]
    if not job or Logic.limited(recent, "k" .. src, GetGameTimer(), 500) then
        return cb(nil)
    end
    local setup = Trunk.setup(job)
    local player = Config.FrameworkPlayer(src)
    if not setup or not setup.garage or not Trunk.running() or not player then
        return cb(nil)
    end
    local data = Store.get(player.identifier)
    if not data then
        return cb(nil)
    end
    if not remember(src, player.identifier) then
        return cb(nil)
    end
    local row = data[job.track]
    local level = (levelOf(row and row.xp or 0))
    local cars = garageCars(player, job, Trunk.owned(player.identifier), vehicleCtx(player, job, hasVip(player), level))
    local picked = nil
    plate = Trunk.normalize(plate)
    if plate then
        for i = 1, #cars do
            if cars[i].plate == plate then
                picked = plate
            end
        end
        if not picked then
            return cb({ cars = Wire.car.packAll(cars), picked = Trunk.picked(player.identifier, job.id), err = true })
        end
    end
    Trunk.setPick(player.identifier, job.id, picked)
    local s = players[src]
    if s and s.job == job.id then
        sendTrunk(src, player, s, job)
    end
    cb({ cars = Wire.car.packAll(cars), picked = picked })
end)

Config.FrameworkAnswer("raven_alljob:start", function(src, cb, id, index)
    local now = GetGameTimer()
    local s = players[src]
    index = math.tointeger(index)
    local job = type(id) == "string" and jobs[id]
    if not s or not job or s.job ~= id or not index then
        return cb(refusal("failed"))
    end
    if Logic.limited(recent, "s" .. src, now, GAP) then
        return cb(refusal("slow"))
    end
    local player = Config.FrameworkPlayer(src)
    local data = player and player.identifier == s.identifier and Store.peek(s.identifier)
    if not data then
        return cb(refusal("failed"))
    end
    local open, reasons = Logic.gate(job, gateCtx(player, data, hasVip(player)))
    if not open then
        endSession(src, "locked")
        return cb({ locked = lockedBy(job, reasons) })
    end
    local point = job.points[index]
    local row = Store.row(s.identifier, job.track)
    if not point or not row then
        return cb(refusal("failed"))
    end
    local level = (levelOf(row.xp))
    if not Logic.unlockedPoint(point, level) then
        suspicious(src, ("asked for locked point %d at %s"):format(index, job.label))
        return cb(refusal("failed"))
    end
    if not Logic.ready(s.cool[id], index, now) then
        return cb(refusal("growing"))
    end
    local inside, pos, ped = inArea(src, job)
    if not inside then
        return cb(refusal("far"))
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 or GetEntityHealth(ped) <= (Config.DeadHealth or 0) then
        return cb(refusal("failed"))
    end
    if not Logic.within2d(pos, point, REACH) then
        suspicious(src, ("started point %d at %s from %.1f m"):format(index, job.label, math.sqrt((pos.x - point.x) ^ 2 + (pos.y - point.y) ^ 2)))
        return cb(refusal("far"))
    end
    local may, stopped = RavenHooks.allow("WillGather", src, id, index)
    if not may then
        return cb(refusal(stopped or "failed"))
    end
    --@ The hook may have waited, and the player may have left or started another gather
    if players[src] ~= s or s.job ~= id then
        return cb(refusal("failed"))
    end
    if not Logic.ready(s.cool[id], index, GetGameTimer()) then
        return cb(refusal("growing"))
    end
    seq = seq + 1
    local duration = durationOf(job, level)
    local p, why = Logic.begin(pending, src, { token = seq, job = id, point = index, duration = duration }, GetGameTimer(), LATE)
    if not p then
        return cb(refusal(why))
    end
    cb({ token = p.token, duration = duration })
end)

RegisterNetEvent("raven_alljob:cancel", function(token)
    local src = source
    local p = pending[src]
    if p and p.token == token then
        pending[src] = nil
    end
end)

Config.FrameworkAnswer("raven_alljob:finish", function(src, cb, token)
    local now = GetGameTimer()
    local p, why, early = Logic.finish(pending, src, math.tointeger(token), now, GRACE, LATE)
    local s = players[src]
    if not p then
        if why == "early" and early then
            suspicious(src, ("finished a gather %d ms early"):format(early.duration - (now - early.at)))
        end
        return cb(refusal(why == "none" and "failed" or why))
    end
    local job = jobs[p.job]
    if not s or s.job ~= p.job or not job then
        return cb(refusal("failed"))
    end
    local point = job.points[p.point]
    local inside, pos, ped = inArea(src, job)
    if not inside or not Logic.within2d(pos, point, REACH + 1.0) then
        return cb(refusal("far"))
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 or GetEntityHealth(ped) <= (Config.DeadHealth or 0) then
        return cb(refusal("failed"))
    end
    local player = Config.FrameworkPlayer(src)
    if not player or player.identifier ~= s.identifier then
        return cb(refusal("failed"))
    end
    local identifier = player.identifier
    local data = Store.peek(identifier)
    local row = data and Store.row(identifier, job.track)
    if not row then
        return cb(refusal("failed"))
    end
    local has = holds(player)
    local needs = Logic.needList(job.needs)
    for i = 1, #needs do
        if not has(needs[i].item) then
            return cb(refusal("tool"))
        end
    end
    local vip = hasVip(player)
    local open, reasons = Logic.gate(job, gateCtx(player, data, vip))
    if not open then
        endSession(src, "locked")
        return cb({ locked = lockedBy(job, reasons) })
    end
    local level = (levelOf(row.xp))
    local perks = perksOf(job, level)
    local multiplier = job.boost == false and 1 or Logic.boost(Config.Boosters, has)
    local amount = Logic.amount(job, point, perks, multiplier, math.random)
    local list = { { item = job.item, count = amount } }
    local extra = Logic.bonus(job.bonus, math.random)
    for i = 1, #extra do
        list[#list + 1] = extra[i]
    end

    --@ The spot is used before anything else that can wait. HasVip may have waited already
    if not Logic.ready(s.cool[p.job], p.point, GetGameTimer()) then
        return cb(refusal("growing"))
    end
    local cool = s.cool[p.job]
    local was = cool[p.point]
    local readyAt = Logic.use(cool, p.point, now, job.respawn or Config.Respawn)
    local function undo()
        if cool[p.point] == readyAt then
            cool[p.point] = was
        end
    end

    local changed = RavenHooks.ask("GatherItems", nil, src, p.job, list, level)
    if type(changed) == "table" then
        list = {}
        for i = 1, #changed do
            local entry = changed[i]
            local count = type(entry) == "table" and math.floor(tonumber(entry.count) or 0) or 0
            if count > 0 and type(entry.item) == "string" then
                list[#list + 1] = { item = entry.item, count = count }
            end
        end
        if #list == 0 then
            undo()
            return cb(refusal("failed"))
        end
        amount = list[1].count
    end

    local status, usage = trunkStatus(src, player, s, job, vip, level)
    if players[src] ~= s or s.job ~= p.job or Store.peek(identifier) ~= data then
        undo()
        if not s.job and s.linked then
            Trunk.unlink(src, s.linked)
            s.linked = nil
        end
        return cb(refusal("failed"))
    end
    local plans = Trunk.plan(player, list, status.state == "linked" and usage or nil, perks)
    if amount <= 0 or plans[1].trunk + plans[1].player <= 0 then
        undo()
        return cb({ err = refusal(status.state == "linked" and "full_both" or "full"), trunk = Wire.trunk.pack(status) })
    end

    local given = Trunk.apply(src, player, plans)
    local main = given[list[1].item]
    local broke = {}
    local worn = Logic.wear(job.needs, math.random)
    for i = 1, #worn do
        local name = worn[i]
        player.removeItem(name, 1)
        broke[#broke + 1] = Wire.needRef(job, name)
        log("Broke", ("%s [%d] broke 1x %s at %s"):format(player.name(), src, name, job.label), src)
    end
    if Store.peek(identifier) ~= data then
        Store.keep(identifier, data)
        row = Store.row(identifier, job.track)
    end
    local xp, before, after, gained = Logic.addXp(row.xp, job.xp or Config.Xp, Config.Levels)
    row.xp = xp
    row.gathered = row.gathered + main.trunk + main.player
    Store.touch(identifier, job.track)
    local gone = players[src] ~= s

    local stats = not gone and s.stats
    if stats then
        stats.count = stats.count + 1
        stats.items = stats.items + main.trunk + main.player
        stats.trunk = stats.trunk + main.trunk
        stats.xp = stats.xp + gained
        stats.to = after
    end
    local named, name = pcall(player.name)
    name = named and name or GetPlayerName(src) or identifier
    for item, g in pairs(given) do
        if g.lost > 0 then
            log("Lost", ("%s [%d] lost %dx %s at %s, no room in the trunk or the inventory"):format(name, src, g.lost, item, job.label), src)
        end
    end
    if after > before then
        log("Level up", ("%s [%d] reached %s level %d"):format(name, src, trackLabel(job.track), after), src)
        RavenHooks.run("OnLevel", src, job.track, after)
    end
    RavenHooks.run("OnGather", src, p.job, given, gained, after)
    if gone then
        return cb(refusal("failed"))
    end

    local tv = s.trunkVehicle
    if status.state == "linked" and tv then
        local fresh = Trunk.usage(tv)
        status = fresh and Logic.trunkStatus("linked", fresh, tv.plate) or { state = "none" }
        status.where = tv.where
    end

    cb({
        respawn = readyAt - now,
        given = Wire.packGiven(job, given),
        gained = gained,
        xp = row.xp,
        gathered = row.gathered,
        waits = after > before and waitsFor(s, job, after, before) or nil,
        trunk = Wire.trunk.pack(status),
        broke = #broke > 0 and broke or nil,
    })
end)

local function forget(src)
    endSession(src, "left")
    local s = players[src]
    if s and s.identifier then
        Store.forget(s.identifier)
        Trunk.dropPicks(s.identifier)
    end
    players[src] = nil
    pending[src] = nil
    for _, key in ipairs({ "b", "e", "v", "s", "k" }) do
        recent[key .. src] = nil
    end
end

AddEventHandler("playerDropped", function()
    forget(source)
end)

AddEventHandler(Config.EventRoute.playerLogout, function(playerId)
    playerId = tonumber(playerId)
    if playerId then
        forget(playerId)
    end
end)

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId, player)
    local identifier = type(player) == "table" and player.identifier
    if identifier and Store.get(identifier) then
        remember(playerId, identifier)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    for src in pairs(players) do
        endSession(src, "stopped")
    end
    Store.flush(nil, true)
end)

CreateThread(function()
    Store.init()
    Console.loaded(#Config.Jobs, "jobs")
    local interval = math.max(5000, tonumber(Config.SaveInterval) or 60000)
    local last = GetGameTimer()
    while true do
        Wait(1000)
        local now = GetGameTimer()
        for src, p in pairs(pending) do
            if now - p.at > p.duration + LATE then
                pending[src] = nil
            end
        end
        if now - last >= interval then
            last = now
            Store.flush()
        end
    end
end)

local function trackFor(name)
    if tracks[name] then
        return tracks[name]
    end
    local job = jobs[name]
    return job and tracks[job.track] or nil
end

local function dataOf(playerId)
    playerId = tonumber(playerId)
    local identifier = playerId and Config.FrameworkIdentifier(playerId)
    if not identifier then
        return nil
    end
    local data = Store.get(identifier)
    if not data or not remember(playerId, identifier) then
        return nil
    end
    return data, identifier
end

exports("getLevel", function(playerId, name)
    local t = trackFor(name)
    local data = t and dataOf(playerId)
    if not data then
        return nil
    end
    return levelOf(data[t.id] and data[t.id].xp or 0)
end)

exports("getPerks", function(playerId, name)
    local t = trackFor(name)
    local data = t and dataOf(playerId)
    if not data then
        return nil
    end
    local job = jobs[name] or jobs[t.jobs[1]]
    local level = levelOf(data[t.id] and data[t.id].xp or 0)
    return perksOf(job, level), level
end)

exports("getPerk", function(playerId, name, key, fallback)
    local t = trackFor(name)
    local data = t and dataOf(playerId)
    if not data then
        return fallback
    end
    local job = jobs[name] or jobs[t.jobs[1]]
    local value = perksOf(job, (levelOf(data[t.id] and data[t.id].xp or 0)))[key]
    if value == nil then
        return fallback
    end
    return value
end)

exports("addXp", function(playerId, name, amount)
    local t = trackFor(name)
    local data, identifier = dataOf(playerId)
    if not t or not data then
        return false
    end
    local row = Store.row(identifier, t.id)
    local xp, before, after = Logic.addXp(row.xp, amount, Config.Levels)
    row.xp = xp
    Store.touch(identifier, t.id)
    if after > before then
        log("Level up", ("%s reached %s level %d through %s"):format(identifier, t.label, after, GetInvokingResource() or "?"), tonumber(playerId) or identifier)
        RavenHooks.run("OnLevel", tonumber(playerId), t.id, after)
    end
    return true, after
end)

exports("current", function(playerId)
    local s = players[tonumber(playerId)]
    return s and s.job or nil
end)
