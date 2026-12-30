Config.Hooks = Config.Hooks or {}

--@ work = { place, recipe, way, rounds, done }: the names of the config, how many rounds were asked for and how many are done.
--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why. The others
--@ run after it happened

--@ Before somebody starts to work or fills a furnace
---@param playerId integer the server id of the player
---@param work table { place, recipe, way, rounds, done }
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillWork = function(playerId, work)
    return true
end

--@ Before every round is paid and handed out. Not for furnaces
---@param playerId integer the server id of the player
---@param work table { place, recipe, way, rounds, done }
---@return boolean|nil false stops the work
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillMake = function(playerId, work)
    return true
end

--@ How many percent faster this player is, with helpers, things in the bag and levels already in it. Asked for every round
---@param playerId integer the server id of the player
---@param work table { place, recipe, way, rounds, done }
---@param faster number percent
---@return number percent, never more than Config.FasterMost counts
Config.Hooks.Faster = function(playerId, work, faster)
    return faster
end

---@param playerId integer the server id of the player
---@param work table { place, recipe, way, rounds, done }
Config.Hooks.Started = function(playerId, work)
end

--@ Every time somebody gets something. things = { { kind, name, count }, ... }
---@param playerId integer the server id of the player
---@param work table { place, recipe, way, rounds, done }
---@param things table[] { kind, name, count }
Config.Hooks.Made = function(playerId, work, things)
end

---@param playerId integer the server id of the player
---@param work table { place, recipe, way, rounds, done }
---@param why string|nil a key of config.locale.lua, nil when it was done or stopped by the player
Config.Hooks.Stopped = function(playerId, work, why)
end

--@ True when the player is dead and can not work
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their items: in handcuffs, searched or robbed. The default asks the item guards of raven_core
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    if Player(playerId).state.cuffed == true then
        return true
    end
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ The game of a recipe or a station. true when it was won, false when it was lost, nil when it could not start. It never costs anything
---@param playerId integer the server id of the player
---@param name string the name of the game
---@param options table|nil the values of the game
---@return boolean|nil
Config.Hooks.PlayGame = function(playerId, name, options)
    if not Config.Uses("raven_minigames") then
        return nil
    end
    return (exports.raven_minigames:start(playerId, name, options))
end

--@ The work was stopped while the game was on. PlayGame has to answer after this
---@param playerId integer the server id of the player
Config.Hooks.StopGame = function(playerId)
    if Config.Uses("raven_minigames") then
        exports.raven_minigames:stop(playerId)
    end
end
