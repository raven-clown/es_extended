Config.Hooks = Config.Hooks or {}

--@ Runs before a search starts, return false to refuse, and a text or a key of config.locale.lua to say why
--@ Use it to require the target to be handcuffed, dead or hands up in your own scripts
---@param searcherId integer the server id of the player who searches
---@param targetId integer the server id of the other player
---@param isAdmin boolean true for a search by staff
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanSearch = function(searcherId, targetId, isAdmin)
    return true
end

--@ Runs when a job with confiscate = true takes something. kind is "items", "accounts" or "weapon"
--@ The target has already lost it, store it in your evidence locker here
---@param searcherId integer the server id of the player who searches
---@param targetId integer the server id of the other player
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what was taken
---@param amount integer how much
Config.Hooks.OnConfiscate = function(searcherId, targetId, kind, name, amount)
end

--@ Runs after a search or robbery opened and after it ended. mode is "job", "admin" or "rob"
---@param searcherId integer the server id of the player who searches
---@param targetId integer the server id of the other player
---@param mode string "job", "admin" or "rob"
Config.Hooks.OnSearchStarted = function(searcherId, targetId, mode)
end

---@param searcherId integer the server id of the player who searches
---@param targetId integer the server id of the other player
---@param mode string "job", "admin" or "rob"
Config.Hooks.OnSearchEnded = function(searcherId, targetId, mode)
end

--@ Runs before every search move. Return false to stop it, and a text or a key of config.locale.lua to say why.
--@ Keep it quick. The default asks the money guards of raven_core 3.10.0 before cash is put on somebody, taking it is never asked
---@param searcherId integer the server id of the player who searches
---@param targetId integer the server id of the other player
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is moved
---@param amount integer how much
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSearchMove = function(searcherId, targetId, act, kind, name, amount)
    if act ~= "put" or kind ~= "accounts" or name ~= "money" then
        return true
    end
    local ok, blocked, text = pcall(function()
        return exports.raven_core:isMoneyGuarded(searcherId, name, amount, targetId)
    end)
    if ok and blocked then
        return false, text
    end
    return true
end

--@ Runs after every search move, for logs of your own. act is "put" or "take"
---@param searcherId integer the server id of the player who searches
---@param targetId integer the server id of the other player
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what was moved
---@param amount integer how much
Config.Hooks.OnSearchMove = function(searcherId, targetId, act, kind, name, amount)
end

--@ True when this player is down and waiting for a revive. The default matches esx_ambulancejob,
--@ which leaves a downed player at 0 health. Point it at your own state if your script differs
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True when this player is in handcuffs. They move no items, search and rob nobody, and can be robbed. The default asks raven_police
---@param playerId integer the server id of the player
---@return boolean true when the player is in handcuffs
Config.Hooks.IsCuffed = function(playerId)
    return GetResourceState("raven_police") == "started" and exports.raven_police:isCuffed(playerId) == true
end

--@ True when this player can be robbed. By default that is dead, hands up or in handcuffs
--@ Add your own states here
--@ Checked again every second while the robbery lasts, so keep it cheap
---@param targetId integer the server id of the other player
---@return boolean only true lets others rob them, false and nil refuse it
Config.Hooks.CanBeRobbed = function(targetId)
    return Config.Hooks.IsDead(targetId) or IsHandsUp(targetId) or Config.Hooks.IsCuffed(targetId)
end

--@ Runs before a robbery starts, after every rule in Config.Rob passed. Return false to refuse
--@ Checked again every second while the robbery lasts, false ends it
---@param robberId integer the server id of the player who robs
---@param targetId integer the server id of the other player
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanRob = function(robberId, targetId)
    return true
end

--@ Runs when the progress bar ends and the target's inventory opens. Send your police alert here. By default it is a case on the
--@ board of raven_police
---@param robberId integer the server id of the player who robs
---@param targetId integer the server id of the other player
Config.Hooks.OnRob = function(robberId, targetId)
    local robber, target = GetPlayerPed(robberId), GetPlayerPed(targetId)
    if GetResourceState("raven_police") == "started" and robber ~= 0 and target ~= 0 then
        exports.raven_police:addCase("rob", GetEntityCoords(target), {
            by = targetId, weapon = GetSelectedPedWeapon(robber), bucket = GetPlayerRoutingBucket(targetId),
        })
    end
end
