HudCar = {}

--@ The vehicle the player sits in. Its loop only runs while there is one

local Car, Page, View, Strap = HudCar, HudPage, HudView, HudStrap
local features <const>, set <const> = Page.features, Page.set
local yes <const>, Values <const>, Turn <const> = Page.yes, HudValues, HudValues.turn

--@ Tyres of the game: front left, front right, rear left, rear right. A bike has the first and the third
local TYRES <const> = { 0, 1, 4, 5 }
local BIKE <const> = { 0, 4 }
--@ Looks between two of the slow values
local SLOW <const> = 4
local LOCKED <const> = 2

local models = {}
for name, own in pairs(set.models) do
    models[joaat(name)] = own
end

--@ { vehicle, seat, kind, belt, top, gears, tank }
local now = nil

---@return table|nil
function Car.now()
    return now
end

local function seatOf(ped, vehicle)
    for seat = -1, GetVehicleModelNumberOfSeats(GetEntityModel(vehicle)) - 2 do
        if GetPedInVehicleSeat(vehicle, seat) == ped then
            return seat
        end
    end
end

local function wide(on)
    return on or false
end

---@return integer[]|false percent of each tyre
function Car.tyres(car)
    if car.kind ~= "car" and car.kind ~= "bike" then
        return false
    end
    local tyres = {}
    for i, id in ipairs(car.kind == "bike" and BIKE or TYRES) do
        tyres[i] = Values.tyre(GetTyreHealth(car.vehicle, id), yes(IsVehicleTyreBurst(car.vehicle, id, false)))
    end
    return tyres
end

---@return integer mask of the open ones, the hood is 4 and the trunk 5
function Car.doors(car)
    if car.kind ~= "car" then
        return 0
    end
    local open = {}
    for door = 0, 5 do
        open[door + 1] = GetVehicleDoorAngleRatio(car.vehicle, door) > 0.1
    end
    return Values.mask(open)
end

---@return boolean
function Car.locked(car)
    return GetVehicleDoorLockStatus(car.vehicle) >= LOCKED
end

--@ Doors, tyres and tank do not change ten times a second
local function slow(car, values)
    local dials, vehicle = features.dials, car.vehicle
    values.top = car.top
    values.gears = car.gears
    values.fuel = wide(dials.fuel and (Values.share(RavenHooks.ask("Fuel", nil, vehicle) or Values.fuel(GetVehicleFuelLevel(vehicle), car.tank, set.fuel), 100)))
    values.body = wide(dials.engine and Values.engine(GetVehicleEngineHealth(vehicle), set.engineDead))
    values.lock = wide(dials.lock and Car.locked(car))
    values.tyres = wide(dials.tyres and Car.tyres(car))
    values.doors = dials.doors and Car.doors(car) or 0
    if car.kind == "plane" then
        values.height = Values.height(math.max(0.0, GetEntityCoords(vehicle).z), set.units)
    end
end

local function look(car, turn)
    local vehicle, dials = car.vehicle, features.dials
    local speed = Values.speed(GetEntitySpeed(vehicle), set.units)
    local mark = Strap.look(speed)
    if not dials or not View.shown() then
        return
    end
    local values = { kind = car.kind, speed = speed }
    if car.kind ~= "slow" then
        local engine = yes(GetIsVehicleEngineRunning(vehicle))
        values.rpm = Values.revs(GetVehicleCurrentRpm(vehicle), engine)
        values.gear = (car.kind == "car" or car.kind == "bike") and Values.gear({
            engine = engine, forward = GetEntitySpeedVector(vehicle, true).y, gear = GetVehicleCurrentGear(vehicle),
        }) or false
        values.belt = mark
        values.turn = dials.signals and Turn(GetVehicleIndicatorLights(vehicle)) or 0
        values.hand = wide(dials.handbrake and yes(GetVehicleHandbrake(vehicle)))
        values.brake = speed > 0 and GetVehicleWheelBrakePressure(vehicle, 0) > 0.05
        if dials.lamps then
            local _, low, high = GetVehicleLightsState(vehicle)
            values.lamp = yes(high) and 2 or yes(low) and 1 or 0
        end
        if car.kind == "boat" then
            values.heading = math.floor(360.5 - GetEntityHeading(vehicle)) % 360
        end
        if turn % SLOW == 0 then
            slow(car, values)
        end
    end
    Page.put("car", values)
    Page.flush()
end

local function leave(ped)
    now = nil
    Strap.leave(ped)
    View.drive(false)
end

local function ride(car)
    local turn = 0
    while now == car do
        local ped = PlayerPedId()
        if GetVehiclePedIsIn(ped, false) ~= car.vehicle then
            return leave(ped)
        end
        if GetPedInVehicleSeat(car.vehicle, car.seat) ~= ped then
            local seat = seatOf(ped, car.vehicle)
            if seat then
                car.seat = seat
                Strap.enter(ped, car.belt)
            end
        end
        look(car, turn)
        turn = View.shown() and turn + 1 or 0
        Wait(set.update.vehicle)
    end
end

local function enter(ped, vehicle)
    local model = GetEntityModel(vehicle)
    local kind = HudVehicles.of({ class = GetVehicleClass(vehicle), model = model, quad = yes(IsThisModelAQuadbike(model)) }, models)
    now = {
        vehicle = vehicle, seat = seatOf(ped, vehicle) or 0, kind = kind.kind, belt = kind.belt,
        top = kind.top or kind.kind ~= "slow" and Values.top(set.tops[kind.kind], GetVehicleEstimatedMaxSpeed(vehicle), set.units) or 0,
        gears = GetVehicleHighGear(vehicle), tank = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fPetrolTankVolume"),
    }
    Page.forget("car")
    Strap.enter(ped, kind.belt)
    View.drive(true)
    --@ The look at the player on foot also sees when they are out again
    if features.dials or features.belt or features.panel then
        local car = now
        CreateThread(function()
            ride(car)
        end)
    end
end

--@ With each look: into a vehicle, out of it, or straight into another one
function Car.look(ped)
    local vehicle = GetVehiclePedIsIn(ped, false)
    if now and now.vehicle ~= vehicle then
        leave(ped)
    end
    if not now and vehicle ~= 0 then
        enter(ped, vehicle)
    end
end
