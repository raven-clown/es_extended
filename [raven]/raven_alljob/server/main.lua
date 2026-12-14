local ESX = exports.es_extended:getSharedObject()
local Logic, Points, Items, Store, Trunk = AllJobLogic, AllJobPoints, AllJobItems, AllJobStore, AllJobTrunk

local REACH <const> = (tonumber(Config.Reach) or 2.0) + (tonumber(Config.Slack) or 1.5)
local SLACK <const> = tonumber(Config.Slack) or 1.5
local HEIGHT <const> = tonumber(Config.Height) or 25.0
local GRACE <const> = tonumber(Config.Grace) or 300
local LATE <const> = tonumber(Config.Late) or 8000
local GAP <const> = tonumber(Config.Gap) or 300
local FIELDS <const> = { "source", "identifier", "getName", "getInventoryItem", "addInventoryItem", "removeInventoryItem", "getWeight", "getMaxWeight", "job" }

local jobs = {}
local tracks = {}
for i = 1, #Config.Jobs do
    local job = Config.Jobs[i]
    job.order = i
    job.track = Logic.trackOf(job)
    job.points = Points.build(job, Config.Spots, Config.PointMargin)
    jobs[job.id] = job
    local t = tracks[job.track]
    if not t then
        local def = Config.Tracks and Config.Tracks[job.track] or {}
        t = { id = job.track, label = def.label or job.label, perks = def.perks, jobs = {} }
        tracks[job.track] = t
    end
    t.jobs[#t.jobs + 1] = job.id
end

local players = {}
local pending = {}
local recent = {}
local seq = 0

local function log(title, message, src)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({ category = category, event = "alljob:" .. title:lower():gsub("%s+", "_"), title = title, message = message, actor = src })
        end)
        if ok then
            return
        end
    end
    pcall(ESX.DiscordLog, category, title, "default", message, src)
end

local function levelOf(xp)
    return Logic.levelOf(xp, Config.Levels)
end

local function ladderOf(job)
    return job.perks or tracks[job.track].perks or Config.Perks
end

local function perksOf(job, level)
    return Logic.perks(ladderOf(job), level)
end

local LEVELS <const> = Logic.levelsOn(Config.Levels)
local TRUNK <const> = Config.Trunk.enabled ~= false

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

local function hasVip(xPlayer)
    local ok, vip = pcall(Config.Hooks.HasVip, xPlayer)
    return ok and vip == true
end

local function holds(xPlayer)
    return function(name)
        local item = xPlayer.getInventoryItem(name)
        return item ~= nil and (item.count or 0) > 0
    end
end

local function gateCtx(xPlayer, data, vip)
    return { vip = vip, levels = levels(data), has = holds(xPlayer) }
end

local function trackLabel(id)
    local t = tracks[id]
    return t and t.label or id
end

local function reasonsFor(reasons)
    for i = 1, #reasons do
        local r = reasons[i]
        if r.kind == "level" then
            r.label = trackLabel(r.job)
        elseif r.kind == "item" then
            r.label = Items.label(r.item)
        end
    end
    return reasons
end

local USES = { vip = false, locks = false, trunk = false }
for i = 1, #Config.Jobs do
    local job = Config.Jobs[i]
    if job.vip then
        USES.vip = true
    end
    if job.vip or (type(job.needs) == "table" and #job.needs > 0) or (LEVELS and type(job.requires) == "table" and next(job.requires)) then
        USES.locks = true
    end
    if TRUNK and Trunk.setup(job) then
        USES.trunk = true
    end
end

local function progress(row)
    local level, into, need = levelOf(row and row.xp or 0)
    return { level = level, into = into, need = need, max = need == 0, gathered = row and row.gathered or 0 }
end

local function durationOf(job, level)
    return Logic.duration(job.duration, perksOf(job, level), Config.MinDuration)
end

local function stateOf(src)
    local s = players[src]
    if not s then
        s = { cool = {} }
        players[src] = s
    end
    return s
end

local function vehicleCtx(xPlayer, job, vip, level)
    return { xPlayer = xPlayer, job = job.id, vip = vip, level = level }
end

local function trunkStatus(src, xPlayer, s, job, vip, level)
    s.trunkVehicle = nil
    if not Trunk.available(job) then
        return { state = "off", final = true }
    end
    local v, why = Trunk.current(src, xPlayer, job, s, vehicleCtx(xPlayer, job, vip, level))
    local info = { vip = vip, level = level, plate = v and v.plate, model = v and v.model, where = v and v.where }
    if not Logic.canTrunk(Config.Hooks.CanUseTrunk, xPlayer, job.id, info) then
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

local function garageCars(xPlayer, job, owned, ctx)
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
    local xPlayer = ESX.GetPlayerFromId(src, "identifier")
    if not xPlayer or xPlayer.identifier ~= identifier then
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

local function boardRow(job, data, ctx)
    local open, reasons = Logic.gate(job, ctx)
    if not open and job.secret then
        return nil
    end
    local p = progress(data[job.track])
    local ladder = {}
    local source = ladderOf(job)
    for i = 1, #source do
        ladder[i] = source[i]
    end
    local spots = Points.spots(job, Config.Spots)
    return {
        id = job.id,
        label = job.label,
        icon = job.icon,
        track = job.track,
        trackLabel = trackLabel(job.track),
        shared = #tracks[job.track].jobs > 1,
        item = job.item,
        itemLabel = Items.label(job.item),
        bonus = job.bonus and #job.bonus > 0 and job.bonus[1].item or nil,
        bonusLabel = job.bonus and #job.bonus > 0 and Items.label(job.bonus[1].item) or nil,
        level = p.level,
        into = p.into,
        need = p.need,
        max = p.max,
        gathered = p.gathered,
        locked = not open,
        reasons = reasonsFor(reasons),
        vip = job.vip == true,
        trunk = Trunk.available(job),
        trunkMode = Trunk.available(job) and Trunk.setup(job).mode or nil,
        secret = job.secret == true,
        duration = durationOf(job, p.level),
        perks = perksOf(job, p.level),
        ladder = ladder,
        spots = spots,
    }
end

ESX.RegisterServerCallback("raven_alljob:board", function(src, cb)
    if Logic.limited(recent, "b" .. src, GetGameTimer(), 800) then
        return cb({ limited = true })
    end
    local xPlayer = ESX.GetPlayerFromId(src, FIELDS)
    local data = xPlayer and Store.get(xPlayer.identifier)
    if not data then
        return cb(nil)
    end
    if not remember(src, xPlayer.identifier) then
        return cb(nil)
    end
    local vip = hasVip(xPlayer)
    local ctx = gateCtx(xPlayer, data, vip)
    local rows = {}
    for i = 1, #Config.Jobs do
        rows[#rows + 1] = boardRow(Config.Jobs[i], data, ctx)
    end
    local owned
    for i = 1, #rows do
        local r = rows[i]
        local job = jobs[r.id]
        if r.trunk and Trunk.setup(job).garage then
            owned = owned or Trunk.owned(xPlayer.identifier)
            r.cars = garageCars(xPlayer, job, owned, vehicleCtx(xPlayer, job, vip, r.level))
            r.picked = Trunk.picked(xPlayer.identifier, job.id)
        end
    end
    local s = players[src]
    cb({
        jobs = rows,
        vip = vip,
        maxLevel = Config.Levels.max,
        levels = LEVELS,
        trunkOn = USES.trunk,
        usesVip = USES.vip,
        usesLocks = USES.locks,
        current = s and s.job or nil,
    })
end)

local function pointsFor(s, job, level, from)
    local now = GetGameTimer()
    local out = {}
    for i = 1, #job.points do
        local pt = job.points[i]
        if Logic.unlockedPoint(pt, level) and (not from or pt.level > from) then
            local at = s.cool[job.id][i]
            out[#out + 1] = { i, at and math.max(0, at - now) or 0 }
        end
    end
    return out
end

ESX.RegisterServerCallback("raven_alljob:enter", function(src, cb, id)
    local job = type(id) == "string" and jobs[id]
    if not job then
        return cb(nil)
    end
    if Logic.limited(recent, "e" .. src, GetGameTimer(), 1000) or not inArea(src, job) then
        return cb({ retry = true })
    end
    local xPlayer = ESX.GetPlayerFromId(src, FIELDS)
    if not xPlayer then
        return cb({ retry = true })
    end
    local data = Store.get(xPlayer.identifier)
    if not data then
        return cb({ retry = true, slow = true })
    end
    local s = remember(src, xPlayer.identifier)
    if not s then
        return cb(nil)
    end
    if s.job and s.job ~= id then
        endSession(src, "moved")
    end
    local vip = hasVip(xPlayer)
    local open, reasons = Logic.gate(job, gateCtx(xPlayer, data, vip))
    if not open then
        s.job = nil
        return cb({ locked = true, reasons = reasonsFor(reasons), label = job.label })
    end
    local row = Store.row(xPlayer.identifier, job.track)
    local p = progress(row)
    if s.job ~= id then
        s.job = id
        s.identifier = xPlayer.identifier
        s.stats = { name = xPlayer.getName(), item = job.item, count = 0, items = 0, trunk = 0, xp = 0, from = p.level, to = p.level, since = GetGameTimer() }
    end
    s.cool[id] = s.cool[id] or {}
    cb({
        id = id,
        label = job.label,
        trackLabel = trackLabel(job.track),
        item = job.item,
        itemLabel = Items.label(job.item),
        progress = p,
        perks = perksOf(job, p.level),
        duration = durationOf(job, p.level),
        points = pointsFor(s, job, p.level),
        trunk = (trunkStatus(src, xPlayer, s, job, vip, p.level)),
        levels = LEVELS,
        trunkOn = TRUNK and Trunk.setup(job) ~= nil,
        nearby = TRUNK and (Trunk.setup(job) or {}).nearby == true,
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
    local xPlayer = ESX.GetPlayerFromId(src, FIELDS)
    if not job or not xPlayer or xPlayer.identifier ~= s.identifier then
        return
    end
    local row = Store.row(xPlayer.identifier, job.track)
    local level = (levelOf(row and row.xp or 0))
    local vip = hasVip(xPlayer)
    local v, why
    if Trunk.available(job) then
        v, why = Trunk.pick(src, xPlayer, job, netIds, vehicleCtx(xPlayer, job, vip, level))
    end
    s.vehicle, s.vehicleWhy = v, not v and why or nil
    TriggerClientEvent("raven_alljob:trunk", src, (trunkStatus(src, xPlayer, s, job, vip, level)))
end)

local function sendTrunk(src, xPlayer, s, job)
    local row = Store.row(xPlayer.identifier, job.track)
    local level = (levelOf(row and row.xp or 0))
    TriggerClientEvent("raven_alljob:trunk", src, (trunkStatus(src, xPlayer, s, job, hasVip(xPlayer), level)))
end

ESX.RegisterServerCallback("raven_alljob:pick", function(src, cb, id, plate)
    local job = type(id) == "string" and jobs[id]
    if not job or Logic.limited(recent, "k" .. src, GetGameTimer(), 500) then
        return cb(nil)
    end
    local setup = Trunk.setup(job)
    local xPlayer = ESX.GetPlayerFromId(src, FIELDS)
    if not setup or not setup.garage or not Trunk.running() or not xPlayer then
        return cb(nil)
    end
    local data = Store.get(xPlayer.identifier)
    if not data then
        return cb(nil)
    end
    if not remember(src, xPlayer.identifier) then
        return cb(nil)
    end
    local p = progress(data[job.track])
    local cars = garageCars(xPlayer, job, Trunk.owned(xPlayer.identifier), vehicleCtx(xPlayer, job, hasVip(xPlayer), p.level))
    local picked = nil
    plate = Trunk.normalize(plate)
    if plate then
        for i = 1, #cars do
            if cars[i].plate == plate then
                picked = plate
            end
        end
        if not picked then
            return cb({ cars = cars, picked = Trunk.picked(xPlayer.identifier, job.id), err = true })
        end
    end
    Trunk.setPick(xPlayer.identifier, job.id, picked)
    local s = players[src]
    if s and s.job == job.id then
        sendTrunk(src, xPlayer, s, job)
    end
    cb({ cars = cars, picked = picked })
end)

ESX.RegisterServerCallback("raven_alljob:start", function(src, cb, id, index)
    local now = GetGameTimer()
    local s = players[src]
    index = math.tointeger(index)
    local job = type(id) == "string" and jobs[id]
    if not s or not job or s.job ~= id or not index then
        return cb({ err = "failed" })
    end
    if Logic.limited(recent, "s" .. src, now, GAP) then
        return cb({ err = "slow" })
    end
    local xPlayer = ESX.GetPlayerFromId(src, FIELDS)
    local data = xPlayer and xPlayer.identifier == s.identifier and Store.peek(s.identifier)
    if not data then
        return cb({ err = "failed" })
    end
    local open, reasons = Logic.gate(job, gateCtx(xPlayer, data, hasVip(xPlayer)))
    if not open then
        endSession(src, "locked")
        return cb({ err = "locked", locked = true, reasons = reasonsFor(reasons), label = job.label })
    end
    local point = job.points[index]
    local row = Store.row(s.identifier, job.track)
    if not point or not row then
        return cb({ err = "failed" })
    end
    local level = (levelOf(row.xp))
    if not Logic.unlockedPoint(point, level) then
        suspicious(src, ("asked for locked point %d at %s"):format(index, job.label))
        return cb({ err = "failed" })
    end
    if not Logic.ready(s.cool[id], index, now) then
        return cb({ err = "growing" })
    end
    local inside, pos, ped = inArea(src, job)
    if not inside then
        return cb({ err = "far" })
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 or GetEntityHealth(ped) <= (Config.DeadHealth or 0) then
        return cb({ err = "failed" })
    end
    if not Logic.within2d(pos, point, REACH) then
        suspicious(src, ("started point %d at %s from %.1f m"):format(index, job.label, math.sqrt((pos.x - point.x) ^ 2 + (pos.y - point.y) ^ 2)))
        return cb({ err = "far" })
    end
    seq = seq + 1
    local duration = durationOf(job, level)
    local p, why = Logic.begin(pending, src, { token = seq, job = id, point = index, duration = duration }, now, LATE)
    if not p then
        return cb({ err = why })
    end
    cb({ ok = true, token = p.token, duration = duration })
end)

RegisterNetEvent("raven_alljob:cancel", function(token)
    local src = source
    local p = pending[src]
    if p and p.token == token then
        pending[src] = nil
    end
end)

ESX.RegisterServerCallback("raven_alljob:finish", function(src, cb, token)
    local now = GetGameTimer()
    local p, why, early = Logic.finish(pending, src, math.tointeger(token), now, GRACE, LATE)
    local s = players[src]
    if not p then
        if why == "early" and early then
            suspicious(src, ("finished a gather %d ms early"):format(early.duration - (now - early.at)))
        end
        return cb({ err = why == "none" and "failed" or why })
    end
    local job = jobs[p.job]
    if not s or s.job ~= p.job or not job then
        return cb({ err = "failed" })
    end
    local point = job.points[p.point]
    local inside, pos, ped = inArea(src, job)
    if not inside or not Logic.within2d(pos, point, REACH + 1.0) then
        return cb({ err = "far" })
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 or GetEntityHealth(ped) <= (Config.DeadHealth or 0) then
        return cb({ err = "failed" })
    end
    local xPlayer = ESX.GetPlayerFromId(src, FIELDS)
    if not xPlayer or xPlayer.identifier ~= s.identifier then
        return cb({ err = "failed" })
    end
    local identifier = xPlayer.identifier
    local data = Store.peek(identifier)
    local row = data and Store.row(identifier, job.track)
    if not row then
        return cb({ err = "failed" })
    end
    local has = holds(xPlayer)
    local needs = Logic.needList(job.needs)
    for i = 1, #needs do
        if not has(needs[i].item) then
            return cb({ err = "tool" })
        end
    end
    local vip = hasVip(xPlayer)
    local open, reasons = Logic.gate(job, gateCtx(xPlayer, data, vip))
    if not open then
        endSession(src, "locked")
        return cb({ err = "locked", locked = true, reasons = reasonsFor(reasons), label = job.label })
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

    local cool = s.cool[p.job]
    local was = cool[p.point]
    local readyAt = Logic.use(cool, p.point, now, job.respawn or Config.Respawn)
    local function undo()
        if cool[p.point] == readyAt then
            cool[p.point] = was
        end
    end

    local status, usage = trunkStatus(src, xPlayer, s, job, vip, level)
    if players[src] ~= s or s.job ~= p.job or Store.peek(identifier) ~= data then
        undo()
        if not s.job and s.linked then
            Trunk.unlink(src, s.linked)
            s.linked = nil
        end
        return cb({ err = "failed" })
    end
    local plans = Trunk.plan(xPlayer, list, status.state == "linked" and usage or nil, perks)
    if amount <= 0 or plans[1].trunk + plans[1].player <= 0 then
        undo()
        return cb({ err = status.state == "linked" and "full_both" or "full", trunk = status })
    end

    local given = Trunk.apply(src, xPlayer, plans)
    local main = given[job.item]
    local broke = {}
    local worn = Logic.wear(job.needs, math.random)
    for i = 1, #worn do
        local name = worn[i]
        xPlayer.removeInventoryItem(name, 1)
        broke[#broke + 1] = { item = name, label = Items.label(name) }
        log("Broke", ("%s [%d] broke 1x %s at %s"):format(xPlayer.getName(), src, name, job.label), src)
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
    local named, name = pcall(xPlayer.getName)
    name = named and name or GetPlayerName(src) or identifier
    for item, g in pairs(given) do
        if g.lost > 0 then
            log("Lost", ("%s [%d] lost %dx %s at %s, no room in the trunk or the inventory"):format(name, src, g.lost, item, job.label), src)
        end
    end
    if after > before then
        log("Level up", ("%s [%d] reached %s level %d"):format(name, src, trackLabel(job.track), after), src)
        pcall(Config.Hooks.OnLevel, src, job.track, after)
    end
    pcall(Config.Hooks.OnGather, src, p.job, given, gained, after)
    if gone then
        return cb({ err = "failed" })
    end

    local tv = s.trunkVehicle
    if status.state == "linked" and tv then
        local fresh = Trunk.usage(tv)
        status = fresh and Logic.trunkStatus("linked", fresh, tv.plate) or { state = "none" }
        status.where = tv.where
    end

    local labels = {}
    for name in pairs(given) do
        labels[name] = Items.label(name)
    end
    cb({
        ok = true,
        point = p.point,
        respawn = readyAt - now,
        given = given,
        labels = labels,
        xp = gained,
        progress = progress(row),
        levelUp = after > before,
        perks = perksOf(job, after),
        duration = durationOf(job, after),
        unlocked = after > before and pointsFor(s, job, after, before) or nil,
        trunk = status,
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

AddEventHandler("esx:playerLogout", function(playerId)
    playerId = tonumber(playerId)
    if playerId then
        forget(playerId)
    end
end)

AddEventHandler("esx:playerLoaded", function(playerId, xPlayer)
    local identifier = type(xPlayer) == "table" and xPlayer.identifier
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
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId, "identifier")
    local identifier = xPlayer and xPlayer.identifier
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
        log("Level up", ("%s reached %s level %d through %s"):format(identifier, t.label, after, GetInvokingResource() or "?"), tonumber(playerId))
        pcall(Config.Hooks.OnLevel, tonumber(playerId), t.id, after)
    end
    return true, after
end)

exports("current", function(playerId)
    local s = players[tonumber(playerId)]
    return s and s.job or nil
end)
