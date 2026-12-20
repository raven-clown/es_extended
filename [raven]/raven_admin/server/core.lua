local ESX = exports.raven_core:getSharedObject()

AdminCore = { ESX = ESX }
AdminActions = {}
local Core = AdminCore
local Input, Staff, Players = AdminInput, AdminStaff, AdminPlayers

function Core.fail(err)
    return { ok = false, error = err }
end

function Core.log(ctx, event, title, message, target, fields, shot)
    if GetResourceState("raven_logs") ~= "started" then
        print(("[raven_admin] %s %s: %s"):format(ctx.name or "?", title, message or ""))
        return
    end
    pcall(function()
        exports.raven_logs:log({
            category = Config.LogCategory,
            event = "admin:" .. event,
            title = title,
            message = message,
            actor = ctx.src > 0 and ctx.src or ctx.license,
            target = target,
            fields = fields,
            shot = shot,
        })
    end)
end

function Core.online(license)
    local src = Players.src(license)
    if src and GetPlayerName(src) then
        return src
    end
    return nil
end

function Core.roleOf(license)
    local src = Core.online(license)
    if src then
        return Staff.roleOf(src), src
    end
    return Staff.roleOfLicense(license), nil
end

function Core.reach(ctx, license, self)
    license = Input.license(license)
    if not license then
        return nil, nil, "bad"
    end
    if license == ctx.license then
        if not self then
            return nil, nil, "self"
        end
        return license, Core.online(license)
    end
    local role, src = Core.roleOf(license)
    if not Staff.outranks(ctx.role, role) then
        return nil, nil, "rank"
    end
    return license, src
end

function Core.reachOnline(ctx, license, self)
    local l, src, err = Core.reach(ctx, license, self)
    if not l then
        return nil, nil, err
    end
    local xPlayer = src and ESX.GetPlayerFromId(src)
    if not xPlayer then
        return nil, nil, "offline"
    end
    return l, xPlayer
end

function Core.sameWorld(a, b)
    return Core.bucketOf(a) == Core.bucketOf(b)
end

function Core.exempt(src, ms, check)
    if GetResourceState("raven_core") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_core:setAntiCheatExempt(src, ms, check)
    end)
end

local function tellFrozen(src, on)
    if GetResourceState("raven_core") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_core:setFrozen(src, on)
    end)
end

function Core.freeze(src, on)
    Player(src).state:set("raven_admin_frozen", on, true)
    tellFrozen(src, on)
end

function Core.restoreFreezes()
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        if Player(src).state.raven_admin_frozen == true then
            tellFrozen(src, true)
        end
    end
end

Core.restoreFreezes()

function Core.bucketOf(src)
    return GetPlayerRoutingBucket(tostring(src))
end

function Core.setBucket(src, bucket, coords)
    local ok, moved = pcall(function()
        return exports.raven_core:setDimension(src, bucket, { force = true, vehicles = "leave", coords = coords })
    end)
    if ok and moved then
        return true
    end
    SetPlayerRoutingBucket(tostring(src), bucket)
    Player(src).state:set("dim", bucket, true)
    Core.exempt(src, 5000, "movement")
    if coords then
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            xPlayer.setCoords(coords)
        end
    end
    return true
end

function Core.dimensions()
    local ok, list = pcall(function()
        return exports.raven_core:getDimensions()
    end)
    local out = {}
    for _, d in ipairs(ok and type(list) == "table" and list or {}) do
        if type(d.bucket) == "number" and not d.instanced then
            out[#out + 1] = { name = d.name, label = d.label or d.name, bucket = d.bucket, count = d.count }
        end
    end
    return out
end

function Core.dimensionLabel(bucket)
    for _, d in ipairs(Core.dimensions()) do
        if d.bucket == bucket then
            return d.label
        end
    end
    return nil
end

function Core.near(src, radius)
    local ped = GetPlayerPed(tostring(src))
    if not ped or ped == 0 then
        return {}
    end
    local bucket = Core.bucketOf(src)
    local list = {}
    for id in Players.each() do
        if Core.bucketOf(id) == bucket then
            local p = GetPlayerPed(tostring(id))
            if p and p ~= 0 then
                local c = GetEntityCoords(p)
                list[#list + 1] = { id = id, x = c.x, y = c.y, z = c.z }
            end
        end
    end
    return AdminGroup.near(list, GetEntityCoords(ped), radius, src)
end

function Core.targets(ctx, t)
    local out = {}
    if t.mode == "one" then
        local src = Players.src(t.license)
        if src and GetPlayerName(src) then
            out[1] = src
        end
    elseif t.mode == "list" then
        for _, id in ipairs(t.ids) do
            if GetPlayerName(id) then
                out[#out + 1] = id
            end
        end
    elseif t.mode == "near" then
        for _, r in ipairs(Core.near(ctx.src, t.radius)) do
            out[#out + 1] = r.id
        end
    else
        for id in Players.each() do
            out[#out + 1] = id
        end
        table.sort(out)
    end
    return out
end

function Core.each(fn)
    local n = 0
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        fn(xPlayer)
        n = n + 1
        if n % 50 == 0 then
            Wait(0)
        end
    end
    return n
end
