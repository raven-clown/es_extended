BreakdownFrames = {}

--@ What the game forgets every frame. Each of them only runs while its feature is on and there is something to do

local Frames, Extras, Speed = BreakdownFrames, BreakdownExtras, BreakdownSpeed

local PAD <const> = 0
--@ Steering and leaning in every direction
local LEANING <const> = { 59, 60, 61, 62, 63, 64 }
local ACCELERATE <const>, BRAKE <const> = 71, 72
local BRAKE_FORCE <const> = "fBrakeForce"

local running = {}

local function start(name, goes, frame, finish)
    if running[name] or not goes() then
        return
    end
    running[name] = true
    CreateThread(function()
        while goes() do
            frame()
            Wait(0)
        end
        running[name] = nil
        if finish then
            finish()
        end
    end)
end

---@param seat table seat.tuned is false once this player no longer drives the vehicle
function Frames.overturned(seat)
    local vehicle = seat.vehicle
    start("overturned", function()
        return seat.tuned and Extras.overturned(GetEntityRoll(vehicle), GetEntitySpeed(vehicle))
    end, function()
        for i = 1, #LEANING do
            DisableControlAction(PAD, LEANING[i], true)
        end
    end)
end

--@ The power the game takes for one frame only: above the top speed, and for soft pedals
---@param seat table seat.limit is the top speed of the vehicle or false
---@param pads table|false features.pads
function Frames.power(seat, pads)
    local vehicle, limit = seat.vehicle, seat.limit
    local pull = 1.0

    local function soft()
        return pads and not seat.dead and not IsUsingKeyboard(PAD)
    end

    local function fast()
        return limit and GetEntitySpeed(vehicle) * 3.6 > limit.speed
    end

    start("power", function()
        return seat.tuned and (fast() or soft())
    end, function()
        pull = fast() and Speed.ease(pull, limit.ease, GetFrameTime()) or 1.0
        local factor = pull
        if pads then
            local brakes = 1.0
            if soft() then
                local forward = GetEntitySpeedVector(vehicle, true).y
                local throttle, brake = Extras.pedals(forward, GetControlNormal(PAD, ACCELERATE), GetControlNormal(PAD, BRAKE))
                factor = pull > 0 and pull * Extras.soften(throttle, pads.throttle) or pull
                brakes = Extras.softenBrake(brake, pads.brake)
            end
            seat.handling.set(BRAKE_FORCE, brakes)
        end
        if factor < 1.0 then
            SetVehicleCheatPowerIncrease(vehicle, factor)
        end
    end, function()
        if pads and seat.tuned then
            seat.handling.set(BRAKE_FORCE, 1.0)
        end
    end)
end

return Frames
