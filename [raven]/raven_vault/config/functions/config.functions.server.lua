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

--@ act is "put" or "take", kind is "items", "accounts" or "weapon". Keep it quick, it runs for every move.
--@ The default asks raven_billing when it runs: cash that is needed for open bills goes into no vault, from another vault neither.
--@ Config.Features.guard there turns it off
Config.Hooks.WillMove = function(playerId, vaultKey, storageId, act, kind, name, amount)
    if act ~= "put" or kind ~= "accounts" or name ~= "money" or GetResourceState("raven_billing") ~= "started" then
        return true
    end
    local ok, blocked, text = pcall(function()
        return exports.raven_billing:isBlocked(playerId, "vault", amount)
    end)
    if ok and blocked then
        return false, text
    end
    return true
end

--@ amount is what was really moved. A move from one vault into another runs both hooks twice, once for each vault
Config.Hooks.OnMove = function(playerId, vaultKey, storageId, act, kind, name, amount)
end

--@ Before a player gets a new vault, before its price is taken. name is what they want to call it, nil for no name
Config.Hooks.WillCreate = function(playerId, vaultKey, name)
    return true
end

Config.Hooks.OnCreated = function(playerId, vaultKey, storageId, name)
end

--@ level is the one it would get, 1 is the first upgrade
Config.Hooks.WillUpgrade = function(playerId, vaultKey, storageId, level)
    return true
end

Config.Hooks.OnUpgraded = function(playerId, vaultKey, storageId, level)
end

--@ Before a player lets another one into a vault. rights is a sum of 1 put, 2 take, 4 history, 8 manage and 16 craft
Config.Hooks.WillShare = function(playerId, vaultKey, storageId, targetId, rights)
    return true
end

--@ rights is nil when the person was taken out
Config.Hooks.OnShared = function(playerId, vaultKey, storageId, identifier, rights)
end

--@ Before an empty vault is deleted by its owner
Config.Hooks.WillDelete = function(playerId, vaultKey, storageId)
    return true
end

Config.Hooks.OnDeleted = function(playerId, vaultKey, storageId)
end
