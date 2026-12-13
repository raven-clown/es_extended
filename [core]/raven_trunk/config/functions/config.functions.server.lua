Config.Hooks = Config.Hooks or {}

--@ Returns the identifier that owns a plate, or nil. Uses raven_garage when it runs,
--@ otherwise reads owned_vehicles. Results are cached for Config.OwnerCache ms
Config.Hooks.GetOwner = function(plate)
    if GetResourceState("raven_garage") == "started" then
        return exports.raven_garage:ownerOf(plate)
    end
    return MySQL.scalar.await("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
end

--@ Is this entity the real vehicle for the plate? Asked when someone other than the owner
--@ opens the trunk of an owned plate, so a copy with a forged plate cannot open it
Config.Hooks.IsReal = function(entity, plate)
    if GetResourceState("raven_garage") == "started" then
        return exports.raven_garage:isIssued(entity, plate)
    end
    return true
end

--@ Last check before a trunk opens. Return false to refuse.
--@ The default keeps rented vehicles closed to everyone but admins
Config.Hooks.CanOpen = function(playerId, plate, owner)
    if GetResourceState("raven_garage") == "started" and exports.raven_garage:isLocked(plate) then
        local xPlayer = exports.es_extended:getSharedObject().GetPlayerFromId(playerId)
        return xPlayer ~= nil and xPlayer.isAdmin()
    end
    return true
end

--@ Linked trunk: may items sent with exports.raven_trunk:store go into this player's linked trunk?
--@ Return false and they go to the player instead. Write your own rule here (VIP, job, gang ...).
--@ The default only asks for Config.Link.item when one is set
Config.Hooks.CanStore = function(xPlayer, plate, name, count)
    local need = Config.Link and Config.Link.item
    if not need then
        return true
    end
    local item = xPlayer.getInventoryItem(need)
    return item ~= nil and item.count > 0
end

--@ Runs after every successful move. act is "put" or "take", kind is "items", "accounts" or "weapon"
Config.Hooks.OnMove = function(playerId, plate, act, kind, name, amount)
end
