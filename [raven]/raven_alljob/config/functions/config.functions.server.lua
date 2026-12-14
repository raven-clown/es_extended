Config.Hooks = Config.Hooks or {}

--@ xPlayer in these hooks carries only source, identifier, job, getName, getInventoryItem,
--@ addInventoryItem, getWeight and getMaxWeight. Call ESX.GetPlayerFromId(xPlayer.source) for anything else

--@ Does the player hold the VIP card? Jobs with vip = true need it. Replace it to read a VIP
--@ status from another resource instead of an item
Config.Hooks.HasVip = function(xPlayer)
    local item = xPlayer.getInventoryItem(Config.Vip.item)
    return item ~= nil and (item.count or 0) > 0
end

--@ May the items of this gather go straight into the trunk of the player's vehicle?
--@ Return true to allow it. Anything else, or an error, sends them to the player.
--@ info = { vip = bool, level = job level, plate = string, model = number }
--@ The default lets VIP card holders use the trunk on every job that does not set trunk = false.
--@ raven_trunk's own Config.Hooks.CanStore and its item rules are checked after this one
Config.Hooks.CanUseTrunk = function(xPlayer, job, info)
    return info.vip == true
end

--@ Identifier that owns a plate, or nil. Only the owner's trunk is used
Config.Hooks.OwnerOf = function(plate)
    if GetResourceState("raven_garage") == "started" then
        return exports.raven_garage:ownerOf(plate)
    end
    return MySQL.scalar.await("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
end

local function garageRow(row)
    local props = type(row.props) == "table" and row.props or {}
    return {
        plate = row.plate,
        name = row.name,
        model = tonumber(props.model) or (type(props.model) == "string" and joaat(props.model)) or nil,
        kind = row.type,
        garage = row.parking,
        stored = row.stored == true and not row.pound,
        renter = row.renter,
    }
end

--@ Garage state of one plate, or nil:
--@ { plate, name, model (hash), kind (garage type), garage, stored = bool, renter }
--@ garage is the garage the vehicle is parked in, or came out of while stored is false.
--@ Replace it and VehiclesOf to use another garage script
Config.Hooks.GarageOf = function(plate)
    if GetResourceState("raven_garage") ~= "started" then
        return nil
    end
    local row = exports.raven_garage:getVehicle(plate)
    return row and garageRow(row) or nil
end

--@ Every vehicle a player owns, in the same shape as GarageOf. The job board lists the ones
--@ parked in a garage for jobs whose trunk mode is "garage" or "both"
Config.Hooks.VehiclesOf = function(identifier)
    if GetResourceState("raven_garage") ~= "started" then
        return {}
    end
    local out = {}
    local list = exports.raven_garage:getVehicles(identifier) or {}
    for i = 1, #list do
        out[#out + 1] = garageRow(list[i])
    end
    return out
end

--@ Runs after every gather. given = { item = { trunk = n, player = n } } for the main and bonus items
Config.Hooks.OnGather = function(playerId, job, given, xp, level)
end

--@ Runs when a player reaches a new level in a track (a job id when the job has no track)
Config.Hooks.OnLevel = function(playerId, track, level)
end
