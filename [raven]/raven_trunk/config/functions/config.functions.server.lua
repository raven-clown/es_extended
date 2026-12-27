Config.Hooks = Config.Hooks or {}
local ESX = exports.raven_core:getSharedObject()

--@ Returns the identifier that owns a plate, or nil. A vehicle of a gang counts as the one of who took it out last, and as
--@ nobody's while it is parked. Uses raven_garage when it runs, otherwise Config.DatabaseVehicleOwner. Results are cached for Config.OwnerCache ms
---@param plate string the plate of the vehicle
---@return string|nil the identifier of the owner, nil for a vehicle of nobody
Config.Hooks.GetOwner = function(plate)
    if GetResourceState("raven_garage") == "started" then
        --@ raven_garage before 3.4.0 has no vehicles of gangs
        local ok, holder = pcall(function()
            return exports.raven_garage:keyHolder(plate)
        end)
        return ok and holder or exports.raven_garage:ownerOf(plate)
    end
    return Config.DatabaseVehicleOwner(plate)
end

--@ Is this entity the real vehicle for the plate? Asked when someone other than the owner
--@ opens the trunk of an owned plate, so a copy with a forged plate cannot open it
---@param entity integer the handle of the entity
---@param plate string the plate of the vehicle
---@return boolean true when it is the real vehicle of the plate
Config.Hooks.IsReal = function(entity, plate)
    if GetResourceState("raven_garage") == "started" then
        return exports.raven_garage:isIssued(entity, plate)
    end
    return true
end

--@ Last check before a trunk opens, asked again every second while it is open. Return false to refuse.
--@ via is "owner", "admin", "job", "unlocked" or "remote" (opened from a garage menu).
--@ The default keeps rented vehicles closed to everyone but admins, and expired vehicles
--@ can only be emptied from the garage menu. A vehicle of a gang opens for who took it out last, and for the admins and jobs
--@ of Config.Access while Config.Access.gangs is on
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param owner string|nil the identifier of the owner, nil for a vehicle of nobody
---@param via string "owner", "admin", "job", "unlocked" or "remote"
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(playerId, plate, owner, via)
    if GetResourceState("raven_garage") ~= "started" then
        return true
    end
    if exports.raven_garage:isLocked(plate) or (via ~= "remote" and exports.raven_garage:isShell(plate)) then
        local xPlayer = ESX.GetPlayerFromId(playerId, "isAdmin")
        return xPlayer ~= nil and xPlayer.isAdmin()
    end
    if via ~= "owner" then
        local ok, group = pcall(function()
            return exports.raven_garage:groupOf(plate)
        end)
        if ok and group then
            return (via == "admin" or via == "job") and Config.Access.gangs ~= false
        end
    end
    return true
end

--@ Linked trunk: may items sent with exports.raven_trunk:store go into this player's linked trunk?
--@ Return false and they go to the player instead. Write your own rule here (VIP, job, gang ...).
--@ The default only asks for Config.Link.item when one is set
---@param xPlayer table the player as raven_core has them
---@param plate string the plate of the vehicle
---@param name string the name of the item
---@param count integer how many
---@return boolean false gives the items to the player instead
Config.Hooks.CanStore = function(xPlayer, plate, name, count)
    local need = Config.Link and Config.Link.item
    if not need then
        return true
    end
    local item = xPlayer.getInventoryItem(need)
    return item ~= nil and item.count > 0
end

--@ Runs after a trunk opened and after it closed. via is the same as in CanOpen
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param owner string|nil the identifier of the owner, nil for a vehicle of nobody
---@param via string "owner", "admin", "job", "unlocked" or "remote"
Config.Hooks.OnOpened = function(playerId, plate, owner, via)
end

---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param owner string|nil the identifier of the owner, nil for a vehicle of nobody
---@param via string "owner", "admin", "job", "unlocked" or "remote"
Config.Hooks.OnClosed = function(playerId, plate, owner, via)
end

--@ Runs before every move. Return false to stop it, and a text or a key of config.locale.lua to say why. Keep it quick.
--@ act is "put" or "take", kind is "items", "accounts" or "weapon".
--@ The default asks raven_billing when it runs: cash that is needed for open bills stays with the player.
--@ Config.Features.guard there turns it off
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is moved
---@param amount integer how much
---@param owner string|nil the identifier of the owner, nil for a vehicle of nobody
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillMove = function(playerId, plate, act, kind, name, amount, owner)
    if act ~= "put" or kind ~= "accounts" or name ~= "money" or GetResourceState("raven_billing") ~= "started" then
        return true
    end
    local ok, blocked, text = pcall(function()
        return exports.raven_billing:isBlocked(playerId, "trunk", amount)
    end)
    if ok and blocked then
        return false, text
    end
    return true
end

--@ Runs after every successful move, amount is what was really moved
---@param playerId integer the server id of the player
---@param plate string the plate of the vehicle
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what was moved
---@param amount integer how much
---@param owner string|nil the identifier of the owner, nil for a vehicle of nobody
Config.Hooks.OnMove = function(playerId, plate, act, kind, name, amount, owner)
end
