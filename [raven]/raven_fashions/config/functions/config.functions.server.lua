Config.Hooks = Config.Hooks or {}

--@ Runs after what a player wears changes. reason is "use", "lost", "job", "load", "clear", "export" or "hide"
---@param playerId integer the server id of the player
---@param worn string[] the items that are worn
---@param hidden boolean true while everything is hidden
---@param reason string "use", "lost", "job", "load", "clear", "export" or "hide"
Config.Hooks.OnChanged = function(playerId, worn, hidden, reason)
end

--@ Runs before a player puts something on, after the item, job and amount rules. Return false to stop it, and a text or
--@ a key of config.locale.lua to say why. reason is "use" or "export"
---@param playerId integer the server id of the player
---@param name string the name of the item
---@param reason string "use" or "export"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillWear = function(playerId, name, reason)
    return true
end
