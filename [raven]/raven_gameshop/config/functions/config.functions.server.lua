Config.Hooks = Config.Hooks or {}

--@ opening = { set, machine, point, count, free }. set and machine are the names of the config, machine is nil for an item, free is true
--@ when a script paid for it

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_access". The hooks without Will run after it happened

--@ Before the window opens and before something is paid. Example: only from level 5
--@   return exports.my_skills:level(playerId) >= 5, "You need level 5 for this"
Config.Hooks.WillOpen = function(playerId, opening)
    return true
end

--@ Paid and drawn. prizes and paid are lists of { kind, name, count }. The prizes are still on their way, see Given
Config.Hooks.Opened = function(playerId, opening, prizes, paid)
end

--@ The prizes are in the bag. waiting are the ones that had no room and wait for the player
Config.Hooks.Given = function(playerId, opening, prizes, waiting)
end

--@ Somebody topped up and has it. order = { id, package, channel, amount in hundredths, points, things }. They may not be here
Config.Hooks.ToppedUp = function(identifier, order)
end

--@ An order waits for the staff, see /shoporders. A good place to tell them
Config.Hooks.OrderWaits = function(identifier, order)
end

--@ A machine with roam moved. points are the numbers of the points that are there now
Config.Hooks.Moved = function(machineName, points)
end

--@ True when the player is dead and can not open anything
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their items, for example handcuffed or being robbed. The default asks raven_core's item guards
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end
