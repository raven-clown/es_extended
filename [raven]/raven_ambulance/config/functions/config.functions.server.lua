Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened

--@ Before somebody gets up. how is "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item" or "script", by the player who
--@ helps or nil. A no while the time is over is asked again after five seconds
Config.Hooks.WillRevive = function(playerId, how, by)
    return true
end

--@ Before a player who is down calls. who is "medic", "gang" or "team"
Config.Hooks.WillCall = function(playerId, who)
    return true
end

--@ Before a medic gives health or a saline drip, looks at a card, carries somebody or gathers bodies. what is "heal", "saline", "card",
--@ "carry" or "gather", playerId nil for bodies
Config.Hooks.WillTreat = function(medicId, playerId, what)
    return true
end

--@ Before a medic takes a case of the dispatch
Config.Hooks.WillTake = function(medicId, case)
    return true
end

--@ A medic is on the way. case is what getCases answers for one
Config.Hooks.Taken = function(medicId, case)
end

--@ A case is over and written down. case has everything getHistory answers for one, for a bonus of your own
Config.Hooks.CaseClosed = function(case)
end

--@ Somebody went down. down is what the export getDown answers
Config.Hooks.Downed = function(playerId, down)
end

Config.Hooks.Revived = function(playerId, how, by, down)
end

--@ The time was over, Revived comes right after it
Config.Hooks.Expired = function(playerId, down)
end

--@ Somebody used a button of a mode, after it happened. mode and action are the names the script gave with setMode, kind is "respawn",
--@ "help", "leave" or "custom"
Config.Hooks.Chose = function(playerId, mode, action, kind)
end

Config.Hooks.Treated = function(medicId, playerId, what)
end
