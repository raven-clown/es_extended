Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. match = { code, mode, arena, size, need, a, b, scoreA, scoreB, round },
--@ a and b are { id, name, tag }

--@ Before the window opens
---@param playerId integer the server id of the player
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(playerId)
    return true
end

--@ Whether somebody belongs to the council. usual is what Config.Council says
---@param playerId integer the server id of the player
---@param usual boolean what Config.Council says
---@return boolean
Config.Hooks.IsCouncil = function(playerId, usual)
    return usual
end

--@ Before a room is created
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b and so on }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCreate = function(playerId, match)
    return true
end

---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b and so on }
Config.Hooks.Created = function(playerId, match)
end

--@ Before the council plans a match for later. plan = { at, mode, arena, size, a, b, note }, at is seconds since 1970, a and b are gang ids
---@param playerId integer the server id of the player
---@param plan table { at, mode, arena, size, a, b, note }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPlan = function(playerId, plan)
    return true
end

---@param playerId integer the server id of the player
---@param plan table { at, mode, arena, size, a, b, note }
Config.Hooks.Planned = function(playerId, plan)
end

--@ Before the leader of a gang challenges another one. challenge = { a, b, mode, arena, size, need, by, left }, a and b are gang ids
---@param playerId integer the server id of the player
---@param challenge table { a, b, mode, arena, size, need, by, left }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillChallenge = function(playerId, challenge)
    return true
end

---@param playerId integer the server id of the player
---@param challenge table { a, b, mode, arena, size, need, by, left }
Config.Hooks.Challenged = function(playerId, challenge)
end

--@ A leader answered. code is the room that opened, nil when they declined
---@param playerId integer the server id of the player
---@param challenge table { a, b, mode, arena, size, need, by, left }
---@param code string|nil the room that opened, nil when they declined
Config.Hooks.ChallengeAnswered = function(playerId, challenge, code)
end

--@ Before somebody joins a room, and again before the match takes them. Handcuffs and the jail of raven_police
--@ are asked on their own, see custody in config.features.lua
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b and so on }
---@param side integer 1 or 2
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanJoin = function(playerId, match, side)
    return true
end

--@ The match took somebody in, or let them go. They are back where they were
---@param playerId integer the server id of the player
---@param match table { code, side, arena, size, need }
---@param side integer 1 or 2
Config.Hooks.Entered = function(playerId, match, side)
end

---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b and so on }
Config.Hooks.Left = function(playerId, match)
end

---@param match table { code, mode, arena, size, a, b and so on }
Config.Hooks.Started = function(match)
end

--@ winner is 1, 2 or 0
---@param match table { code, mode, arena, size, a, b and so on }
---@param round integer the number of the round
---@param winner integer 1, 2 or 0
Config.Hooks.RoundOver = function(match, round, winner)
end

--@ kill = { round, killer, victim, weapon, head, far }, killer and victim are identifiers. killer is nil when nobody did it
---@param match table { code, mode, arena, size, a, b and so on }
---@param kill table { round, killer, victim, weapon, head, far }
Config.Hooks.Died = function(match, kill)
end

--@ winner is 1, 2 or 0. people = { { identifier, name, side, kills, deaths, assists, revives, damage, mvp, points }, ... }
---@param match table { code, mode, arena, size, a, b and so on }
---@param winner integer 1, 2 or 0
---@param people table[] { identifier, name, side, kills, deaths, assists, revives, damage, mvp, points }
Config.Hooks.Over = function(match, winner, people)
end

--@ Before somebody wins a prize. things = { { kind = 1 for an item and 2 for money, name, count }, ... }
---@param identifier string the identifier of the character
---@param match table { code, mode, arena, size, a, b and so on }
---@param things table[] { kind, name, count }
---@return boolean|nil false gives them nothing, they are not told
Config.Hooks.WillPrize = function(identifier, match, things)
    return true
end

--@ Somebody got a prize of the match with that code
---@param identifier string the identifier of the character
---@param code string the code of the match
---@param things table[] { kind, name, count }
Config.Hooks.Prized = function(identifier, code, things)
end

---@param match table { code, mode, arena, size, a, b and so on }
Config.Hooks.Cancelled = function(match)
end

--@ Somebody came into council mode, or left it
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b and so on }
---@param on boolean true when they came, false when they left
Config.Hooks.Watching = function(playerId, match, on)
end

--@ Before somebody watches a match from outside. match = { code, mode, arena, size, a, b }, a and b are gang ids
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b }
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanSpectate = function(playerId, match)
    return true
end

--@ Somebody watches, or does not any more
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b }
---@param on boolean true while they watch
Config.Hooks.Spectating = function(playerId, match, on)
end

--@ Somebody asked the council
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, size, a, b and so on }
---@param text string what they wrote
Config.Hooks.Reported = function(playerId, match, text)
end

--@ The council put something right. name is what was done, playerId is who did it, nil for a script. target is a player id or nil
---@param playerId integer|nil the server id of who did it, nil for a script
---@param match table { code, mode, arena, size, a, b and so on }
---@param name string what was done
---@param target integer|nil the server id of who it was done to
---@param reason string|nil what they wrote
Config.Hooks.Corrected = function(playerId, match, name, target, reason)
end

--@ Before the council puts the result of a match right that is over. match = { code, mode, arena, scoreA, scoreB }
---@param playerId integer the server id of the player
---@param match table { code, mode, arena, scoreA, scoreB }
---@param scoreA integer the new score of the first side
---@param scoreB integer the new score of the second side
---@param reason string|nil what they wrote
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillAmend = function(playerId, match, scoreA, scoreB, reason)
    return true
end

--@ playerId is nil for a script
---@param playerId integer|nil the server id of who did it, nil for a script
---@param match table { code, mode, arena, scoreA, scoreB }
---@param scoreA integer the new score of the first side
---@param scoreB integer the new score of the second side
---@param reason string|nil what they wrote
Config.Hooks.Amended = function(playerId, match, scoreA, scoreB, reason)
end
