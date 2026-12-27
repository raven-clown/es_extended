Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened

--@ Before somebody gets up. how is "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item" or "script", by the player who
--@ helps or nil. A no while the time is over is asked again after five seconds
---@param playerId integer the server id of the player
---@param how string "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item" or "script"
---@param by integer|nil the server id of who helps
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillRevive = function(playerId, how, by)
    return true
end

--@ Before a player who is down calls. who is "medic", "gang" or "team"
---@param playerId integer the server id of the player
---@param who string "medic", "gang" or "team"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCall = function(playerId, who)
    return true
end

--@ Before a medic gives health or a saline drip, looks at a card, carries somebody or gathers bodies. what is "heal", "saline", "card",
--@ "carry" or "gather", playerId nil for bodies
---@param medicId integer the server id of the medic
---@param playerId integer|nil the server id of the player, nil for bodies
---@param what string "heal", "saline", "card", "carry" or "gather"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillTreat = function(medicId, playerId, what)
    return true
end

--@ Before a medic takes a case of the dispatch
---@param medicId integer the server id of the medic
---@param case integer the id of the case
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillTake = function(medicId, case)
    return true
end

--@ A medic is on the way. case is what getCases answers for one
---@param medicId integer the server id of the medic
---@param case table { id, patients, medics, coords, called, zone and so on }
Config.Hooks.Taken = function(medicId, case)
end

--@ A case is over and written down. case has everything getHistory answers for one, for a bonus of your own
---@param case table { id, how, patient, patientName, medic, medicName, crew, since, called, taken, arrived, ended, zone, place, fee, paid, bill, counts }
Config.Hooks.CaseClosed = function(case)
end

--@ Somebody went down. down is what the export getDown answers
---@param playerId integer the server id of the player
---@param down table { id, playerId, identifier, name, since, till, left, kind, coords, cause, killer, called, mode }
Config.Hooks.Downed = function(playerId, down)
end

---@param playerId integer the server id of the player
---@param how string "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item" or "script"
---@param by integer|nil the server id of who helped
---@param down table { id, playerId, identifier, name, since, till, left, kind, coords, cause, killer, called, mode }
Config.Hooks.Revived = function(playerId, how, by, down)
end

--@ The time was over, Revived comes right after it
---@param playerId integer the server id of the player
---@param down table { id, playerId, identifier, name, since, till, left, kind, coords, cause, killer, called, mode }
Config.Hooks.Expired = function(playerId, down)
end

--@ Somebody used a button of a mode, after it happened. mode and action are the names the script gave with setMode, kind is "respawn",
--@ "help", "leave" or "custom"
---@param playerId integer the server id of the player
---@param mode string the name of the mode
---@param action string the name of the button
---@param kind string "respawn", "help", "leave" or "custom"
Config.Hooks.Chose = function(playerId, mode, action, kind)
end

---@param medicId integer the server id of the medic
---@param playerId integer the server id of the player
---@param what string "heal", "saline", "card", "carry" or "gather"
Config.Hooks.Treated = function(medicId, playerId, what)
end
