Config.Hooks = Config.Hooks or {}

--@ Returns the identifier that owns a plate, or nil. Uses raven_garage when it runs,
--@ otherwise reads owned_vehicles. Results are cached for Config.OwnerCache ms
Config.Hooks.GetOwner = function(plate)
    if GetResourceState("raven_garage") == "started" then
        return exports.raven_garage:ownerOf(plate)
    end
    return MySQL.scalar.await("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
end

--@ Last check before a trunk opens. Return false to refuse
Config.Hooks.CanOpen = function(playerId, plate, owner)
    return true
end

--@ Runs after every successful move. act is "put" or "take", kind is "items", "accounts" or "weapon"
Config.Hooks.OnMove = function(playerId, plate, act, kind, name, amount)
end
