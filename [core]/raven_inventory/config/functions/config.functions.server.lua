Config.Hooks = Config.Hooks or {}

--@ Runs before a search starts, return false to refuse
--@ Use it to require the target to be handcuffed, dead or hands up in your own scripts
Config.Hooks.CanSearch = function(searcherId, targetId, isAdmin)
    return true
end

--@ Runs when a job with confiscate = true takes something. kind is "items", "accounts" or "weapon"
--@ The target has already lost it, store it in your evidence locker here
Config.Hooks.OnConfiscate = function(searcherId, targetId, kind, name, amount)
end

--@ Runs after every search move, for logs of your own. act is "put" or "take"
Config.Hooks.OnSearchMove = function(searcherId, targetId, act, kind, name, amount)
end
