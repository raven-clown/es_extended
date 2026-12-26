Config.Hooks = Config.Hooks or {}

--@ WillInvite runs before somebody is asked. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. Other scripts use the events in config.events.lua instead

--@ playerId asks, nil for a script. targetId is asked, agency is the name of the job and grade the rank they would start with
Config.Hooks.WillInvite = function(playerId, targetId, agency, grade)
    return true
end

--@ who = { playerId = nil when they are away, name, grade, by = identifier of who did it, nil for an admin or a script }
Config.Hooks.Joined = function(agency, identifier, who)
end

--@ who.before is the old grade
Config.Hooks.RankChanged = function(agency, identifier, who)
end

--@ who.how is "kicked", "quit" or "changed", who.reason the reason of a kick
Config.Hooks.Left = function(agency, identifier, who)
end

--@ who = { playerId, name, grade, shift, since }
Config.Hooks.ShiftStarted = function(agency, identifier, who)
end

--@ who has seconds, what counts of the shift, and why: "off", "gone", "left" or "idle"
Config.Hooks.ShiftEnded = function(agency, identifier, who)
end

--@ Runs before a leader pays before the time has come. need is what everybody together should get. Return false to stop it, as above
Config.Hooks.WillPay = function(playerId, agency, need)
    return true
end

--@ who has amount and run, the number of the run
Config.Hooks.Paid = function(agency, identifier, who)
end
