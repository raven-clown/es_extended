Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "refused". The other hooks run after it happened

--@ Before somebody sets off, and again when the countdown is over. Nothing was paid yet
---@param playerId integer the server id of the player
---@param what table { name, zone, price, vehicle = true when a vehicle comes along }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillTravel = function(playerId, what)
    return true
end

--@ They have arrived
---@param playerId integer the server id of the player
---@param what table { name, zone, price, vehicle }
Config.Hooks.Travelled = function(playerId, what)
end
