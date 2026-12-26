local settings <const> = Config.AntiCheat or {}

--@ Reasons that are guesses from what the server sees. Always a log, whatever Actions says, and never part of the score
Core.GuessReasons = { vehicleSpeed = true, godmodeHit = true, cameraFar = true, headNever = true, headWide = true, headOften = true }

if settings.Enabled == false then
    return
end

for reason in pairs(Core.GuessReasons) do
    local action <const> = settings.Actions and settings.Actions[reason]

    if action == "kick" or action == "ban" then
        Console.warning("anticheat", "Actions.%s is a guess and stays 'log', '%s' is not possible", reason, action)
    end
end

local function switch(value)
    if value == true then
        return { Enabled = true }
    end

    return type(value) == "table" and value.Enabled == true and value or nil
end

local vehicles <const> = switch((settings.Movement or {}).Vehicles)
local camera <const> = switch(settings.Camera)

Core.Guesses = {}

if vehicles then
    local MAX_FALL <const> = tonumber(vehicles.MaxFallSpeed) or 10.0
    local defaults <const> = { automobile = 95.0, bike = 85.0, boat = 60.0, heli = 95.0, plane = 130.0, submarine = 40.0 }
    local limits, models, lowest = {}, {}, math.huge

    for kind, limit in pairs(defaults) do
        local own = (vehicles.Max or {})[kind]

        if own ~= false then
            limits[kind] = tonumber(own) or limit
            lowest = math.min(lowest, limits[kind])
        end
    end

    for model, limit in pairs(vehicles.Models or {}) do
        local hash = type(model) == "string" and joaat(model) or math.tointeger(model)

        if hash and (limit == false or tonumber(limit)) then
            models[hash & 0xFFFFFFFF] = tonumber(limit) or false
            lowest = math.min(lowest, tonumber(limit) or math.huge)
        else
            Console.warning("anticheat", "Movement.Vehicles.Models takes a model and a speed, %s does not fit", tostring(model))
        end
    end

    Core.Guesses.vehicleStrikes = math.max(2, tonumber(vehicles.Strikes) or 3)

    ---@param playerId number
    ---@param ped number
    ---@param speed number m/s over the ground since the last round
    ---@param climb number m/s, below 0 on the way down
    ---@return string? detail when the driver is faster than this vehicle can be
    function Core.Guesses.vehicle(playerId, ped, speed, climb)
        if speed <= lowest or climb < -MAX_FALL then
            return nil
        end

        local vehicle <const> = GetVehiclePedIsIn(ped, false)

        --@ The game of its owner moves it, that is not always the driver
        if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= ped or GetEntityAttachedTo(vehicle) ~= 0 or NetworkGetEntityOwner(vehicle) ~= playerId then
            return nil
        end

        local model <const> = GetEntityModel(vehicle) & 0xFFFFFFFF
        local kind <const> = GetVehicleType(vehicle)
        local limit = models[model]

        if limit == nil then
            limit = limits[kind]
        end

        if not limit or speed <= limit then
            return nil
        end

        return ("%.0f m/s with %s %d, allowed %.0f"):format(speed, kind, model, limit)
    end
end

if camera then
    local MAX <const> = tonumber(camera.MaxDistance) or 200.0

    Core.Guesses.cameraStrikes = math.max(2, tonumber(camera.Strikes) or 5)

    ---@param playerId number
    ---@param ped number
    ---@return string? detail when the camera is further from the ped than MaxDistance
    function Core.Guesses.camera(playerId, ped)
        local at <const> = GetPlayerFocusPos(playerId)

        --@ All zero until the game has sent one
        if not at or at.x == 0.0 and at.y == 0.0 and at.z == 0.0 then
            return nil
        end

        local coords <const> = GetEntityCoords(ped)
        local dx <const>, dy <const>, dz <const> = at.x - coords.x, at.y - coords.y, at.z - coords.z
        local distance <const> = math.sqrt(dx * dx + dy * dy + dz * dz)

        return distance > MAX and ("camera %.0f m away"):format(distance) or nil
    end
end
