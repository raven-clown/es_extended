Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened

--@ Before somebody takes a reward, nothing was handed out yet. what = { kind = "today", "calendar" or "streak", minutes, hours or days,
--@ premium, things = { { kind, name, count }, ... } }
---@param playerId integer the server id of the player
---@param what table { kind, minutes, hours, days, premium, things }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillClaim = function(playerId, what)
    return true
end

---@param playerId integer the server id of the player
---@param what table { kind, minutes, hours, days, premium, things }
Config.Hooks.Claimed = function(playerId, what)
end

--@ Whether somebody has premium for a reason of your own, on top of Config.Premium. It has to answer at once, without a Wait or a
--@ database call
--@ Example: return exports.my_vip:has(playerId)
---@param playerId integer the server id of the player
---@return boolean|nil true gives them premium
Config.Hooks.Premium = function(playerId)
    return false
end

--@ True when the player is dead
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end
