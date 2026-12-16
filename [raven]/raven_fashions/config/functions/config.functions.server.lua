Config.Hooks = Config.Hooks or {}

--@ Message to a player. kind is "info", "success" or "error"
Config.Hooks.Notify = function(playerId, text, kind)
    TriggerClientEvent("esx:showNotification", playerId, text, kind or "info")
end

--@ Runs after what a player wears changes. reason is "use", "lost", "job", "load", "clear", "export" or "hide"
Config.Hooks.OnChanged = function(playerId, worn, hidden, reason)
end
