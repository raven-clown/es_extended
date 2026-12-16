Config.Hooks = Config.Hooks or {}

--@ Extra keys, for example job vehicles. Return true to let this player lock or unlock the vehicle
--@ entity is the vehicle and plate its trimmed upper case plate
--@ Example: return exports.es_extended:meetsRequirement(playerId, { jobs = { police = true } }) and plate:sub(1, 3) == "LSP"
Config.Hooks.CanUse = function(playerId, entity, plate)
    return false
end
