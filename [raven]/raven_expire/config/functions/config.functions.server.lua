Config.Hooks = Config.Hooks or {}

--@ Runs after an expired item or weapon is removed. kind is "item" or "weapon"
---@param identifier string the identifier of the character
---@param kind string "item" or "weapon"
---@param name string the name of the item or weapon
---@param count integer how many
Config.Hooks.OnExpired = function(identifier, kind, name, count)
end

--@ Runs after a box is opened. rewards is the list from Config.Boxes
---@param playerId integer the server id of the player
---@param box string the name of the box
---@param rewards table[] the list from Config.Boxes
Config.Hooks.OnBoxOpened = function(playerId, box, rewards)
end

--@ Runs before a box is opened. Return false to stop it, and a text or a key of config.locale.lua to say why
---@param playerId integer the server id of the player
---@param box string the name of the box
---@param rewards table[] the list from Config.Boxes
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillOpenBox = function(playerId, box, rewards)
    return true
end
