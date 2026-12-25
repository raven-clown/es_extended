--@ Vehicles for whoever buys them with tickets. For another garage than raven_garage change the functions here

local RESOURCE <const> = Config.Garage and Config.Garage.resource or "raven_garage"

---@return boolean answered, any ...
local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return false
    end
    local args = table.pack(...)
    local out = table.pack(pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end))
    if not out[1] then
        Console.error("garage", "%s of %s failed: %s", name, RESOURCE, tostring(out[2]))
        return false
    end
    return true, table.unpack(out, 2, out.n)
end

function Config.GarageOn()
    return GetResourceState(RESOURCE) == "started"
end

--@ A plate no vehicle has. It is written down before the vehicle is made, so it can be looked for after a crash
---@return string|nil plate
function Config.GaragePlate()
    local ok, plate = ask("newPlate")
    return ok and type(plate) == "string" and plate ~= "" and plate or nil
end

--@ Whether there is a vehicle with this plate, whoever it belongs to, or with an owner whether it is theirs
---@param owner string|nil
---@return boolean|nil there nil when nobody can say it now
function Config.GarageHas(plate, owner)
    local state = GetResourceState(RESOURCE)
    if state == "missing" or state == "unknown" then
        return false
    end
    local ok, vehicle = ask("getVehicle", plate)
    if not ok then
        return nil
    end
    return type(vehicle) == "table" and (owner == nil or vehicle.owner == owner)
end

--@ A new vehicle that is in a garage and belongs to this player
---@param opts table { type, garage }
---@return boolean|nil done nil when nobody knows
function Config.GarageNew(identifier, plate, model, opts)
    local ok, done = ask("addVehicle", identifier, plate, model, opts.type, opts.garage, { reason = "Gang shop", modelName = model })
    if not ok then
        return nil
    end
    return done == true
end
