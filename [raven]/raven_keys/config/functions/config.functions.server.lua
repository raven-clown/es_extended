Config.Hooks = Config.Hooks or {}

--@ Extra keys, for example job vehicles. Return true to let this player lock or unlock the vehicle
--@ entity is the vehicle and plate its trimmed upper case plate
--@ Example: return exports.raven_core:meetsRequirement(playerId, { jobs = { police = true } }) and plate:sub(1, 3) == "LSP"
Config.Hooks.CanUse = function(playerId, entity, plate)
    return false
end

--@ Runs when the player has a key that fits and the vehicle is about to change. locked is what it will be.
--@ Return false to stop it, and a text or a key of config.locale.lua to say why: return false, "not_issued"
Config.Hooks.WillToggle = function(playerId, entity, plate, locked)
    return true
end

Config.Hooks.OnToggled = function(playerId, entity, plate, locked)
end
