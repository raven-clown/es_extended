--@ The other resources raven_police talks to: carrying, bills, the bank, medics, the bag, vehicles, gangs and the phone. Change this file to use another one.
--@ Whatever is not running is left out

local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@param resource string
---@param name string of the export
---@param ... any the values for the %s of the text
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
---@param officerId integer the server id of the officer
---@param targetId integer the server id of the other player
---@param pose string the key of the pose
---@return boolean done, string|nil why
function Config.Escorting.start(officerId, targetId, pose)
    local answered, ok, why = Config.Call("raven_hold", "carry", officerId, targetId, pose, { force = true })
    return answered == true and ok == true, why
end

--@ Lets go, no matter which of the two is asked for
---@param playerId integer the server id of the player
---@return boolean released
function Config.Escorting.stop(playerId)
    local answered, ok = Config.Call("raven_hold", "release", playerId)
    return answered == true and ok == true
end

---@param officerId integer the server id of the officer
---@return integer|nil targetId whom the officer walks along
function Config.Escorting.with(officerId)
    local answered, target = Config.Call("raven_hold", "getCarried", officerId)
    return answered and math.tointeger(target) or nil
end

---@param playerId integer the server id of the player
---@return boolean somebody walks or carries this player
function Config.Escorting.led(playerId)
    local answered, on = Config.Call("raven_hold", "isCarried", playerId)
    return answered == true and on == true
end

--@ Prisoners are not carried out of jail, and carry nobody
---@param playerId integer the server id of the player
---@param on boolean
function Config.Escorting.forbid(playerId, on)
    Config.Call("raven_hold", "forbid", playerId, on)
end

--@ A resource that is on the server counts, also while it does not run right now
---@return boolean
local function installed(resource)
    local state = GetResourceState(resource)
    return state ~= "missing" and state ~= "unknown"
end

Config.Bills = {}

--@ Whether a new fine goes out as a bill. Otherwise cash is taken
---@return boolean
function Config.Bills.runs()
    return GetResourceState("raven_billing") == "started"
end

--@ Whether a fine that was meant to be a bill still waits for one
---@return boolean
function Config.Bills.here()
    return installed("raven_billing")
end

--@ Writes a bill. The same ref again has to write nothing and answer like the first time, that is how a bill is never written twice
---@param identifier string who has to pay, also when they are not here
---@param lines table[] { label, amount }
---@param ref string
---@param agency string the job that gets the money
---@param minutes integer the time in minutes
---@return integer|false|nil bill its number, false when there will never be one, nil when nobody knows, then it is asked again
---@return string|nil why
function Config.Bills.write(identifier, lines, ref, agency, minutes)
    local answered, ok, value = Config.Call("raven_billing", "create", identifier, { kind = "fine", agency = agency, reasons = lines, minutes = minutes, ref = ref })
    if not answered then
        return nil, ok
    end
    if ok then
        return math.tointeger(tonumber(value)) or 0
    end
    if value == "database" or value == "not_ready" or value == "offline" or value == nil then
        return nil, value
    end
    return false, value
end

--@ How a bill stands
---@param number integer
---@return table|nil bill { paid, owed }, nil when nobody knows. A bill that is gone or cancelled owes nothing
function Config.Bills.look(number)
    local answered, bill = Config.Call("raven_billing", "getBill", number)
    --@ false is a database that does not answer, a bill that is gone is nil
    if not answered or bill == false then
        return nil
    elseif type(bill) ~= "table" or bill.state == "cancelled" then
        return { paid = 0, owed = 0 }
    end
    return { paid = math.max(0, math.floor(tonumber(bill.paid) or 0)), owed = math.max(0, math.floor(tonumber(bill.owed) or 0)) }
end

Config.Bank = {}

---@return boolean
function Config.Bank.runs()
    return GetResourceState("raven_banking") == "started"
end

--@ Puts money into an account. The same ref again has to do nothing and answer like the first time
---@param account string the account: "money", "bank" or "black_money"
---@param amount integer how much
---@param ref string the same one never counts twice
---@param note string what the history says
---@return boolean|nil ok false when it will never work, nil when nobody knows, then it is asked again
function Config.Bank.add(account, amount, ref, note)
    if not installed("raven_banking") then
        return false
    end
    local answered, ok, why = Config.Call("raven_banking", "add", account, amount, { ref = ref, note = note })
    if not answered or not ok and (why == "database" or why == "not_ready" or why == nil) then
        return nil
    end
    return ok and true or false
end

Config.Medics = {}

--@ Somebody who died in jail gets up again inside
---@param playerId integer the server id of the player
---@param place table { x, y, z, w }
function Config.Medics.revive(playerId, place)
    Config.Call("raven_ambulance", "revive", playerId, { how = "script", at = { x = place.x, y = place.y, z = place.z, w = place.w } })
end

---@return boolean
function Config.Medics.here()
    return GetResourceState("raven_ambulance") == "started"
end

--@ The bag, raven_inventory
Config.Bag = {}

---@param officerId integer the server id of the officer
---@param targetId integer the server id of the other player
---@return boolean opened the page of the inventory says itself why it does not open
function Config.Bag.search(officerId, targetId)
    return (Config.Call("raven_inventory", "searchPlayer", officerId, targetId))
end

--@ Ends a search that is still open. A robbery is none
---@param officerId integer the server id of the officer
---@param targetId integer the server id of the other player
function Config.Bag.close(officerId, targetId)
    local answered, open = Config.Call("raven_inventory", "isSearched", targetId)
    if not answered or not open then
        return
    end
    local _, robbing = Config.Call("raven_inventory", "isRobbing", officerId)
    if robbing ~= true then
        Config.Call("raven_inventory", "endSearch", officerId)
    end
end

--@ Handcuffs are on, nobody holds up their hands in them
---@param playerId integer the server id of the player
function Config.Bag.lower(playerId)
    Config.Call("raven_inventory", "setHandsUp", playerId, false)
end

--@ Matches nobody should win with handcuffs. Who goes in and out comes with matchEntered and matchLeft of config.events.lua
Config.Matches = { resource = "raven_battleworld" }

---@param playerId integer the server id of the player
---@return boolean
function Config.Matches.inside(playerId)
    local answered, on = Config.Call(Config.Matches.resource, "isInMatch", playerId)
    return answered == true and on == true
end

Config.Vehicles = {}

--@ Whose vehicle a plate is. Waits for the database
---@param plate string the plate of the vehicle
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
---@param reason string|nil what the officer wrote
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
---@param playerId integer the server id of the player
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
