Config.Hooks = Config.Hooks or {}

--@ player in these hooks is the table made in config.framework.server.lua: source, identifier, job, name(),
--@ count(item), weight(), maxWeight(), addItem(item, amount), removeItem(item, amount)

--@ Does the player hold the VIP card? Jobs with vip = true need it. Replace it to read a VIP
--@ status from another resource instead of an item
---@param player table the player as Config.FrameworkPlayer reads them
---@return boolean
Config.Hooks.HasVip = function(player)
    return player.count(Config.Vip.item) > 0
end

--@ May the items of this gather go straight into the trunk of the player's vehicle?
--@ Return true to allow it. Anything else, or an error, sends them to the player.
--@ info = { vip = bool, level = job level, plate = string, model = number }
--@ The default lets VIP card holders use the trunk on every job that does not set trunk = false.
--@ raven_trunk's own Config.Hooks.CanStore and its item rules are checked after this one
---@param player table the player as Config.FrameworkPlayer reads them
---@param job string the id of the job
---@param info table { vip, level, plate, model }
---@return boolean true lets the items go into the trunk
Config.Hooks.CanUseTrunk = function(player, job, info)
    return info.vip == true
end

--@ Identifier that owns a plate, or nil. Only the owner's trunk is used.
---@param plate string the plate of the vehicle
---@return string|nil the identifier of the owner
Config.Hooks.OwnerOf = function(plate)
    if GetResourceState("raven_garage") == "started" then
        return exports.raven_garage:ownerOf(plate)
    end
    return Config.DatabaseOwnerOf(plate)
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
        --@ One that is with a gang is in the hands of somebody else, the way a rented one is
        renter = row.renter or row.group,
    }
end

--@ Garage state of one plate, or nil:
--@ { plate, name, model (hash), kind (garage type), garage, stored = bool, renter }
--@ garage is the garage the vehicle is parked in, or came out of while stored is false.
--@ Replace it and VehiclesOf to use another garage script
---@param plate string the plate of the vehicle
---@return table|nil { plate, name, model, kind, garage, stored, renter }
Config.Hooks.GarageOf = function(plate)
    if GetResourceState("raven_garage") ~= "started" then
        return nil
    end
    local row = exports.raven_garage:getVehicle(plate)
    return row and garageRow(row) or nil
end

--@ Every vehicle a player owns, in the same shape as GarageOf. The job board lists the ones
--@ parked in a garage for jobs whose trunk mode is "garage" or "both"
---@param identifier string the identifier of the character
---@return table[] { plate, name, model, kind, garage, stored, renter }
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

--@ Runs before a gather starts, after every rule of the job passed. Return false to stop it, and a text or a key of
--@ config.locale.lua to say why. Keep it quick, it runs on every gather
---@param playerId integer the server id of the player
---@param job string the id of the job
---@param spot integer the number of the spot in the job
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillGather = function(playerId, job, spot)
    return true
end

--@ Changes what a gather gives. items = { { item, count } }, the main item first and then the bonus items that came out.
--@ Return a list like it, or nothing to keep it. The amounts are what the server hands out, so check your own numbers
---@param playerId integer the server id of the player
---@param job string the id of the job
---@param items table[] { item, count }
---@param level integer their level in the job
---@return table[]|nil items { item, count }, the main item first. nil keeps what it was, an empty list gives nothing
Config.Hooks.GatherItems = function(playerId, job, items, level)
end

--@ Runs after every gather. given = { item = { trunk = n, player = n } } for the main and bonus items
---@param playerId integer the server id of the player
---@param job string the id of the job
---@param given table<string, table> { [item] = { trunk, player } }
---@param xp number how much experience it gave
---@param level integer the level after it
Config.Hooks.OnGather = function(playerId, job, given, xp, level)
end

--@ Runs when a player reaches a new level in a track (a job id when the job has no track)
---@param playerId integer the server id of the player
---@param track string the track, or the id of the job when it has none
---@param level integer the new level
Config.Hooks.OnLevel = function(playerId, track, level)
end
