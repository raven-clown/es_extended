Config.Hooks = Config.Hooks or {}

--@ Message to a player. kind is "info", "success" or "error"
Config.Hooks.Notify = function(playerId, text, kind)
    TriggerClientEvent("esx:showNotification", playerId, text, kind or "info")
end

--@ Runs after an expired item or weapon is removed. kind is "item" or "weapon"
Config.Hooks.OnExpired = function(identifier, kind, name, count)
end

--@ Runs after a box is opened. rewards is the list from Config.Boxes
Config.Hooks.OnBoxOpened = function(playerId, box, rewards)
end
