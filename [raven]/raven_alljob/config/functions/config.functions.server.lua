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

--@ Runs after every gather. given = { item = { trunk = n, player = n } } for the main and bonus items
Config.Hooks.OnGather = function(playerId, job, given, xp, level)
end

--@ Runs when a player reaches a new level in a track (a job id when the job has no track)
Config.Hooks.OnLevel = function(playerId, track, level)
end
