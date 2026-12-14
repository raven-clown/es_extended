local Logic, Items = AllJobLogic, AllJobItems

local Trunk = {}
AllJobTrunk = Trunk

local RADIUS <const> = (tonumber(Config.Trunk.radius) or 40.0) + (tonumber(Config.Slack) or 1.5)
local CANDIDATES <const> = math.max(1, math.floor(tonumber(Config.Trunk.candidates) or 4))
local OWNER_CACHE <const> = 30000

local owners = {}

local function normalize(plate)
    if type(plate) ~= "string" then
        return nil
    end
    plate = plate:gsub("^%s+", ""):gsub("%s+$", ""):upper()
    if plate == "" or #plate > 12 then
        return nil
    end
    return plate
end

local function ownerOf(plate)
    local now = GetGameTimer()
    local hit = owners[plate]
    if hit and now - hit.at < OWNER_CACHE then
        return hit.owner or nil
    end
    local ok, owner = pcall(Config.Hooks.OwnerOf, plate)
    owner = ok and owner or nil
    owners[plate] = { owner = owner or false, at = now }
    return owner
end

function Trunk.running()
    return Config.Trunk.enabled ~= false and GetResourceState("raven_trunk") == "started"
end

function Trunk.available(job)
    return job.trunk ~= false and Trunk.running()
end

local function close(src, entity)
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return false
    end
    if GetEntityRoutingBucket(entity) ~= GetPlayerRoutingBucket(src) then
        return false
    end
    local ped = GetPlayerPed(src)
    return ped ~= 0 and #(GetEntityCoords(ped) - GetEntityCoords(entity)) <= RADIUS
end

function Trunk.pick(src, identifier, netIds)
    if type(netIds) ~= "table" then
        return nil
    end
    for i = 1, math.min(#netIds, CANDIDATES) do
        local netId = math.tointeger(netIds[i])
        if netId and netId > 0 then
            local entity = NetworkGetEntityFromNetworkId(netId)
            if close(src, entity) then
                local plate = normalize(GetVehicleNumberPlateText(entity))
                if plate and ownerOf(plate) == identifier then
                    return {
                        entity = entity,
                        netId = netId,
                        plate = plate,
                        model = GetEntityModel(entity),
                        vtype = GetVehicleType(entity),
                    }
                end
            end
        end
    end
    return nil
end

function Trunk.near(src, v)
    return v ~= nil and close(src, v.entity) and normalize(GetVehicleNumberPlateText(v.entity)) == v.plate
end

function Trunk.usage(v)
    local ok, res = pcall(function()
        return exports.raven_trunk:usage({ { plate = v.plate, model = v.model, type = v.vtype } })
    end)
    return ok and type(res) == "table" and res[v.plate] or nil
end

function Trunk.link(src, v)
    local ok, current = pcall(function()
        return exports.raven_trunk:getLink(src)
    end)
    if ok and current == v.plate then
        return true
    end
    local linked
    ok, linked = pcall(function()
        return exports.raven_trunk:link(src, v.plate, v.model, v.vtype)
    end)
    return ok and linked == true
end

function Trunk.unlink(src, plate)
    if not plate or not Trunk.running() then
        return
    end
    pcall(function()
        if exports.raven_trunk:getLink(src) == plate then
            exports.raven_trunk:unlink(src)
        end
    end)
end

function Trunk.forget(plate)
    owners[plate] = nil
end

function Trunk.plan(xPlayer, list, usage, perks)
    local weight, maxWeight = xPlayer.getWeight(), xPlayer.getMaxWeight()
    local plans = {}
    for i = 1, #list do
        local entry = list[i]
        local info = Items.info(entry.item)
        local owned = xPlayer.getInventoryItem(entry.item)
        local playerRoom = Logic.fit(entry.count, Logic.limitWith(info, perks), owned and owned.count or 0, weight, maxWeight)
        local trunkRoom = usage and Logic.trunkRoom(usage, info) or 0
        local plan = Logic.split(entry.count, trunkRoom, playerRoom)
        plan.item = entry.item
        plan.info = info
        plans[i] = plan
        local per = info and tonumber(info.weight) or 0
        weight = weight + plan.player * per
        if usage and plan.trunk > 0 then
            usage = { used = (usage.used or 0) + plan.trunk * (usage.mode == "weight" and per or 1), capacity = usage.capacity, mode = usage.mode }
        end
    end
    return plans
end

function Trunk.apply(src, xPlayer, plans)
    local given = {}
    for i = 1, #plans do
        local plan = plans[i]
        local out = given[plan.item] or { trunk = 0, player = 0, lost = 0 }
        given[plan.item] = out
        if plan.player > 0 then
            xPlayer.addInventoryItem(plan.item, plan.player)
            out.player = out.player + plan.player
        end
        if plan.trunk > 0 then
            local ok, toTrunk, toPlayer = pcall(function()
                return exports.raven_trunk:store(src, plan.item, plan.trunk)
            end)
            toTrunk = ok and tonumber(toTrunk) or 0
            toPlayer = ok and tonumber(toPlayer) or 0
            if not ok then
                xPlayer.addInventoryItem(plan.item, plan.trunk)
                toPlayer = plan.trunk
            end
            out.trunk = out.trunk + toTrunk
            out.player = out.player + toPlayer
            out.lost = out.lost + math.max(0, plan.trunk - toTrunk - toPlayer)
        end
        out.lost = out.lost + plan.lost
    end
    return given
end

return Trunk
