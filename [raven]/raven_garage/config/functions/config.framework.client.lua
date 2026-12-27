local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character. job is what an event sent, when there is one
---@param job table|nil the job an event sent, nil to ask for it
---@return table|nil { name, grade }
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ The nearest vehicle to coords and how far it is, or nil
---@param coords vector3 the place in the world
---@return integer|nil the handle of the vehicle, nil when there is none
---@return number|nil how far it is, in metres
function Config.FrameworkClosestVehicle(coords)
    local vehicle, distance = ESX.Game.GetClosestVehicle(coords)
    if not vehicle or vehicle == -1 then
        return nil
    end
    return vehicle, distance
end
