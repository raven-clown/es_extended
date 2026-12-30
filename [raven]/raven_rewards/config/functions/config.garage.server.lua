--@ Vehicles as a reward. For another garage than raven_garage change the functions here

local RESOURCE <const> = type(Config.Garage) == "table" and Config.Garage.resource or "raven_garage"
local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@return boolean answered, any ...
local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return false
    end
    local args, waiting, over = table.pack(...), promise.new(), false
    local function finish(answer)
        if not over then
            over = true
            waiting:resolve(answer)
        end
    end
    Citizen.CreateThreadNow(function()
        finish(table.pack(pcall(function()
            return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
        end)))
    end)
    if not over then
        SetTimeout(WAIT_MS, function()
            finish({ n = 1, false })
        end)
    end
    local answer = Citizen.Await(waiting)
    if not answer[1] then
        if answer[2] then
            Console.error("garage", "%s of %s failed: %s", name, RESOURCE, tostring(answer[2]))
        end
        return false
    end
    return table.unpack(answer, 1, answer.n)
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

--@ Whose vehicle has this plate
---@param plate string the plate of the vehicle
---@return string|false|nil owner false when there is no such vehicle, nil when nobody can say it now
function Config.GarageOwner(plate)
    local ok, vehicle = ask("getVehicle", plate)
    if not ok then
        return nil
    end
    return type(vehicle) == "table" and (vehicle.owner or "") or false
end

--@ A new vehicle that is in a garage and belongs to this character
---@param identifier string the identifier of the character
---@param thing table { name = the model, plate, type, garage, days }
---@return boolean|nil done nil when nobody knows, it can still be on its way
function Config.GarageNew(identifier, thing)
    local garage = thing.garage or type(Config.Garage) == "table" and Config.Garage.garage or nil
    local ok, done = ask("addVehicle", identifier, thing.plate, thing.name, thing.type, garage, {
        reason = "Reward", modelName = thing.name, expires = thing.days and os.time() + thing.days * 86400 or nil,
    })
    if not ok then
        return nil
    end
    return done == true
end
