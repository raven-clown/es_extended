--@ The garage behind the vehicles of a gang. For another one than raven_garage change the functions here, resource in
--@ config/config.garage.lua and in the rights of config/config.types.lua. raven_garage asks this resource with the exports getCarGangs
--@ and mayTakeCar

local RESOURCE <const> = Config.Garage.resource or "raven_garage"

local function group(gangId)
    return ("gang:%d"):format(gangId)
end

local function ask(name, ...)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local out = table.pack(pcall(function()
        return exports[RESOURCE][name](exports[RESOURCE], table.unpack(args, 1, args.n))
    end))
    if not out[1] then
        Console.error("garage", "%s of %s failed: %s", name, RESOURCE, tostring(out[2]))
        return nil
    end
    return out[2], out[3]
end

--@ True when it runs and knows every vehicle of a gang
---@return boolean
function Config.GarageOn()
    return ask("groupsReady") == true
end

--@ True when it is not on this server at all, so nobody waits for it
---@return boolean
function Config.GarageMissing()
    local state = GetResourceState(RESOURCE)
    return state == "missing" or state == "unknown"
end

---@param gangId integer the id of the gang
---@return table[]|nil vehicles { plate, model, name, type, garage, garageLabel, state = "garage"|"out"|"pound", fuel, engine, body, expires,
--- owner, given, by, holder, holderName, holderAt, holderLast }, nil when it does not answer
function Config.GarageList(gangId)
    local list = ask("groupVehicles", group(gangId))
    return type(list) == "table" and list or nil
end

---@param gangId integer the id of the gang
---@return integer|nil count nil when it does not answer
function Config.GarageCount(gangId)
    return tonumber((ask("groupCount", group(gangId))))
end

--@ The vehicles a player who is here owns. lend and give are true, or a text that says why not
---@param identifier string the identifier of the character
---@return table[] the vehicles, empty without one
function Config.GarageChoices(identifier)
    return ask("groupChoices", identifier) or {}
end

---@param plate string the plate of the vehicle
---@param gangId integer the id of the gang
---@param identifier string the identifier of the character
---@param give boolean true when it will belong to the gang, false when it is only lent
---@param name string the name of who puts it in
---@return boolean done, string|nil text why not
function Config.GaragePut(plate, gangId, identifier, give, name)
    return ask("groupPut", plate, group(gangId), identifier, { give = give, name = name })
end

--@ A lent vehicle goes to its owner, a given one to the identifier in to
---@param plate string the plate of the vehicle
---@param gangId integer the id of the gang
---@param to string|nil the identifier of who gets a vehicle that was given
---@param opts table { name, reason, patient, force }
---@return boolean done, string|nil text why not
function Config.GarageBack(plate, gangId, to, opts)
    return ask("groupBack", plate, group(gangId), to, opts)
end

---@param plate string the plate of the vehicle
---@return boolean true when it is gone
function Config.GarageDelete(plate)
    return ask("removeVehicle", plate) == true
end

---@param plate string the plate of the vehicle
---@return boolean there A vehicle has this plate already
function Config.GarageHas(plate)
    return ask("getVehicle", plate) ~= nil
end

--@ A new vehicle that is in a garage and belongs to this player
---@param identifier string the identifier of the character
---@param model string the name of the model
---@param opts table { type, garage, reason, plate }, without a plate the garage makes one up
---@return string|nil plate
function Config.GarageNew(identifier, model, opts)
    local plate = opts.plate or ask("newPlate")
    if type(plate) ~= "string" then
        return nil
    end
    return ask("addVehicle", identifier, plate, model, opts.type, opts.garage, { reason = opts.reason, modelName = model }) == true and plate or nil
end

--@ Calls run whenever something happened to a vehicle of a gang
---@param run fun(what: string, gangId: integer, info: table) what is "put", "back", "out", "in", "pound", "drop" or "gone"
function Config.GarageWatch(run)
    AddEventHandler("raven_garage:group", function(what, info)
        local gangId = type(info) == "table" and tonumber(tostring(info.group):match("^gang:(%d+)$"))
        if gangId then
            run(what, gangId, info)
        end
    end)
end
