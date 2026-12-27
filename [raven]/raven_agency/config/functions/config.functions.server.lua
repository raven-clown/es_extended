Config.Hooks = Config.Hooks or {}

--@ WillInvite runs before somebody is asked. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. Other scripts use the events in config.events.lua instead

--@ playerId asks, nil for a script. targetId is asked, agency is the name of the job and grade the rank they would start with
---@param playerId integer|nil the server id of who asks, nil for a script
---@param targetId integer the server id of the other player
---@param agency string the name of the job
---@param grade integer the grade of the job
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillInvite = function(playerId, targetId, agency, grade)
    return true
end

--@ who = { playerId = nil when they are away, name, grade, by = identifier of who did it, nil for an admin or a script }
---@param agency string the name of the job
---@param identifier string the identifier of the character
---@param who table { playerId, name, grade, by }
Config.Hooks.Joined = function(agency, identifier, who)
end

--@ who.before is the old grade
---@param agency string the name of the job
---@param identifier string the identifier of the character
---@param who table { playerId, name, grade, by, before }
Config.Hooks.RankChanged = function(agency, identifier, who)
end

--@ who.how is "kicked", "quit" or "changed", who.reason the reason of a kick
---@param agency string the name of the job
---@param identifier string the identifier of the character
---@param who table { playerId, name, grade, by, how, reason }
Config.Hooks.Left = function(agency, identifier, who)
end

--@ who = { playerId, name, grade, shift, since }
---@param agency string the name of the job
---@param identifier string the identifier of the character
---@param who table { playerId, name, grade, shift, since }
Config.Hooks.ShiftStarted = function(agency, identifier, who)
end

--@ who has seconds, what counts of the shift, and why: "off", "gone", "left" or "idle"
---@param agency string the name of the job
---@param identifier string the identifier of the character
---@param who table { playerId, name, grade, shift, since, till, seconds, why }
Config.Hooks.ShiftEnded = function(agency, identifier, who)
end

--@ Runs before a leader pays before the time has come. need is what everybody together should get. Return false to stop it, as above
---@param playerId integer the server id of the player
---@param agency string the name of the job
---@param need integer what everybody together should get
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPay = function(playerId, agency, need)
    return true
end

--@ who has amount and run, the number of the run
---@param agency string the name of the job
---@param identifier string the identifier of the character
---@param who table { playerId, name, grade, amount, run }
Config.Hooks.Paid = function(agency, identifier, who)
end
