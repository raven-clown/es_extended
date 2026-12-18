local Logic, Items = AllJobLogic, AllJobItems

local Trunk = {}
AllJobTrunk = Trunk

local RADIUS <const> = (tonumber(Config.Trunk.radius) or 40.0) + (tonumber(Config.Slack) or 1.5)
local CANDIDATES <const> = math.max(1, math.floor(tonumber(Config.Trunk.candidates) or 4))
local OWNER_CACHE <const> = 30000
local GARAGE_CACHE <const> = 10000

local owners = {}
local garages = {}
local setups = {}
local picks = {}
local learned = {}
local learnedDirty = false

do
    local ok, saved = pcall(json.decode, GetResourceKvpString("types") or "{}")
    if ok and type(saved) == "table" then
        for k, v in pairs(saved) do
            local model = tonumber(k)
            if model and type(v) == "string" then
                learned[model] = v
            end
        end
    end
end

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

Trunk.normalize = normalize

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

local function garageOf(plate)
    local now = GetGameTimer()
    local hit = garages[plate]
    if hit and now - hit.at < GARAGE_CACHE then
        return hit.info or nil
    end
    local ok, info = pcall(Config.Hooks.GarageOf, plate)
    info = ok and type(info) == "table" and info or nil
    garages[plate] = { info = info or false, at = now }
    return info
end

local function learn(entity)
    local model = GetEntityModel(entity)
    if learned[model] == nil then
        local vtype = GetVehicleType(entity)
        if type(vtype) == "string" then
            learned[model] = vtype
            learnedDirty = true
        end
    end
end

function Trunk.setup(job)
    local setup = setups[job.id]
    if setup == nil then
        setup = Logic.trunkSetup(job, Config.Trunk) or false
        setups[job.id] = setup
        if setup then
            for key in pairs(setup.rules) do
                if type(Config.VehicleRules[key]) ~= "function" then
                    print(("^3[raven_alljob] job %s: there is no vehicle rule called %s in config.vehicles.server.lua^7"):format(job.id, tostring(key)))
                end
            end
        end
    end
    return setup or nil
end

function Trunk.running()
    return Config.Trunk.enabled ~= false and GetResourceState("raven_trunk") == "started"
end

function Trunk.available(job)
    return Trunk.setup(job) ~= nil and Trunk.running()
end

local function check(setup, v, ctx)
    return Logic.checkVehicle(setup.rules, Config.VehicleRules, v, ctx)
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

local function nearbyVehicle(entity, netId, plate)
    local g = garageOf(plate)
    local vtype = GetVehicleType(entity)
    return {
        where = "nearby",
        entity = entity,
        netId = netId,
        plate = plate,
        model = GetEntityModel(entity),
        type = vtype,
        vtype = vtype,
        garage = g and g.garage,
        stored = g and g.stored,
        renter = g and g.renter,
    }
end

local function storedVehicle(g, plate)
    local vtype = Logic.storedType(g.kind, g.model and learned[g.model])
    return {
        where = "garage",
        plate = plate,
        name = g.name,
        model = g.model,
        type = vtype,
        vtype = vtype,
        garage = g.garage,
        stored = true,
        renter = g.renter,
    }
end

function Trunk.pick(src, xPlayer, job, netIds, ctx)
    local setup = Trunk.setup(job)
    if not setup or not setup.nearby or type(netIds) ~= "table" then
        return nil
    end
    local why
    for i = 1, math.min(#netIds, CANDIDATES) do
        local netId = math.tointeger(netIds[i])
        if netId and netId > 0 then
            local entity = NetworkGetEntityFromNetworkId(netId)
            if close(src, entity) then
                learn(entity)
                local plate = normalize(GetVehicleNumberPlateText(entity))
                if plate and ownerOf(plate) == xPlayer.identifier then
                    local v = nearbyVehicle(entity, netId, plate)
                    local ok, reason = check(setup, v, ctx)
                    if ok then
                        return v
                    end
                    why = why or reason
                end
            end
        end
    end
    return nil, why
end

local function picksOf(identifier)
    local p = picks[identifier]
    if not p then
        local ok, saved = pcall(json.decode, GetResourceKvpString("pick:" .. identifier) or "{}")
        p = ok and type(saved) == "table" and saved or {}
        picks[identifier] = p
    end
    return p
end

function Trunk.picked(identifier, jobId)
    local plate = picksOf(identifier)[jobId]
    return type(plate) == "string" and plate or nil
end

function Trunk.setPick(identifier, jobId, plate)
    local p = picksOf(identifier)
    p[jobId] = plate
    if next(p) then
        SetResourceKvp("pick:" .. identifier, json.encode(p))
    else
        DeleteResourceKvp("pick:" .. identifier)
    end
end

function Trunk.dropPicks(identifier)
    picks[identifier] = nil
end

function Trunk.stored(xPlayer, job, ctx)
    local setup = Trunk.setup(job)
    if not setup or not setup.garage then
        return nil
    end
    local plate = Trunk.picked(xPlayer.identifier, job.id)
    if not plate or ownerOf(plate) ~= xPlayer.identifier then
        return nil, "pick"
    end
    local g = garageOf(plate)
    if not g then
        return nil, "pick"
    end
    if not g.stored then
        return nil, "out"
    end
    local v = storedVehicle(g, plate)
    local ok, why = check(setup, v, ctx)
    if not ok then
        return nil, why
    end
    return v
end

function Trunk.current(src, xPlayer, job, s, ctx)
    local setup = Trunk.setup(job)
    if not setup then
        return nil
    end
    local why = s.vehicleWhy
    local v = s.vehicle
    if v then
        if setup.nearby and Trunk.near(src, v) then
            local ok, reason = check(setup, v, ctx)
            if ok then
                return v
            end
            why = reason
        end
        s.vehicle = nil
    end
    if setup.garage then
        local stored, reason = Trunk.stored(xPlayer, job, ctx)
        if stored then
            return stored
        end
        if not why then
            why = setup.nearby and reason == "pick" and "park_or_pick" or reason
        end
    end
    return nil, why
end

function Trunk.owned(identifier)
    local ok, list = pcall(Config.Hooks.VehiclesOf, identifier)
    return ok and type(list) == "table" and list or {}
end

function Trunk.garageCars(job, owned, ctx)
    local setup = Trunk.setup(job)
    local out = {}
    if not setup or not setup.garage then
        return out
    end
    for i = 1, #owned do
        local g = owned[i]
        local plate = g.stored and normalize(g.plate)
        if plate then
            local v = storedVehicle(g, plate)
            if check(setup, v, ctx) then
                out[#out + 1] = v
            end
        end
    end
    return out
end

function Trunk.usageMany(list)
    if #list == 0 or not Trunk.running() then
        return {}
    end
    local query = {}
    for i = 1, #list do
        local v = list[i]
        query[i] = { plate = v.plate, model = v.model, type = v.vtype }
    end
    local ok, res = pcall(function()
        return exports.raven_trunk:usage(query)
    end)
    return ok and type(res) == "table" and res or {}
end

function Trunk.near(src, v)
    if not v then
        return false
    end
    if v.where == "garage" then
        local g = garageOf(v.plate)
        return g ~= nil and g.stored == true
    end
    return close(src, v.entity) and normalize(GetVehicleNumberPlateText(v.entity)) == v.plate
end

function Trunk.usage(v)
    return Trunk.usageMany({ v })[v.plate]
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
    garages[plate] = nil
end

function Trunk.plan(xPlayer, list, usage, perks)
    local weight, maxWeight = xPlayer.getWeight(), xPlayer.getMaxWeight()
    local plans = {}
    local counts = {}
    for i = 1, #list do
        local entry = list[i]
        local info = Items.info(entry.item)
        local owned = counts[entry.item]
        if not owned then
            local item = xPlayer.getInventoryItem(entry.item)
            owned = item and tonumber(item.count) or 0
        end
        local limited = Logic.limitWith(info, perks)
        local playerRoom = Logic.fit(entry.count, limited, owned, weight, maxWeight)
        local trunkRoom = usage and Logic.trunkRoom(usage, info) or 0
        local plan = Logic.split(entry.count, trunkRoom, playerRoom)
        plan.item = entry.item
        plan.info = info
        plan.limited = limited
        plan.perk = limited ~= info
        plans[i] = plan
        counts[entry.item] = owned + plan.player
        local per = info and tonumber(info.weight) or 0
        weight = weight + plan.player * per
        if usage and plan.trunk > 0 then
            usage = { used = (usage.used or 0) + plan.trunk * (usage.mode == "weight" and per or 1), capacity = usage.capacity, mode = usage.mode }
        end
    end
    return plans
end

local function room(xPlayer, plan, count)
    local info = plan.limited or Items.info(plan.item)
    local owned = xPlayer.getInventoryItem(plan.item)
    return Logic.fit(count, info, owned and tonumber(owned.count) or 0, xPlayer.getWeight(), xPlayer.getMaxWeight())
end

function Trunk.apply(src, xPlayer, plans)
    local given = {}
    for i = 1, #plans do
        local plan = plans[i]
        local out = given[plan.item] or { trunk = 0, player = 0, lost = 0 }
        given[plan.item] = out
        if plan.player > 0 then
            local fit = room(xPlayer, plan, plan.player)
            if fit > 0 and xPlayer.addInventoryItem(plan.item, fit, nil, plan.perk == true) then
                out.player = out.player + fit
                out.lost = out.lost + plan.player - fit
            else
                out.lost = out.lost + plan.player
            end
        end
        if plan.trunk > 0 then
            local ok, toTrunk, toPlayer = pcall(function()
                return exports.raven_trunk:store(src, plan.item, plan.trunk)
            end)
            toTrunk = ok and tonumber(toTrunk) or 0
            toPlayer = ok and tonumber(toPlayer) or 0
            if not ok then
                local fit = room(xPlayer, plan, plan.trunk)
                if fit > 0 and xPlayer.addInventoryItem(plan.item, fit, nil, plan.perk == true) then
                    toPlayer = fit
                end
            end
            out.trunk = out.trunk + toTrunk
            out.player = out.player + toPlayer
            out.lost = out.lost + math.max(0, plan.trunk - toTrunk - toPlayer)
        end
        out.lost = out.lost + plan.lost
    end
    return given
end

CreateThread(function()
    while true do
        Wait(60000)
        if learnedDirty then
            learnedDirty = false
            local out = {}
            for model, vtype in pairs(learned) do
                out[tostring(model)] = vtype
            end
            SetResourceKvp("types", json.encode(out))
        end
    end
end)

return Trunk
