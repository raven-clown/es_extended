Config.Hooks = Config.Hooks or {}

--@ True when this player is down and waiting for a revive
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ Revive one player. by is who used the item
Config.Hooks.Revive = function(playerId, by)
    TriggerClientEvent("esx_ambulancejob:revive", playerId)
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
