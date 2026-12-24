local exported, handlers, sent, saved = {}, {}, {}, {}
local db, online, players, ready = {}, {}, {}, nil
local blobs, nextBlob = {}, 0
local added, invoked = {}, nil

Config = {
    EventRoute = { playerLoaded = "loaded", playerDropped = "dropped" },
    Hooks = { GeneratePlate = function() return "GEN 001" end },
    Impound = { reason = "police" },
    Garages = {},
    Pounds = {},
}
function GetGameTimer() return 1000 end
function GetInvokingResource() return invoked end
function GetResourceState() return "missing" end
function CreateThread() end
function AddEventHandler(name, fn)
    local before = handlers[name]
    handlers[name] = before and function(...) before(...) fn(...) end or fn
end
function TriggerClientEvent(name, target, ...) sent[#sent + 1] = { name, target, ... } end
function GetEntityType() return 2 end
function DoesEntityExist() return false end
function GetAllVehicles() return {} end
function joaat(name) return #name * 1000 end
json = {
    encode = function(t)
        nextBlob = nextBlob + 1
        local key = "blob" .. nextBlob
        local function copy(v)
            if type(v) ~= "table" then return v end
            local out = {}
            for k, x in pairs(v) do out[k] = copy(x) end
            return out
        end
        blobs[key] = copy(t)
        return key
    end,
    decode = function(key)
        local function copy(v)
            if type(v) ~= "table" then return v end
            local out = {}
            for k, x in pairs(v) do out[k] = copy(x) end
            return out
        end
        return copy(blobs[key])
    end,
}
exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })

History = {
    seed = function() end,
    nextVid = function() return 9000 + #added end,
    ensure = function(row) return row.vid end,
    place = function() return nil end,
    add = function(row, action, extra) added[#added + 1] = { plate = row.plate, action = action, extra = extra } end,
}

local COLUMNS = {
    stored = "stored", parking = "parking", pound = "pound", name = "name", props = "vehicle", owner = "owner",
    expires = "expires_at", renter = "renter", rentUntil = "rent_until", rentGarage = "rent_garage", locks = "locks",
}
local failSave = false
for name, fn in pairs({
    Ready = function(fn) ready = fn end,
    Create = function() end,
    MaxVid = function() return true, 100 end,
    TimedVehicles = function()
        local out = {}
        for _, r in pairs(db) do
            if r.expires_at or r.rent_until then out[#out + 1] = r end
        end
        return out
    end,
    VehiclesFor = function(id)
        local out = {}
        for _, r in pairs(db) do
            if r.owner == id or r.renter == id then out[#out + 1] = r end
        end
        return out
    end,
    VehiclesOwnedBy = function(owner)
        local out = {}
        for _, r in pairs(db) do
            if r.owner == owner then out[#out + 1] = r end
        end
        return out
    end,
    Vehicle = function(plate) return db[plate] end,
    VehicleOwner = function(plate) return db[plate] and db[plate].owner or nil end,
    PlateTaken = function(plate) return db[plate] ~= nil end,
    SaveVehicle = function(dbPlate, changes)
        if failSave then return false, "down" end
        saved[#saved + 1] = { dbPlate, changes }
        for _, c in ipairs(changes) do
            db[dbPlate][COLUMNS[c[1]]] = c[2]
        end
        return true
    end,
    AddVehicle = function(owner, plate, props, vtype, garage, expires, vid)
        db[plate] = {
            owner = owner, plate = plate, vehicle = props, type = vtype, stored = garage and 1 or 0, parking = garage,
            expires_at = expires, locks = 0, vid = vid,
        }
        return true
    end,
    DeleteVehicle = function(dbPlate) db[dbPlate] = nil end,
    SetOwner = function(dbPlate, newOwner, expected)
        local r = db[dbPlate]
        if r and r.owner == expected then
            r.owner = newOwner
            return true, 1
        end
        return true, 0
    end,
    MoveVehicles = function(old, new)
        local n = 0
        for _, r in pairs(db) do
            if r.owner == old then
                r.owner = new
                n = n + 1
            end
        end
        return n
    end,
    RenamePlate = function(old, new, props)
        local r = db[old]
        if not r then return true, 0 end
        db[old], db[new] = nil, r
        r.plate, r.vehicle = new, props
        return true, 1
    end,
}) do
    Config["Database" .. name] = fn
end

local function person(id, identifier)
    local p = { source = id, identifier = identifier }
    players[id] = p
    online[identifier] = p
    return p
end
Config.FrameworkPlayer = function(id) return players[id] end
Config.FrameworkPlayerByIdentifier = function(identifier) return online[identifier] end
Config.FrameworkOnline = function()
    local out = {}
    for id in pairs(players) do out[#out + 1] = id end
    table.sort(out)
    return out
end
local notified = {}
Config.FrameworkNotify = function(id, text, kind) notified[#notified + 1] = { id, text, kind } end

load_module("raven_garage/shared/domain/garage.lua")
Config.FrameworkLog = function() end
load_module("raven_lib/adapters/hooks.lua")
load_module("raven_garage/shared/domain/groups.lua")
load_module("raven_garage/server/vehicles.lua")
load_module("raven_garage/server/groups.lua")

local function row(owner, plate, extra)
    local r = {
        owner = owner, plate = plate, vehicle = json.encode({ model = 4000 }), type = "car", stored = 1, parking = "city",
        locks = 0, vid = 5,
    }
    for k, v in pairs(extra or {}) do r[k] = v end
    db[plate] = r
    return r
end

local function reset()
    db, online, players, sent, saved, added, notified = {}, {}, {}, {}, {}, {}, {}
    failSave = false
    Vehicles.unload("char1:a")
    Vehicles.unload("char1:b")
    Timers = {}
end

local function changedFor(id)
    local n = 0
    for _, e in ipairs(sent) do
        if e[1] == "raven_garage:changed" and e[2] == id then n = n + 1 end
    end
    return n
end

--@ must run first, the module is ready for good after the first database ready
test("a_player_who_joins_before_the_database_is_ready_is_loaded_later", function()
    reset()
    row("char1:a", "OWN 003")
    person(1, "char1:a")
    handlers.loaded(1)
    eq(Vehicles.isLoaded("char1:a"), false)
    ready()
    eq(Vehicles.isLoaded("char1:a"), true)
end)

test("adding_a_vehicle_stores_it_and_answers_lookups", function()
    reset()
    eq(exported.addVehicle("char1:a", "abc 123", { model = 4000 }, "car", "city"), true)
    local v = exported.getVehicle("ABC 123")
    eq(v.owner, "char1:a")
    eq(v.stored, true)
    eq(v.parking, "city")
    eq(v.type, "car")
    eq(db["ABC 123"].stored, 1)
    eq(exported.ownerOf("abc 123"), "char1:a")
    eq(added[1].action, "created")
end)

test("a_vehicle_without_a_plate_or_a_model_is_refused", function()
    reset()
    eq(exported.addVehicle("char1:a", "", { model = 1 }, "car"), false)
    eq(exported.addVehicle("char1:a", "ABC 123", {}, "car"), false)
    eq(exported.addVehicle(5, "ABC 123", { model = 1 }, "car"), false)
    eq(next(db), nil)
end)

test("a_model_name_becomes_a_hash_and_no_garage_means_out", function()
    reset()
    eq(exported.addVehicle("char1:a", "OUT 001", "blista", "car"), true)
    eq(db["OUT 001"].stored, 0)
    eq(db["OUT 001"].parking, nil)
    eq(json.decode(db["OUT 001"].vehicle).model, joaat("blista"))
end)

test("an_online_owner_sees_the_new_vehicle_and_is_told", function()
    reset()
    person(1, "char1:a")
    ready()
    eq(Vehicles.isLoaded("char1:a"), true)
    eq(exported.addVehicle("char1:a", "NEW 001", { model = 1 }, "car", "city"), true)
    eq(Vehicles.mine("char1:a", "NEW 001") ~= nil, true)
    eq(changedFor(1), 1)
end)

test("joining_loads_the_vehicles_and_leaving_drops_them", function()
    reset()
    row("char1:a", "OWN 001")
    row("char1:b", "RNT 001", { renter = "char1:a", rent_until = 5000 })
    ready()
    person(1, "char1:a")
    handlers.loaded(1)
    local list = Vehicles.list("char1:a")
    eq(list["OWN 001"] ~= nil, true)
    eq(list["RNT 001"] ~= nil, true)
    local _, role = Vehicles.mine("char1:a", "RNT 001")
    eq(role, "renter")
    handlers.dropped(1)
    eq(Vehicles.isLoaded("char1:a"), false)
end)

test("players_already_online_are_loaded_when_the_database_is_ready", function()
    reset()
    row("char1:a", "OWN 002")
    person(1, "char1:a")
    ready()
    eq(Vehicles.mine("char1:a", "OWN 002") ~= nil, true)
end)

test("changing_the_owner_moves_the_cache_and_the_row", function()
    reset()
    row("char1:a", "OWN 004")
    person(1, "char1:a")
    person(2, "char1:b")
    ready()
    eq(exported.changeOwner("OWN 004", "char1:b"), true)
    eq(db["OWN 004"].owner, "char1:b")
    eq(Vehicles.mine("char1:a", "OWN 004"), nil)
    eq(Vehicles.mine("char1:b", "OWN 004") ~= nil, true)
    eq(changedFor(1) >= 1 and changedFor(2) >= 1, true)
    eq(exported.ownerOf("OWN 004"), "char1:b")
end)

test("the_owner_must_be_the_expected_one_and_a_locked_vehicle_stays", function()
    reset()
    row("char1:a", "OWN 005")
    row("char1:a", "OWN 006", { expires_at = 5000 })
    eq(exported.changeOwner("OWN 005", "char1:b", "char1:z"), false)
    eq(db["OWN 005"].owner, "char1:a")
    eq(exported.changeOwner("OWN 006", "char1:b"), false)
    eq(db["OWN 006"].owner, "char1:a")
end)

test("a_plate_change_needs_a_free_plate_and_moves_the_row", function()
    reset()
    row("char1:a", "OLD 001")
    row("char1:a", "TAKEN 01")
    eq(exported.changePlate("OLD 001", "TAKEN 01"), false)
    eq(exported.changePlate("OLD 001", "same"), true)
    eq(db["OLD 001"], nil)
    eq(db["SAME"].owner, "char1:a")
    eq(json.decode(db["SAME"].vehicle).plate, "SAME")
    eq(exported.changePlate("SAME", "SAME"), false)
    eq(exported.changePlate("SAME", ""), false)
end)

test("removing_a_vehicle_deletes_it_and_tells_the_owner", function()
    reset()
    row("char1:a", "DEL 001")
    person(1, "char1:a")
    ready()
    eq(exported.removeVehicle("DEL 001"), true)
    eq(db["DEL 001"], nil)
    eq(Vehicles.mine("char1:a", "DEL 001"), nil)
    eq(changedFor(1) >= 1, true)
    eq(exported.removeVehicle("DEL 001"), false)
    eq(added[#added].action, "removed")
end)

test("impounding_and_setting_a_garage_write_nulls_where_the_field_is_empty", function()
    reset()
    row("char1:a", "POU 001")
    eq(exported.impound("POU 001", "tow"), true)
    eq(db["POU 001"].stored, 0)
    eq(db["POU 001"].pound, "tow")
    eq(exported.setGarage("POU 001", "harbor"), true)
    eq(db["POU 001"].stored, 1)
    eq(db["POU 001"].parking, "harbor")
    eq(db["POU 001"].pound, nil)
    local last = saved[#saved][2]
    eq(last[3][1], "pound")
    eq(last[3][2], nil)
    eq(exported.setGarage("POU 001", 5), false)
end)

test("a_failed_save_leaves_the_row_as_it_was", function()
    reset()
    row("char1:a", "FAIL 001")
    failSave = true
    eq(exported.impound("FAIL 001", "tow"), false)
    eq(exported.getVehicle("FAIL 001").pound, nil)
    eq(exported.setLocks("FAIL 001", { give = true }), false)
    eq(exported.getLocks("FAIL 001").give, false)
end)

test("locks_and_expiry_are_stored_and_read_back", function()
    reset()
    row("char1:a", "LCK 001")
    eq(exported.setLocks("LCK 001", { give = true, rent = true }), true)
    eq(db["LCK 001"].locks, 3)
    eq(exported.getLocks("LCK 001").rent, true)
    eq(exported.setExpiry("LCK 001", "soon"), false)
    eq(exported.setExpiry("LCK 001", 99999), true)
    eq(exported.expiryOf("LCK 001").expires, 99999)
    eq(exported.setExpiry("LCK 001", nil), true)
    eq(exported.expiryOf("LCK 001"), nil)
    eq(db["LCK 001"].expires_at, nil)
end)

test("moving_every_vehicle_reports_how_many_moved", function()
    reset()
    row("char1:a", "ALL 001")
    row("char1:a", "ALL 002")
    row("char1:b", "ALL 003")
    eq(exported.changeVehicleAll("char1:a", "char1:b"), 2)
    eq(db["ALL 001"].owner, "char1:b")
    eq(exported.changeVehicleAll("char1:b", "char1:b"), 0)
    eq(exported.changeVehicleAll(5, "char1:b"), 0)
end)

test("a_car_someone_rents_right_now_gets_its_new_owner_too", function()
    reset()
    row("char1:a", "RNT 001")
    db["RNT 001"].renter, db["RNT 001"].rent_until = "char1:r", 99999
    Vehicles.load("char1:r")
    eq(Vehicles.cached("RNT 001").owner, "char1:a")
    eq(exported.changeVehicleAll("char1:a", "char1:b"), 1)
    eq(Vehicles.cached("RNT 001").owner, "char1:b")
end)

test("a_key_is_only_given_for_a_vehicle_the_player_holds", function()
    reset()
    row("char1:a", "KEY 001")
    person(1, "char1:a")
    ready()
    eq(exported.keyOf("char1:a", "KEY 001").role, "owner")
    eq(exported.keyOf("char1:b", "KEY 001"), nil)
    eq(exported.keyOf(5, "KEY 001"), nil)
end)

test("a_new_plate_comes_from_the_hook_and_must_be_unused", function()
    reset()
    eq(exported.newPlate(), "GEN 001")
    row("char1:a", "GEN 001")
    person(1, "char1:a")
    ready()
    eq(exported.newPlate(), nil)
    Config.Hooks.GeneratePlate = function() error("core down") end
    eq(exported.newPlate(), nil)
    Config.Hooks.GeneratePlate = function() return "GEN 002" end
    eq(exported.newPlate(), "GEN 002")
end)

test("say_reaches_only_an_online_character", function()
    reset()
    person(7, "char1:a")
    Vehicles.say("char1:a", "hello", "success")
    Vehicles.say("char1:b", "nobody", "success")
    Vehicles.say(nil, "nobody", "success")
    eq(#notified, 1)
    eq(notified[1][1], 7)
    eq(notified[1][2], "hello")
    eq(notified[1][3], "success")
end)
