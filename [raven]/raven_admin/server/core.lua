AdminCore = {}
AdminActions = {}
local Core = AdminCore
local Input, Staff, Players = AdminInput, AdminStaff, AdminPlayers

function Core.fail(err)
    return { ok = false, error = err }
end

---@param refs string[]|nil what it is about, "plate:ABC 123" for example, so raven_logs finds the line there too
function Core.log(ctx, event, title, message, target, fields, shot, refs)
    Config.FrameworkLog({
        event = "admin:" .. event,
        title = title,
        message = message,
        actor = ctx.src > 0 and ctx.src or ctx.license,
        target = target,
        fields = fields,
        shot = shot,
        refs = refs,
    }, ctx.name)
end

---@param plates string[]
function Core.plateRefs(plates)
    local out = {}
    for i = 1, math.min(#plates, 20) do
        out[i] = "plate:" .. plates[i]
    end
    return out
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
    local player = src and Config.FrameworkPlayer(src)
    if not player then
        return nil, nil, "offline"
    end
    return l, player
end

function Core.sameWorld(a, b)
    return Core.bucketOf(a) == Core.bucketOf(b)
end

function Core.exempt(src, ms, check)
    Config.FrameworkExempt(src, ms, check)
end

function Core.freeze(src, on)
    Player(src).state:set("raven_admin_frozen", on, true)
    Config.FrameworkFrozen(src, on)
end

function Core.restoreFreezes()
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        if Player(src).state.raven_admin_frozen == true then
            Config.FrameworkFrozen(src, true)
        end
    end
end

Core.restoreFreezes()

function Core.bucketOf(src)
    return GetPlayerRoutingBucket(tostring(src))
end

function Core.setBucket(src, bucket, coords)
    if Config.FrameworkSetDimension(src, bucket, coords) then
        return true
    end
    SetPlayerRoutingBucket(tostring(src), bucket)
    Player(src).state:set("dim", bucket, true)
    Core.exempt(src, 5000, "movement")
    if coords then
        local player = Config.FrameworkPlayer(src)
        if player then
            player.setCoords(coords)
        end
    end
    return true
end

function Core.dimensions()
    local out = {}
    for _, d in ipairs(Config.FrameworkDimensions()) do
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

--@ The middle of what a staff member sees: themselves, or the player they watch
function Core.viewOf(src)
    local ped = GetPlayerPed(tostring(AdminSelf.target(src) or src))
    if ped and ped ~= 0 then
        return GetEntityCoords(ped)
    end
end

function Core.near(src, radius)
    local center = Core.viewOf(src)
    if not center then
        return {}
    end
    local bucket = Core.bucketOf(src)
    local list = {}
    for id in Players.each() do
        local home, from = AdminSelf.home(id)
        if (from or Core.bucketOf(id)) == bucket then
            local p = GetPlayerPed(tostring(id))
            if p and p ~= 0 then
                local c = home or GetEntityCoords(p)
                list[#list + 1] = { id = id, x = c.x, y = c.y, z = c.z }
            end
        end
    end
    return AdminGroup.near(list, center, radius, src)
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
    for _, id in ipairs(Config.FrameworkOnline()) do
        fn(id)
        n = n + 1
        if n % 50 == 0 then
            Wait(0)
        end
    end
    return n
end
