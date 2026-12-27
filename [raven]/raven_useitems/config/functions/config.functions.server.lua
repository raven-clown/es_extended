Config.Hooks = Config.Hooks or {}

--@ True when this player is down and waiting for a revive. The default matches esx_ambulancejob,
--@ which leaves a downed player dead at 0 health. Point it at your own state if your script differs
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= (Config.DeadHealth or 0)
end

--@ Revive one player. by is who used the item. Return false when it did not work, then the item comes back
Config.Hooks.Revive = function(playerId, by)
    if GetResourceState("raven_ambulance") == "started" then
        return exports.raven_ambulance:revive(playerId, { by = by, how = "item" }) == true
    end
    TriggerClientEvent(Config.EventRoute.revive, playerId)
end

--@ Lets a player make their character again. Return false when nothing opened, then the item comes back
--@ The default is the creator of raven_skin. The slider menu of raven_core knows nothing of its locks, it opens only without raven_skin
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
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ True when the player stands in the named area from Config.Areas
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
Config.Hooks.WillUse = function(playerId, name, def, target)
    return true
end

--@ Runs after the item was taken and its effect ran
Config.Hooks.OnUse = function(playerId, name, def, target)
end
