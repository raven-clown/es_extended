local Core, A = AdminCore, AdminActions
local Input, Group, Cart, Staff = AdminInput, AdminGroup, AdminCart, AdminStaff
local fail = Core.fail
local L = Config.Limits

local back = {}
local watchHome = {}

AddEventHandler("playerDropped", function()
    back[source] = nil
    watchHome[source] = nil
end)

local function coordsOf(src)
    local ped = GetPlayerPed(tostring(src))
    if not ped or ped == 0 then
        return nil
    end
    local c = GetEntityCoords(ped)
    return vector4(c.x, c.y, c.z, GetEntityHeading(ped))
end

--@ The body of somebody who watches a player is under that player, so the place and dimension from before count
local function standsAt(src)
    local home = AdminSelf.home(src)
    local bucket = Core.bucketOf(src)
    if not home then
        return coordsOf(src), bucket
    end
    return home, watchHome[src] or bucket
end

Core.coordsOf = function(src)
    return (standsAt(src))
end

local function remember(src)
    local c, bucket = standsAt(src)
    if c then
        back[src] = { coords = c, bucket = bucket }
    end
end

--@ The dimension somebody who watches goes back to at the end
local function homeBucket(src, bucket)
    if AdminSelf.home(src) then
        watchHome[src] = bucket
    end
end

--@ Returns the dimension from before, nil when there was nothing to change
local function moveDimension(src, bucket)
    local _, before = standsAt(src)
    local now = Core.bucketOf(src)
    if before == bucket and now == bucket then
        return nil
    end
    remember(src)
    homeBucket(src, bucket)
    if now ~= bucket then
        Core.setBucket(src, bucket)
    end
    return before
end

local function moveTo(src, coords, bucket)
    AdminSelf.moved(src)
    if bucket ~= Core.bucketOf(src) then
        local _, before = standsAt(src)
        homeBucket(src, before)
        return Core.setBucket(src, bucket, coords)
    end
    local player = Config.FrameworkPlayer(src)
    if not player then
        return false
    end
    player.setCoords(coords)
    return true
end

local function sendBack(src)
    local b = back[src]
    if not b then
        return false
    end
    back[src] = nil
    if b.coords == AdminSelf.home(src) then
        homeBucket(src, b.bucket)
    end
    return moveTo(src, b.coords, b.bucket)
end

local function target(ctx, p, self)
    local license, src, err = Core.reach(ctx, p.license, self)
    if not license then
        return nil, err
    end
    if not src then
        return nil, "offline"
    end
    return src
end

function Core.heal(src)
    TriggerClientEvent("raven_admin:heal", src)
    Config.FrameworkFillStatuses(src)
end

function Core.revive(src)
    --@ Config.Revive is where this hook was before 1.7.0, a kept config.general.lua still has it
    local handled
    if Config.Revive then
        local ok, answer = pcall(Config.Revive, src)
        handled = ok and answer
    else
        handled = RavenHooks.ask("Revive", false, src)
    end
    if not handled then
        TriggerClientEvent("raven_admin:revive", src)
    end
    Config.FrameworkFillStatuses(src)
end

A["goto"] = { perm = "teleport", run = function(ctx, p)
    local license = Input.license(p.license)
    local src = license and Core.online(license)
    if not src then
        return fail(license and "offline" or "bad")
    end
    if src == ctx.src then
        return fail("self")
    end
    local c, bucket = standsAt(src)
    if not c then
        return fail("offline")
    end
    remember(ctx.src)
    moveTo(ctx.src, vector4(c.x + 1.0, c.y, c.z, c.w), bucket)
    Core.log(ctx, "goto", "Go to player", nil, src)
    return { ok = true }
end }

A.bring = { perm = "teleport", run = function(ctx, p)
    local src, err = target(ctx, p)
    if not src then
        return fail(err)
    end
    local c, bucket = standsAt(ctx.src)
    if not c then
        return fail("offline")
    end
    remember(src)
    moveTo(src, vector4(c.x + 1.0, c.y, c.z, c.w), bucket)
    Core.log(ctx, "bring", "Bring player", nil, src)
    return { ok = true }
end }

A.back = { perm = "teleport", run = function(ctx, p)
    local src, err = target(ctx, p, true)
    if not src then
        return fail(err)
    end
    if not sendBack(src) then
        return fail("no_back")
    end
    Core.log(ctx, "back", "Send back", nil, src)
    return { ok = true }
end }

A.bucket = { perm = "bucket", run = function(ctx, p)
    local src, err = target(ctx, p, true)
    if not src then
        return fail(err)
    end
    local bucket = Group.bucket(p.bucket)
    if not bucket then
        return fail("bad")
    end
    local before = moveDimension(src, bucket)
    if before then
        Core.log(ctx, "bucket", "Dimension", ("%d -> %d"):format(before, bucket), src)
    end
    return { ok = true, bucket = bucket }
end }

A.nearby = { perm = "panel", run = function(ctx, p)
    local radius = Input.count(p.radius, L.Radius)
    if not radius then
        return fail("bad")
    end
    local rows = {}
    for _, r in ipairs(Core.near(ctx.src, radius)) do
        if #rows >= 200 then
            break
        end
        local license = AdminPlayers.license(r.id)
        rows[#rows + 1] = { id = r.id, dist = r.dist, name = GetPlayerName(r.id), license = license }
    end
    return { ok = true, rows = rows }
end }

local function groupRun(ctx, op, src, i, n, extra)
    if op == "bring" then
        local o = Group.ring(i, n)
        remember(src)
        return moveTo(src, vector4(extra.c.x + o.x, extra.c.y + o.y, extra.c.z, extra.c.w), extra.bucket)
    elseif op == "back" then
        return sendBack(src)
    elseif op == "heal" then
        Core.heal(src)
    elseif op == "revive" then
        Core.revive(src)
    elseif op == "freeze" or op == "unfreeze" then
        Core.freeze(src, op == "freeze")
    elseif op == "bucket" then
        moveDimension(src, extra.bucket)
    end
    return true
end

local GROUP_TITLES <const> = {
    bring = "Bring group", back = "Send group back", heal = "Heal group", revive = "Revive group",
    freeze = "Freeze group", unfreeze = "Unfreeze group", bucket = "Dimension for group",
}

A.group = { perm = "panel", run = function(ctx, p)
    local op = type(p.op) == "string" and p.op or nil
    local perm = Group.perm(op)
    if not perm then
        return fail("bad")
    end
    if not Staff.can(ctx.role, perm) then
        return fail("denied")
    end
    local t, terr = Cart.targets(p, L.Players, L.Radius)
    if not t then
        return fail(terr)
    end
    if t.mode == "all" and not Staff.can(ctx.role, "everyone") then
        return fail("denied")
    end
    if p.confirm ~= true then
        return fail("bad")
    end
    local extra = {}
    if op == "bring" then
        extra.c, extra.bucket = standsAt(ctx.src)
        if not extra.c then
            return fail("offline")
        end
    elseif op == "bucket" then
        extra.bucket = Group.bucket(p.bucket)
        if not extra.bucket then
            return fail("bad")
        end
    end
    local list = Core.targets(ctx, t)
    local helps = Group.helps(op)
    local picked = {}
    local skipped = 0
    for _, src in ipairs(list) do
        if src == ctx.src then
            if helps then
                picked[#picked + 1] = src
            end
        elseif helps or Staff.outranks(ctx.role, Staff.roleOf(src)) then
            picked[#picked + 1] = src
        else
            skipped = skipped + 1
        end
    end
    if #picked == 0 then
        return fail(skipped > 0 and "rank" or "nobody")
    end
    local done = 0
    for i, src in ipairs(picked) do
        if groupRun(ctx, op, src, i, #picked, extra) then
            done = done + 1
        end
        if i % 50 == 0 then
            Wait(0)
        end
    end
    local where = t.mode == "near" and ("within %dm"):format(t.radius) or t.mode == "all" and "everyone online" or "picked players"
    Core.log(ctx, "group_" .. op, GROUP_TITLES[op], ("%d players, %s%s"):format(done, where, op == "bucket" and (", dimension " .. extra.bucket) or ""), nil, {
        { name = "Done", value = tostring(done), inline = true },
        { name = "Skipped (rank)", value = tostring(skipped), inline = true },
    })
    return { ok = true, done = done, skipped = skipped }
end }

A.freeze = { perm = "freeze", run = function(ctx, p)
    local src, err = target(ctx, p)
    if not src then
        return fail(err)
    end
    local on = p.on == true
    Core.freeze(src, on)
    Core.log(ctx, "freeze", on and "Freeze" or "Unfreeze", nil, src)
    return { ok = true, frozen = on }
end }

A.heal = { perm = "heal", run = function(ctx, p)
    local src, err = target(ctx, p, true)
    if not src then
        return fail(err)
    end
    Core.heal(src)
    Core.log(ctx, "heal", "Heal", nil, src)
    return { ok = true }
end }

A.revive = { perm = "heal", run = function(ctx, p)
    local src, err = target(ctx, p, true)
    if not src then
        return fail(err)
    end
    Core.revive(src)
    Core.log(ctx, "revive", "Revive", nil, src)
    return { ok = true }
end }

A.kill = { perm = "kill", run = function(ctx, p)
    local src, err = target(ctx, p)
    if not src then
        return fail(err)
    end
    TriggerClientEvent("raven_admin:kill", src)
    Core.log(ctx, "kill", "Kill", nil, src)
    return { ok = true }
end }

A.spectate = { perm = "spectate", run = function(ctx, p)
    local src, err = target(ctx, p)
    if not src then
        return fail(err)
    end
    local c, place = coordsOf(src), coordsOf(ctx.src)
    if not c or not place then
        return fail("offline")
    end
    --@ Left over from a watch whose end never came
    if not AdminSelf.home(ctx.src) then
        watchHome[ctx.src] = nil
    end
    local bucket = Core.bucketOf(src)
    if bucket ~= Core.bucketOf(ctx.src) then
        if watchHome[ctx.src] == nil then
            watchHome[ctx.src] = Core.bucketOf(ctx.src)
        end
        Core.setBucket(ctx.src, bucket)
    end
    AdminSelf.watch(ctx.src, place)
    Core.log(ctx, "spectate", "Spectate", nil, src)
    return { ok = true, id = src, coords = { x = c.x, y = c.y, z = c.z } }
end }

local function endWatch(src, leaving)
    local home = watchHome[src]
    if home ~= nil then
        watchHome[src] = nil
        if Core.bucketOf(src) ~= home then
            Core.setBucket(src, home)
        end
    end
    AdminSelf.unwatch(src, leaving)
end

A.spectateEnd = { perm = "spectate", run = function(ctx)
    endWatch(ctx.src)
    return { ok = true }
end }

--@ The selection of the characters may have a dimension of its own, so this can not wait for the client
AddEventHandler(Config.EventRoute.playerDropped or "esx:playerDropped", function(playerId)
    back[playerId] = nil
    endWatch(playerId, true)
end)

--@ Without the right the client can not end it here any more
AddEventHandler("raven_admin:roleChanged", function(src)
    if not Staff.can(Staff.roleOf(src), "spectate") then
        endWatch(src)
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        for src in pairs(watchHome) do
            endWatch(src)
        end
    end
end)

local function mimeOf(name)
    local ext = name:match("%.(%a+)$")
    if ext == "jpg" or ext == "jpeg" then
        return "image/jpeg"
    end
    if ext == "png" then
        return "image/png"
    end
    return "image/webp"
end

A.screenshot = { perm = "screenshot", run = function(ctx, p)
    local license, src, err = Core.reach(ctx, p.license, true)
    if not license then
        return fail(err)
    end
    if not src then
        return fail("offline")
    end
    if GetResourceState("raven_logs") ~= "started" then
        return fail("logs")
    end
    local asked = ctx.src
    local started = exports.raven_logs:capture(src, "image", nil, function(name, why)
        if not name then
            TriggerClientEvent("raven_admin:shot", asked, license, nil, nil, why or "failed")
            return
        end
        local data = LoadResourceFile("raven_logs", "media/" .. name)
        Core.log(ctx, "screenshot", "Screenshot", nil, src, nil, name)
        if data and GetPlayerName(asked) then
            TriggerLatentClientEvent("raven_admin:shot", asked, 250000, license, mimeOf(name), data)
        end
    end)
    if not started then
        return fail("offline")
    end
    return { ok = true, pending = true }
end }

local function savedShots(license)
    local ok, rows = pcall(function()
        return exports.raven_logs:search({ category = Config.LogCategory, event = "admin:screenshot", player = license, limit = 50 })
    end)
    local out = {}
    if not ok or type(rows) ~= "table" then
        return out
    end
    for _, e in ipairs(rows) do
        if e.shot and e.target and e.target.license == license then
            out[#out + 1] = { name = e.shot, time = (math.tointeger(tonumber(e.id)) or 0) // 100000, by = e.actor and e.actor.name or nil }
            if #out >= 12 then
                break
            end
        end
    end
    return out
end

A.shots = { perm = "screenshot", run = function(ctx, p)
    local license, _, err = Core.reach(ctx, p.license, true)
    if not license then
        return fail(err)
    end
    if GetResourceState("raven_logs") ~= "started" then
        return fail("logs")
    end
    return { ok = true, rows = savedShots(license) }
end }

A.shotView = { perm = "screenshot", run = function(ctx, p)
    if type(p.name) ~= "string" or not p.name:match("^%x+%.%a+$") then
        return fail("bad")
    end
    local license, _, err = Core.reach(ctx, p.license, true)
    if not license then
        return fail(err)
    end
    if GetResourceState("raven_logs") ~= "started" then
        return fail("logs")
    end
    local known = false
    for _, s in ipairs(savedShots(license)) do
        if s.name == p.name then
            known = true
            break
        end
    end
    if not known then
        return fail("bad")
    end
    local data = LoadResourceFile("raven_logs", "media/" .. p.name)
    if not data then
        return fail("gone_file")
    end
    TriggerLatentClientEvent("raven_admin:shot", ctx.src, 250000, license, mimeOf(p.name), data)
    return { ok = true, pending = true }
end }
