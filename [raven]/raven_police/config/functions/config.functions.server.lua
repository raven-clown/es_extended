Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. Other scripts use the events in config.events.lua instead

--@ Before handcuffs go on or off. officerId is nil for a script
---@param officerId integer|nil the server id of the officer, nil for a script
---@param targetId integer the server id of the other player
---@param on boolean true puts them on
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCuff = function(officerId, targetId, on)
    return true
end

--@ officerId is nil for a script, for the end of the time and for somebody who comes back in handcuffs
---@param targetId integer the server id of the other player
---@param on boolean true in handcuffs
---@param officerId integer|nil the server id of the officer, nil for a script and for the end of the time
Config.Hooks.Cuffed = function(targetId, on, officerId)
end

--@ Before everything else in the menu. what is "card", "escort", "enter" (into a vehicle), "exit", "search", "owner", "impound" or
--@ "chase", target the player id, the plate for "owner" and "impound", and nil for "chase"
---@param officerId integer the server id of the officer
---@param what string "card", "escort", "enter", "exit", "search", "owner", "impound" or "chase"
---@param target integer|string|nil a server id, the plate for "owner" and "impound", nil for "chase"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillAct = function(officerId, what, target)
    return true
end

--@ The same after it happened
---@param officerId integer the server id of the officer
---@param what string "card", "escort", "enter", "exit", "search", "owner", "impound" or "chase"
---@param target integer|string|nil a server id, the plate for "owner" and "impound", nil for "chase"
Config.Hooks.Acted = function(officerId, what, target)
end

--@ Before an officer takes a case. case is what getCases answers for one
---@param officerId integer the server id of the officer
---@param case table { id, kind, title, coords, at, count, by, byName, note, crew and so on }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillTake = function(officerId, case)
    return true
end

---@param case table { id, kind, title, coords, at, count, by, byName, note, crew and so on }
Config.Hooks.CaseAdded = function(case)
end

---@param officerId integer the server id of the officer
---@param case table { id, kind, title, coords, at, count, by, byName, note, crew and so on }
Config.Hooks.CaseTaken = function(officerId, case)
end

--@ A case is over and written down. case has everything getHistory answers for one
---@param case table { id, kind, title, coords, at, taken, ended, result, by, byName, note, crew, paid }
Config.Hooks.CaseClosed = function(case)
end

--@ Before somebody is charged. sentence = { charges = codes, fine, minutes = 0 without jail, place }
---@param officerId integer the server id of the officer
---@param targetId integer the server id of the other player
---@param sentence table { charges, fine, minutes, place }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCharge = function(officerId, targetId, sentence)
    return true
end

--@ record is what the export getRecord answers for one of its records. officerId is nil for a script, targetId for somebody who is not here
---@param officerId integer|nil the server id of the officer, nil for a script
---@param targetId integer|nil the server id of who was charged, nil when they are not here
---@param record table one of the records getRecord answers with
Config.Hooks.Charged = function(officerId, targetId, record)
end

--@ Before somebody goes to jail or gets more time there. officerId is nil for a script
---@param targetId integer the server id of the other player
---@param minutes integer the time in minutes
---@param officerId integer|nil the server id of the officer, nil for a script
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillJail = function(targetId, minutes, officerId)
    return true
end

--@ playerId is nil for somebody who is not here
---@param identifier string the identifier of the character
---@param playerId integer|nil the server id of the player, nil when they are not here
---@param minutes integer the time in minutes
---@param officerId integer|nil the server id of the officer, nil for a script
Config.Hooks.Jailed = function(identifier, playerId, minutes, officerId)
end

--@ how is "time", "officer" or "script"
---@param identifier string the identifier of the character
---@param playerId integer|nil the server id of the player, nil when they are not here
---@param how string "time", "officer" or "script"
---@param officerId integer|nil the server id of the officer
Config.Hooks.Released = function(identifier, playerId, how, officerId)
end

--@ Officers look for somebody from now on, or not any more. entry = { kind = "warrant" or "watch", identifier, name, reason, at, till, by, byName }
---@param entry table { kind, identifier, name, reason, at, till, by, byName }
---@param on boolean true from now on, false when it is over
Config.Hooks.Wanted = function(entry, on)
end

--@ Before an officer starts a curfew. area = { coords, radius, name = nil without one }
---@param officerId integer the server id of the officer
---@param area table { coords, radius, name }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCurfew = function(officerId, area)
    return true
end

--@ A curfew started or ended. area is what getCurfews answers for one, officerId is nil for a script and for the end of the time
---@param area table { id, coords, radius, name, bucket, at, till, by, byName }
---@param on boolean true when it started, false when it ended
---@param officerId integer|nil the server id of the officer, nil for a script and for the end of the time
Config.Hooks.Curfew = function(area, on, officerId)
end

--@ True when the player is down
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if GetResourceState("raven_ambulance") == "started" then
        local ok, down = pcall(function()
            return exports.raven_ambulance:isDown(playerId)
        end)
        if ok then
            return down == true
        end
    end
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True when the player holds up their hands
---@param playerId integer the server id of the player
---@return boolean
Config.Hooks.HandsUp = function(playerId)
    if GetResourceState("raven_inventory") ~= "started" then
        return false
    end
    return exports.raven_inventory:isHandsUp(playerId) == true
end

--@ True when nobody gets into or out of the vehicle
---@param entity integer the handle of the entity
---@return boolean
Config.Hooks.IsLocked = function(entity)
    if GetResourceState("raven_keys") == "started" then
        return exports.raven_keys:isLocked(entity) == true
    end
    return GetVehicleDoorLockStatus(entity) >= 2
end

--@ The address of a picture for the identity card, nil shows the first letters of the name. player = { source, identifier, name() }
---@param player table { source, identifier, name() }
---@return string|nil address of the picture, it starts with http:// or https://
Config.Hooks.Photo = function(player)
    return nil
end
