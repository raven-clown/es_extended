BreakdownCar = {}

--@ What the game knows about a car, and what is written back

local Car, Ledger = BreakdownCar, BreakdownLedger

local HANDLING <const> = "CHandlingData"
local FORCE <const> = "fInitialDriveForce"

---@return table health { engine, body, tank }
function Car.health(vehicle)
    return {
        engine = GetVehicleEngineHealth(vehicle),
        body = GetVehicleBodyHealth(vehicle),
        tank = GetVehiclePetrolTankHealth(vehicle),
    }
end

---@param now table What the car has
---@param want table What it should have
function Car.write(vehicle, now, want)
    if want.engine ~= now.engine then
        SetVehicleEngineHealth(vehicle, want.engine)
    end
    if want.body ~= now.body then
        SetVehicleBodyHealth(vehicle, want.body)
    end
    if want.tank ~= now.tank then
        SetVehiclePetrolTankHealth(vehicle, want.tank)
    end
end

--@ Only who controls a vehicle can change its health
function Car.mine(vehicle)
    return not NetworkGetEntityIsNetworked(vehicle) or NetworkHasControlOfEntity(vehicle)
end

function Car.driver(vehicle)
    return GetPedInVehicleSeat(vehicle, -1)
end

--@ A new drive force counts once the gears are set up again, and this native is what does that. It also sets the bonus on the top
--@ speed, so the car keeps the one it has
local function rebuild(vehicle)
    ModifyVehicleTopSpeed(vehicle, math.max(0.0, GetVehicleTopSpeedModifier(vehicle)))
end

---@return table handling of one car, for as long as this player drives it
function Car.handling(vehicle)
    local ledger = Ledger.new()
    local fields = {}
    local self = {}

    function self.set(field, factor)
        fields[field] = true
        local value = ledger.set(field, GetVehicleHandlingFloat(vehicle, HANDLING, field), factor)
        if value then
            SetVehicleHandlingFloat(vehicle, HANDLING, field, value + 0.0)
            if field == FORCE then
                rebuild(vehicle)
            end
        end
    end

    function self.power(factor)
        self.set(FORCE, factor)
    end

    function self.restore()
        for field in pairs(fields) do
            local value = ledger.restore(field, GetVehicleHandlingFloat(vehicle, HANDLING, field))
            if value then
                SetVehicleHandlingFloat(vehicle, HANDLING, field, value + 0.0)
                if field == FORCE then
                    rebuild(vehicle)
                end
            end
        end
        fields = {}
    end

    return self
end

return Car
