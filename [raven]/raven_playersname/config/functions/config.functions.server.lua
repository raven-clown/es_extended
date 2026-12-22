Config.Hooks = Config.Hooks or {}

--@ May this player use a command of Config.Commands. name is "server" or "hide", allowed is what its rule says.
--@ Example that asks for a permission of the server instead: return IsPlayerAceAllowed(playerId, "raven_playersname." .. name)
Config.Hooks.CanUse = function(playerId, name, allowed)
    return allowed
end

--@ Staff changed what the whole server sees. playerId is 0 for the console, mode is "everyone", "staff" or "off",
--@ part and on are set when only one part changed. The place to log it
Config.Hooks.OnMode = function(playerId, mode, part, on)
end

--@ A name was hidden or shown with the command. The place to log it
Config.Hooks.OnHide = function(playerId, target, hidden)
end
