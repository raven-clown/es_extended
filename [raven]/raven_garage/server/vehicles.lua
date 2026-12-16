local ESX = exports.es_extended:getSharedObject()

Vehicles = { busy = {} }
Spawned = {}

local issued = {}
local found = {}
local upper, match, find = string.upper, string.match, string.find

local owned = {}
local plateOwner = {}
local rented = {}
local plateRenter = {}
Timers = {}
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
    p = upper(match(p, "^%s*(.-)%s*$"))
    if p == "" or #p > 12 then
        return nil
    end
    return p
end

local function plateMatches(e, plate)
    local text = GetVehicleNumberPlateText(e)
    return text ~= nil and find(upper(text), plate, 1, true) ~= nil and Vehicles.plate(text) == plate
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
        owner = db.owner,
        props = decodeProps(db.vehicle),
        type = db.type or "car",
        stored = db.stored == 1 or db.stored == true,
        parking = db.parking,
        pound = db.pound,
        name = db.name,
        expires = tonumber(db.expires_at),
        renter = db.renter,
        rentUntil = tonumber(db.rent_until),
        rentGarage = db.rent_garage,
        locks = math.tointeger(tonumber(db.locks)) or 0,
        vid = math.tointeger(tonumber(db.vid)),
    }
end

local SELECT <const> = "SELECT `owner`, `plate`, `vehicle`, `type`, `stored`, `parking`, `pound`, `name`, `expires_at`, `renter`, `rent_until`, `rent_garage`, `locks`, `vid` FROM `owned_vehicles`"

Vehicles.LOCK_GIVE = 1
Vehicles.LOCK_RENT = 2

function Vehicles.lockBits(locks)
    if math.type(locks) == "integer" then
        return locks & 3
    end
    if type(locks) ~= "table" then
        return 0
    end
    return (locks.give and Vehicles.LOCK_GIVE or 0) | (locks.rent and Vehicles.LOCK_RENT or 0)
end

function Vehicles.cached(plate)
    local owner = plateOwner[plate]
    if owner and owned[owner] and owned[owner][plate] then
        return owned[owner][plate]
    end
    local renter = plateRenter[plate]
    if renter and rented[renter] and rented[renter][plate] then
        return rented[renter][plate]
    end
    return nil
end

function Vehicles.track(row)
    if row.expires or row.rentUntil then
        Timers[row.plate] = { expires = row.expires, rentUntil = row.rentUntil }
    else
        Timers[row.plate] = nil
    end
end

function Vehicles.load(identifier)
    local rows = MySQL.query.await(SELECT .. " WHERE `owner` = ? OR `renter` = ?", { identifier, identifier }) or {}
    local list, borrowed = {}, {}
    for i = 1, #rows do
        local fresh = rowFrom(rows[i])
        local row = Vehicles.cached(fresh.plate) or fresh
        if (row.expires or row.rentUntil) and not Timers[row.plate] then
            Vehicles.track(row)
        end
        if row.owner == identifier then
            list[row.plate] = row
            plateOwner[row.plate] = identifier
        elseif row.renter == identifier then
            borrowed[row.plate] = row
            plateRenter[row.plate] = identifier
        end
    end
    owned[identifier] = list
    rented[identifier] = borrowed
    return list
end

function Vehicles.unload(identifier)
    for plate in pairs(owned[identifier] or {}) do
        if plateOwner[plate] == identifier then
            plateOwner[plate] = nil
        end
    end
    for plate in pairs(rented[identifier] or {}) do
        if plateRenter[plate] == identifier then
            plateRenter[plate] = nil
        end
    end
    owned[identifier] = nil
    rented[identifier] = nil
end

function Vehicles.isLoaded(identifier)
    return owned[identifier] ~= nil
end

function Vehicles.list(identifier)
    local out = {}
    for plate, row in pairs(owned[identifier] or {}) do
        out[plate] = row
    end
    for plate, row in pairs(rented[identifier] or {}) do
        out[plate] = row
    end
    return out
end

function Vehicles.mine(identifier, plate)
    local list = owned[identifier]
    if list and list[plate] then
        return list[plate], "owner"
    end
    list = rented[identifier]
    if list and list[plate] then
        return list[plate], "renter"
    end
    return nil
end

function Vehicles.setRenter(row, renter)
    local old = row.renter
    if old and rented[old] then
        rented[old][row.plate] = nil
    end
    if plateRenter[row.plate] == old then
        plateRenter[row.plate] = nil
    end
    row.renter = renter
    if renter and rented[renter] then
        rented[renter][row.plate] = row
        plateRenter[row.plate] = renter
    end
end

function Vehicles.find(plate)
    plate = Vehicles.plate(plate)
    if not plate then
        return nil
    end
    local row = Vehicles.cached(plate)
    if row then
        return row, row.owner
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

local COLUMNS <const> = {
    stored = "stored", parking = "parking", pound = "pound", name = "name", props = "vehicle", owner = "owner",
    expires = "expires_at", renter = "renter", rentUntil = "rent_until", rentGarage = "rent_garage", locks = "locks",
}

function Vehicles.save(row, fields)
    local sets, params = {}, {}
    for _, key in ipairs(fields) do
        local column = COLUMNS[key]
        if column then
            local value = row[key]
            if key == "props" then
                value = json.encode(row.props)
            elseif key == "stored" then
                value = row.stored and 1 or 0
            end
            if value == nil then
                sets[#sets + 1] = ("`%s` = NULL"):format(column)
            else
                sets[#sets + 1] = ("`%s` = ?"):format(column)
                params[#params + 1] = value
            end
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
        if plateMatches(e, plate) then
            Spawned[plate] = e
            found[e] = plate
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
        if e ~= except and plateMatches(e, plate) then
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
    local list = {}
    local spawned = Spawned[plate]
    if spawned and DoesEntityExist(spawned) then
        list[1] = spawned
    end
    local all = GetAllVehicles()
    for i = 1, #all do
        local e = all[i]
        if e ~= spawned and plateMatches(e, plate) then
            list[#list + 1] = e
        end
    end
    for i = 1, #list do
        local e = list[i]
        DeleteEntity(e)
        if DoesEntityExist(e) then
            break
        end
        issued[e] = nil
        found[e] = nil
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
        expires = row.expires,
        renter = row.renter,
        rentUntil = row.rentUntil,
        rentGarage = row.rentGarage,
        locks = row.locks,
        vid = row.vid,
    }
end

local function notifyOwner(owner, event, ...)
    local xPlayer = owner and ESX.GetPlayerFromIdentifier(owner)
    if xPlayer then
        TriggerClientEvent(event, xPlayer.source, ...)
    end
end

Vehicles.tell = notifyOwner

function ExpireDate(unix)
    return os.date("%d/%m/%Y %H:%M", math.floor(unix))
end

MySQL.ready(function()
    pcall(MySQL.query.await, "ALTER TABLE `owned_vehicles` ADD COLUMN IF NOT EXISTS `name` VARCHAR(50) NULL DEFAULT NULL")
    pcall(MySQL.query.await, [[
        ALTER TABLE `owned_vehicles`
            ADD COLUMN IF NOT EXISTS `expires_at` INT NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `renter` VARCHAR(60) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `rent_until` INT NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `rent_garage` VARCHAR(60) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `locks` TINYINT NOT NULL DEFAULT 0,
            ADD INDEX IF NOT EXISTS `renter` (`renter`)
    ]])
    pcall(MySQL.query.await, [[
        CREATE TABLE IF NOT EXISTS `raven_garage_rentals` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `plate` VARCHAR(12) NOT NULL,
            `model` BIGINT NULL DEFAULT NULL,
            `owner` VARCHAR(60) NOT NULL,
            `owner_name` VARCHAR(100) NULL DEFAULT NULL,
            `renter` VARCHAR(60) NOT NULL,
            `renter_name` VARCHAR(100) NULL DEFAULT NULL,
            `hours` INT NOT NULL DEFAULT 0,
            `price` INT NOT NULL DEFAULT 0,
            `fee` INT NOT NULL DEFAULT 0,
            `started_at` INT NOT NULL,
            `ends_at` INT NOT NULL,
            `ended_at` INT NULL DEFAULT NULL,
            `end_reason` VARCHAR(60) NULL DEFAULT NULL,
            PRIMARY KEY (`id`),
            KEY `plate` (`plate`),
            KEY `owner` (`owner`),
            KEY `renter` (`renter`),
            KEY `ended_at` (`ended_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    pcall(MySQL.query.await, "ALTER TABLE `owned_vehicles` ADD INDEX IF NOT EXISTS `expires_at` (`expires_at`)")
    pcall(MySQL.query.await, "ALTER TABLE `owned_vehicles` ADD INDEX IF NOT EXISTS `rent_until` (`rent_until`)")
    pcall(MySQL.query.await, "ALTER TABLE `raven_garage_rentals` ADD INDEX IF NOT EXISTS `ended_at` (`ended_at`)")
    pcall(MySQL.query.await, "ALTER TABLE `owned_vehicles` ADD COLUMN IF NOT EXISTS `vid` BIGINT UNSIGNED NULL DEFAULT NULL, ADD UNIQUE INDEX IF NOT EXISTS `vid` (`vid`)")
    local okVid, maxVid = pcall(MySQL.scalar.await, "SELECT MAX(`vid`) FROM `owned_vehicles`")
    if okVid then
        History.seed(maxVid)
    end
    local timed = MySQL.query.await("SELECT `plate`, `expires_at`, `rent_until` FROM `owned_vehicles` WHERE `expires_at` IS NOT NULL OR `rent_until` IS NOT NULL") or {}
    for i = 1, #timed do
        local plate = Vehicles.plate(timed[i].plate)
        if plate then
            Timers[plate] = { expires = tonumber(timed[i].expires_at), rentUntil = tonumber(timed[i].rent_until) }
        end
    end
    ready = true
    for _, playerId in ipairs(ESX.GetExtendedPlayers(nil, nil, true)) do
        local xPlayer = ESX.GetPlayerFromId(playerId, "identifier")
        if xPlayer then
            Vehicles.load(xPlayer.identifier)
        end
    end
end)

AddEventHandler("esx:playerLoaded", function(_, xPlayer)
    if ready and xPlayer then
        Vehicles.load(xPlayer.identifier)
    end
end)

AddEventHandler("esx:playerDropped", function(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId, "identifier")
    if xPlayer then
        Vehicles.unload(xPlayer.identifier)
    end
end)

AddEventHandler("entityRemoved", function(entity)
    local a, b = issued[entity], found[entity]
    if not a and not b then
        return
    end
    if GetEntityType(entity) ~= 2 then
        return
    end
    issued[entity], found[entity] = nil, nil
    if a and Spawned[a] == entity then
        Spawned[a] = nil
    elseif b and Spawned[b] == entity then
        Spawned[b] = nil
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

local function addVehicle(owner, plate, props, vtype, garage, opts)
    plate = Vehicles.plate(plate)
    if type(owner) ~= "string" or not plate then
        return false
    end
    opts = type(opts) == "table" and opts or {}
    local expires = math.tointeger(opts.expires)
    if type(props) ~= "table" then
        props = { model = props }
    end
    local modelName = type(opts.modelName) == "string" and opts.modelName:lower() or nil
    if type(props.model) == "string" then
        modelName = modelName or props.model:lower()
        props.model = joaat(props.model)
    end
    if type(props.model) ~= "number" then
        return false
    end
    props.plate = plate
    vtype = vtype or "car"
    local stored = garage ~= nil and garage ~= ""
    local vid = History.nextVid(os.time())

    local ok = pcall(MySQL.insert.await,
        ("INSERT INTO `owned_vehicles` (`owner`, `plate`, `vehicle`, `type`, `stored`, `parking`, `expires_at`, `vid`) VALUES (?, ?, ?, ?, ?, %s, %s, ?)")
            :format(stored and "?" or "NULL", expires and "?" or "NULL"),
        (function()
            local params = { owner, plate, json.encode(props), vtype, stored and 1 or 0 }
            if stored then
                params[#params + 1] = garage
            end
            if expires then
                params[#params + 1] = expires
            end
            params[#params + 1] = vid
            return params
        end)())
    if not ok then
        return false
    end

    Vehicles.forget(plate)
    local row = { plate = plate, dbPlate = plate, owner = owner, props = props, type = vtype, stored = stored, parking = stored and garage or nil, expires = expires, locks = 0, vid = vid }
    History.add(row, "created", { modelName = modelName, reason = opts.reason, price = opts.price, detail = expires and ("expires " .. expires) or nil })
    local locks = Vehicles.lockBits(opts.locks)
    if locks ~= 0 then
        row.locks = locks
        Vehicles.save(row, { "locks" })
    end
    Vehicles.track(row)
    if owned[owner] then
        owned[owner][plate] = row
        plateOwner[plate] = owner
        notifyOwner(owner, "raven_garage:changed")
    end
    return true
end

exports("addVehicle", addVehicle)

exports("AddVehicle", function(owner, plate, vtype, garage, props)
    return addVehicle(owner, plate, props, vtype, garage)
end)

function Vehicles.remove(plate, why)
    local row, owner = Vehicles.find(plate)
    if not row then
        return false
    end
    History.ensure(row)
    MySQL.update.await("DELETE FROM `owned_vehicles` WHERE `plate` = ?", { row.dbPlate or row.plate })
    History.add(row, "removed", type(why) == "table" and why or { reason = why })
    if owner and owned[owner] then
        owned[owner][row.plate] = nil
    end
    local renter = row.renter
    Vehicles.setRenter(row, nil)
    plateOwner[row.plate] = nil
    Timers[row.plate] = nil
    Vehicles.forget(row.plate)
    notifyOwner(owner, "raven_garage:changed")
    notifyOwner(renter, "raven_garage:changed")
    return true, owner, row
end

function Vehicles.guarded(plate, fn)
    local row = Vehicles.find(plate)
    if not row or Vehicles.busy[row.plate] then
        return false
    end
    local key = row.plate
    Vehicles.busy[key] = true
    local ok, result = pcall(fn, row)
    Vehicles.busy[key] = nil
    if not ok then
        print(("^1[raven_garage] %s: %s^7"):format(key, tostring(result)))
        return false
    end
    return result
end

exports("removeVehicle", function(a, b)
    return Vehicles.guarded(b or a, function(row)
        return (Vehicles.remove(row.plate))
    end)
end)

function Vehicles.locked(row)
    return row ~= nil and (row.expires ~= nil or row.renter ~= nil)
end

exports("changeOwner", function(plate, newOwner, expectedOwner)
    return Vehicles.guarded(plate, function(row)
        if expectedOwner ~= nil and row.owner ~= expectedOwner then
            return false
        end
        return Vehicles.changeOwner(row.plate, newOwner)
    end)
end)

function Vehicles.changeOwner(plate, newOwner, extra)
    local row, owner = Vehicles.find(plate)
    if not row or type(newOwner) ~= "string" or Vehicles.locked(row) then
        return false
    end
    History.ensure(row)
    local ok, changed = pcall(MySQL.update.await, "UPDATE `owned_vehicles` SET `owner` = ? WHERE `plate` = ? AND `owner` = ?", { newOwner, row.dbPlate or row.plate, row.owner })
    if not ok or not changed or changed < 1 then
        return false
    end
    if owner and owned[owner] then
        owned[owner][row.plate] = nil
    end
    plateOwner[row.plate] = nil
    local before = row.owner
    row.owner = newOwner
    extra = type(extra) == "table" and extra or {}
    extra.other = before
    History.add(row, "owner", extra)
    if owned[newOwner] then
        owned[newOwner][row.plate] = row
        plateOwner[row.plate] = newOwner
    end
    Vehicles.forget(row.plate)
    notifyOwner(owner, "raven_garage:changed")
    notifyOwner(newOwner, "raven_garage:changed")
    return true
end

exports("isLocked", function(plate)
    plate = Vehicles.plate(plate)
    local t = plate and Timers[plate]
    return t ~= nil and t.rentUntil ~= nil
end)

exports("expiryOf", function(plate)
    plate = Vehicles.plate(plate)
    local t = plate and Timers[plate]
    if not t then
        return nil
    end
    local row = Vehicles.cached(plate)
    return { expires = t.expires, rentUntil = t.rentUntil, renter = row and row.renter or (t.rentUntil and true or nil) }
end)

exports("setExpiry", function(plate, unix)
    if unix ~= nil and not math.tointeger(unix) then
        return false
    end
    return Vehicles.guarded(plate, function(row)
        local before = row.expires
        row.expires = unix
        if not Vehicles.save(row, { "expires" }) then
            row.expires = before
            return false
        end
        if before ~= unix then
            History.add(row, "expiry", { prev = before and tostring(before) or "none", detail = unix and ("until=" .. unix) or "permanent" })
        end
        Vehicles.track(row)
        notifyOwner(row.owner, "raven_garage:changed")
        return true
    end)
end)

exports("setLocks", function(plate, locks)
    return Vehicles.guarded(plate, function(row)
        local before = row.locks
        row.locks = Vehicles.lockBits(locks)
        if not Vehicles.save(row, { "locks" }) then
            row.locks = before
            return false
        end
        notifyOwner(row.owner, "raven_garage:changed")
        return true
    end)
end)

exports("getLocks", function(plate)
    local row = Vehicles.find(plate)
    if not row then
        return nil
    end
    return { give = (row.locks or 0) & Vehicles.LOCK_GIVE ~= 0, rent = (row.locks or 0) & Vehicles.LOCK_RENT ~= 0 }
end)

local PLATE_LETTERS <const> = "ABCDEFGHJKLMNPRSTUVWXYZ"

exports("newPlate", function(prefix)
    prefix = type(prefix) == "string" and prefix:upper():gsub("[^A-Z0-9]", ""):sub(1, 4) or nil
    for _ = 1, 50 do
        local head = prefix
        if not head or head == "" then
            head = ""
            for _ = 1, 3 do
                local i = math.random(1, #PLATE_LETTERS)
                head = head .. PLATE_LETTERS:sub(i, i)
            end
        end
        local digits = 8 - #head - 1
        local plate = ("%s %0" .. digits .. "d"):format(head, math.random(0, 10 ^ digits - 1))
        if not Vehicles.cached(plate) and not MySQL.scalar.await("SELECT 1 FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate }) then
            return plate
        end
    end
    return nil
end)

exports("changeVehicleAll", function(oldOwner, newOwner)
    if type(oldOwner) ~= "string" or type(newOwner) ~= "string" or oldOwner == newOwner then
        return 0
    end
    local moving = {}
    for _, db in ipairs(MySQL.query.await(SELECT .. " WHERE `owner` = ?", { oldOwner }) or {}) do
        local row = rowFrom(db)
        History.ensure(row)
        moving[#moving + 1] = row
    end
    local changed = MySQL.update.await("UPDATE `owned_vehicles` SET `owner` = ? WHERE `owner` = ?", { newOwner, oldOwner }) or 0
    if changed > 0 then
        for _, row in ipairs(moving) do
            row.owner = newOwner
            History.add(row, "owner", { other = oldOwner, reason = "all vehicles moved" })
        end
    end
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
    History.ensure(row)
    local model = row.props.model
    local before = row.props
    local modelName = type(props.model) == "string" and props.model:lower() or nil
    row.props = json.decode(json.encode(props))
    row.props.model = type(row.props.model) == "string" and joaat(row.props.model) or (row.props.model or model)
    row.props.plate = row.plate
    if not Vehicles.save(row, { "props" }) then
        row.props = before
        return false
    end
    if owner and owned[owner] then
        owned[owner][row.plate] = row
    end
    if not Vehicles.sameModel(model, row.props.model) then
        History.add(row, "model", { prev = model and math.tointeger(model) or nil, modelName = modelName })
    end
    return true
end)

exports("setGarage", function(plate, garage)
    if type(garage) ~= "string" then
        return false
    end
    return Vehicles.guarded(plate, function(row)
        Vehicles.despawn(row.plate)
        local pound = row.pound
        row.stored, row.parking, row.pound = true, garage, nil
        local saved = Vehicles.save(row, { "stored", "parking", "pound" })
        if saved and pound then
            History.add(row, "release", { prev = pound, reason = "script", detail = History.place(garage, nil, nil) })
        end
        return saved
    end)
end)

exports("impound", function(plate, reason)
    reason = type(reason) == "string" and reason or (Config.Impound and Config.Impound.reason) or "impound"
    return Vehicles.guarded(plate, function(row)
        Vehicles.despawn(row.plate)
        row.stored, row.pound = false, reason
        local saved = Vehicles.save(row, { "stored", "pound" })
        if saved then
            History.add(row, "impound", { reason = reason })
        end
        return saved
    end)
end)

function Vehicles.changePlate(oldPlate, newPlate, extra)
    newPlate = Vehicles.plate(newPlate)
    local row, owner = Vehicles.find(oldPlate)
    if not row or not newPlate or newPlate == row.plate or Vehicles.locked(row) then
        return false
    end
    if Vehicles.cached(newPlate) or MySQL.scalar.await("SELECT 1 FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { newPlate }) then
        return false
    end
    History.ensure(row)
    local old = row.plate
    local props = json.decode(json.encode(row.props))
    props.plate = newPlate
    local ok, changed = pcall(MySQL.update.await, "UPDATE `owned_vehicles` SET `plate` = ?, `vehicle` = ? WHERE `plate` = ?", { newPlate, json.encode(props), row.dbPlate or old })
    if not ok or not changed or changed < 1 then
        return false
    end
    Vehicles.despawn(old)
    if owner and owned[owner] then
        owned[owner][old] = nil
        owned[owner][newPlate] = row
        plateOwner[newPlate] = owner
    end
    plateOwner[old] = nil
    row.plate, row.dbPlate, row.props = newPlate, newPlate, props
    Timers[newPlate], Timers[old] = Timers[old], nil
    Vehicles.forget(old)
    Vehicles.forget(newPlate)
    if GetResourceState("raven_trunk") == "started" then
        pcall(exports.raven_trunk.movePlate, exports.raven_trunk, old, newPlate)
    end
    extra = type(extra) == "table" and extra or {}
    extra.prev = old
    History.add(row, "plate", extra)
    notifyOwner(owner, "raven_garage:changed")
    return true
end

exports("changePlate", function(oldPlate, newPlate)
    return Vehicles.guarded(oldPlate, function(row)
        return Vehicles.changePlate(row.plate, newPlate)
    end)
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

exports("keyOf", function(identifier, plate)
    plate = Vehicles.plate(plate)
    if type(identifier) ~= "string" or not plate then
        return nil
    end
    local row, role = Vehicles.mine(identifier, plate)
    if not row then
        return nil
    end
    return { role = role, owner = row.owner, renter = row.renter, rentUntil = row.rentUntil, expires = row.expires }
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
