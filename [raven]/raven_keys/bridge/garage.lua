local Rights = KeyRights
local providers = {}

providers.raven_garage = {
    key = function(identifier, plate)
        if GetResourceState("raven_garage") ~= "started" then
            return nil
        end
        local ok, key = pcall(function()
            return exports.raven_garage:keyOf(identifier, plate)
        end)
        return ok and key or nil
    end,
    fits = function(entity, plate)
        local ok, real = pcall(function()
            return exports.raven_garage:isIssued(entity, plate)
        end)
        return ok and real == true
    end,
    sweep = function() end,
}

local rows = {}
local bound = {}
local spawner = {}

local function row(plate, fresh)
    local t = GetGameTimer()
    local hit = rows[plate]
    if not fresh and hit and t < hit.stale then
        return hit, true
    end
    local found = Config.DatabaseVehicle(plate)
    hit = { stale = t + (tonumber(Config.Extensions.garageCache) or 30) * 1000 }
    if found then
        hit.owner = found.owner
        local ok, props = pcall(json.decode, found.vehicle)
        local model = ok and type(props) == "table" and props.model or nil
        if type(model) == "string" then
            model = GetHashKey(model)
        end
        hit.model = model
    end
    rows[plate] = hit
    return hit, false
end

local function spawnedFor(entity, playerId)
    local first = spawner[entity] or NetworkGetFirstEntityOwner(entity)
    return first == playerId or first <= 0 or first == 65535
end

local function holds(entity, plate)
    return DoesEntityExist(entity) and Rights.plate(GetVehicleNumberPlateText(entity)) == plate
end

providers.owned_vehicles = {
    start = function()
        AddEventHandler("entityCreated", function(entity)
            if DoesEntityExist(entity) and GetEntityType(entity) == 2 then
                spawner[entity] = NetworkGetFirstEntityOwner(entity)
            end
        end)
        AddEventHandler("entityRemoved", function(entity)
            spawner[entity] = nil
        end)
    end,
    key = function(identifier, plate)
        local found, cached = row(plate)
        if cached and found.owner == identifier then
            found = row(plate, true)
        end
        if found.owner ~= identifier then
            return nil
        end
        return { role = "owner", owner = identifier }
    end,
    fits = function(entity, plate, playerId)
        if not Rights.sameModel(row(plate).model, GetEntityModel(entity)) then
            return false
        end
        local known = bound[plate]
        if known and holds(known, plate) then
            return known == entity
        end
        if not spawnedFor(entity, playerId) then
            return false
        end
        bound[plate] = entity
        return true
    end,
    sweep = function()
        local t = GetGameTimer()
        for plate, hit in pairs(rows) do
            if t >= hit.stale then
                rows[plate] = nil
            end
        end
        for plate, entity in pairs(bound) do
            if not holds(entity, plate) then
                bound[plate] = nil
            end
        end
    end,
}

local name = Config.Extensions.garage
Garage = providers[name] or error(("Config.Extensions.garage %q is not known"):format(tostring(name)))
if Garage.start then
    Garage.start()
end
