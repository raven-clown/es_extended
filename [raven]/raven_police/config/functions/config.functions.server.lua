Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_now". The other hooks run after it happened. Other scripts use the events in config.events.lua instead

--@ Before handcuffs go on or off. officerId is nil for a script
Config.Hooks.WillCuff = function(officerId, targetId, on)
    return true
end

--@ officerId is nil for a script, for the end of the time and for somebody who comes back in handcuffs
Config.Hooks.Cuffed = function(targetId, on, officerId)
end

--@ Before everything else in the menu. what is "card", "escort", "enter" (into a vehicle), "exit", "search", "owner" or "impound",
--@ target the player id, or the plate for "owner" and "impound"
Config.Hooks.WillAct = function(officerId, what, target)
    return true
end

--@ The same after it happened
Config.Hooks.Acted = function(officerId, what, target)
end

--@ Before an officer takes a case. case is what getCases answers for one
Config.Hooks.WillTake = function(officerId, case)
    return true
end

Config.Hooks.CaseAdded = function(case)
end

Config.Hooks.CaseTaken = function(officerId, case)
end

--@ A case is over and written down. case has everything getHistory answers for one
Config.Hooks.CaseClosed = function(case)
end

--@ True when the player is down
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
Config.Hooks.HandsUp = function(playerId)
    if GetResourceState("raven_inventory") ~= "started" then
        return false
    end
    return exports.raven_inventory:isHandsUp(playerId) == true
end

--@ True when nobody gets into or out of the vehicle
Config.Hooks.IsLocked = function(entity)
    if GetResourceState("raven_keys") == "started" then
        return exports.raven_keys:isLocked(entity) == true
    end
    return GetVehicleDoorLockStatus(entity) >= 2
end

--@ The address of a picture for the identity card, nil shows the first letters of the name. player = { source, identifier, name() }
Config.Hooks.Photo = function(player)
    return nil
end
