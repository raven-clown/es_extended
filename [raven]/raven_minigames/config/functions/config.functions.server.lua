Config.Hooks = Config.Hooks or {}

--@ Writes down a win that was not possible. Change it to use your own log resource.
--@ flagged is true when the anti-cheat of the core was told, it writes its own log with a picture
function Config.Log(playerId, message, data, flagged)
    if flagged then
        return
    end
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or GetResourceState("raven_logs") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_logs:log({ category = category, event = "minigames:refused", title = "Win refused", message = message, actor = playerId, data = data })
    end)
end

--@ These run for the games a script on the server started. A game started on the client never comes here

--@ Runs before the game is sent to the player. Return false to refuse it, the script then gets nil
Config.Hooks.WillStart = function(playerId, note)
    return true
end

--@ The game is over. stats = { reason, perfect, misses, time }, see the README
Config.Hooks.OnOver = function(playerId, note, won, stats)
end

--@ The answer came sooner than the game can be won, or with more mistakes than it allows, and counts as lost. ms is how long it took, fastest the least it takes.
--@ The console has a line about it already, and the anti-cheat of raven_core knows when it runs
Config.Hooks.OnRefused = function(playerId, note, ms, fastest)
end
