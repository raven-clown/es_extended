Config.Hooks = Config.Hooks or {}

--@ craft = { table, recipe, method, count, round, remote }. table, recipe and method are the names of the config, count is how
--@ many the player wants, round the one that runs now, remote is true when a script started it away from a table

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened

--@ Before a player sees a table and before a craft starts. Example: only with a skill
--@   return exports.my_skills:level(playerId, "smith") >= 5, "Your smithing level is too low"
Config.Hooks.CanUse = function(playerId, tableName)
    return true
end

Config.Hooks.WillCraft = function(playerId, craft)
    return true
end

--@ The chance of this player, 0 to 100, with the boosters already in it. Asked once when the craft starts
Config.Hooks.Chance = function(playerId, craft, chance)
    return chance
end

--@ How long one craft takes for this player in ms. Asked once when the craft starts
Config.Hooks.Duration = function(playerId, craft, duration)
    return duration
end

--@ After every single craft. outcome is "success", "guaranteed", "failed" or "protected". given and taken are lists of
--@ { kind, name, count }, taken has vault = true on what came out of a vault.
--@ Example: exports.raven_alljob:addXp(playerId, "smith", 5)
Config.Hooks.Crafted = function(playerId, craft, outcome, given, taken)
end

--@ The player is done or was stopped. made and failed are how many worked and did not, why is a key of config.locale.lua or nil
Config.Hooks.Stopped = function(playerId, craft, made, failed, why)
end

--@ A table with roam moved. points are the numbers of the points that are there now
Config.Hooks.Moved = function(tableName, points)
end

--@ True when the player is dead and can not craft
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their items, for example handcuffed or being robbed. Stops a running craft too.
--@ The default asks raven_core's item guards
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ The game of a recipe. true when it was won, false when it was lost, nil when it could not start. nil costs nothing
Config.Hooks.PlayGame = function(playerId, name, options)
    if GetResourceState("raven_minigames") ~= "started" then
        return nil
    end
    return (exports.raven_minigames:start(playerId, name, options))
end

--@ The craft was stopped while the game was on. PlayGame has to answer after this
Config.Hooks.StopGame = function(playerId)
    if GetResourceState("raven_minigames") == "started" then
        exports.raven_minigames:stop(playerId)
    end
end
