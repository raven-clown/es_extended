local Session = UseSession
local Hooks = Config.Hooks

local Effects = {}
UseEffects = Effects

local function isDead(id)
    local ok, dead = pcall(Hooks.IsDead, id)
    return ok and dead == true
end

local function deadAround(ctx, radius, ids)
    local players = {}
    for i = 1, #ids do
        local id = ids[i]
        if id ~= ctx.src and GetPlayerName(id) and GetPlayerRoutingBucket(id) == ctx.bucket then
            local ped = GetPlayerPed(id)
            if ped ~= 0 then
                local c = GetEntityCoords(ped)
                if Session.within(c, ctx.coords, radius) then
                    players[#players + 1] = { id = id, x = c.x, y = c.y, z = c.z, dead = isDead(id) }
                end
            end
        end
    end
    return Session.near(players, ctx.coords, radius, ctx.src)
end

local function vehicleTarget(ctx, netId)
    local id = math.tointeger(netId)
    local entity = id and id > 0 and NetworkGetEntityFromNetworkId(id) or 0
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return "no_target"
    end
    if GetEntityRoutingBucket(entity) ~= ctx.bucket then
        return "no_target"
    end
    if not Session.within(GetEntityCoords(entity), ctx.coords, (ctx.def.distance or 4.0) + Config.Slack) then
        return "too_far"
    end
    if ctx.def.driverFree and GetPedInVehicleSeat(entity, -1) ~= 0 then
        return "driver"
    end
    ctx.entity = entity
    ctx.target = id
end

local function playerTarget(ctx, serverId)
    local id = math.tointeger(serverId)
    if not id or id == ctx.src or not GetPlayerName(id) then
        return "no_target"
    end
    local ped = GetPlayerPed(id)
    if ped == 0 or GetPlayerRoutingBucket(id) ~= ctx.bucket then
        return "no_target"
    end
    if not Session.within(GetEntityCoords(ped), ctx.coords, (ctx.def.distance or 3.0) + Config.Slack) then
        return "too_far"
    end
    if not isDead(id) then
        return "no_target"
    end
    ctx.target = id
end

local kinds = {}

kinds.give = {
    check = function(ctx)
        for name, count in pairs(ctx.effect.items or {}) do
            if not ctx.player.canCarry(name, count) then
                return "cant_carry"
            end
        end
    end,
    apply = function(ctx)
        local player, given = ctx.player, {}
        for name, count in pairs(ctx.effect.items or {}) do
            if not player.addItem(name, count) then
                for i = 1, #given do
                    player.removeItem(given[i][1], given[i][2], "Refund: use failed")
                end
                ctx.why = "cant_carry"
                return false
            end
            given[#given + 1] = { name, count }
        end
        return true
    end,
}

kinds.ammo = {
    check = function(ctx)
        local ammo = ctx.player.ammo(ctx.effect.weapon)
        if not ammo then
            return "no_weapon"
        end
        ctx.amount = Session.ammo(ammo, ctx.effect.amount, ctx.effect.max, Config.MaxAmmo)
        if not ctx.amount then
            return "full"
        end
    end,
    apply = function(ctx)
        return ctx.player.addAmmo(ctx.effect.weapon, ctx.amount) ~= false
    end,
}

kinds.heal = {
    apply = function(ctx)
        TriggerClientEvent("raven_useitems:heal", ctx.src, math.floor(tonumber(ctx.effect.amount) or 0))
        return true
    end,
}

kinds.armour = {
    apply = function(ctx)
        SetPedArmour(ctx.ped, math.max(0, math.min(100, math.floor(tonumber(ctx.effect.amount) or 0))))
        return true
    end,
}

kinds.repair = {
    check = function(ctx)
        if not ctx.entity then
            return "no_target"
        end
    end,
    apply = function(ctx)
        local owner = NetworkGetEntityOwner(ctx.entity)
        TriggerClientEvent("raven_useitems:repair", owner and owner > 0 and owner or ctx.src, ctx.target)
        return true
    end,
}

--@ A hook that answers nothing did its work, only false says that nobody got up
local function revive(playerId, by)
    local ok, answer = pcall(Hooks.Revive, playerId, by)
    return ok and answer ~= false
end

kinds.revive = {
    check = function(ctx)
        if not ctx.target then
            return "no_target"
        end
    end,
    apply = function(ctx)
        return revive(ctx.target, ctx.src)
    end,
}

kinds.revive_near = {
    check = function(ctx)
        ctx.revive = deadAround(ctx, (tonumber(ctx.effect.radius) or 10.0) + Config.Slack, Session.ids(ctx.raw, Config.ReviveMax or 8))
        if #ctx.revive == 0 then
            return "no_target"
        end
    end,
    apply = function(ctx)
        local up = {}
        for i = 1, #ctx.revive do
            if revive(ctx.revive[i], ctx.src) then
                up[#up + 1] = ctx.revive[i]
            end
        end
        ctx.revive = up
        return #up > 0
    end,
}

kinds.reskin = {
    apply = function(ctx)
        local ok, answer = pcall(Hooks.Reskin, ctx.src)
        return ok and answer ~= false
    end,
}

kinds.client = {
    apply = function(ctx)
        TriggerClientEvent("raven_useitems:effect", ctx.src, ctx.name, ctx.target)
        return true
    end,
}

Effects.kinds = kinds

function Effects.check(player, src, name, def, target, from)
    if player.count(name) < 1 then
        return "no_item"
    end
    local ped = GetPlayerPed(src)
    if ped == 0 or isDead(src) then
        return "dead"
    end
    if def.onFoot and GetVehiclePedIsIn(ped, false) ~= 0 then
        return "in_vehicle"
    end
    if def.require and not Config.FrameworkAllowed(src, def.require) then
        return "job"
    end
    local ctx = {
        src = src,
        player = player,
        name = name,
        ped = ped,
        coords = GetEntityCoords(ped),
        bucket = GetPlayerRoutingBucket(src),
        def = def,
        effect = def.effect or {},
        raw = target,
    }
    if from and def.block and def.block.move and not Session.within(ctx.coords, from, Config.Drift) then
        return "moved"
    end
    if def.area then
        local ok, inside = pcall(Hooks.InArea, src, def.area, ctx.coords)
        if not ok or inside ~= true then
            return "area"
        end
    end
    local why
    if def.target == "vehicle" then
        why = vehicleTarget(ctx, target)
    elseif def.target == "dead_player" then
        why = playerTarget(ctx, target)
    end
    if why then
        return why
    end
    local kind = kinds[ctx.effect.type]
    if not kind then
        return "failed"
    end
    if kind.check then
        why = kind.check(ctx)
        if why then
            return why
        end
    end
    return nil, ctx
end

function Effects.apply(ctx)
    local ok, result = pcall(kinds[ctx.effect.type].apply, ctx)
    if not ok then
        Console.error("effects", "the effect %s failed for %s (id %d): %s", ctx.effect.type, GetPlayerName(ctx.src), ctx.src, tostring(result))
        return false
    end
    return result ~= false
end

return Effects
