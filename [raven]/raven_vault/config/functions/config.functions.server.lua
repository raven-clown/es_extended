Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened.
--@ vaultKey is the name in Config.Vaults, storageId the id of what is stored, for example "player:char1:..."

--@ Last check before a vault opens, before its cost is taken
Config.Hooks.CanOpen = function(playerId, vaultKey, storageId)
    return true
end

Config.Hooks.OnOpened = function(playerId, vaultKey, storageId)
end

Config.Hooks.OnClosed = function(playerId, vaultKey, storageId)
end

--@ act is "put" or "take", kind is "items", "accounts" or "weapon". Keep it quick, it runs for every move
Config.Hooks.WillMove = function(playerId, vaultKey, storageId, act, kind, name, amount)
    return true
end

--@ amount is what was really moved
Config.Hooks.OnMove = function(playerId, vaultKey, storageId, act, kind, name, amount)
end
