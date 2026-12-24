local Rules = GarageRules

Vehicles = { busy = {} }
Spawned = {}

local issued = {}
local found = {}
local upper, find = string.upper, string.find

local owned = {}
local plateOwner = {}
local rented = {}
local plateRenter = {}
local grouped = {}
local plateGroup = {}
--@ Counts every vehicle that goes into a group or leaves it
local turns = 0
Timers = {}
local lookups = {}
local LOOKUP_TTL <const> = 60000
local ready = false

local function u32(n)
    return math.tointeger(n) and (n & 0xFFFFFFFF) or n
end

Vehicles.plate = Rules.plate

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

--@ Whether there are groups with vehicles, see config.groups.server.lua. Without them the columns of a group are not looked at
Vehicles.groups = (Config.Groups or {}).enabled ~= false and RavenHooks.ask("HasGroups", false) == true
if Vehicles.groups and not (Config.DatabaseGroupVehicles and Config.DatabaseVehiclesOfGroup and Config.DatabaseSetGroup) then
    Vehicles.groups = false
    Console.warning("groups", "config/config.database.lua is from before 3.4.0, so vehicles of gangs are off. The changelog says what to copy")
end

local function rowFrom(db)
    local group = Vehicles.groups and db.group_id or nil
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
        group = group,
        groupBy = group and db.group_by or nil,
        holder = group and db.holder or nil,
        holderName = group and db.holder_name or nil,
        holderAt = group and tonumber(db.holder_at) or nil,
        holderLast = group and db.holder_last or nil,
    }
end

Vehicles.LOCK_GIVE = Rules.LOCK_GIVE
Vehicles.LOCK_RENT = Rules.LOCK_RENT
Vehicles.lockBits = Rules.lockBits

function Vehicles.cached(plate)
    local owner = plateOwner[plate]
    if owner and owned[owner] and owned[owner][plate] then
        return owned[owner][plate]
    end
    local renter = plateRenter[plate]
    if renter and rented[renter] and rented[renter][plate] then
        return rented[renter][plate]
    end
    local group = plateGroup[plate]
    return group and grouped[group] and grouped[group][plate] or nil
end

--@ The vehicles of a group. The same row as the one of an owner who is here
function Vehicles.loadGroup(group)
    if grouped[group] then
        return grouped[group]
    end
    local rows, turn
    repeat
        turn = turns
        rows = Config.DatabaseVehiclesOfGroup(group)
        --@ Somebody else asked for it at the same time
        if grouped[group] then
            return grouped[group]
        end
    until turn == turns
    local list = {}
    for i = 1, #rows do
        local fresh = rowFrom(rows[i])
        local row = Vehicles.cached(fresh.plate) or fresh
        if row.group == group then
            list[row.plate], plateGroup[row.plate] = row, group
        end
    end
    grouped[group] = list
    return list
end

function Vehicles.unloadGroup(group)
    for plate in pairs(grouped[group] or {}) do
        plateGroup[plate] = nil
    end
    grouped[group] = nil
end

--@ Only in memory, server/groups.lua saves it
function Vehicles.setGroup(row, group)
    local old = row.group
    turns = turns + 1
    if old and grouped[old] then
        grouped[old][row.plate] = nil
    end
    plateGroup[row.plate] = nil
    row.group = group
    if group and grouped[group] then
        grouped[group][row.plate], plateGroup[row.plate] = row, group
    end
end

function Vehicles.setOwner(row, owner)
    local old = row.owner
    if old and owned[old] then
        owned[old][row.plate] = nil
    end
    plateOwner[row.plate] = nil
    row.owner = owner
    if owned[owner] then
        owned[owner][row.plate] = row
        plateOwner[row.plate] = owner
    end
end

function Vehicles.track(row)
    if row.expires or row.rentUntil then
        Timers[row.plate] = { expires = row.expires, rentUntil = row.rentUntil }
    else
        Timers[row.plate] = nil
    end
end

function Vehicles.load(identifier)
    --@ The start loads everybody who is here
    if not ready then
        return {}
    end
    local rows, turn
    repeat
        turn = turns
        rows = Config.DatabaseVehiclesFor(identifier)
    until turn == turns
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
    local db = Config.DatabaseVehicle(plate)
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
    local owner = Config.DatabaseVehicleOwner(plate)
    lookups[plate] = { owner = owner or false, at = now }
    return owner
end

function Vehicles.forget(plate)
    lookups[plate] = nil
    if GetResourceState("raven_trunk") == "started" then
        exports.raven_trunk:forgetOwner(plate)
    end
end

function Vehicles.save(row, fields)
    local changes = {}
    for i, key in ipairs(fields) do
        local value = row[key]
        if key == "props" then
            value = json.encode(row.props)
        elseif key == "stored" then
            value = row.stored and 1 or 0
        end
        changes[i] = { key, value }
    end
    local ok, err = Config.DatabaseSaveVehicle(row.dbPlate or row.plate, changes)
    if not ok then
        Console.each("error", "vehicles", "could not save %s: %s", row.plate, tostring(err))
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
        group = row.group,
        holder = row.holder,
    }
end

local function notifyOwner(owner, event, ...)
    local player = owner and Config.FrameworkPlayerByIdentifier(owner)
    if player then
        TriggerClientEvent(event, player.source, ...)
    end
end

Vehicles.tell = notifyOwner

---Shows a message to a character when they are online. key is a key of config.locale.lua, the rest fills its %s
function Vehicles.say(identifier, key, kind, ...)
    local player = identifier and Config.FrameworkPlayerByIdentifier(identifier)
    if player then
        Config.FrameworkNotify(player.source, key, kind or "info", ...)
    end
end

function ExpireDate(unix)
    return os.date("%d/%m/%Y %H:%M", math.floor(unix))
end

Config.DatabaseReady(function()
    Config.DatabaseCreate()
    local okVid, maxVid = Config.DatabaseMaxVid()
    if okVid then
        History.seed(maxVid)
    end
    local timed = Config.DatabaseTimedVehicles()
    for i = 1, #timed do
        local plate = Vehicles.plate(timed[i].plate)
        if plate then
            Timers[plate] = { expires = tonumber(timed[i].expires_at), rentUntil = tonumber(timed[i].rent_until) }
        end
    end
    local together = Vehicles.groups and Config.DatabaseGroupVehicles() or {}
    ready = true
    Groups.start(together)
    Console.loaded(#Config.Garages, "garages")
    Console.loaded(#Config.Pounds, "pounds")
    Console.loaded(#timed, "vehicles with a time")
    if Vehicles.groups then
        Console.loaded(#together, "vehicles of groups")
    end
    for _, playerId in ipairs(Config.FrameworkOnline()) do
        local player = Config.FrameworkPlayer(playerId, "identifier")
        if player then
            Vehicles.load(player.identifier)
        end
    end
end)

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId)
    local player = ready and Config.FrameworkPlayer(playerId, "identifier")
    if player then
        Vehicles.load(player.identifier)
    end
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    local player = Config.FrameworkPlayer(playerId, "identifier")
    if player then
        Vehicles.unload(player.identifier)
        Groups.unlook(player.identifier)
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
    if not Config.FrameworkPlayerByIdentifier(identifier) then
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

    local ok = Config.DatabaseAddVehicle(owner, plate, json.encode(props), vtype, stored and garage or nil, expires, vid)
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
    Config.DatabaseDeleteVehicle(row.dbPlate or row.plate)
    History.add(row, "removed", type(why) == "table" and why or { reason = why })
    if owner and owned[owner] then
        owned[owner][row.plate] = nil
    end
    local renter = row.renter
    Vehicles.setRenter(row, nil)
    plateOwner[row.plate] = nil
    Timers[row.plate] = nil
    local group = row.group
    Vehicles.setGroup(row, nil)
    Groups.gone(row, group)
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
        Console.error("vehicles", "working on %s failed: %s", key, tostring(result))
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
    return row ~= nil and (row.expires ~= nil or row.renter ~= nil or row.group ~= nil)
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
    local ok, changed = Config.DatabaseSetOwner(row.dbPlate or row.plate, newOwner, row.owner)
    if not ok or not changed or changed < 1 then
        return false
    end
    local before = row.owner
    Vehicles.setOwner(row, newOwner)
    extra = type(extra) == "table" and extra or {}
    extra.other = before
    History.add(row, "owner", extra)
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
        --@ Nobody would be told when a vehicle of a group is gone
        if unix and row.group and row.owner == row.group then
            return false
        end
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

exports("newPlate", function(letters)
    for _ = 1, 5 do
        local ok, plate = pcall(Config.Hooks.GeneratePlate, letters)
        if not ok or type(plate) ~= "string" then
            return nil
        end
        if not Vehicles.cached(plate) and not Config.DatabasePlateTaken(plate) then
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
    for _, db in ipairs(Config.DatabaseVehiclesOwnedBy(oldOwner)) do
        local row = rowFrom(db)
        History.ensure(row)
        moving[#moving + 1] = row
    end
    local changed = Config.DatabaseMoveVehicles(oldOwner, newOwner)
    if changed > 0 then
        for _, row in ipairs(moving) do
            row.owner = newOwner
            --@ A renter who is online holds the same car
            local live = Vehicles.cached(row.plate)
            if live then
                live.owner = newOwner
            end
            Groups.mark(live or row)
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
    CreateThread(function()
        Groups.check(newOwner)
    end)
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
        if saved then
            Groups.drop(row)
        end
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
            Groups.drop(row, "pound", { reason = reason })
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
    if Vehicles.cached(newPlate) or Config.DatabasePlateTaken(newPlate) then
        return false
    end
    History.ensure(row)
    local old = row.plate
    local props = json.decode(json.encode(row.props))
    props.plate = newPlate
    local ok, changed = Config.DatabaseRenamePlate(row.dbPlate or old, newPlate, json.encode(props))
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
    local shared = Groups.keyOf(identifier, plate)
    if shared ~= false then
        return shared
    end
    local row, role = Vehicles.mine(identifier, plate)
    if not row then
        return nil
    end
    return { role = role, owner = row.owner, renter = row.renter, rentUntil = row.rentUntil, expires = row.expires }
end)

exports("reload", function(identifier)
    if Config.FrameworkPlayerByIdentifier(identifier) then
        Vehicles.load(identifier)
        notifyOwner(identifier, "raven_garage:changed")
    end
end)

exports("GarageFlushAllNow", function()
    return 0
end)
