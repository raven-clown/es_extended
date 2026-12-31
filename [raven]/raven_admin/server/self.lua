local Core, A = AdminCore, AdminActions
local Tools, Staff = AdminTools, AdminStaff
local fail = Core.fail

AdminSelf = {}
local Self = AdminSelf
local active = {}

local function copy(t)
    local out = {}
    for k, v in pairs(t or {}) do
        out[k] = v
    end
    return out
end

local function apply(src, before, after)
    local change = Tools.diff(before, after)
    for _, check in ipairs(change.set) do
        Core.exempt(src, -1, check)
    end
    for _, check in ipairs(change.clear) do
        Core.exempt(src, 0, check)
        Core.exempt(src, 10000, check)
    end
end

function Self.active(src)
    local out = {}
    for name, on in pairs(active[src] or {}) do
        if on and Tools.valid(name) then
            out[#out + 1] = name
        end
    end
    table.sort(out)
    return out
end

function Self.set(src, name, on)
    local before = active[src] or {}
    local after = copy(before)
    after[name] = on or nil
    apply(src, before, after)
    active[src] = next(after) and after or nil
end

--@ Where everybody who watches a player stood before
local watch = {}
local WATCH_MS <const> = 20000
--@ A game that hangs says nothing more, and is only dropped and saved about a minute later
local KEEP_MS <const> = 120000
--@ Until the ped is back and the server has seen it
local AFTER_MS <const> = 5000

local function keep(src, place, ms, bucket)
    if Config.FrameworkKeepPlace then
        Config.FrameworkKeepPlace(src, place, ms, bucket)
    end
end

local function hold(src, entry)
    keep(src, entry.place, KEEP_MS, entry.bucket or Core.bucketOf(src))
end

local function renew(src)
    for _, check in ipairs(Tools.extra(active[src], "spectate")) do
        Core.exempt(src, WATCH_MS, check)
    end
    local entry = watch[src]
    entry.ends = GetGameTimer() + WATCH_MS
    hold(src, entry)
end

--@ Whoever asks again while watching is under a player already, so the first place counts
---@param target integer who is watched
---@param seen integer the dimension of the target
---@param bucket integer|nil the dimension from before, when it is another one
function Self.watch(src, place, target, seen, bucket)
    if GetPlayerName(src) then
        local entry = watch[src]
        if not entry or GetGameTimer() >= entry.ends then
            entry = { place = place }
            watch[src] = entry
        elseif entry.over then
            entry.over, entry.bucket = nil, nil
        end
        entry.target, entry.seen = target, seen
        entry.bucket = entry.bucket or bucket
        renew(src)
    end
end

local function watching(src)
    local entry = watch[src]
    if entry and not entry.over and GetGameTimer() < entry.ends then
        return entry
    end
end

--@ Where somebody who watches right now stood before, nil for everybody else. The dimension only when it is another one
---@return vector4|nil place
---@return integer|nil bucket
---@return integer|nil seen the dimension they watch in
function Self.home(src)
    local entry = watching(src)
    if entry then
        return entry.place, entry.bucket, entry.seen
    end
end

--@ Who is watched by this player right now
function Self.target(src)
    local entry = watching(src)
    return entry and entry.target
end

--@ The dimension somebody who watches goes back to at the end
function Self.rehome(src, bucket)
    local entry = watching(src)
    if entry then
        entry.bucket = bucket
        hold(src, entry)
    end
end

--@ The body stands at a new place, so the watch is over. Right after one the next does not start from the old place
function Self.moved(src, place)
    if watch[src] then
        watch[src] = nil
        keep(src, place, AFTER_MS)
        TriggerClientEvent("raven_admin:landed", src, place.x, place.y, place.z, place.w or place.heading)
    end
end

--@ A character who leaves is saved after this, and still at the place from before
---@return integer|nil bucket the dimension to go back to
function Self.unwatch(src, leaving)
    local entry = watch[src]
    if not entry then
        return nil
    end
    local active = not entry.over
    if leaving then
        watch[src] = nil
    elseif active then
        entry.over = true
        entry.ends = GetGameTimer() + AFTER_MS
        keep(src, entry.place, AFTER_MS)
    end
    return active and entry.bucket or nil
end

function Self.forget(src)
    watch[src] = nil
end

---@return integer[]
function Self.watchers()
    local out = {}
    for src in pairs(watch) do
        out[#out + 1] = src
    end
    return out
end

A.spectatePing = { perm = "spectate", run = function(ctx)
    local entry = watch[ctx.src]
    if not entry or entry.over then
        return fail("bad")
    end
    renew(ctx.src)
    return { ok = true }
end }

function Self.clear(src, tell)
    local before = active[src]
    if not before then
        return
    end
    apply(src, before, {})
    active[src] = nil
    if tell then
        TriggerClientEvent("raven_admin:tools", src, {})
    end
end

AddEventHandler("playerDropped", function()
    active[source] = nil
    watch[source] = nil
end)

AddEventHandler("raven_admin:roleChanged", function(src)
    local role = Staff.roleOf(src)
    if not Staff.can(role, "self.tools") then
        Self.clear(src, true)
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    for src, set in pairs(active) do
        for _, check in ipairs(Tools.checks(set)) do
            Core.exempt(src, 0, check)
        end
    end
end)

A.tool = { perm = "self.tools", run = function(ctx, p)
    if not Tools.valid(p.name) then
        return fail("bad")
    end
    local on = p.on == true
    Self.set(ctx.src, p.name, on)
    if p.name ~= "names" and p.name ~= "stamina" then
        Core.log(ctx, "tool", "Tool " .. p.name, on and "on" or "off")
    end
    return { ok = true, tools = Self.active(ctx.src) }
end }

A.waypoint = { perm = "teleport", run = function(ctx)
    --@ The client goes there by itself, so a next watch must not start from the place before this one
    Core.endWatch(ctx.src)
    Self.forget(ctx.src)
    Core.exempt(ctx.src, 10000, "movement")
    Core.log(ctx, "waypoint", "Teleport to marker")
    return { ok = true }
end }

local function spawn(ctx, model)
    if type(model) ~= "string" or #model > 32 or not model:match("^[%w_]+$") then
        return fail("model")
    end
    local ped = GetPlayerPed(tostring(ctx.src))
    if not ped or ped == 0 then
        return fail("offline")
    end
    local found, plate = pcall(Config.FrameworkPlate, Config.VehiclePlate)
    if not found then
        return fail("core")
    end
    if type(plate) ~= "string" then
        Console.warning("actions", "there is no free plate for a staff vehicle, check owned_vehicles and the database connection")
        return fail("failed")
    end
    local c, bucket = Core.comeBack(ctx.src)
    if not c then
        return fail("offline")
    end
    local p = promise.new()
    local ok = pcall(Config.FrameworkSpawnVehicle, model:lower(), vector3(c.x, c.y, c.z), c.w, plate, function(netId)
        p:resolve(netId)
    end)
    if not ok then
        return fail("model")
    end
    SetTimeout(10000, function()
        p:resolve(false)
    end)
    local netId = Citizen.Await(p)
    if not netId then
        return fail("model")
    end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if vehicle and DoesEntityExist(vehicle) then
        SetEntityRoutingBucket(vehicle, bucket)
    end
    pcall(Config.GiveVehicleKey, ctx.src, plate, Config.VehicleKeyHours or 6)
    TriggerClientEvent("raven_admin:intoVehicle", ctx.src, netId)
    Core.log(ctx, "vehicle_spawn", "Spawn vehicle", model:lower() .. " " .. plate, nil, nil, nil, { "plate:" .. plate })
    return { ok = true }
end

local VEHICLE <const> = { fix = "Repair vehicle", tune = "Tune vehicle", clean = "Clean vehicle", delete = "Delete vehicle" }

A.vehicle = { perm = "vehicle", run = function(ctx, p)
    if p.op == "spawn" then
        return spawn(ctx, p.model)
    end
    if not VEHICLE[p.op] then
        return fail("bad")
    end
    if p.op ~= "clean" then
        Core.log(ctx, "vehicle_" .. p.op, VEHICLE[p.op])
    end
    return { ok = true }
end }
