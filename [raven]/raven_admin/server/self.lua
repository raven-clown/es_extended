local Core, A = AdminCore, AdminActions
local ESX = Core.ESX
local Tools, Staff, Plate = AdminTools, AdminStaff, AdminPlate
local fail = Core.fail

AdminSelf = {}
local Self = AdminSelf
local active = {}
local issued = {}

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

local watch = {}
local WATCH_MS <const> = 20000

local function renew(src)
    for _, check in ipairs(Tools.extra(active[src], "spectate")) do
        Core.exempt(src, WATCH_MS, check)
    end
end

function Self.watch(src, on)
    if on and GetPlayerName(src) then
        watch[src] = true
        renew(src)
    else
        watch[src] = nil
    end
end

A.spectatePing = { perm = "spectate", run = function(ctx)
    if not watch[ctx.src] then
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
    if not Staff.can(role, "spectate") then
        watch[src] = nil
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
    Core.exempt(ctx.src, 10000, "movement")
    Core.log(ctx, "waypoint", "Teleport to marker")
    return { ok = true }
end }

local function plateTaken(plate)
    if issued[plate] then
        return true
    end
    issued[plate] = true
    local ok, hit = pcall(MySQL.scalar.await, "SELECT 1 FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
    return not ok or hit ~= nil
end

local function spawn(ctx, model)
    if type(model) ~= "string" or #model > 32 or not model:match("^[%w_]+$") then
        return fail("model")
    end
    local ped = GetPlayerPed(tostring(ctx.src))
    if not ped or ped == 0 then
        return fail("offline")
    end
    local plate = Plate.make(Config.VehiclePlate, plateTaken)
    if not plate then
        print("^3[raven_admin]^7 no free plate for a staff vehicle, check owned_vehicles and the database connection")
        return fail("failed")
    end
    local c = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local p = promise.new()
    local ok = pcall(ESX.OneSync.SpawnVehicle, model:lower(), vector3(c.x, c.y, c.z), heading, { plate = plate }, function(netId)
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
    if GetResourceState("raven_keys") == "started" then
        pcall(function()
            exports.raven_keys:giveKey(ctx.src, plate, 21600)
        end)
    end
    TriggerClientEvent("raven_admin:intoVehicle", ctx.src, netId)
    Core.log(ctx, "vehicle_spawn", "Spawn vehicle", model:lower() .. " " .. plate)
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
