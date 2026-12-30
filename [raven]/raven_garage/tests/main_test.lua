local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

local world
local CAR <const>, OTHER <const> = 500, 501

local function vec(x, y, z, w)
    local v = setmetatable({ x = x, y = y, z = z, w = w }, V)
    v.xyz = v
    return v
end

local function load(onDuty)
    world = {
        onDuty = onDuty,
        time = 100000, handlers = {}, sent = {}, spawned = {}, deleted = {}, saved = {}, seats = {}, inside = {}, money = 10000,
        coords = { [1] = vec(0.0, 0.0, 0.0) }, vehicles = {},
        row = { plate = "AAA 111", type = "car", stored = true, parking = "city", owner = "char:1", locks = 0, props = { model = 7 } },
    }
    vector3, vector4 = vec, vec
    GetGameTimer = function() return world.time end
    GetConvar = function(_, fallback) return fallback end
    GetResourceState = function() return "missing" end
    CreateThread = function() end
    Wait = function() end
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    RegisterNetEvent = AddEventHandler
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    GetPlayerPed = function(id) return world.coords[id] and id or 0 end
    GetEntityCoords = function(entity) return world.coords[entity] end
    GetVehiclePedIsIn = function(ped) return world.inside[ped] or 0 end
    GetPedInVehicleSeat = function(entity) return world.seats[entity] or 0 end
    IsPedAPlayer = function() return true end
    GetAllVehicles = function() return world.vehicles end
    DoesEntityExist = function(entity) return world.coords[entity] ~= nil end
    NetworkGetEntityFromNetworkId = function(id) return id end
    GetEntityType = function() return 2 end
    GetVehicleType = function() return "automobile" end
    GetEntityModel = function() return 7 end
    GetVehicleNumberPlateText = function() return "AAA 111" end
    GetVehicleBodyHealth = function() return 1000.0 end
    GetVehicleEngineHealth, GetVehiclePetrolTankHealth = GetVehicleBodyHealth, GetVehicleBodyHealth
    GetVehicleDirtLevel = function() return 0.0 end
    DeleteEntity = function(entity) world.deleted[#world.deleted + 1] = entity end
    TaskWarpPedIntoVehicle = function() end
    Entity = function() return { state = { set = function() end } } end
    json = { encode = function() return "saved" end, decode = function() return { model = 7 } end }
    local xPlayer = {
        source = 1, identifier = "char:1", job = { name = "police", grade = 5, onDuty = world.onDuty },
        getName = function() return "Player1" end,
        getAccount = function() return { money = world.money } end,
        removeAccountMoney = function(_, n) world.money = world.money - n return true end,
        addAccountMoney = function(_, n) world.money = world.money + n return true end,
        getInventoryItem = function() return { count = 0 } end,
    }
    exports = { raven_core = { getSharedObject = function()
        return {
            GetPlayerFromId = function() return xPlayer end,
            GetPlayerFromIdentifier = function() return xPlayer end,
            DiscordLog = function() end,
        }
    end, isItemGuarded = function() return false end } }
    setmetatable(exports, { __call = function() end })

    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/row.lua",
        "raven_garage/shared/domain/wire.lua", "raven_garage/config/config.general.lua", "raven_garage/config/config.locale.lua",
        "raven_garage/config/config.events.lua", "raven_garage/shared/domain/garage.lua", "raven_garage/shared/domain/groups.lua",
        "raven_garage/config/functions/config.framework.server.lua", "raven_garage/config/functions/config.functions.server.lua",
    }) do
        load_module(path)
    end
    local spawns = { vec(5.0, 0.0, 0.0, 0.0), vec(20.0, 0.0, 0.0, 0.0) }
    local points = { { coords = vec(0.0, 0.0, 0.0), radius = 2.0 } }
    Config.Garages = { { name = "city", label = "City", type = "car", options = { spawn = 100, repair = 50 }, points = points, spawns = spawns } }
    Config.Pounds = { { name = "pound", label = "Pound", type = "car", price = 300, points = points, spawns = spawns } }
    Config.Stores = { { garage = "city", type = "car", coords = vec(0.0, 0.0, 0.0), radius = 4.0, price = 25 } }
    Config.Impound = { jobs = { police = 0 }, reason = "police", distance = 5.0 }
    Config.BlockPoundWhenDriven = true
    Config.FrameworkSpawnVehicle = function(_, at)
        world.spawned[#world.spawned + 1] = at.x
        world.coords[900] = at
        return 900
    end

    Spawned, Watch = {}, nil
    ExpireDate = tostring
    History = { add = function() end, place = function() end }
    Expiry = { isShell = function() return false end }
    Rentals = { finish = function() end, nameOf = tostring, offer = function() end }
    Vehicles = {
        busy = {}, LOCK_GIVE = 1, LOCK_RENT = 2,
        plate = function(plate) return plate end,
        list = function() return { [world.row.plate] = world.row } end,
        mine = function(_, plate) if plate == world.row.plate then return world.row, "owner" end end,
        find = function(plate) return plate == world.row.plate and world.row or nil end,
        entity = function() return world.road end,
        despawn = function() end, issue = function() end,
        isIssued = function() return true end, sameModel = function() return true end,
        save = function(_, fields) world.saved[#world.saved + 1] = table.concat(fields, ",") return true end,
    }
    load_module("raven_garage/server/groups.lua")
    load_module("raven_garage/server/main.lua")
end

local function fire(name, ...)
    source = 1
    world.time = world.time + 3000
    world.handlers["raven_garage:" .. name](...)
end

local function said()
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_garage:notify" then
            out[#out + 1] = select(3, RavenNotice.new(Config.Locale).read(table.unpack(s, 3)))
        end
    end
    return out
end

test("a_vehicle_leaves_the_garage_for_its_price", function()
    load()
    fire("open", "garage", 1, 1)
    fire("action", "spawn", "AAA 111")
    eq({ world.spawned, world.money, world.row.stored }, { { 5.0 }, 9900, false })
end)

test("closing_the_window_while_the_hook_waits_costs_nothing", function()
    load()
    for _, leave in ipairs({
        function() fire("close") end,
        function() world.coords[1] = vec(50.0, 0.0, 0.0) end,
        function() world.coords[1] = nil end,
    }) do
        world.coords[1] = vec(0.0, 0.0, 0.0)
        Config.Hooks.WillSpawn = nil
        fire("open", "garage", 1, 1)
        Config.Hooks.WillSpawn = function()
            leave()
            return true
        end
        fire("action", "spawn", "AAA 111")
        eq({ world.spawned, world.money, world.row.stored }, { {}, 10000, true })
        eq(next(Vehicles.busy), nil)
    end
end)

test("a_garage_does_not_open_for_who_left_the_character_while_the_vehicles_were_read", function()
    load()
    local list = Vehicles.list
    Vehicles.list = function(...)
        world.handlers[Config.EventRoute.playerDropped](1)
        return list(...)
    end
    fire("open", "garage", 1, 1)
    Vehicles.list = list
    fire("action", "spawn", "AAA 111")
    local opened = 0
    for _, row in ipairs(world.sent) do
        opened = opened + (row[1] == "raven_garage:opened" and 1 or 0)
    end
    eq({ opened, world.spawned, world.money }, { 0, {}, 10000 })
end)

test("the_spot_is_looked_up_again_after_the_hook", function()
    load()
    fire("open", "garage", 1, 1)
    Config.Hooks.WillSpawn = function()
        world.vehicles, world.coords[OTHER] = { OTHER }, vec(5.0, 0.0, 0.0)
        return true
    end
    fire("action", "spawn", "AAA 111")
    eq(world.spawned, { 20.0 })
end)

test("a_pound_does_not_fetch_a_car_someone_got_into_meanwhile", function()
    load()
    world.row.stored = false
    fire("open", "pound", 1, 1)
    Config.Hooks.WillSpawn = function()
        world.road, world.seats[CAR] = CAR, 2
        return true
    end
    fire("action", "retrieve", "AAA 111")
    eq({ world.spawned, world.money, said() }, { {}, 10000, { "in_use" } })
end)

test("a_second_action_cannot_start_while_a_price_is_worked_out", function()
    load()
    fire("open", "garage", 1, 1)
    local nested
    Config.Hooks.Price = function(_, _, action, price)
        if not nested and action == "spawn" then
            nested = true
            fire("action", "spawn", "AAA 111")
        end
        return price
    end
    fire("action", "spawn", "AAA 111")
    eq({ #world.spawned, world.money }, { 1, 9900 })
end)

test("a_car_is_only_stored_by_the_one_still_driving_it", function()
    load()
    world.row.stored = false
    world.coords[CAR], world.seats[CAR] = vec(1.0, 0.0, 0.0), 1
    Config.Hooks.WillStore = function()
        world.seats[CAR] = 2
        return true
    end
    fire("store", 1, CAR, {})
    eq({ world.deleted, world.money, world.row.stored }, { {}, 10000, false })
    Config.Hooks.WillStore = nil
    world.seats[CAR] = 1
    fire("store", 1, CAR, {})
    eq({ world.deleted, world.money, world.row.stored }, { { CAR }, 9975, true })
end)

test("an_impound_stops_when_someone_gets_in", function()
    load()
    world.row.stored = false
    world.coords[CAR] = vec(1.0, 0.0, 0.0)
    Config.Hooks.WillImpound = function()
        world.seats[CAR] = 2
        return true
    end
    fire("impound", CAR)
    eq({ world.deleted, world.row.pound, said() }, { {}, nil, { "driver_inside" } })
    Config.Hooks.WillImpound = nil
    world.seats[CAR] = nil
    fire("impound", CAR)
    eq({ world.deleted, world.row.pound }, { { CAR }, "police" })
end)

test("off_duty_nobody_impounds_unless_the_config_allows_it", function()
    load(false)
    Config.Impound.duty = true
    world.row.stored = false
    world.coords[CAR] = vec(1.0, 0.0, 0.0)
    fire("impound", CAR)
    eq({ world.deleted, said() }, { {}, { "off_duty" } })
    Config.Impound.duty = false
    fire("impound", CAR)
    eq({ world.deleted, world.row.pound }, { { CAR }, "police" })
end)

test("a_guard_that_fails_takes_no_money", function()
    load()
    fire("open", "garage", 1, 1)
    Config.Hooks.ItemGuarded = function() error("broken") end
    fire("action", "repair", "AAA 111")
    eq({ world.money, said() }, { 10000, { "guarded" } })
end)
