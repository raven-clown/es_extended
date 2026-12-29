--@ Watches the vehicle this player sits in. On foot nothing here runs

local Car, Damage, Extras, Frames = BreakdownCar, BreakdownDamage, BreakdownExtras, BreakdownFrames
local Pause, Settings, Speed = BreakdownPause, BreakdownSettings, BreakdownSpeed

--@ Mistakes in the config are told in the server console
local settings <const> = Settings.read(Config, function() end)
local health <const>, features <const>, checks <const> = settings.health, settings.features, settings.checks
local limits <const> = Speed.read(Config.TopSpeed, joaat, function() end)

local BOATS <const> = 14
local DENTS <const>, SHOTS <const>, IMPACTS <const> = "fDeformationDamageMult", "fWeaponDamageMult", "fCollisionDamageMult"
--@ A car this slow stands, in m/s
local STANDING <const> = 0.5

--@ { vehicle, driver, class, boat, quiet = no crash counts before this time, last = health after the last look, handling, tuned,
--@   limit = its top speed, dead, stalled, limping, leaving, standing } or nil
local seat = nil
local looping = false

---@return integer|nil vehicle
---@return boolean|nil driver
local function place()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 then
        return nil
    end
    return vehicle, Car.driver(vehicle) == ped
end

local function empties(boat)
    return features.leave and features.stall and not features.limp and (features.leave.boats or not boat)
end

---@return table|nil seat nil when there is nothing to do in it
local function sit(vehicle, driver)
    local number = GetVehicleClass(vehicle)
    local class, boat = Settings.class(settings, number), number == BOATS
    if not class or not driver and not empties(boat) then
        return nil
    end
    return {
        vehicle = vehicle, driver = driver, class = class, boat = boat, quiet = GetGameTimer() + checks.settle,
        handling = driver and Car.handling(vehicle) or nil,
        limit = driver and features.topspeed and Speed.of(limits, GetEntityModel(vehicle)),
    }
end

local function tune(car)
    for field, feature in pairs({ [DENTS] = features.dents, [SHOTS] = features.shots, [IMPACTS] = features.impacts }) do
        if feature then
            car.handling.set(field, feature.factor)
        end
    end
    car.tuned = true
end

--@ Puts everything back the game does not put back by itself
local function release(car)
    if DoesEntityExist(car.vehicle) then
        if car.tuned then
            car.handling.restore()
        end
        if car.stalled then
            SetVehicleUndriveable(car.vehicle, false)
        end
        if car.limping then
            SetVehicleMaxSpeed(car.vehicle, 0.0)
        end
    end
    car.tuned, car.last, car.dead, car.stalled, car.limping, car.leaving, car.standing = false, nil, nil, nil, nil, nil, nil
end

local function breakDown(car, silent)
    local limp <const>, vehicle <const> = features.limp, car.vehicle
    car.dead = true
    if limp then
        car.limping = true
        SetVehicleMaxSpeed(vehicle, limp.speed / 3.6)
    elseif features.stall then
        car.stalled = true
        SetVehicleUndriveable(vehicle, true)
    else
        return
    end
    if silent then
        return
    end
    car.leaving = empties(car.boat)
    if features.notice then
        local code = limp and "limping" or "broken"
        RavenHooks.run("Notify", Config.Locale[code] or code, "error", code)
    end
    RavenHooks.run("BrokeDown", vehicle, limp ~= false)
end

local function revive(car)
    local vehicle <const>, stalled <const>, limping <const> = car.vehicle, car.stalled, car.limping
    car.dead, car.stalled, car.limping, car.leaving, car.standing = nil, nil, nil, nil, nil
    if stalled then
        SetVehicleUndriveable(vehicle, false)
        SetVehicleEngineOn(vehicle, true, true, false)
    elseif limping then
        SetVehicleMaxSpeed(vehicle, 0.0)
    else
        return
    end
    RavenHooks.run("Repaired", vehicle)
end

--@ Once for each time the car breaks down, so whoever gets back in can sit there
local function getOut(car, time)
    if not car.leaving then
        return
    end
    if GetEntitySpeed(car.vehicle) > STANDING then
        car.standing = nil
        return
    end
    car.standing = car.standing or time
    if time - car.standing >= features.leave.after * 1000 then
        car.leaving = nil
        if RavenHooks.allow("WillLeave", car.vehicle) then
            TaskLeaveVehicle(PlayerPedId(), car.vehicle, 0)
        end
    end
end

local function flatten(vehicle, seconds)
    if not Extras.punctured(GetEntitySpeed(vehicle), seconds, features.punctures.minutes, math.random()) or not GetVehicleTyresCanBurst(vehicle) then
        return
    end
    local tyre = Extras.tyre(GetVehicleNumberOfWheels(vehicle), math.random())
    if tyre and not IsVehicleTyreBurst(vehicle, tyre, false) then
        SetVehicleTyreBurst(vehicle, tyre, false, 1000.0)
    end
end

---@return integer wait ms until the next look
local function drive(car)
    local vehicle <const>, time <const> = car.vehicle, GetGameTimer()
    if IsEntityDead(vehicle) or Pause.on(vehicle) then
        release(car)
        return checks.calm
    end
    if not Car.mine(vehicle) then
        return checks.calm
    end
    if not car.tuned then
        tune(car)
    end

    local seconds = math.min(1.0, (time - (car.at or time)) / 1000)
    local now, fresh, want = Car.health(vehicle), not car.last or time < car.quiet, nil
    car.at = time
    if fresh then
        want = Damage.first(now, health)
    else
        local hit = Damage.hit(car.last, now, features.crash, car.class)
        if hit and hit > 0 and not RavenHooks.allow("WillDamage", vehicle, hit) then
            hit = nil
        end
        want = Damage.step(car.last, now, hit, settings, seconds, GetIsVehicleEngineRunning(vehicle))
    end
    Car.write(vehicle, now, want)
    car.last = want

    local dead = Damage.isDead(want.engine, health.floor)
    if dead and not car.dead then
        breakDown(car, fresh)
    elseif not dead and car.dead then
        revive(car)
    elseif car.stalled and GetIsVehicleEngineRunning(vehicle) then
        SetVehicleUndriveable(vehicle, true)
    end
    car.handling.power(Damage.power(want.engine, health.floor, features))

    getOut(car, time)
    if features.punctures and seconds > 0 then
        flatten(vehicle, seconds)
    end
    if features.overturned then
        Frames.overturned(car)
    end
    if features.pads or car.limit then
        Frames.power(car, features.pads)
    end
    return want.drain and checks.fast or checks.calm
end

--@ Everyone gets out by themself, so nobody has to be told over the network
local function ride(car)
    local vehicle <const>, time <const> = car.vehicle, GetGameTimer()
    if IsEntityDead(vehicle) or Pause.on(vehicle) then
        car.dead, car.leaving, car.standing = nil, nil, nil
        car.quiet = time + checks.settle
        return checks.passenger
    end
    local dead = Damage.looksDead(GetVehicleEngineHealth(vehicle), health.floor)
    if dead and not car.dead then
        car.leaving = time >= car.quiet
    elseif not dead then
        car.leaving, car.standing = nil, nil
    end
    car.dead = dead
    getOut(car, time)
    return checks.passenger
end

local function change()
    local vehicle, driver = place()
    if seat and (seat.vehicle ~= vehicle or seat.driver ~= driver) then
        if seat.driver then
            release(seat)
        end
        seat = nil
    end
    if vehicle and not seat then
        seat = sit(vehicle, driver)
    end
end

local function look()
    change()
    if not seat or looping then
        return
    end
    looping = true
    CreateThread(function()
        while seat do
            Wait(seat.driver and drive(seat) or ride(seat))
            change()
        end
        looping = false
    end)
end

for _, name in ipairs({ Config.EventRoute.enteredVehicle, Config.EventRoute.exitedVehicle, Config.EventRoute.seatChanged }) do
    AddEventHandler(name, look)
end

--@ The framework is about to write the old damage of this car into it
if (Config.EventRoute.propertiesState or "") ~= "" then
    AddStateBagChangeHandler(Config.EventRoute.propertiesState, nil, function(bagName)
        if seat and GetEntityFromStateBagName(bagName) == seat.vehicle then
            seat.quiet = GetGameTimer() + checks.settle
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and seat then
        if seat.driver then
            release(seat)
        end
        seat = nil
    end
end)

--@ True while the engine is dead: the car stands, or crawls with features.limp. False for a paused vehicle and for a class that is off
---@param vehicle integer the handle of the vehicle
---@return boolean
exports("isBroken", function(vehicle)
    vehicle = math.tointeger(tonumber(vehicle))
    if not vehicle or vehicle == 0 or not DoesEntityExist(vehicle) or not IsEntityAVehicle(vehicle) then
        return false
    end
    return Settings.class(settings, GetVehicleClass(vehicle)) ~= false and (features.stall or features.limp) ~= false
        and not Pause.on(vehicle) and Damage.looksDead(GetVehicleEngineHealth(vehicle), health.floor)
end)

--@ Started while somebody already sits in a car
CreateThread(look)
