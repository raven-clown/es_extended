Config.Hooks = Config.Hooks or {}

--@ Runs after an expired item or weapon is removed. kind is "item" or "weapon"
Config.Hooks.OnExpired = function(identifier, kind, name, count)
end

--@ Runs after a box is opened. rewards is the list from Config.Boxes
Config.Hooks.OnBoxOpened = function(playerId, box, rewards)
end

--@ Runs before a box is opened. Return false to stop it, and a text or a key of config.locale.lua to say why
Config.Hooks.WillOpenBox = function(playerId, box, rewards)
    return true
end
