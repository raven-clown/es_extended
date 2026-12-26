Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. match = { code, mode, arena, size, need, a, b, scoreA, scoreB, round },
--@ a and b are { id, name, tag }

--@ Before the window opens
Config.Hooks.CanOpen = function(playerId)
    return true
end

--@ Whether somebody belongs to the council. usual is what Config.Council says
Config.Hooks.IsCouncil = function(playerId, usual)
    return usual
end

--@ Before a room is created
Config.Hooks.WillCreate = function(playerId, match)
    return true
end

Config.Hooks.Created = function(playerId, match)
end

--@ Before the council plans a match for later. plan = { at, mode, arena, size, a, b, note }, at is seconds since 1970, a and b are gang ids
Config.Hooks.WillPlan = function(playerId, plan)
    return true
end

Config.Hooks.Planned = function(playerId, plan)
end

--@ Before the leader of a gang challenges another one. challenge = { a, b, mode, arena, size, need, by, left }, a and b are gang ids
Config.Hooks.WillChallenge = function(playerId, challenge)
    return true
end

Config.Hooks.Challenged = function(playerId, challenge)
end

--@ A leader answered. code is the room that opened, nil when they declined
Config.Hooks.ChallengeAnswered = function(playerId, challenge, code)
end

--@ Before somebody joins a room, and again before the match takes them. Handcuffs and the jail of raven_police
--@ are asked on their own, see custody in config.features.lua
Config.Hooks.CanJoin = function(playerId, match, side)
    return true
end

--@ The match took somebody in, or let them go. They are back where they were
Config.Hooks.Entered = function(playerId, match, side)
end

Config.Hooks.Left = function(playerId, match)
end

Config.Hooks.Started = function(match)
end

--@ winner is 1, 2 or 0
Config.Hooks.RoundOver = function(match, round, winner)
end

--@ kill = { round, killer, victim, weapon, head, far }, killer and victim are identifiers. killer is nil when nobody did it
Config.Hooks.Died = function(match, kill)
end

--@ winner is 1, 2 or 0. people = { { identifier, name, side, kills, deaths, assists, revives, damage, mvp, points }, ... }
Config.Hooks.Over = function(match, winner, people)
end

--@ Before somebody wins a prize. things = { { kind = 1 for an item and 2 for money, name, count }, ... }
Config.Hooks.WillPrize = function(identifier, match, things)
    return true
end

--@ Somebody got a prize of the match with that code
Config.Hooks.Prized = function(identifier, code, things)
end

Config.Hooks.Cancelled = function(match)
end

--@ Somebody came into council mode, or left it
Config.Hooks.Watching = function(playerId, match, on)
end

--@ Before somebody watches a match from outside. match = { code, mode, arena, size, a, b }, a and b are gang ids
Config.Hooks.CanSpectate = function(playerId, match)
    return true
end

--@ Somebody watches, or does not any more
Config.Hooks.Spectating = function(playerId, match, on)
end

--@ Somebody asked the council
Config.Hooks.Reported = function(playerId, match, text)
end

--@ The council put something right. name is what was done, playerId is who did it, nil for a script. target is a player id or nil
Config.Hooks.Corrected = function(playerId, match, name, target, reason)
end

--@ Before the council puts the result of a match right that is over. match = { code, mode, arena, scoreA, scoreB }
Config.Hooks.WillAmend = function(playerId, match, scoreA, scoreB, reason)
    return true
end

--@ playerId is nil for a script
Config.Hooks.Amended = function(playerId, match, scoreA, scoreB, reason)
end
