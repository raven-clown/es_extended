Config.Hooks = Config.Hooks or {}

--@ Extra keys, for example job vehicles. Return true to let this player lock or unlock the vehicle
--@ entity is the vehicle and plate its trimmed upper case plate
--@ Example: return exports.raven_core:meetsRequirement(playerId, { jobs = { police = true } }) and plate:sub(1, 3) == "LSP"
---@param playerId integer the server id of the player
---@param entity integer the handle of the entity
---@param plate string the plate of the vehicle
---@return boolean|nil true lets the player use the vehicle without a key
Config.Hooks.CanUse = function(playerId, entity, plate)
    return false
end

--@ Runs when the player has a key that fits and the vehicle is about to change. locked is what it will be.
--@ Return false to stop it, and a text or a key of config.locale.lua to say why: return false, "not_issued"
---@param playerId integer the server id of the player
---@param entity integer the handle of the entity
---@param plate string|nil the plate of the key that was used, nil for the nearest vehicle
---@param locked boolean what the vehicle will be
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillToggle = function(playerId, entity, plate, locked)
    return true
end

---@param playerId integer the server id of the player
---@param entity integer the handle of the entity
---@param plate string the plate of the vehicle
---@param locked boolean true when it is locked now
Config.Hooks.OnToggled = function(playerId, entity, plate, locked)
end
