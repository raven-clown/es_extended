Config.Hooks = Config.Hooks or {}

--@ craft = { table, recipe, method, count, round, remote }. table, recipe and method are the names of the config, count is how
--@ many the player wants, round the one that runs now, remote is true when a script started it away from a table

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened

--@ Before a player sees a table and before a craft starts. Example: only with a skill
--@   return exports.my_skills:level(playerId, "smith") >= 5, "Your smithing level is too low"
---@param playerId integer the server id of the player
---@param tableName string the name of the table
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanUse = function(playerId, tableName)
    return true
end

---@param playerId integer the server id of the player
---@param craft table { table, recipe, method, count, round }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCraft = function(playerId, craft)
    return true
end

--@ The chance of this player, 0 to 100, with the boosters already in it. Asked once when the craft starts
---@param playerId integer the server id of the player
---@param craft table { table, recipe, method, count, round }
---@param chance number the chance with the boosters, 0 to 100
---@return number 0 to 100
Config.Hooks.Chance = function(playerId, craft, chance)
    return chance
end

--@ How long one craft takes for this player in ms. Asked once when the craft starts
---@param playerId integer the server id of the player
---@param craft table { table, recipe, method, count, round }
---@param duration integer the time from the config, in milliseconds
---@return integer in milliseconds
Config.Hooks.Duration = function(playerId, craft, duration)
    return duration
end

--@ After every single craft. outcome is "success", "guaranteed", "failed" or "protected". given and taken are lists of
--@ { kind, name, count }, taken has vault = true on what came out of a vault.
--@ Example: exports.raven_alljob:addXp(playerId, "smith", 5)
---@param playerId integer the server id of the player
---@param craft table { table, recipe, method, count, round }
---@param outcome string "success", "guaranteed", "failed" or "protected"
---@param given table[] { kind, name, count }
---@param taken table[] { kind, name, count, vault }
Config.Hooks.Crafted = function(playerId, craft, outcome, given, taken)
end

--@ The player is done or was stopped. made and failed are how many worked and did not, why is a key of config.locale.lua or nil
---@param playerId integer the server id of the player
---@param craft table { table, recipe, method, count, round }
---@param made integer how many worked
---@param failed integer how many did not
---@param why string|nil a key of config.locale.lua
Config.Hooks.Stopped = function(playerId, craft, made, failed, why)
end

--@ A table with roam moved. points are the numbers of the points that are there now
---@param tableName string the name of the table
---@param points integer[] the numbers of the points that are there now
Config.Hooks.Moved = function(tableName, points)
end

--@ True when the player is dead and can not craft
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their items, for example handcuffed or being robbed. Stops a running craft too.
--@ The default asks raven_core's item guards
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ The game of a recipe. true when it was won, false when it was lost, nil when it could not start. nil costs nothing
---@param playerId integer the server id of the player
---@param name string the name of the game
---@param options table|nil the values of the game
---@return boolean|nil true when it was won, false when it was lost, nil when it could not start
Config.Hooks.PlayGame = function(playerId, name, options)
    if GetResourceState("raven_minigames") ~= "started" then
        return nil
    end
    return (exports.raven_minigames:start(playerId, name, options))
end

--@ The craft was stopped while the game was on. PlayGame has to answer after this
---@param playerId integer the server id of the player
Config.Hooks.StopGame = function(playerId)
    if GetResourceState("raven_minigames") == "started" then
        exports.raven_minigames:stop(playerId)
    end
end
