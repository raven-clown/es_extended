local world

--@ The game keeps these numbers with less digits than Lua
local function float(value) return (string.unpack("f", string.pack("f", value))) end
local function bool(value) return value and 1 or false end

local OWN <const>, ME <const> = "raven_breakdown", 100
local FORCE <const>, DENT <const>, SHOT <const>, CRASH <const> = "fInitialDriveForce", "fDeformationDamageMult", "fWeaponDamageMult", "fCollisionDamageMult"
local BRAKE <const> = "fBrakeForce"

function GetCurrentResourceName() return OWN end
function GetInvokingResource() return world.invoking end
function GetGameTimer() return world.time end
function GetFrameTime() return 0.01 end
function PlayerPedId() return ME end
function joaat(name)
    local sum = 0
    for i = 1, #name do
        sum = (sum * 31 + name:lower():byte(i)) % 4294967296
    end
    return sum >= 2147483648 and sum - 4294967296 or sum
end
function CreateThread(fn) world.threads[#world.threads + 1] = { run = coroutine.create(fn), at = world.time } end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler(name, fn)
    world.handlers[name] = world.handlers[name] or {}
    table.insert(world.handlers[name], fn)
end
function TriggerEvent(name, ...) world.events[#world.events + 1] = { name, ... } end
function TriggerServerEvent() error("nothing here goes to the server") end
function AddStateBagChangeHandler(name, _, fn) world.bags[name] = fn end
function GetEntityFromStateBagName(bag) return tonumber(bag:match("%d+")) end
function Entity(vehicle) return { state = world.cars[vehicle].state } end

local function of(vehicle) return world.cars[vehicle] end
function DoesEntityExist(vehicle) return bool(of(vehicle)) end
function IsEntityAVehicle(vehicle) return bool(of(vehicle)) end
function IsEntityDead(vehicle) return bool(of(vehicle).wreck) end
function GetVehiclePedIsIn() return world.inside or 0 end
function GetPedInVehicleSeat(vehicle, index) return of(vehicle).seats[index] or 0 end
function GetVehicleClass(vehicle) return of(vehicle).class end
function GetEntityModel(vehicle) return joaat(of(vehicle).model) end
function NetworkGetEntityIsNetworked() return 1 end
function NetworkHasControlOfEntity(vehicle) return bool(not of(vehicle).foreign) end
function GetVehicleEngineHealth(vehicle) return of(vehicle).engine end
function GetVehicleBodyHealth(vehicle) return of(vehicle).body end
function GetVehiclePetrolTankHealth(vehicle) return of(vehicle).tank end
local function writer(field)
    return function(vehicle, value)
        assert(math.type(value) == "float", field .. " has to be a float")
        world.writes = world.writes + 1
        of(vehicle)[field] = float(value)
    end
end
SetVehicleEngineHealth, SetVehicleBodyHealth, SetVehiclePetrolTankHealth = writer("engine"), writer("body"), writer("tank")
function GetIsVehicleEngineRunning(vehicle) return bool(of(vehicle).running) end
function SetVehicleUndriveable(vehicle, on)
    of(vehicle).undriveable = on
    if on then
        of(vehicle).running = false
    end
end
function SetVehicleEngineOn(vehicle, on) of(vehicle).running = on and not of(vehicle).undriveable end
function SetVehicleMaxSpeed(vehicle, speed) of(vehicle).max = speed end
function GetEntitySpeed(vehicle) return of(vehicle).speed end
function GetEntitySpeedVector(vehicle) return { x = 0.0, y = of(vehicle).speed, z = 0.0 } end
function GetEntityRoll(vehicle) return of(vehicle).roll end
function GetVehicleHandlingFloat(vehicle, class, field)
    assert(class == "CHandlingData")
    return assert(of(vehicle).handling[field], field)
end
function SetVehicleHandlingFloat(vehicle, class, field, value)
    assert(class == "CHandlingData" and math.type(value) == "float")
    of(vehicle).handling[field] = float(value)
end
function GetVehicleTopSpeedModifier(vehicle) return of(vehicle).modifier end
function ModifyVehicleTopSpeed(vehicle, value)
    of(vehicle).modifier, of(vehicle).geared = value, of(vehicle).handling[FORCE]
end
function TaskLeaveVehicle(ped, vehicle)
    assert(ped == ME)
    world.left[#world.left + 1] = vehicle
end
function GetVehicleTyresCanBurst(vehicle) return bool(not of(vehicle).bulletproof) end
function GetVehicleNumberOfWheels() return 4 end
function IsVehicleTyreBurst(vehicle, tyre) return bool(of(vehicle).flat[tyre]) end
function SetVehicleTyreBurst(vehicle, tyre) of(vehicle).flat[tyre] = true end
function IsUsingKeyboard() return bool(not world.pad) end
function GetControlNormal(_, control) return world.pressed[control] or 0.0 end
function DisableControlAction(_, control) world.blocked[control] = (world.blocked[control] or 0) + 1 end
function SetVehicleCheatPowerIncrease(vehicle, value) of(vehicle).pulls[#of(vehicle).pulls + 1] = value end
exports = setmetatable({}, { __call = function(_, name, fn) world.exported[name] = fn end })

local function fire(name, ...)
    for _, fn in ipairs(world.handlers[name] or {}) do
        fn(...)
    end
end

--@ Threads that waited long enough go on. Returns how often one did
local function pass(ms)
    local till, turns = world.time + ms, 0
    while true do
        local first
        for _, thread in ipairs(world.threads) do
            if coroutine.status(thread.run) ~= "dead" and (not first or thread.at < first.at) then
                first = thread
            end
        end
        if not first or first.at > till then
            world.time = till
            return turns
        end
        world.time = math.max(world.time, first.at)
        local ok, wait = coroutine.resume(first.run)
        assert(ok, wait)
        first.at = world.time + math.max(10, wait or 0)
        turns = turns + 1
    end
end

local function newCar(change)
    local car = {
        class = 4, model = "blista", seats = {}, state = {}, engine = 1000.0, body = 1000.0, tank = 1000.0, running = true, speed = 20.0,
        roll = 0.0, modifier = -1.0, flat = {}, pulls = {},
        handling = { [FORCE] = float(0.32), [DENT] = float(0.8), [SHOT] = 1.0, [CRASH] = float(0.9), [BRAKE] = float(1.1) },
    }
    for key, value in pairs(change or {}) do
        car[key] = value
    end
    return car
end

local function enter(vehicle, seat)
    world.inside, world.cars[vehicle].seats[seat or -1] = vehicle, ME
    fire("esx:enteredVehicle", vehicle)
end

local function exit()
    local vehicle = world.inside
    world.inside = nil
    for seat, ped in pairs(world.cars[vehicle] and world.cars[vehicle].seats or {}) do
        if ped == ME then
            world.cars[vehicle].seats[seat] = nil
        end
    end
    fire("esx:exitedVehicle", vehicle)
end

--@ change(config) runs before the files that read it
local function boot(change)
    world = {
        time = 5000, threads = {}, handlers = {}, events = {}, bags = {}, cars = { [7] = newCar(), [8] = newCar() }, exported = {}, left = {},
        blocked = {}, pressed = {}, writes = 0,
    }
    for _, file in ipairs({ "general", "features", "classes", "speeds", "locale", "events" }) do
        load_module(("raven_breakdown/config/config.%s.lua"):format(file))
    end
    load_module("raven_lib/adapters/hooks.lua")
    for _, file in ipairs({ "settings", "damage", "holds", "speed" }) do
        load_module(("raven_breakdown/shared/domain/%s.lua"):format(file))
    end
    load_module("raven_breakdown/config/functions/config.functions.client.lua")
    if change then
        change(Config)
    end
    for _, file in ipairs({ "shared/domain/ledger", "shared/domain/extras", "client/car", "client/pause", "client/frames", "client/main" }) do
        load_module(("raven_breakdown/%s.lua"):format(file))
    end
    return world.cars[7], world.cars[8]
end

--@ In the driver seat and past the first moments that do not count
local function drive(change)
    local car, other = boot(change)
    pass(10)
    enter(7)
    pass(2500)
    return car, other
end

local function notes()
    local out = {}
    for _, event in ipairs(world.events) do
        assert(event[1] == "esx:showNotification", event[1])
        out[#out + 1] = event[2]
    end
    return out
end

local function near(actual, expected, msg)
    if math.abs(actual - expected) > 0.01 then
        error(("%s: expected %s, got %s"):format(msg or "number", expected, actual), 2)
    end
end

local BROKEN <const> = "The engine is dead. The car needs a repair"

--@ One hard crash, and the moment the engine still runs after it
local function kill(car)
    car.engine = 100.0
    pass(5000)
end

--@ Old damage that is no crash
local function worn(car, engine)
    world.bags.VehicleProperties("entity:7", "VehicleProperties", {})
    car.engine = engine
    pass(2500)
end

test("nothing runs on foot", function()
    boot()
    pass(1000)
    eq({ pass(60000), world.writes }, { 0, 0 })
end)

test("nothing is written while nothing happens", function()
    local car = drive()
    local turns = pass(10000)
    eq({ world.writes, car.engine, turns >= 39 and turns <= 41 }, { 0, 1000.0, true })
end)

test("a crash goes into the engine by the class of the car", function()
    local car = drive()
    car.body = 980.0
    pass(300)
    near(car.engine, 940)
    eq({ car.body, car.undriveable }, { 980.0, nil })
end)

test("a boat hardly feels it, a class of the config that is off is left alone", function()
    local car = boot()
    car.class = 14
    enter(7)
    pass(2500)
    car.body = 980.0
    pass(300)
    near(car.engine, 998)
    for _, class in ipairs({ 13, 15, 16, 21 }) do
        car = boot()
        car.class, car.engine = class, 50.0
        enter(7)
        pass(2500)
        car.body = 500.0
        pass(1000)
        eq({ car.engine, world.writes, car.handling[DENT] }, { 50.0, 0, float(0.8) }, "class " .. class)
    end
end)

test("every class from 0 to 22 can be driven, also one the config does not have", function()
    for class = 0, 23 do
        local car = boot(function(config) config.Classes[22] = nil end)
        car.class = class
        enter(7)
        pass(3000)
        car.body = 990.0
        pass(1000)
        eq(car.engine < 1000, not (class == 13 or class == 15 or class == 16 or class == 21), "class " .. class)
    end
end)

test("the power falls with the engine and the gears are set up again only when it changes", function()
    local car = drive()
    eq(car.geared, nil)
    car.body = 900.0
    pass(300)
    near(car.engine, 700)
    near(car.handling[FORCE], 0.32 * 0.85, "force")
    eq({ car.geared, car.modifier }, { car.handling[FORCE], 0.0 })
    car.geared = nil
    pass(5000)
    eq(car.geared, nil)
end)

test("a car that was made faster keeps that when the power changes", function()
    local car = drive()
    car.modifier = 25.0
    car.engine = 700.0
    pass(300)
    eq(car.modifier, 25.0)
end)

test("dents and bullets count less while driving and everything is back after getting out", function()
    local car = drive(function(config) config.Features.impacts = { factor = 0.5 } end)
    near(car.handling[DENT], 0.08)
    near(car.handling[SHOT], 0.1)
    near(car.handling[CRASH], 0.45)
    car.engine = 600.0
    pass(300)
    assert(car.handling[FORCE] < 0.3)
    exit()
    pass(300)
    eq(car.handling, newCar().handling)
    eq(car.geared, car.handling[FORCE])
    eq(pass(60000), 0)
end)

test("changing the car puts the first back and starts fresh with the second", function()
    local car, other = drive()
    car.engine = 600.0
    pass(300)
    other.engine, other.body = 400.0, 300.0
    exit()
    enter(8)
    pass(3000)
    eq({ car.handling, other.engine, other.body }, { newCar().handling, 400.0, 300.0 })
    near(other.handling[DENT], 0.08)
end)

test("a car changed without any event in between is noticed too", function()
    local car, other = drive()
    car.seats[-1], world.inside, other.seats[-1] = nil, 8, ME
    pass(500)
    eq(car.handling, newCar().handling)
    near(other.handling[SHOT], 0.1)
end)

test("sliding over to the other seat gives the car back, sliding in takes it", function()
    local car = drive()
    car.seats[-1], car.seats[0] = nil, ME
    fire("esx:vehicleSeatChanged", 0)
    eq(car.handling, newCar().handling)
    car.seats[-1], car.seats[0] = ME, nil
    fire("esx:vehicleSeatChanged", -1)
    pass(300)
    near(car.handling[DENT], 0.08)
end)

test("a car that is gone breaks nothing", function()
    drive()
    world.cars[7], world.inside = nil, nil
    fire("esx:exitedVehicle", 7)
    eq({ pass(1000) <= 1, pass(1000) }, { true, 0 })
end)

test("stopping while driving a dead car leaves nothing of this resource on it", function()
    local car = drive()
    kill(car)
    eq({ car.undriveable, car.engine }, { true, 100.0 })
    fire("onResourceStop", "another")
    eq(car.undriveable, true)
    fire("onResourceStop", OWN)
    eq({ car.handling, car.undriveable }, { newCar().handling, false })
end)

test("starting while somebody drives takes the car over", function()
    local car = boot()
    world.inside, car.seats[-1] = 7, ME
    pass(3000)
    near(car.handling[DENT], 0.08)
end)

test("a hard crash lets the engine run a moment, then the car is dead and does not burn", function()
    local car = drive()
    car.body, car.engine, car.tank = 300.0, -800.0, 200.0
    pass(300)
    eq({ car.engine > 100, car.engine <= 140, car.tank, car.undriveable }, { true, true, 700.0, nil })
    pass(5000)
    eq({ car.engine, car.undriveable, car.running }, { 100.0, true, false })
    eq(notes(), { BROKEN })
end)

test("the notification comes once and goes through the event of the framework", function()
    local car = drive()
    car.speed = 0.0
    kill(car)
    pass(20000)
    eq({ #world.events, world.events[1] }, { 1, { "esx:showNotification", BROKEN, "error", 6000 } })
end)

test("the text can be switched off", function()
    local car = drive(function(config) config.Features.notice = false end)
    kill(car)
    eq(notes(), {})
    car = drive(function(config) config.Notify.broken = false end)
    kill(car)
    eq({ notes(), car.undriveable }, { {}, true })
end)

test("nobody is thrown out while the car still rolls", function()
    local car = drive()
    kill(car)
    pass(10000)
    eq(world.left, {})
    car.speed = 0.1
    pass(700)
    eq(world.left, {})
    pass(1000)
    eq(world.left, { 7 })
end)

test("getting out happens once, whoever sits down again can stay", function()
    local car = drive()
    car.speed = 0.0
    kill(car)
    pass(3000)
    exit()
    enter(7)
    pass(20000)
    eq({ world.left, notes(), car.undriveable }, { { 7 }, { BROKEN }, true })
end)

test("leave can be switched off and refused by a hook", function()
    local car = drive(function(config) config.Features.leave = false end)
    car.speed = 0.0
    kill(car)
    pass(5000)
    eq(world.left, {})
    car = drive(function(config) config.Hooks.WillLeave = function() return false end end)
    car.speed = 0.0
    kill(car)
    pass(5000)
    eq(world.left, {})
end)

test("nobody is sent into the water", function()
    for boats, left in pairs({ [false] = {}, [true] = { 7 } }) do
        local car = boot(function(config)
            config.Classes[14] = 0.3
            config.Features.leave = { after = 1, boats = boats }
        end)
        car.class, car.speed = 14, 0.0
        enter(7)
        pass(2500)
        kill(car)
        pass(5000)
        eq({ world.left, car.undriveable }, { left, true })
    end
end)

test("a passenger gets out by themself and touches nothing", function()
    local car = boot()
    enter(7, 0)
    pass(5000)
    eq(world.left, {})
    car.engine = 100.4
    pass(3000)
    eq(world.left, {})
    car.speed = 0.0
    pass(4000)
    eq({ world.left, world.writes, car.undriveable, car.handling, notes() }, { { 7 }, 0, nil, newCar().handling, {} })
end)

test("a passenger who gets into a dead car can sit there", function()
    local car = boot()
    car.engine, car.speed = 100.0, 0.0
    enter(7, 0)
    pass(20000)
    eq(world.left, {})
end)

test("passengers cost nothing when nobody has to get out", function()
    for _, change in ipairs({ { leave = false }, { stall = false }, { limp = true } }) do
        boot(function(config)
            for name, value in pairs(change) do
                config.Features[name] = value
            end
        end)
        pass(10)
        enter(7, 0)
        pass(2000)
        eq(pass(60000), 0)
    end
end)

test("the repair of the core brings a dead car back, which does not clear what this resource set", function()
    local car = drive(function(config) config.Features.leave = false end)
    kill(car)
    SetVehicleEngineHealth(7, 1000.0)
    SetVehicleEngineOn(7, true, true, false)
    car.body, car.tank = 1000.0, 1000.0
    eq({ car.undriveable, car.running }, { true, false })
    pass(300)
    eq({ car.engine, car.undriveable, car.running }, { 1000.0, false, true })
    eq(car.handling[FORCE], float(0.32))
end)

test("a partial repair of a dead car is enough and stays", function()
    local car = drive(function(config) config.Features.leave = false end)
    kill(car)
    car.engine = 250.0
    pass(5000)
    eq({ car.engine, car.undriveable, car.running }, { 250.0, false, true })
end)

test("a car that was repaired breaks down again with a new message", function()
    local car = drive()
    car.speed = 0.0
    kill(car)
    pass(2000)
    car.engine = 1000.0
    pass(500)
    kill(car)
    pass(2000)
    eq({ notes(), world.left }, { { BROKEN, BROKEN }, { 7, 7 } })
end)

test("a car repaired while nobody sat in it drives", function()
    local car = drive()
    kill(car)
    exit()
    eq(car.undriveable, false)
    car.engine = 1000.0
    enter(7)
    pass(3000)
    eq({ car.undriveable, car.engine }, { false, 1000.0 })
end)

test("another script that starts a dead engine gets it stopped again", function()
    local car = drive()
    kill(car)
    car.undriveable, car.running = false, true
    pass(300)
    eq({ car.undriveable, car.running }, { true, false })
end)

test("the old damage a garage puts on a car is no crash", function()
    local car = boot()
    enter(7)
    pass(700)
    car.engine, car.body, car.tank = 640.0, 350.0, 900.0
    pass(3000)
    eq({ car.engine, car.body, car.tank }, { 640.0, 350.0, 900.0 })
    pass(20000)
    world.bags.VehicleProperties("entity:7", "VehicleProperties", {})
    car.engine, car.body = 500.0, 200.0
    pass(3000)
    eq({ car.engine, car.body, notes() }, { 500.0, 200.0, {} })
    car.body = 190.0
    pass(300)
    near(car.engine, 470)
end)

test("a car that comes dead from the garage says nothing and throws nobody out", function()
    local car = boot()
    enter(7)
    pass(500)
    car.engine, car.speed = 60.0, 0.0
    pass(5000)
    eq({ car.engine, car.undriveable, notes(), world.left }, { 100.0, true, {}, {} })
end)

test("a car somebody else still controls is left alone until it is ours", function()
    local car = boot()
    car.foreign, car.engine = true, 50.0
    enter(7)
    pass(5000)
    eq({ world.writes, car.engine }, { 0, 50.0 })
    car.foreign = false
    pass(300)
    eq(car.engine, 100.0)
end)

test("a wreck is left alone", function()
    local car = drive()
    car.wreck, car.engine, car.body = true, -4000.0, 0.0
    pass(5000)
    eq({ car.engine, car.undriveable, car.handling, notes() }, { -4000.0, nil, newCar().handling, {} })
end)

test("without crash a car only loses what the game takes, and still dies at the floor", function()
    local car = drive(function(config) config.Features.crash = false end)
    car.engine, car.body = 950.0, 500.0
    pass(300)
    eq(car.engine, 950.0)
    car.engine = -20.0
    pass(300)
    eq({ car.engine, car.undriveable }, { 100.0, true })
end)

test("without stall the car goes on at the floor and nobody is told", function()
    local car = drive(function(config) config.Features.stall = false end)
    car.speed = 0.0
    kill(car)
    pass(5000)
    eq({ car.engine, car.undriveable, car.running, notes(), world.left }, { 100.0, nil, true, {}, {} })
    eq(world.exported.isBroken(7), false)
end)

test("switches for dents, shots and power leave the handling alone", function()
    local car = drive(function(config)
        config.Features.dents, config.Features.shots, config.Features.power = false, false, false
    end)
    car.engine = 400.0
    pass(1000)
    eq({ car.handling, car.geared }, { newCar().handling, nil })
end)

test("limp crawls instead of dying, and a repair takes that away", function()
    local car = drive(function(config) config.Features.limp = { power = 0.15, speed = 18 } end)
    car.speed = 0.0
    kill(car)
    pass(3000)
    eq({ car.undriveable, car.running, car.max, world.left }, { nil, true, 5.0, {} })
    near(car.handling[FORCE], 0.048)
    eq(notes(), { "The engine is almost gone. The car only crawls until it is repaired" })
    car.engine = 1000.0
    pass(300)
    eq({ car.max, car.handling[FORCE] }, { 0.0, float(0.32) })
    kill(car)
    exit()
    eq({ car.max, car.handling }, { 0.0, newCar().handling })
end)

test("cascade is off by default and kills a bad engine when it is on", function()
    local car = drive()
    worn(car, 300.0)
    pass(300000)
    eq(car.engine, 300.0)
    car = drive(function(config) config.Features.cascade = { below = 360, loss = 3 } end)
    worn(car, 300.0)
    pass(30000)
    eq({ car.engine > 205, car.engine < 215 }, { true, true })
    pass(60000)
    eq({ car.engine, car.undriveable }, { 100.0, true })
end)

test("a hook can refuse a crash and hears about the rest", function()
    local seen = {}
    local car = drive(function(config)
        config.Hooks.WillDamage = function(vehicle, loss)
            seen[#seen + 1] = { vehicle, math.floor(loss + 0.5) }
            return false
        end
        config.Hooks.BrokeDown = function(vehicle, limping) seen[#seen + 1] = { "down", vehicle, limping } end
        config.Hooks.Repaired = function(vehicle) seen[#seen + 1] = { "back", vehicle } end
    end)
    car.engine, car.body = 990.0, 980.0
    pass(300)
    eq({ car.engine, car.body, seen }, { 990.0, 980.0, { { 7, 60 } } })
    kill(car)
    car.engine = 900.0
    pass(300)
    eq({ seen[#seen - 1], seen[#seen] }, { { "down", 7, false }, { "back", 7 } })
end)

test("a paused car is left to the game until the resource that asked says so or stops", function()
    local car = drive()
    world.invoking = "race"
    eq({ world.exported.pause(7, true), world.exported.isPaused(7), world.exported.pause(99, true) }, { true, true, false })
    pass(300)
    eq(car.handling, newCar().handling)
    car.body, car.engine = 500.0, 90.0
    pass(5000)
    eq({ car.engine, car.undriveable, world.exported.isBroken(7) }, { 90.0, nil, false })
    car.engine = 900.0
    world.exported.pause(7, false)
    pass(5000)
    near(car.handling[DENT], 0.08)
    eq({ car.engine, world.exported.isPaused(7) }, { 900.0, false })
    world.exported.pause(7, true)
    fire("onClientResourceStop", "another")
    eq(world.exported.isPaused(7), true)
    fire("onClientResourceStop", "race")
    eq(world.exported.isPaused(7), false)
end)

test("the server can pause a car for everyone", function()
    local car = drive()
    car.state.raven_breakdown_off = true
    pass(300)
    car.body = 500.0
    pass(1000)
    eq({ car.engine, world.exported.isPaused(7) }, { 1000.0, true })
end)

test("other scripts can ask whether a car is broken", function()
    local car = boot()
    car.engine = 100.3
    eq({ world.exported.isBroken(7), world.exported.isBroken(8), world.exported.isBroken(99), world.exported.isBroken(nil) }, { true, false, false, false })
    car.class = 15
    eq(world.exported.isBroken(7), false)
end)

test("getting out while the engine runs out does not save it", function()
    local car = drive()
    car.body = 300.0
    pass(500)
    assert(car.engine > 100 and car.engine < 140)
    exit()
    eq(car.engine, 100.0)
    enter(7)
    pass(3000)
    eq({ car.engine, car.undriveable }, { 100.0, true })
end)

test("sliding over while the engine runs out does not save it", function()
    local car = drive()
    car.body = 300.0
    pass(500)
    car.seats[-1], car.seats[0] = nil, ME
    fire("esx:vehicleSeatChanged", 0)
    eq(car.engine, 100.0)
end)

test("a new look of the car or a pause does not stop an engine from running out, a repair does", function()
    local car = drive()
    car.body = 300.0
    pass(500)
    world.bags.VehicleProperties("entity:7", "VehicleProperties", {})
    pass(6000)
    eq({ car.engine, car.undriveable, notes() }, { 100.0, true, { BROKEN } })

    car = drive()
    car.body = 300.0
    pass(500)
    world.exported.pause(7, true)
    pass(1000)
    assert(car.engine > 100)
    exit()
    assert(car.engine > 100)
    enter(7)
    world.exported.pause(7, false)

    car = drive()
    car.body = 300.0
    pass(500)
    world.exported.pause(7, true)
    pass(1000)
    world.exported.pause(7, false)
    pass(6000)
    eq({ car.engine, notes() }, { 100.0, { BROKEN } })

    car = drive()
    car.body = 300.0
    pass(500)
    world.bags.VehicleProperties("entity:7", "VehicleProperties", {})
    car.engine = 600.0
    pass(10000)
    eq({ car.engine, notes() }, { 600.0, {} })
end)

test("a hook that waits while the player gets out harms nothing", function()
    local car, other = drive(function(config)
        config.Hooks.WillDamage = function() Wait(1000) return true end
    end)
    car.body = 950.0
    pass(500)
    exit()
    pass(2000)
    eq({ car.engine, car.handling }, { 1000.0, newCar().handling })
    enter(8)
    pass(3000)
    near(other.handling[DENT], 0.08)
    other.body = 950.0
    pass(2000)
    near(other.engine, 850)
end)

test("a repair that comes while a hook waits is kept", function()
    local car = drive(function(config)
        config.Hooks.WillDamage = function() Wait(1000) return true end
    end)
    car.engine, car.body = 950.0, 900.0
    pass(500)
    car.engine, car.body = 1000.0, 1000.0
    pass(3000)
    eq({ car.engine, car.body }, { 1000.0, 1000.0 })
end)

test("nobody is sent out of a car they left while a hook waited", function()
    local car = drive(function(config)
        config.Hooks.WillLeave = function() Wait(1000) return true end
    end)
    car.speed = 0.0
    car.body = 300.0
    pass(5500)
    exit()
    pass(3000)
    eq(world.left, {})
end)

test("an error ends the look at one car, the next one is watched again", function()
    local real, said = GetVehicleBodyHealth, {}
    local car, other = drive()
    local loud = print
    print = function(text) said[#said + 1] = text end
    GetVehicleBodyHealth = function() error("broken") end
    pass(1000)
    print, GetVehicleBodyHealth = loud, real
    eq({ #said, car.handling }, { 1, newCar().handling })
    exit()
    enter(8)
    pass(3000)
    near(other.handling[DENT], 0.08)
end)

test("texts and events that are missing in the config break nothing", function()
    local car = drive(function(config) config.Locale, config.EventRoute = nil, nil end)
    kill(car)
    eq({ car.undriveable, notes() }, { true, { "broken" } })
    car = drive(function(config) config.EventRoute.enteredVehicle, config.EventRoute.notify = nil, 5 end)
    kill(car)
    eq({ car.undriveable, notes() }, { true, { BROKEN } })
end)

test("a long time between two looks costs as much as short ones", function()
    local car = drive(function(config)
        config.Checks.calm = 2000
        config.Features.cascade = { below = 360, loss = 3 }
    end)
    worn(car, 350.0)
    local before = car.engine
    pass(20000)
    near(before - car.engine, 60, "20 seconds")
end)

test("a driver whose seat was told too early is found a moment later", function()
    local car = boot(function(config) config.Features.leave = false end)
    enter(7, 0)
    pass(5000)
    fire("esx:vehicleSeatChanged", -1)
    car.seats[0], car.seats[-1] = nil, ME
    pass(3000)
    near(car.handling[DENT], 0.08)
end)

test("above its top speed a car loses power bit by bit, below it nothing runs", function()
    local car = boot()
    car.model, car.speed = "ELEGY", 60.0
    enter(7)
    pass(2500)
    eq(#car.pulls, 0)
    car.speed = 251 / 3.6
    pass(1250)
    local count, last = #car.pulls, car.pulls[#car.pulls]
    eq({ count > 95, last < 0.8, last > 0.7 }, { true, true, true })
    pass(60000)
    eq(car.pulls[#car.pulls], -2.0)
    car.speed = 60.0
    pass(500)
    count = #car.pulls
    eq({ pass(1000) <= 5, #car.pulls }, { true, count })
    car.speed = 251 / 3.6
    pass(300)
    assert(car.pulls[#car.pulls] > 0.9, "it starts from full power again")
end)

test("a car that is not in the list has the default top speed, and the switch turns it off", function()
    local car = drive()
    car.speed = 319 / 3.6
    pass(1000)
    eq(#car.pulls, 0)
    car.speed = 321 / 3.6
    pass(1000)
    assert(#car.pulls > 50)
    car = drive(function(config) config.Features.topspeed = false end)
    car.speed = 500 / 3.6
    pass(1000)
    eq(#car.pulls, 0)
end)

test("the top speed ends with the seat", function()
    local car = drive()
    car.speed = 400 / 3.6
    pass(1000)
    exit()
    pass(300)
    local count = #car.pulls
    eq({ pass(5000), #car.pulls }, { 0, count })
end)

test("a car on its roof can not be rocked back, only when that is on and only while it lies there", function()
    local car = drive()
    car.roll, car.speed = 180.0, 0.0
    pass(1000)
    eq(world.blocked, {})
    car = drive(function(config) config.Features.overturned = true end)
    pass(1000)
    eq(world.blocked, {})
    car.roll, car.speed = 180.0, 0.0
    pass(1000)
    eq({ world.blocked[59] > 50, world.blocked[60] > 50, world.blocked[71] }, { true, true, nil })
    car.roll = 0.0
    pass(300)
    local count = world.blocked[59]
    pass(1000)
    eq(world.blocked[59], count)
end)

test("tyres go flat by themselves only when that is on", function()
    local car = drive()
    pass(600000)
    eq(car.flat, {})
    car = drive(function(config) config.Features.punctures = { minutes = 1 } end)
    pass(3600000)
    assert(next(car.flat) ~= nil, "an hour with one a minute")
    car = drive(function(config) config.Features.punctures = { minutes = 1 } end)
    --@ One may have gone flat on the way here
    car.bulletproof, car.flat = true, {}
    pass(3600000)
    eq(car.flat, {})
end)

test("soft pedals only with a controller, and the brake is back afterwards", function()
    local car = drive(function(config) config.Features.pads = { throttle = 2, brake = 2 } end)
    world.pressed = { [71] = 0.5 }
    pass(1000)
    eq({ #car.pulls, car.handling[BRAKE] }, { 0, float(1.1) })
    world.pad = true
    pass(1000)
    eq(car.pulls[#car.pulls], 0.5)
    world.pressed = { [72] = 0.5 }
    pass(100)
    near(car.handling[BRAKE], 0.55)
    world.pad = false
    pass(100)
    eq(car.handling[BRAKE], float(1.1))
    world.pad = true
    pass(1000)
    near(car.handling[BRAKE], 0.55)
    exit()
    pass(100)
    eq(car.handling, newCar().handling)
end)

test("soft pedals and the top speed work together", function()
    local car = drive(function(config) config.Features.pads = { throttle = 2, brake = 2 } end)
    world.pad, world.pressed = true, { [71] = 0.5 }
    car.speed = 330 / 3.6
    pass(270)
    local first = car.pulls[1]
    eq({ first < 0.5, first > 0.4 }, { true, true })
    pass(1000)
    eq(car.pulls[#car.pulls], -2.0)
end)
