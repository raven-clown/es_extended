--@ Vehicles for whoever buys them with tickets. For another garage than raven_garage change the functions here

local RESOURCE <const> = Config.Garage and Config.Garage.resource or "raven_garage"

---@return boolean answered, any ...
local function ask(name, ...)
    local out = table.pack(Config.Call(RESOURCE, name, ...))
    if not out[1] then
        if out[2] then
            Console.error("garage", "%s of %s failed: %s", name, RESOURCE, tostring(out[2]))
        end
        return false
    end
    return table.unpack(out, 1, out.n)
end

---@return boolean true while the garage runs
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
---@param plate string the plate of the vehicle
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
---@param identifier string the identifier of the character
---@param plate string the plate of the vehicle
---@param model string the name of the model
---@param opts table { type, garage }
---@return boolean|nil done nil when nobody knows, it can still be on its way
function Config.GarageNew(identifier, plate, model, opts)
    local ok, done = ask("addVehicle", identifier, plate, model, opts.type, opts.garage, { reason = "Gang shop", modelName = model })
    if not ok then
        return nil
    end
    return done == true
end
