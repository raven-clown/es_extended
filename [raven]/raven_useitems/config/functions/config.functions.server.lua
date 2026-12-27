Config.Hooks = Config.Hooks or {}

--@ True when this player is down and waiting for a revive. The default matches esx_ambulancejob,
--@ which leaves a downed player dead at 0 health. Point it at your own state if your script differs
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= (Config.DeadHealth or 0)
end

--@ Revive one player. by is who used the item. Return false when it did not work, then the item comes back
---@param playerId integer the server id of the player
---@param by integer the server id of who used the item
---@return boolean|nil false gives the item back
Config.Hooks.Revive = function(playerId, by)
    if GetResourceState("raven_ambulance") == "started" then
        return exports.raven_ambulance:revive(playerId, { by = by, how = "item" }) == true
    end
    TriggerClientEvent(Config.EventRoute.revive, playerId)
end

--@ Lets a player make their character again. Return false when nothing opened, then the item comes back
--@ The default is the creator of raven_skin. The slider menu of raven_core knows nothing of its locks, it opens only without raven_skin
---@param playerId integer the server id of the player
---@return boolean|nil false gives the item back
Config.Hooks.Reskin = function(playerId)
    if GetResourceState("raven_skin") == "started" then
        if exports.raven_skin:isOpen(playerId) then
            return false
        end
        return exports.raven_skin:openCreation(playerId, true) == true
    end
    if exports.raven_core:isSkinSessionOpen(playerId) then
        return false
    end
    return exports.raven_core:openSkinSession(playerId, { keys = "all", menu = true }) == true
end

--@ True when the player may not use items right now, for example with hands up or while being robbed.
--@ The default asks raven_core's item guards. A stopped core or an error never blocks
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ True when the player stands in the named area from Config.Areas
---@param playerId integer the server id of the player
---@param name string the name in Config.Areas
---@param coords vector3 the place in the world
---@return boolean true inside the area
Config.Hooks.InArea = function(playerId, name, coords)
    local list = Config.Areas[name]
    if not list then
        return false
    end
    for i = 1, #list do
        if #(coords - list[i].coords) <= list[i].radius then
            return true
        end
    end
    return false
end

--@ Runs before a use starts, after every rule of the item passed. Return false to stop it, and a text or a key of
--@ config.locale.lua to say why. target is a server id, a list of them or the network id of a vehicle, or nil
---@param playerId integer the server id of the player
---@param name string the name of the item
---@param def table the entry in config.items.lua
---@param target integer|integer[]|nil a server id, a list of them or the network id of a vehicle
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUse = function(playerId, name, def, target)
    return true
end

--@ Runs after the item was taken and its effect ran
---@param playerId integer the server id of the player
---@param name string the name of the item
---@param def table the entry in config.items.lua
---@param target integer|integer[]|nil a server id, a list of them or the network id of a vehicle
Config.Hooks.OnUse = function(playerId, name, def, target)
end
