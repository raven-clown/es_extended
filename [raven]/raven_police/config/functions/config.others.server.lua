--@ The other resources raven_police talks to: carrying, the bag, vehicles, gangs and the phone. Change this file to use another one.
--@ Whatever is not running is left out

local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@param resource string
---@param name string of the export
---@return boolean answered
---@return any ... What it answered. Without an answer the mistake, nil when it is not running or took too long
function Config.Call(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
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
            return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
        end)))
    end)
    if not over then
        SetTimeout(WAIT_MS, function()
            finish({ n = 1, false })
        end)
    end
    local answer = Citizen.Await(waiting)
    return table.unpack(answer, 1, answer.n)
end

--@ Walking somebody along, raven_hold
Config.Escorting = {}

---@return boolean
function Config.Escorting.here()
    return GetResourceState("raven_hold") == "started"
end

--@ They are not asked, they are in handcuffs
---@return boolean done, string|nil why
function Config.Escorting.start(officerId, targetId, pose)
    local answered, ok, why = Config.Call("raven_hold", "carry", officerId, targetId, pose, { force = true })
    return answered == true and ok == true, why
end

--@ Lets go, no matter which of the two is asked for
---@return boolean released
function Config.Escorting.stop(playerId)
    local answered, ok = Config.Call("raven_hold", "release", playerId)
    return answered == true and ok == true
end

---@return integer|nil targetId whom the officer walks along
function Config.Escorting.with(officerId)
    local answered, target = Config.Call("raven_hold", "getCarried", officerId)
    return answered and math.tointeger(target) or nil
end

---@return boolean somebody walks or carries this player
function Config.Escorting.led(playerId)
    local answered, on = Config.Call("raven_hold", "isCarried", playerId)
    return answered == true and on == true
end

--@ The bag, raven_inventory
Config.Bag = {}

---@return boolean opened the page of the inventory says itself why it does not open
function Config.Bag.search(officerId, targetId)
    return (Config.Call("raven_inventory", "searchPlayer", officerId, targetId))
end

--@ Handcuffs are on, nobody holds up their hands in them
function Config.Bag.lower(playerId)
    Config.Call("raven_inventory", "setHandsUp", playerId, false)
end

Config.Vehicles = {}

--@ Whose vehicle a plate is. Waits for the database
---@return string|nil identifier
---@return table|nil gang { name, tag } of a vehicle a gang uses
function Config.Vehicles.owner(plate)
    local answered, identifier = Config.Call("raven_garage", "ownerOf", plate)
    if not answered or not identifier then
        return nil
    end
    local told, group = Config.Call("raven_garage", "groupOf", plate)
    local gang = told and type(group) == "string" and tonumber(group:match("^gang:(%d+)$")) or nil
    if gang then
        local known, info = Config.Call("raven_gangsystem", "getInfo", gang)
        if known and type(info) == "table" and info.name then
            return identifier, { name = info.name, tag = info.tag }
        end
    end
    return identifier
end

--@ Sends the vehicle to the pound and takes it off the street. A vehicle that belongs to nobody, or a copy of one, is only taken away
---@param entity integer
---@param plate string
---@return boolean done
function Config.Vehicles.impound(entity, plate, reason)
    local answered, row = Config.Call("raven_garage", "getVehicle", plate)
    if not answered and GetResourceState("raven_garage") == "started" then
        return false
    end
    local real = answered and type(row) == "table"
    if real and type(row.props) == "table" and row.props.issued then
        local told, issued = Config.Call("raven_garage", "isIssued", entity, plate)
        if not told then
            return false
        end
        real = issued == true
    end
    if real and row.stored ~= true then
        local told, done = Config.Call("raven_garage", "impound", plate, reason)
        if not told or not done then
            return false
        end
    end
    if DoesEntityExist(entity) then
        DeleteEntity(entity)
    end
    return true
end

Config.Gangs = {}

--@ What the identity card shows of the gangs and families of a player
---@param types string[] in this order
---@return table[] { tag, name, color, logo }
function Config.Gangs.of(playerId, types)
    local out = {}
    for _, kind in ipairs(types) do
        local answered, gang = Config.Call("raven_gangsystem", "getGang", playerId, kind)
        if answered and type(gang) == "table" and gang.name then
            out[#out + 1] = { tag = gang.tag, name = gang.name, color = gang.color, logo = gang.logo }
        end
    end
    return out
end

Config.Phone = {}

--@ The number of somebody who reported a case, nil shows none
---@param identifier string
---@return string|nil
function Config.Phone.number(identifier)
    local answered, number = Config.Call("raven_phone", "getNumber", identifier)
    if not answered or not number then
        return nil
    end
    local told, text = Config.Call("raven_phone", "formatNumber", number)
    return tostring(told and text or number)
end
