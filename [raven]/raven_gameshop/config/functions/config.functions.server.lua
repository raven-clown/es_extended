Config.Hooks = Config.Hooks or {}

--@ opening = { set, machine, point, count, free }. set and machine are the names of the config, machine is nil for an item, free is true
--@ when a script paid for it

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_access". The hooks without Will run after it happened

--@ Before the window opens and before something is paid. Example: only from level 5
--@   return exports.my_skills:level(playerId) >= 5, "You need level 5 for this"
---@param playerId integer the server id of the player
---@param opening table { set, machine, point, count, free }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillOpen = function(playerId, opening)
    return true
end

--@ Paid and drawn. prizes and paid are lists of { kind, name, count }. The prizes are still on their way, see Given
---@param playerId integer the server id of the player
---@param opening table { set, machine, point, count, free }
---@param prizes table[] { kind, name, count }
---@param paid table[] { kind, name, count }
Config.Hooks.Opened = function(playerId, opening, prizes, paid)
end

--@ The prizes are in the bag. waiting are the ones that had no room and wait for the player
---@param playerId integer the server id of the player
---@param opening table { set, machine, point, count, free }
---@param prizes table[] { kind, name, count }
---@param waiting table[] { kind, name, count }, the ones without room
Config.Hooks.Given = function(playerId, opening, prizes, waiting)
end

--@ Somebody topped up and has it. order = { id, package, channel, amount in hundredths, points, things }. They may not be here
---@param identifier string the identifier of the character
---@param order table { id, package, channel, amount in hundredths, points, things }
Config.Hooks.ToppedUp = function(identifier, order)
end

--@ An order waits for the staff, see /shoporders. A good place to tell them
---@param identifier string the identifier of the character
---@param order table { id, identifier, package, channel, amount in hundredths and so on }
Config.Hooks.OrderWaits = function(identifier, order)
end

--@ A machine with roam moved. points are the numbers of the points that are there now
---@param machineName string the name of the machine
---@param points integer[] the numbers of the points that are there now
Config.Hooks.Moved = function(machineName, points)
end

--@ True when the player is dead and can not open anything
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their items, for example handcuffed or being robbed. The default asks raven_core's item guards
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end
