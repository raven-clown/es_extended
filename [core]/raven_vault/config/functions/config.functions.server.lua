Config.Hooks = Config.Hooks or {}

--@ Last check before a vault opens. Return false to refuse
Config.Hooks.CanOpen = function(playerId, vaultKey, storageId)
    return true
end

--@ Runs after every successful move. act is "put" or "take", kind is "items", "accounts" or "weapon"
Config.Hooks.OnMove = function(playerId, vaultKey, storageId, act, kind, name, amount)
end
