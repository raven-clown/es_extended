local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

local function vec(x, y, z, w)
    local v = setmetatable({ x = x, y = y, z = z, w = w }, V)
    v.xyz = v
    return v
end

local world, db, call, people, members, rights
local HWK <const> = { id = "gang:1", name = "Hawks", tag = "HWK", type = "gang" }

local function person(id, identifier, name)
    people[id] = {
        source = id, identifier = identifier, job = { name = "none", grade = 0 },
        name = function() return name end,
        leaving = function() return false end,
        money = function() return 10000 end,
        removeMoney = function() return true end,
        addMoney = function() return true end,
        count = function() return 0 end,
    }
    world.at[id] = vec(0.0, 0.0, 0.0)
end

local function car(plate, owner, extra)
    db[plate] = { plate = plate, owner = owner, vehicle = "7", type = "car", stored = 1, parking = "city", locks = 0, vid = 1 }
    for key, value in pairs(extra or {}) do
        db[plate][key] = value
    end
end

local COLUMNS <const> = {
    props = "vehicle", stored = "stored", parking = "parking", pound = "pound", name = "name", owner = "owner", expires = "expires_at",
    renter = "renter", rentUntil = "rent_until", rentGarage = "rent_garage", locks = "locks",
    holder = "holder", holderName = "holder_name", holderAt = "holder_at", holderLast = "holder_last",
}

local function rows(wanted)
    local out = {}
    for _, row in pairs(db) do
        if wanted(row) then
            out[#out + 1] = row
        end
    end
    return out
end

---@param before function|nil Fills the database before the garage starts
---@param set function|nil Changes the config
local function load(before, set)
    world = { time = 100000, handlers = {}, sent = {}, events = {}, at = {}, alive = {}, seats = {}, forgot = {}, empty = true, next = 900, trunk = "started", gang = "started" }
    db, call, people, rights = {}, {}, {}, {}
    members = { ["char:1"] = { HWK }, ["char:2"] = { HWK } }

    vector3, vector4 = vec, vec
    os.time = function() return 1000000 end
    GetGameTimer = function() return world.time end
    GetConvar = function(_, fallback) return fallback end
    GetInvokingResource = function() return "raven_gangsystem" end
    GetResourceState = function(name)
        return name == "raven_trunk" and world.trunk or name == "raven_gangsystem" and world.gang or "missing"
    end
    CreateThread = function() end
    Wait = function() end
    joaat = function() return 7 end
    AddEventHandler = function(name, fn)
        local old = world.handlers[name]
        world.handlers[name] = old and function(...) old(...) fn(...) end or fn
    end
    RegisterNetEvent = function(name, fn) if fn then AddEventHandler(name, fn) end end
    TriggerEvent = function(name, ...) world.events[#world.events + 1] = { name, ... } end
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    GetPlayerPed = function(id) return people[id] and id or 0 end
    GetPlayerName = function() return "x" end
    GetEntityCoords = function(entity) return world.at[entity] end
    GetVehiclePedIsIn = function() return 0 end
    GetPedInVehicleSeat = function(entity) return world.seats[entity] or 0 end
    IsPedAPlayer = function() return true end
    GetAllVehicles = function()
        local out = {}
        for entity in pairs(world.alive) do
            out[#out + 1] = entity
        end
        return out
    end
    DoesEntityExist = function(entity) return world.alive[entity] ~= nil end
    NetworkGetEntityFromNetworkId = function(id) return id end
    GetEntityType = function() return 2 end
    GetVehicleType = function() return "automobile" end
    GetEntityModel = function() return 7 end
    GetVehicleNumberPlateText = function(entity) return world.alive[entity] end
    GetVehicleBodyHealth = function() return 500.0 end
    GetVehicleEngineHealth, GetVehiclePetrolTankHealth = GetVehicleBodyHealth, GetVehicleBodyHealth
    GetVehicleDirtLevel = function() return 0.0 end
    DeleteEntity = function(entity) world.alive[entity] = nil end
    TaskWarpPedIntoVehicle = function(ped, entity) world.seats[entity] = ped end
    Entity = function() return { state = { set = function() end } } end
    json = { encode = function() return "7" end, decode = function() return { model = 7, issued = true } end }

    local others = {
        raven_core = { getSharedObject = function() return {} end, isItemGuarded = function() return false end },
        raven_trunk = {
            isEmpty = function() return world.empty end,
            forgetOwner = function(_, plate) world.forgot[#world.forgot + 1] = plate end,
            usage = function() return {} end, getLink = function() end, link = function(_, _, plate) world.linked = plate end,
        },
        raven_gangsystem = {
            getCarGangs = function(_, identifier)
                local out = {}
                for i, gang in ipairs(members[identifier] or {}) do
                    out[i] = { id = tonumber(gang.id:match("%d+")), name = gang.name, tag = gang.tag, type = gang.type }
                end
                return out
            end,
            mayTakeCar = function(_, gang, identifier, plate)
                eq(gang, 1)
                return rights[identifier .. plate] ~= false
            end,
        },
    }
    exports = setmetatable(others, { __call = function(_, name, fn) call[name] = fn end })

    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/row.lua",
        "raven_garage/shared/domain/wire.lua", "raven_garage/shared/domain/groups.lua", "raven_garage/config/config.general.lua",
        "raven_garage/config/config.locale.lua", "raven_garage/config/config.events.lua", "raven_garage/shared/domain/garage.lua",
        "raven_garage/config/functions/config.framework.server.lua", "raven_garage/config/functions/config.functions.server.lua",
        "raven_garage/config/functions/config.groups.server.lua", "raven_garage/server/rent_rules.lua",
    }) do
        load_module(path)
    end
    local spawns, points = { vec(50.0, 0.0, 0.0, 0.0) }, { { coords = vec(0.0, 0.0, 0.0), radius = 2.0 } }
    Config.Garages = {
        { name = "city", label = "City", type = "car", options = { spawn = 100, repair = 50, trunk = true, rename = true }, points = points, spawns = spawns },
        { name = "den", label = "Den", type = "car", groups = { "HWK" }, options = { spawn = 0 }, points = points, spawns = spawns },
    }
    Config.Pounds = { { name = "pound", label = "Pound", type = "car", price = 300, points = points, spawns = spawns } }
    Config.Stores = { { garage = "city", type = "car", coords = vec(50.0, 0.0, 0.0), radius = 4.0, link = true, deleteUnowned = true } }
    Config.FrameworkPlayer = function(id) return people[id] end
    Config.FrameworkPlayerByIdentifier = function(identifier)
        for _, one in pairs(people) do
            if one.identifier == identifier then
                return one
            end
        end
    end
    Config.FrameworkOnline = function()
        local out = {}
        for id in pairs(people) do
            out[#out + 1] = id
        end
        return out
    end
    Config.FrameworkLog = function() end
    Config.FrameworkMoneyText = tostring
    Config.FrameworkSpawnVehicle = function(_, at)
        world.next = world.next + 1
        world.alive[world.next], world.at[world.next] = world.fresh, at
        return world.next
    end
    Config.DatabaseCreate = function() end
    Config.DatabaseMaxVid = function() return true, 1 end
    Config.DatabaseTimedVehicles = function() return {} end
    Config.DatabaseGroupVehicles = function() return rows(function(row) return row.group_id end) end
    Config.DatabaseVehiclesOfGroup = function(group) return rows(function(row) return row.group_id == group end) end
    Config.DatabaseVehiclesFor = function(id) return rows(function(row) return row.owner == id or row.renter == id end) end
    Config.DatabaseVehicle = function(plate) return db[plate] end
    Config.DatabaseVehicleOwner = function(plate) return db[plate] and db[plate].owner end
    Config.DatabaseDeleteVehicle = function(plate) db[plate] = nil end
    Config.DatabaseSaveVehicle = function(plate, changes)
        if world.down then
            return false, "down"
        end
        for _, change in ipairs(changes) do
            db[plate][COLUMNS[change[1]]] = change[2]
        end
        return true
    end
    Config.DatabaseSetGroup = function(plate, owner, group, newOwner, newGroup, by)
        local row = db[plate]
        if world.down or row.owner ~= owner or row.group_id ~= group then
            return false
        end
        row.owner, row.group_id, row.group_by, row.holder, row.holder_name, row.holder_at, row.holder_last = newOwner, newGroup, by, nil, nil, nil, nil
        return true
    end
    local start
    Config.DatabaseReady = function(fn) start = fn end

    History = { add = function() end, place = function() end, ensure = function() end, seed = function() end }
    Rentals = { finish = function() end, nameOf = tostring, offer = function() end }
    Watch = nil
    if set then
        set()
    end
    load_module("raven_garage/server/vehicles.lua")
    load_module("raven_garage/server/groups.lua")
    Expiry = { isShell = function(row) return row.expires ~= nil and row.expires <= os.time() end }
    load_module("raven_garage/server/main.lua")

    person(1, "char:1", "Anan")
    person(2, "char:2", "Boon")
    person(3, "char:3", "Chai")
    car("OWN 111", "char:1")
    car("GNG 111", "gang:1", { group_id = "gang:1", group_by = "Anan" })
    if before then
        before()
    end
    CreateThread = function(fn) fn() end
    start()
end

local function fire(id, name, ...)
    source = id
    world.time = world.time + 5000
    world.handlers["raven_garage:" .. name](...)
end

local function said()
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_garage:notify" then
            out[#out + 1] = select(3, RavenNotice.new(Config.Locale).read(table.unpack(s, 3)))
        end
    end
    world.sent = {}
    return out
end

local function take(id, plate, index)
    world.fresh = plate
    fire(id, "open", "garage", index or 1, 1)
    fire(id, "action", "spawn", plate)
    return world.next
end

local function park(id, entity)
    world.seats[entity], world.at[id] = id, vec(50.0, 0.0, 0.0)
    fire(id, "store", 1, entity, {})
    world.at[id] = vec(0.0, 0.0, 0.0)
end

local function shown(id, kind)
    world.sent = {}
    fire(id, "open", kind or "garage", 1, 1)
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_garage:opened" then
            for _, v in ipairs(GarageWire.vehicle.unpackAll(s[5])) do
                out[v.plate] = v
            end
        end
    end
    world.sent = {}
    return out
end

local function heard()
    local out = {}
    for _, e in ipairs(world.events) do
        if e[1] == "raven_garage:group" then
            out[#out + 1] = e[2] .. " " .. e[3].plate
        end
    end
    return out
end

local function key(identifier, plate)
    local one = call.keyOf(identifier, plate)
    return one and one.role or nil
end

test("a_member_takes_a_vehicle_of_the_group_and_only_they_hold_it", function()
    load()
    eq({ key("char:1", "GNG 111"), call.keyHolder("GNG 111") }, { nil, "gang:1" })
    world.forgot = {}
    take(1, "GNG 111")
    eq({ key("char:1", "GNG 111"), key("char:2", "GNG 111"), call.keyHolder("GNG 111") }, { "holder", nil, "char:1" })
    eq({ db["GNG 111"].holder, db["GNG 111"].holder_name, db["GNG 111"].stored }, { "char:1", "Anan", 0 })
    eq(world.forgot, { "GNG 111" })
    eq(heard(), { "out GNG 111" })
end)

test("somebody_outside_the_group_does_not_see_or_take_it", function()
    load()
    eq(shown(3)["GNG 111"], nil)
    take(3, "GNG 111")
    eq({ said(), db["GNG 111"].stored }, { { "not_owner" }, 1 })
end)

test("the_right_moves_when_somebody_else_takes_it_out", function()
    load()
    local entity = take(1, "GNG 111")
    world.alive[entity] = nil
    fire(2, "open", "pound", 1, 1)
    fire(2, "action", "retrieve", "GNG 111")
    eq({ key("char:1", "GNG 111"), key("char:2", "GNG 111") }, { nil, "holder" })
    eq({ db["GNG 111"].holder, db["GNG 111"].holder_last }, { "char:2", "Anan" })
end)

test("the_pound_does_not_take_it_from_who_has_it_right_now", function()
    load()
    take(1, "GNG 111")
    eq({ shown(2, "pound")["GNG 111"].no, shown(2, "pound")["GNG 111"].with }, { "held", "Anan" })
    fire(2, "action", "retrieve", "GNG 111")
    eq({ said(), db["GNG 111"].holder }, { { "group_held" }, "char:1" })
    people[1], world.seats, world.at[world.next] = nil, {}, vec(90.0, 0.0, 0.0)
    fire(2, "action", "retrieve", "GNG 111")
    eq(db["GNG 111"].holder, "char:2")
end)

test("parking_ends_the_right_and_does_not_link_the_trunk", function()
    load()
    park(1, take(1, "GNG 111"))
    eq({ db["GNG 111"].stored, db["GNG 111"].holder, db["GNG 111"].holder_last, world.linked }, { 1, nil, "Anan", nil })
    eq({ key("char:1", "GNG 111"), call.keyHolder("GNG 111") }, { nil, "gang:1" })
    eq(heard(), { "out GNG 111", "in GNG 111" })
end)

test("a_save_that_fails_leaves_the_vehicle_with_its_holder", function()
    load()
    local entity = take(1, "GNG 111")
    world.down = true
    park(1, entity)
    eq({ key("char:1", "GNG 111"), call.keyHolder("GNG 111"), db["GNG 111"].stored }, { "holder", "char:1", 0 })
end)

test("somebody_who_leaves_while_it_comes_out_does_not_keep_it", function()
    load()
    local save = Vehicles.save
    Vehicles.save = function(...)
        members["char:1"] = {}
        return save(...)
    end
    take(1, "GNG 111")
    Vehicles.save = save
    eq({ call.keyHolder("GNG 111"), db["GNG 111"].holder }, { "gang:1", nil })
    eq(heard(), { "out GNG 111", "drop GNG 111" })
end)

test("who_lent_a_vehicle_takes_it_out_without_the_right", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    rights["char:1OWN 111"], rights["char:2OWN 111"] = false, false
    take(2, "OWN 111")
    eq({ said(), call.keyHolder("OWN 111") }, { { "group_no_right" }, "gang:1" })
    take(1, "OWN 111")
    eq(call.keyHolder("OWN 111"), "char:1")
end)

test("a_group_that_is_gone_gives_back_what_is_outside", function()
    load()
    take(1, "GNG 111")
    eq({ call.groupBack("GNG 111", "gang:1", "char:2", {}) }, { false, Config.Locale.not_stored })
    eq({ call.groupsReady(), call.groupBack("GNG 111", "gang:1", "char:2", { force = true }) }, { true, true })
    eq({ db["GNG 111"].owner, db["GNG 111"].group_id, db["GNG 111"].stored, call.keyHolder("GNG 111") }, { "char:2", nil, 0, nil })
end)

test("a_member_without_the_right_sees_it_but_can_not_take_it", function()
    load()
    rights["char:2GNG 111"] = false
    eq(shown(2)["GNG 111"].no, "right")
    take(2, "GNG 111")
    eq({ said(), db["GNG 111"].stored }, { { "group_no_right" }, 1 })
end)

test("nobody_opens_the_trunk_or_renames_it_from_the_window", function()
    load()
    fire(1, "open", "garage", 1, 1)
    world.sent = {}
    fire(1, "action", "trunk", "GNG 111")
    fire(1, "action", "rename", "GNG 111", "Mine")
    eq({ said(), db["GNG 111"].name }, { { "group_cannot", "group_cannot" }, nil })
end)

test("a_lent_vehicle_stays_with_its_owner_who_has_no_key_for_it", function()
    load()
    Vehicles.load("char:1")
    eq({ key("char:1", "OWN 111"), call.groupPut("OWN 111", "gang:1", "char:1", { name = "Anan" }) }, { "owner", true })
    eq({ db["OWN 111"].owner, db["OWN 111"].group_id, db["OWN 111"].group_by }, { "char:1", "gang:1", "Anan" })
    eq({ key("char:1", "OWN 111"), call.ownerOf("OWN 111") }, { nil, "char:1" })
    local card = shown(1)["OWN 111"]
    eq({ card.role, card.group, card.lent }, { "group", "HWK", "Anan" })
    take(2, "OWN 111")
    eq({ key("char:1", "OWN 111"), key("char:2", "OWN 111") }, { nil, "holder" })
end)

test("the_owner_takes_a_lent_vehicle_back_while_it_is_out", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    local entity = take(2, "OWN 111")
    eq(call.groupBack("OWN 111", "gang:1", nil, { reason = "taken" }), true)
    eq({ key("char:1", "OWN 111"), key("char:2", "OWN 111"), db["OWN 111"].group_id, db["OWN 111"].holder }, { "owner", nil, nil, nil })
    eq({ world.alive[entity], call.groupOf("OWN 111") }, { "OWN 111", nil })
end)

test("a_given_vehicle_belongs_to_the_group_and_leaves_it_from_a_garage", function()
    load()
    Vehicles.load("char:1")
    eq(call.groupPut("OWN 111", "gang:1", "char:1", { give = true, name = "Anan" }), true)
    eq({ db["OWN 111"].owner, next(Vehicles.list("char:1")) }, { "gang:1", nil })
    take(1, "OWN 111")
    eq({ call.groupBack("OWN 111", "gang:1", "char:2", {}) }, { false, Config.Locale.not_stored })
    park(1, world.next)
    eq(call.groupBack("OWN 111", "gang:1", "char:2", {}), true)
    eq({ db["OWN 111"].owner, db["OWN 111"].group_id }, { "char:2", nil })
end)

test("what_can_not_go_into_a_group", function()
    load(function()
        car("RNT 111", "char:1", { renter = "char:3", rent_until = 2000000 })
        car("EXP 111", "char:1", { expires_at = 2000000 })
        car("LCK 111", "char:1", { locks = 1 })
        car("OUT 111", "char:1", { stored = 0 })
    end)
    local function why(plate, give)
        local done, text = call.groupPut(plate, "gang:1", "char:1", { give = give })
        return done or text
    end
    local L = Config.Locale
    eq(why("RNT 111"), L.rented_out:format(ExpireDate(1000000)))
    eq({ why("EXP 111", true), why("LCK 111", true), why("OUT 111") }, { L.expiring_group, L.group_blocked, L.not_stored })
    eq({ why("GNG 111"), why("EXP 111"), why("LCK 111") }, { L.not_owner, true, true })
    world.empty = false
    eq(why("OWN 111"), L.group_trunk)
    Config.Groups.emptyFirst = false
    eq(why("OWN 111"), true)
end)

test("a_vehicle_with_a_group_is_not_given_sold_or_rented", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    local row = Vehicles.find("OWN 111")
    eq({ RentRules.canGive(row, "char:1", Config.Transfer, 1000000) }, { false, "in_group" })
    eq({ RentRules.validate(row, "char:1", nil, 1, 1, Config.Rent, 1000000) }, { false, "in_group" })
    eq({ call.changeOwner("OWN 111", "char:3"), call.changePlate("OWN 111", "NEW 111") }, { false, false })
    eq({ call.setExpiry("GNG 111", 2000000), call.setExpiry("OWN 111", 2000000) }, { false, true })
end)

test("leaving_brings_the_lent_ones_home_and_ends_the_right", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    take(1, "GNG 111")
    members["char:1"] = {}
    world.handlers["raven_gangsystem:left"]({ id = 1 }, "char:1")
    eq({ db["OWN 111"].group_id, key("char:1", "OWN 111") }, { nil, "owner" })
    eq({ key("char:1", "GNG 111"), call.keyHolder("GNG 111"), db["GNG 111"].holder, db["GNG 111"].stored }, { nil, "gang:1", nil, 0 })
end)

test("members_who_left_while_the_garage_was_off_are_found_at_the_start", function()
    load(function()
        car("LNT 111", "char:3", { group_id = "gang:1" })
        db["GNG 111"].holder, db["GNG 111"].stored = "char:3", 0
    end)
    eq({ db["LNT 111"].group_id, db["GNG 111"].holder, db["LNT 111"].owner }, { nil, nil, "char:3" })
end)

test("the_right_is_still_there_after_a_restart", function()
    load(function()
        db["GNG 111"].holder, db["GNG 111"].stored = "char:1", 0
    end)
    eq({ key("char:1", "GNG 111"), key("char:2", "GNG 111") }, { "holder", nil })
end)

test("while_nobody_knows_the_gangs_a_lent_vehicle_stays_where_it_is", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    world.gang = "stopped"
    eq({ shown(1)["OWN 111"].no, shown(1)["GNG 111"] }, { "away", nil })
    take(1, "OWN 111")
    eq({ said(), db["OWN 111"].group_id, db["OWN 111"].stored }, { { "group_away" }, "gang:1", 1 })
end)

test("without_groups_a_lent_vehicle_is_one_like_any_other", function()
    load(function()
        car("LNT 111", "char:1", { group_id = "gang:1" })
    end, function()
        Config.Groups.enabled = false
    end)
    eq({ key("char:1", "LNT 111"), call.groupOf("LNT 111"), shown(1)["GNG 111"] }, { "owner", nil, nil })
    eq({ call.groupPut("OWN 111", "gang:1", "char:1", {}) }, { false, Config.Locale.group_away })
end)

test("a_garage_for_one_group_is_closed_to_everybody_else", function()
    load()
    fire(3, "open", "garage", 2, 1)
    eq(said(), { "no_access" })
    take(1, "GNG 111", 2)
    eq(said(), { "not_here" })
    eq({ GroupRules.opens(true, {}), GroupRules.opens({ "gang" }, { HWK }), GroupRules.opens({ "gang:1" }, { HWK }), GroupRules.opens({ "mc" }, { HWK }) },
        { false, true, true, false })
end)

test("an_impound_ends_the_right", function()
    load()
    take(1, "GNG 111")
    eq({ call.impound("GNG 111", "police"), db["GNG 111"].holder, db["GNG 111"].pound }, { true, nil, "police" })
    eq(heard(), { "out GNG 111", "pound GNG 111" })
end)

test("a_vehicle_that_is_removed_leaves_the_group", function()
    load()
    eq({ call.groupCount("gang:1"), call.removeVehicle("GNG 111"), call.groupCount("gang:1"), call.groupOf("GNG 111") }, { 1, true, 0, nil })
    eq(heard(), { "gone GNG 111" })
end)

test("a_vehicle_asked_for_while_the_garage_starts_keeps_its_group", function()
    load(function()
        car("LNT 111", "char:1", { group_id = "gang:1" })
        eq({ #call.getVehicles("char:1"), Vehicles.isLoaded("char:1") }, { 0, false })
    end)
    eq({ #call.groupVehicles("gang:1"), shown(2)["LNT 111"] ~= nil }, { 2, true })
    eq({ call.changeOwner("LNT 111", "char:3"), call.groupBack("LNT 111", "gang:1", "char:1", {}) }, { false, true })
end)

test("a_lent_vehicle_goes_home_later_when_the_database_was_away", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    take(1, "GNG 111")
    local waiting = {}
    CreateThread = function(fn) waiting[#waiting + 1] = fn end
    world.down, members["char:1"] = true, {}
    world.handlers["raven_gangsystem:left"]({ id = 1 }, "char:1")
    world.handlers["raven_gangsystem:left"]({ id = 1 }, "char:1")
    eq({ db["OWN 111"].group_id, call.keyHolder("GNG 111"), #waiting }, { "gang:1", "char:1", 1 })
    waiting[1]()
    eq({ db["OWN 111"].group_id, #waiting }, { "gang:1", 2 })
    world.down = false
    waiting[2]()
    eq({ db["OWN 111"].group_id, db["GNG 111"].holder, call.keyHolder("GNG 111"), #waiting }, { nil, nil, "gang:1", 2 })
end)

test("a_lent_vehicle_that_moves_to_somebody_outside_leaves_the_group", function()
    load()
    Vehicles.load("char:1")
    call.groupPut("OWN 111", "gang:1", "char:1", {})
    Config.DatabaseVehiclesOwnedBy = function(owner) return rows(function(row) return row.owner == owner end) end
    Config.DatabaseMoveVehicles = function(from, to)
        local moved = rows(function(row) return row.owner == from end)
        for _, row in ipairs(moved) do
            row.owner = to
        end
        return #moved
    end
    eq(call.changeVehicleAll("char:1", "char:2"), 1)
    eq({ db["OWN 111"].owner, db["OWN 111"].group_id }, { "char:2", "gang:1" })
    eq(call.changeVehicleAll("char:2", "char:3"), 1)
    eq({ db["OWN 111"].owner, db["OWN 111"].group_id, call.groupOf("OWN 111") }, { "char:3", nil, nil })
end)

test("the_trunk_asks_again_once_the_garage_knows_its_groups", function()
    load()
    eq(world.forgot, { "GNG 111" })
end)

test("a_vehicle_rented_out_while_groups_were_off_leaves_its_group", function()
    load(function()
        car("LNT 111", "char:1", { group_id = "gang:1", renter = "char:3", rent_until = 2000000 })
    end)
    eq({ db["LNT 111"].group_id, db["LNT 111"].owner, key("char:3", "LNT 111") }, { nil, "char:1", "renter" })
end)

test("a_new_owner_does_not_get_the_group_of_the_old_one", function()
    local asked
    MySQL = { update = { await = function(sql) asked = sql return 1 end } }
    Config = { VehicleTable = "owned_vehicles" }
    load_module("raven_garage/config/config.database.lua")
    eq({ Config.DatabaseSetOwner("OWN 111", "char:3", "char:1") }, { true, 1 })
    for _, column in ipairs({ "group_id", "group_by", "holder", "holder_name", "holder_at", "holder_last" }) do
        eq({ column, asked:find("`" .. column .. "` = NULL", 1, true) ~= nil }, { column, true })
    end
end)

test("a_database_config_from_before_only_turns_groups_off", function()
    load(nil, function() Config.DatabaseGroupVehicles = nil end)
    eq({ call.groupsReady(), Vehicles.isLoaded("char:1"), shown(1)["OWN 111"] ~= nil }, { false, true, true })
end)

test("a_vehicle_that_leaves_its_group_while_its_owner_joins_is_free", function()
    local function lent() car("LNT 111", "char:1", { group_id = "gang:1" }) end
    local function snapshot(id)
        return rows(function(row) return row.owner == id end)
    end
    load(lent)
    Vehicles.unload("char:1")
    local once = true
    Config.DatabaseVehiclesFor = function(id)
        local out = {}
        for i, row in ipairs(snapshot(id)) do
            out[i] = {}
            for name, value in pairs(row) do
                out[i][name] = value
            end
        end
        if once then
            once = false
            eq(call.groupBack("LNT 111", "gang:1", "char:1", {}), true)
        end
        return out
    end
    Vehicles.load("char:1")
    eq(Vehicles.cached("LNT 111").group, nil)

    load(lent)
    Vehicles.unload("char:1")
    local save = Config.DatabaseSetGroup
    Config.DatabaseSetGroup = function(...)
        Vehicles.load("char:1")
        return save(...)
    end
    eq(call.groupBack("LNT 111", "gang:1", "char:1", {}), true)
    eq({ Vehicles.cached("LNT 111").group, call.groupOf("LNT 111") }, { nil, nil })
end)

test("the_pound_leaves_a_vehicle_with_its_holder_after_a_restart", function()
    load(function()
        db["GNG 111"].holder, db["GNG 111"].holder_name, db["GNG 111"].stored = "char:1", "Anan", 0
        world.alive[500], world.at[500] = "GNG 111", vec(90.0, 0.0, 0.0)
    end)
    eq(shown(2, "pound")["GNG 111"].no, "held")
    fire(2, "action", "retrieve", "GNG 111")
    eq({ said(), db["GNG 111"].holder }, { { "group_held" }, "char:1" })
end)

test("the_last_one_who_looks_takes_the_vehicles_out_of_memory", function()
    load()
    shown(1)
    eq(Vehicles.cached("GNG 111") ~= nil, true)
    world.handlers[Config.EventRoute.playerDropped](1)
    eq(Vehicles.cached("GNG 111"), nil)
    eq(#call.groupVehicles("gang:1"), 1)
    eq(Vehicles.cached("GNG 111"), nil)
end)
