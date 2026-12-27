Config.Hooks = Config.Hooks or {}

--@ theft = { job, label, coords, point }. job is the name in the config, coords where it is, point the number of the point, nil
--@ for a prop of the map

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened

--@ Before a theft starts. Example: only with a skill
--@   return exports.my_skills:level(playerId, "thief") >= 5, "You are not good enough at this"
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSteal = function(playerId, theft)
    return true
end

--@ The chance of this player, 0 to 100. Asked once when the theft starts
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@param chance number the chance from the config, 0 to 100
---@return number 0 to 100
Config.Hooks.Chance = function(playerId, theft, chance)
    return chance
end

--@ How long the theft takes for this player in ms. Asked once when the theft starts
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@param duration integer the time from the config, in milliseconds
---@return integer in milliseconds
Config.Hooks.Duration = function(playerId, theft, duration)
    return duration
end

---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
Config.Hooks.Started = function(playerId, theft)
end

--@ It worked. given and taken are lists of { kind, name, count }.
--@ Example: exports.raven_alljob:addXp(playerId, "thief", 5)
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@param given table[] { kind, name, count }
---@param taken table[] { kind, name, count }
Config.Hooks.Stolen = function(playerId, theft, given, taken)
end

--@ The game was lost or the chance was against them
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@param given table[] { kind, name, count }
---@param taken table[] { kind, name, count }
Config.Hooks.Failed = function(playerId, theft, given, taken)
end

--@ The player gave up, walked away, died or left. why is a key of config.locale.lua or nil
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@param given table[] { kind, name, count }
---@param taken table[] { kind, name, count }
---@param why string|nil a key of config.locale.lua
Config.Hooks.Stopped = function(playerId, theft, given, taken, why)
end

--@ A job with roam moved. points are the numbers of the points that are there now
---@param jobName string the name of the job
---@param points integer[] the numbers of the points that are there now
Config.Hooks.Moved = function(jobName, points)
end

--@ How many officers there are. count is what raven_stealjobs counted of the jobs
---@param jobs string[] the names of the jobs
---@param count integer how many
---@return integer the number that counts
Config.Hooks.PoliceCount = function(jobs, count)
    return count
end

--@ Tells the police. moment is "start", "success", "failed" or "stop". Return true when your own dispatch did it, then the officers
--@ get no message and no blip from here. While raven_police runs it is a case on its board.
--@ Example: exports.my_dispatch:send({ code = "10-31", coords = coords, text = theft.label }) return true
---@param playerId integer the server id of the player
---@param theft table { job, label, coords, point }
---@param coords vector3 the place in the world
---@param moment string "start", "success", "failed" or "stop"
---@return boolean|nil true when your own dispatch did it
Config.Hooks.Alert = function(playerId, theft, coords, moment)
    if GetResourceState("raven_police") ~= "started" then
        return false
    end
    local ok, id = pcall(function()
        return exports.raven_police:addCase("steal", coords, { title = theft.label })
    end)
    return ok and id ~= nil and id ~= false
end

--@ True when the player is dead and can not steal
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their items, for example handcuffed or being robbed. Stops a running theft too.
--@ The default asks raven_core's item guards
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end

--@ The game of a job. true when it was won, false when it was lost, nil when it could not start. nil costs nothing, only a
--@ player whose game fails to open again and again loses, see Config.GameFailures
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

--@ The theft was stopped while the game was on. PlayGame has to answer after this
---@param playerId integer the server id of the player
Config.Hooks.StopGame = function(playerId)
    if GetResourceState("raven_minigames") == "started" then
        exports.raven_minigames:stop(playerId)
    end
end
