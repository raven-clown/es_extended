Config.Hooks = Config.Hooks or {}

--@ These run for the games a script on the server started. A game started on the client never comes here

--@ Runs before the game is sent to the player. Return false to refuse it, the script then gets nil
Config.Hooks.WillStart = function(playerId, note)
    return true
end

--@ The game is over. stats = { reason, perfect, misses, time }, see the README
Config.Hooks.OnOver = function(playerId, note, won, stats)
end

--@ The answer came sooner than the game can be won, or with more mistakes than it allows, and counts as lost. ms is how long it took, fastest the least it takes.
--@ The console has a line about it already
Config.Hooks.OnRefused = function(playerId, note, ms, fastest)
end
