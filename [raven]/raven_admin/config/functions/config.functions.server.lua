Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a code to say why: return false, "denied". A code
--@ is shown with the text err_<code> of web/src/lib/i18n.js, or your own one from Locale.UI. The hooks without Will run
--@ after it happened

--@ Runs before every action of the panel, after the permission was checked. action is a name like "grant", "ban", "bring"
--@ or "vehicle", data is what the panel sent. Lists and searches come through here too ("open", "online", "profile"),
--@ so return true for the ones you do not care about
---@param playerId integer the server id of the player
---@param action string "grant", "ban", "bring", "vehicle" and so on
---@param data table|nil what the panel sent
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillAction = function(playerId, action, data)
    return true
end

--@ Runs after an action that worked. result is what the panel got back
---@param playerId integer the server id of the player
---@param action string "grant", "ban", "bring", "vehicle" and so on
---@param data table|nil what the panel sent
---@param result any what the panel got back
Config.Hooks.OnAction = function(playerId, action, data, result)
end

--@ How a revive is done. Return true when you handled it, otherwise the player is revived on the spot by the game
---@param playerId integer the server id of the player
---@return boolean|nil true when you handled it
Config.Hooks.Revive = function(playerId)
    if GetResourceState("raven_ambulance") == "started" then
        --@ Somebody who stands is healed on the spot by the game, somebody it does not let up stays down
        return exports.raven_ambulance:revive(playerId, { how = "admin", health = 100 }) == true or exports.raven_ambulance:isDown(playerId) == true
    end
    if GetResourceState("esx_ambulancejob") == "started" then
        TriggerClientEvent("esx_ambulancejob:revive", playerId)
        return true
    end
    return false
end

--@ Runs before staff ban a player. seconds is nil for a permanent ban. Bans of the anticheat do not come through here
---@param playerId integer the server id of the player
---@param license string the license of the player
---@param reason string what the staff member wrote
---@param seconds integer|nil how long, nil for ever
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillBan = function(playerId, license, reason, seconds)
    return true
end

--@ Runs after every ban, also those of the anticheat. ban = { id, license, name, reason, by_name, created_at, expires_at }
---@param ban table { id, license, name, reason, by_name, created_at, expires_at }
Config.Hooks.OnBan = function(ban)
end

---@param ban table { id, license, name, reason, by_name, created_at, expires_at }
---@param by string the name of the staff member
---@param reason string|nil what they wrote
Config.Hooks.OnUnban = function(ban, by, reason)
end

--@ Runs before a player report is saved. Return false and a key of config.locale.lua, or a text, to refuse it
---@param playerId integer the server id of the player
---@param text string what the player wrote
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillReport = function(playerId, text)
    return true
end

--@ Runs after a player report was saved, for a phone message or a Discord ping for example
---@param id integer the number of the report
---@param playerId integer the server id of the player
---@param text string what the player wrote
Config.Hooks.OnReport = function(id, playerId, text)
end

--@ Runs when staff go on or off duty with the switch in the panel, and when they leave
---@param license string the license of the staff member
---@param on boolean
Config.Hooks.OnDuty = function(license, on)
end

--@ The time that is left before a restart, once, Config.Restarts.Countdown minutes before it. seconds is false when the
--@ restart was cancelled or moved. How it looks is in Config.Countdowns.restart of raven_notify
---@param seconds integer|false the time in seconds, false when it was cancelled or moved
Config.Hooks.RestartCountdown = function(seconds)
    if GetResourceState("raven_notify") ~= "started" then
        return
    end
    if seconds then
        exports.raven_notify:countdown(-1, { id = "restart", seconds = seconds })
    else
        exports.raven_notify:stopCountdown(-1, "restart")
    end
end

--@ Runs when everyone is saved and kicked for a restart, right before the server stops. It waits until this returns,
--@ 30 seconds at most
Config.Hooks.OnRestart = function()
end
