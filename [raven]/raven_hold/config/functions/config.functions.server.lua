Config.Hooks = Config.Hooks or {}

--@ WillCarry runs before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_here". The others run after it happened

--@ Before somebody is asked, and again before they are picked up. It counts for scripts as well.
--@ what = { pose = its key, dead, takeover = who carries the body now or nil, asks = the player is asked next, agreed = they said yes }
--@ Example: nobody is carried inside a match
--@   if exports.my_event:isPlaying(playerId) or exports.my_event:isPlaying(targetId) then return false end
---@param playerId integer the server id of the player
---@param targetId integer the server id of the other player
---@param what table { pose, dead, takeover = who carries the body now, asks, agreed }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCarry = function(playerId, targetId, what)
    return true
end

--@ what = { pose, dead, takeover, agreed }
---@param playerId integer the server id of the player
---@param targetId integer the server id of the other player
---@param what table { pose, dead, takeover, agreed }
Config.Hooks.Carried = function(playerId, targetId, what)
end

--@ what = { pose, dead, reason }. reason is "put_down", "freed" (they got off), "carrier_dead", "woke_up", "died", "apart", "cuffed",
--@ "uncuffed", "vehicle", "zone", "forbidden" (by another resource), "taken" (somebody took the body), "left" or "script". One of the two may be gone already
---@param playerId integer the server id of the player
---@param targetId integer the server id of the other player
---@param what table { pose, dead, reason }
Config.Hooks.Released = function(playerId, targetId, what)
end

--@ True when the player is down. While the resource of Config.DeadState runs its export knows, or the state when it has no such export.
--@ Without it the health the server sees decides
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    local from = Config.DeadState
    if GetResourceState(from.resource) == "started" then
        local ok, down = pcall(function()
            return from.export and exports[from.resource][from.export](nil, playerId)
        end)
        if ok and type(down) == "boolean" and from.export then
            return down
        end
        return Player(playerId).state[from.name] == true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True when the player can not use their hands: they carry nobody, and put down who they carry. Who is in cuffs can still be carried,
--@ and poses with cuffed = true are only for them
---@param playerId integer the server id of the player
---@return boolean true when the player can not use their hands
Config.Hooks.IsCuffed = function(playerId)
    return GetResourceState("raven_police") == "started" and exports.raven_police:isCuffed(playerId) == true
end

--@ The name somebody reads who is asked. person is what Config.FrameworkPerson returned
---@param playerId integer the server id of the player
---@param person table|nil what Config.FrameworkPerson returned
---@return string
Config.Hooks.Name = function(playerId, person)
    return person.name or GetPlayerName(playerId)
end
