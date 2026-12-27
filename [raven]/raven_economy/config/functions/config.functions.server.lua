Config.Hooks = Config.Hooks or {}

--@ Runs when a shop opens and again for every trade, after distance and the require field. Return false to refuse,
--@ and a text or a key of config.locale.lua to say why. Keep it quick
---@param playerId integer the server id of the player
---@param shop table the checked entry of the config
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanUse = function(playerId, shop)
    return true
end

--@ Last check before a trade runs, after distance, job and limits. Return false and a locale key or text to refuse
--@ shop and offer are the checked config entries, times is how many times the offer runs
---@param playerId integer the server id of the player
---@param shop table the checked entry of the config
---@param offer table the checked entry of the config
---@param times integer how many times it runs
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanTrade = function(playerId, shop, offer, times)
    if not Config.UseWhileDead and Player(playerId).state.isDead == true then
        return false, "dead"
    end
    return true
end

--@ Runs after a trade went through, for example to give job experience for a mission
---@param playerId integer the server id of the player
---@param shop table the checked entry of the config
---@param offer table the checked entry of the config
---@param times integer how many times it runs
Config.Hooks.OnTrade = function(playerId, shop, offer, times)
end

--@ Level used by offers with level = n. The default reads the core rank named "level".
--@ Point it at your own level script, for example exports.my_levels:get(playerId)
---@param playerId integer the server id of the player
---@return integer the level, 0 for none
Config.Hooks.GetLevel = function(playerId)
    local ok, level = pcall(exports.raven_core.getRank, exports.raven_core, playerId, "level")
    return ok and tonumber(level) or 0
end
