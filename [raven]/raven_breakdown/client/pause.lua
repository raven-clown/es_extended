BreakdownPause = {}

--@ Vehicles another resource took out of this one, here or on the server

local Pause = BreakdownPause
local holds <const> = BreakdownHolds.new()
local OWN <const> = GetCurrentResourceName()
--@ Written by the server, for everyone
local STATE <const> = "raven_breakdown_off"

---@return boolean
function Pause.on(vehicle)
    return holds.held(vehicle) or Entity(vehicle).state[STATE] == true
end

--@ Handles of vehicles that are gone are given to new ones later
local function sweep()
    for _, vehicle in ipairs(holds.all()) do
        if not DoesEntityExist(vehicle) then
            holds.forget(vehicle)
        end
    end
end

--@ Only on this client. It is over when the resource that asked calls it with false or stops
---@param vehicle integer the handle of the vehicle
---@param on boolean
---@return boolean done false when there is no such vehicle
exports("pause", function(vehicle, on)
    vehicle = math.tointeger(tonumber(vehicle))
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle) then
        return false
    end
    sweep()
    holds.set(vehicle, GetInvokingResource() or OWN, on == true)
    return true
end)

---@param vehicle integer the handle of the vehicle
---@return boolean
exports("isPaused", function(vehicle)
    vehicle = math.tointeger(tonumber(vehicle))
    return vehicle ~= nil and vehicle ~= 0 and DoesEntityExist(vehicle) and Pause.on(vehicle) or false
end)

AddEventHandler("onClientResourceStop", function(name)
    holds.drop(name)
end)

return Pause
