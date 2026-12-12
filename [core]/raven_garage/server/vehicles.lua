ESX = exports.es_extended:getSharedObject()

Vehicles = { busy = {} }
Spawned = {}

local issued = {}

local owned = {}
local plateOwner = {}
local lookups = {}
local LOOKUP_TTL <const> = 60000
local ready = false

local function u32(n)
    return math.tointeger(n) and (n & 0xFFFFFFFF) or n
end

function Vehicles.plate(p)
    if type(p) ~= "string" then
        return nil
    end
    p = string.upper(ESX.Math.Trim(p))
    if p == "" or #p > 12 then
        return nil
    end
    return p
end

function Vehicles.sameModel(a, b)
    if type(a) == "string" then
        a = joaat(a)
    end
    if type(b) == "string" then
        b = joaat(b)
    end
    return type(a) == "number" and type(b) == "number" and u32(a) == u32(b)
end

local function decodeProps(raw)
    local ok, props = pcall(json.decode, raw or "")
    props = ok and type(props) == "table" and props or {}
    if type(props.model) == "string" then
        props.model = joaat(props.model)
    end
    return props
end

local function rowFrom(db)
    return {
        plate = Vehicles.plate(db.plate) or db.plate,
        dbPlate = db.plate,
        props = decodeProps(db.vehicle),
        type = db.type or "car",
        stored = db.stored == 1 or db.stored == true,
        parking = db.parking,
        pound = db.pound,
        name = db.name,
    }
end

local SELECT <const> = "SELECT `owner`, `plate`, `vehicle`, `type`, `stored`, `parking`, `pound`, `name` FROM `owned_vehicles`"

function Vehicles.load(identifier)
    local rows = MySQL.query.await(SELECT .. " WHERE `owner` = ?", { identifier }) or {}
    local list = {}
    for i = 1, #rows do
        local row = rowFrom(rows[i])
        list[row.plate] = row
        plateOwner[row.plate] = identifier
    end
    owned[identifier] = list
    return list
end

function Vehicles.unload(identifier)
    local list = owned[identifier]
    if not list then
        return
    end
    for plate in pairs(list) do
        if plateOwner[plate] == identifier then
            plateOwner[plate] = nil
        end
    end
    owned[identifier] = nil
end

function Vehicles.list(identifier)
    return owned[identifier] or {}
end

function Vehicles.mine(identifier, plate)
    local list = owned[identifier]
    return list and list[plate] or nil
end

function Vehicles.find(plate)
    plate = Vehicles.plate(plate)
    if not plate then
        return nil
    end
    local owner = plateOwner[plate]
    if owner and owned[owner] and owned[owner][plate] then
        return owned[owner][plate], owner
    end
    local db = MySQL.single.await(SELECT .. " WHERE `plate` = ? LIMIT 1", { plate })
    if not db then
        return nil
    end
    return rowFrom(db), db.owner
end

function Vehicles.ownerOf(plate)
    plate = Vehicles.plate(plate)
    if not plate then
        return nil
    end
    if plateOwner[plate] then
        return plateOwner[plate]
    end
    local now = GetGameTimer()
    local hit = lookups[plate]
    if hit and now - hit.at < LOOKUP_TTL then
        return hit.owner or nil
    end
    local owner = MySQL.scalar.await("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
    lookups[plate] = { owner = owner or false, at = now }
    return owner
end

function Vehicles.forget(plate)
    lookups[plate] = nil
    if GetResourceState("raven_trunk") == "started" then
        exports.raven_trunk:forgetOwner(plate)
    end
end

local COLUMNS <const> = { stored = "stored", parking = "parking", pound = "pound", name = "name", props = "vehicle", owner = "owner" }

function Vehicles.save(row, fields)
    local sets, params = {}, {}
    for _, key in ipairs(fields) do
        local column = COLUMNS[key]
        if column then
            sets[#sets + 1] = ("`%s` = ?"):format(column)
            local value = row[key]
            if key == "props" then
                value = json.encode(row.props)
            elseif key == "stored" then
                value = row.stored and 1 or 0
            end
            params[#params + 1] = value
        end
    end
    if #sets == 0 then
        return true
    end
    params[#params + 1] = row.dbPlate or row.plate
    local ok, err = pcall(MySQL.update.await, ("UPDATE `owned_vehicles` SET %s WHERE `plate` = ?"):format(table.concat(sets, ", ")), params)
    if not ok then
        print(("^1[raven_garage] could not save %s: %s^7"):format(row.plate, tostring(err)))
    end
    return ok
end

function Vehicles.entity(plate)
    local entity = Spawned[plate]
    if entity and DoesEntityExist(entity) then
        return entity
    end
    Spawned[plate] = nil
    local all = GetAllVehicles()
    for i = 1, #all do
        local e = all[i]
        if Vehicles.plate(GetVehicleNumberPlateText(e)) == plate then
            Spawned[plate] = e
            return e
        end
    end
    return nil
end

function Vehicles.copyInWorld(plate, except)
    local spawned = Spawned[plate]
    if spawned and spawned ~= except and DoesEntityExist(spawned) then
        return spawned
    end
    local all = GetAllVehicles()
    for i = 1, #all do
        local e = all[i]
        if e ~= except and Vehicles.plate(GetVehicleNumberPlateText(e)) == plate then
            return e
        end
    end
    return nil
end

function Vehicles.issue(entity, plate)
    issued[entity] = plate
    Spawned[plate] = entity
end

function Vehicles.isIssued(entity, plate)
    return entity ~= nil and issued[entity] ~= nil and issued[entity] == plate and DoesEntityExist(entity)
end

function Vehicles.despawn(plate)
    local e = Vehicles.copyInWorld(plate)
    while e do
        DeleteEntity(e)
        if DoesEntityExist(e) then
            break
        end
        issued[e] = nil
        e = Vehicles.copyInWorld(plate)
    end
    Spawned[plate] = nil
end

local function copy(row, owner)
    return {
        owner = owner,
        plate = row.plate,
        props = json.decode(json.encode(row.props)),
        type = row.type,
        stored = row.stored,
        parking = row.parking,
        pound = row.pound,
        name = row.name,
    }
end

local function notifyOwner(owner, event, ...)
    local xPlayer = owner and ESX.GetPlayerFromIdentifier(owner)
    if xPlayer then
        TriggerClientEvent(event, xPlayer.source, ...)
    end
end

MySQL.ready(function()
    pcall(MySQL.query.await, "ALTER TABLE `owned_vehicles` ADD COLUMN IF NOT EXISTS `name` VARCHAR(50) NULL DEFAULT NULL")
    ready = true
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        Vehicles.load(xPlayer.identifier)
    end
end)

AddEventHandler("esx:playerLoaded", function(_, xPlayer)
    if ready and xPlayer then
        Vehicles.load(xPlayer.identifier)
    end
end)

AddEventHandler("esx:playerDropped", function(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer then
        Vehicles.unload(xPlayer.identifier)
    end
end)

AddEventHandler("entityRemoved", function(entity)
    if GetEntityType(entity) ~= 2 then
        return
    end
    issued[entity] = nil
    for plate, e in pairs(Spawned) do
        if e == entity then
            Spawned[plate] = nil
            return
        end
    end
end)

CreateThread(function()
    while true do
        Wait(60000)
        local now = GetGameTimer()
        for plate, hit in pairs(lookups) do
            if now - hit.at > LOOKUP_TTL then
                lookups[plate] = nil
            end
        end
    end
end)

exports("ownerOf", Vehicles.ownerOf)

exports("getVehicle", function(plate)
    local row, owner = Vehicles.find(plate)
    return row and copy(row, owner) or nil
end)

exports("getVehicles", function(identifier)
    local list = owned[identifier] or Vehicles.load(identifier)
    local out = {}
    for _, row in pairs(list) do
        out[#out + 1] = copy(row, identifier)
    end
    if not ESX.GetPlayerFromIdentifier(identifier) then
        Vehicles.unload(identifier)
    end
    return out
end)

local function addVehicle(owner, plate, props, vtype, garage)
    plate = Vehicles.plate(plate)
    if type(owner) ~= "string" or not plate then
        return false
    end
    if type(props) ~= "table" then
        props = { model = props }
    end
    if type(props.model) == "string" then
        props.model = joaat(props.model)
    end
    if type(props.model) ~= "number" then
        return false
    end
    props.plate = plate
    vtype = vtype or "car"
    local stored = garage ~= nil and garage ~= ""

    local ok = pcall(MySQL.insert.await,
        "INSERT INTO `owned_vehicles` (`owner`, `plate`, `vehicle`, `type`, `stored`, `parking`) VALUES (?, ?, ?, ?, ?, ?)",
        { owner, plate, json.encode(props), vtype, stored and 1 or 0, stored and garage or nil })
    if not ok then
        return false
    end

    Vehicles.forget(plate)
    if owned[owner] then
        local row = { plate = plate, dbPlate = plate, props = props, type = vtype, stored = stored, parking = stored and garage or nil }
        owned[owner][plate] = row
        plateOwner[plate] = owner
    end
    return true
end

exports("addVehicle", addVehicle)

exports("AddVehicle", function(owner, plate, vtype, garage, props)
    return addVehicle(owner, plate, props, vtype, garage)
end)

exports("removeVehicle", function(plate)
    local row, owner = Vehicles.find(plate)
    if not row then
        return false
    end
    MySQL.update.await("DELETE FROM `owned_vehicles` WHERE `plate` = ?", { row.dbPlate or row.plate })
    if owner and owned[owner] then
        owned[owner][row.plate] = nil
    end
    plateOwner[row.plate] = nil
    Vehicles.forget(row.plate)
    notifyOwner(owner, "raven_garage:changed")
    return true
end)

exports("changeOwner", function(plate, newOwner)
    local row, owner = Vehicles.find(plate)
    if not row or type(newOwner) ~= "string" then
        return false
    end
    MySQL.update.await("UPDATE `owned_vehicles` SET `owner` = ? WHERE `plate` = ?", { newOwner, row.dbPlate or row.plate })
    if owner and owned[owner] then
        owned[owner][row.plate] = nil
    end
    plateOwner[row.plate] = nil
    if owned[newOwner] then
        owned[newOwner][row.plate] = row
        plateOwner[row.plate] = newOwner
    end
    Vehicles.forget(row.plate)
    notifyOwner(owner, "raven_garage:changed")
    notifyOwner(newOwner, "raven_garage:changed")
    return true
end)

exports("changeVehicleAll", function(oldOwner, newOwner)
    if type(oldOwner) ~= "string" or type(newOwner) ~= "string" or oldOwner == newOwner then
        return 0
    end
    local changed = MySQL.update.await("UPDATE `owned_vehicles` SET `owner` = ? WHERE `owner` = ?", { newOwner, oldOwner }) or 0
    Vehicles.unload(oldOwner)
    if owned[newOwner] then
        Vehicles.load(newOwner)
    end
    for plate in pairs(lookups) do
        lookups[plate] = nil
    end
    return changed
end)

exports("setProps", function(plate, props)
    local row, owner = Vehicles.find(plate)
    if not row or type(props) ~= "table" then
        return false
    end
    local model = row.props.model
    row.props = json.decode(json.encode(props))
    row.props.model = type(row.props.model) == "string" and joaat(row.props.model) or (row.props.model or model)
    row.props.plate = row.plate
    if owner and owned[owner] then
        owned[owner][row.plate] = row
    end
    return Vehicles.save(row, { "props" })
end)

exports("setGarage", function(plate, garage)
    local row = Vehicles.find(plate)
    if not row or type(garage) ~= "string" or Vehicles.busy[row.plate] then
        return false
    end
    Vehicles.despawn(row.plate)
    row.stored, row.parking, row.pound = true, garage, nil
    return Vehicles.save(row, { "stored", "parking", "pound" })
end)

exports("impound", function(plate, reason)
    local row = Vehicles.find(plate)
    if not row or Vehicles.busy[row.plate] then
        return false
    end
    reason = type(reason) == "string" and reason or (Config.Impound and Config.Impound.reason) or "impound"
    Vehicles.despawn(row.plate)
    row.stored, row.pound = false, reason
    return Vehicles.save(row, { "stored", "pound" })
end)

exports("register", function(entity, plate)
    plate = Vehicles.plate(plate)
    if not plate or type(entity) ~= "number" or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return false
    end
    if Vehicles.plate(GetVehicleNumberPlateText(entity)) ~= plate then
        return false
    end
    Vehicles.issue(entity, plate)
    return true
end)

exports("isIssued", function(entity, plate)
    return Vehicles.isIssued(entity, Vehicles.plate(plate))
end)

exports("getOwner", function(identifier, plate)
    return Vehicles.ownerOf(plate) == identifier
end)

exports("reload", function(identifier)
    if ESX.GetPlayerFromIdentifier(identifier) then
        Vehicles.load(identifier)
        notifyOwner(identifier, "raven_garage:changed")
    end
end)

exports("GarageFlushAllNow", function()
    return 0
end)
