Config.Hooks = Config.Hooks or {}

--@ Before something happens in the car panel. It counts for every press, after the rules of config.general.lua
--@ Example: nobody works the vehicle of a race
--@   if exports.my_race:isRacing(playerId) then return false end
---@param playerId integer the server id of the player
---@param vehicle integer the handle of the vehicle on the server
---@param action string "door", "window", "hood", "trunk", "seat", "engine" or "hazard"
---@param index integer the door, window or seat, 0 for the rest
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUse = function(playerId, vehicle, action, index)
    return true
end

---@param playerId integer the server id of the player
---@param vehicle integer the handle of the vehicle on the server
---@param action string "door", "window", "hood", "trunk", "seat", "engine" or "hazard"
---@param index integer the door, window or seat, 0 for the rest
Config.Hooks.Used = function(playerId, vehicle, action, index)
end

--@ A player closed or opened the belt
---@param playerId integer the server id of the player
---@param on boolean
Config.Hooks.Belted = function(playerId, on)
end

--@ True when the player is down. Without the resource of Config.DeadState the health the server sees decides
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDown = function(playerId)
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

--@ True when the player can not use their hands
---@param playerId integer the server id of the player
---@return boolean true when the player can not use their hands
Config.Hooks.IsCuffed = function(playerId)
    return GetResourceState("raven_police") == "started" and exports.raven_police:isCuffed(playerId) == true
end
