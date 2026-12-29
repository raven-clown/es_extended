Config.Hooks = Config.Hooks or {}

--@ plant = { id, kind, label, owner, name, coords, percent, grown, water, fertiliser, field }: water in seconds, fertiliser is its item or nil,
--@ field the name of its place in config.zones.lua or nil

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "elsewhere". The others run after it happened

--@ Will hooks are asked when the work starts. where = { kind, label, coords, field }
--@ Example: only gardeners
--@   return exports.raven_core:meetsRequirement(playerId, { jobs = { "gardener" } }), "You are no gardener"
---@param playerId integer the server id of the player
---@param where table { kind, label, coords, field }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPlant = function(playerId, where)
    return true
end

---@param playerId integer the server id of the player
---@param plant table
Config.Hooks.Planted = function(playerId, plant)
end

---@param playerId integer the server id of the player
---@param plant table
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillWater = function(playerId, plant)
    return true
end

---@param playerId integer the server id of the player
---@param plant table
Config.Hooks.Watered = function(playerId, plant)
end

---@param playerId integer the server id of the player
---@param plant table
---@param item string the item of the fertiliser
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillFertilise = function(playerId, plant, item)
    return true
end

---@param playerId integer the server id of the player
---@param plant table
---@param item string the item of the fertiliser
Config.Hooks.Fertilised = function(playerId, plant, item)
end

---@param playerId integer the server id of the player
---@param plant table
---@param stolen boolean true when it is not their plant
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillHarvest = function(playerId, plant, stolen)
    return true
end

--@ things is a list of { item, count }.
--@ Example: exports.my_quests:done(playerId, "harvest", #things)
---@param playerId integer the server id of the player
---@param plant table
---@param things table[] { item, count }
---@param stolen boolean true when it was not their plant
Config.Hooks.Harvested = function(playerId, plant, things, stolen)
end

--@ place is a number of Config.WaterPlaces, nil at the sea, a lake or a river
---@param playerId integer the server id of the player
---@param uses integer how many plants the can waters now
---@param place integer|nil
Config.Hooks.Refilled = function(playerId, uses, place)
end

--@ Staff or a script took a plant away
---@param plant table
---@param by integer|string|nil a server id or the name of a resource
Config.Hooks.Removed = function(plant, by)
end

--@ How many plants this player can have. most is what the config, the VIP item and the level say
---@param playerId integer the server id of the player
---@param most integer
---@return integer
Config.Hooks.Most = function(playerId, most)
    return most
end

--@ The harvest times this. times is what fertiliser, level and theft say
---@param playerId integer the server id of the player
---@param plant table
---@param times number
---@return number
Config.Hooks.Yield = function(playerId, plant, times)
    return times
end

--@ True while it rains, features.rain
---@return boolean
Config.Hooks.IsRaining = function()
    if GetResourceState("raven_weather") ~= "started" then
        return false
    end
    local now = GlobalState.raven_weather
    return type(now) == "table" and (now.weather == "RAIN" or now.weather == "THUNDER")
end

--@ The level of the player, nil when nobody counts levels. track is Config.Levels.track
---@param playerId integer the server id of the player
---@param track string
---@return integer|nil
Config.Hooks.Level = function(playerId, track)
    if GetResourceState("raven_alljob") ~= "started" then
        return nil
    end
    return exports.raven_alljob:getLevel(playerId, track)
end

---@param playerId integer the server id of the player
---@param track string
---@param amount integer
Config.Hooks.AddXp = function(playerId, track, amount)
    if GetResourceState("raven_alljob") == "started" then
        exports.raven_alljob:addXp(playerId, track, amount)
    end
end

--@ True when the player is down
---@param playerId integer the server id of the player
---@return boolean
Config.Hooks.IsDead = function(playerId)
    if GetResourceState("raven_ambulance") == "started" and exports.raven_ambulance:isDown(playerId) == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped == 0 or GetEntityHealth(ped) <= 0
end

--@ True when the player can not use their hands or their bag: handcuffed, searched or robbed
---@param playerId integer the server id of the player
---@return boolean
Config.Hooks.ItemGuarded = function(playerId)
    if GetResourceState("raven_police") == "started" and exports.raven_police:isCuffed(playerId) == true then
        return true
    end
    if GetResourceState("raven_inventory") == "started" and exports.raven_inventory:isLocked(playerId) == true then
        return true
    end
    return exports.raven_core:isItemGuarded(playerId) == true
end

--@ True while the player is in an event and does nothing in a garden. Everybody outside of dimension 0 is refused anyway
---@param playerId integer the server id of the player
---@return boolean
Config.Hooks.InEvent = function(playerId)
    return GetResourceState("raven_battleworld") == "started" and exports.raven_battleworld:isInMatch(playerId) == true
end

--@ The game at the end of the work, features.games. true when it was won, false when it was lost, nil when it could not start.
--@ Without raven_minigames there is none and the work counts
---@param playerId integer the server id of the player
---@param name string the name of the game
---@param options table|nil the values of the game
---@return boolean|nil
Config.Hooks.PlayGame = function(playerId, name, options)
    if GetResourceState("raven_minigames") ~= "started" then
        return true
    end
    return (exports.raven_minigames:start(playerId, name, options))
end

--@ The work was stopped while the game was on. PlayGame has to answer after this
---@param playerId integer the server id of the player
Config.Hooks.StopGame = function(playerId)
    if GetResourceState("raven_minigames") == "started" then
        exports.raven_minigames:stop(playerId)
    end
end
