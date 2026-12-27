--@ How a vehicle reaches the player. thing = { name = the model, label, vehicle = { type, garage, letters, days, props } }

local function running(name)
    return GetResourceState(name) == "started"
end

local function props(thing, plate)
    local out = {}
    for key, value in pairs(type(thing.vehicle.props) == "table" and thing.vehicle.props or {}) do
        out[key] = value
    end
    out.model, out.plate = joaat(thing.name), plate
    return out
end

local Systems = {}

--@ Whoever owns a vehicle in raven_garage has its key in raven_keys
---@param player table the player as Config.FrameworkPlayer reads them
---@param thing table { name, label, vehicle = { type, garage, letters, days, props } }
---@return boolean given
---@return string|nil plate
function Systems.raven_garage(player, thing)
    local set = thing.vehicle
    local plate = exports.raven_garage:newPlate(set.letters or Config.VehiclePlate)
    local expires = set.days and math.floor(os.time() + set.days * 86400) or nil
    local done = plate and exports.raven_garage:addVehicle(player.identifier, plate, props(thing, plate), set.type, set.garage or Config.VehicleGarage,
        { expires = expires, modelName = thing.name, reason = "raven_gameshop" })
    return done == true, plate
end

---@param player table the player as Config.FrameworkPlayer reads them
---@param thing table { name, label, vehicle = { type, garage, letters, days, props } }
---@return boolean given
---@return string|nil plate
function Systems.owned_vehicles(player, thing)
    local set = thing.vehicle
    local plate = Config.FrameworkPlate(set.letters or Config.VehiclePlate)
    if set.days then
        Console.warning("vehicles", "%s should be there for %s days, only raven_garage can do that, so it stays", thing.name, set.days)
    end
    return plate ~= nil and Config.DatabaseAddVehicle(player.identifier, plate, json.encode(props(thing, plate)), set.type) == true, plate
end

---@param player table the player as Config.FrameworkPlayer reads them
---@param thing table { name, label, vehicle = { type, garage, letters, days, props } }
---@return boolean given
---@return string|nil plate
function Systems.nc_garage(player, thing)
    local done, plate = Systems.owned_vehicles(player, thing)
    if done then
        pcall(function()
            exports.nc_garage:UpdateProperties(plate, props(thing, plate), true)
        end)
        if running("nc_vehiclekey") then
            pcall(function()
                exports.nc_vehiclekey:ReloadVehicleKey(plate)
            end)
        end
    end
    return done, plate
end

--@ Runs in a thread, waiting for a database is fine
---@param player table the player as Config.FrameworkPlayer reads them
---@param thing table { name, label, vehicle = { type, garage, letters, days, props } }
---@return boolean given false puts the vehicle to what waits for the player, they can take it later
---@return string|nil plate
function Config.GiveVehicle(player, thing)
    local name = Config.VehicleSystem
    if name == "auto" or not Systems[name] then
        name = running("raven_garage") and "raven_garage" or running("nc_garage") and "nc_garage" or "owned_vehicles"
    end
    return Systems[name](player, thing)
end
