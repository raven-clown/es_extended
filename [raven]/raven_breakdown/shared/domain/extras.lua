BreakdownExtras = {}

--@ The rules of what is off by default: cars on their roof, flat tyres, soft pedals

local Extras = BreakdownExtras

local TILTED <const> = 75.0
local SLOW <const> = 2.0
--@ Driving, in m/s. A standing car gets no flat tyre
local DRIVING <const> = 3.0

--@ Tyres as the game numbers them, by how many wheels there are
local WHEELS <const> = {
    [2] = { 0, 4 },
    [3] = { 0, 4, 5 },
    [4] = { 0, 1, 4, 5 },
}
local MANY <const> = { 0, 1, 2, 3, 4, 5 }

---@param roll number Degrees
---@param speed number m/s
---@return boolean
function Extras.overturned(roll, speed)
    return math.abs(roll) > TILTED and speed < SLOW
end

---@param speed number m/s
---@param seconds number Since the last look
---@param minutes number How long it takes on average
---@param draw number 0 to 1
---@return boolean
function Extras.punctured(speed, seconds, minutes, draw)
    return speed > DRIVING and draw < 1.0 - math.exp(-seconds / (minutes * 60.0))
end

---@param count integer How many wheels the vehicle has
---@param draw number 0 to 1
---@return integer|nil tyre nil without wheels
function Extras.tyre(count, draw)
    if count < 2 then
        return nil
    end
    local list = WHEELS[count] or MANY
    return list[math.min(#list, math.floor(draw * #list) + 1)]
end

--@ A pedal pressed halfway does less than half, fully pressed it does all
---@param pressed number 0 to 1
---@param curve number 1 changes nothing
---@return number factor Of what the game would do
function Extras.soften(pressed, curve)
    if pressed <= 0.01 or pressed >= 1.0 then
        return 1.0
    end
    return math.max(0.1, pressed ^ (curve - 1.0))
end

--@ The brake is written into the handling, so it moves in steps
---@return number factor
function Extras.softenBrake(pressed, curve)
    return math.floor(Extras.soften(pressed, curve) * 10.0 + 0.5) / 10.0
end

--@ In reverse the two pedals swap what they do
---@param forward number m/s, below 0 backwards
---@param right number The pedal that goes forward
---@param left number The other one
---@return number throttle
---@return number brake
function Extras.pedals(forward, right, left)
    if forward < -0.5 or forward < 0.5 and left > right then
        return left, right
    end
    return right, left
end

return Extras
