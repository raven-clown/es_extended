PhoneView = {}

--@ Where the camera of the phone is and how much it sees

local View = PhoneView

local function within(value, least, most)
    return math.max(least, math.min(most, value))
end

--@ Twice the zoom shows half as much of the middle
---@param angle number Degrees from the top to the bottom at 1
---@return number degrees
function View.angle(angle, zoom)
    return within(math.deg(2 * math.atan(math.tan(math.rad(angle) / 2) / zoom)), 1.5, 120.0)
end

---@return number zoom Between the first and the last step
function View.zoom(value, steps)
    return within(tonumber(value) or 1.0, steps[1] + 0.0, steps[#steps] + 0.0)
end

--@ The short way round: 350 to 10 is 20
---@return number degrees -180 to 180
function View.between(from, to)
    return (to - from + 180.0) % 360.0 - 180.0
end

--@ The camera goes on in one curve instead of jumping to where it was moved
---@param seconds number Since the last picture
function View.glide(now, to, seconds)
    return now + (to - now) * (1.0 - math.exp(-14.0 * seconds))
end

function View.tilt(value)
    return within(value, -75.0, 75.0)
end

--@ In front of the body and over the feet
---@param place table Config.Camera.place.back
---@return number x, number y, number z From the middle of the body
function View.back(heading, place)
    local way = math.rad(heading)
    return -math.sin(way) * place.ahead, math.cos(way) * place.ahead, place.up
end

--@ In front of the face, moved around it by turn and tilt
---@param place table Config.Camera.place.selfie
---@return number x, number y, number z From the face
function View.selfie(heading, turn, tilt, place)
    local way = math.rad(heading + within(turn, -place.turn, place.turn))
    local up = math.rad(within(tilt, -place.tilt, place.tilt))
    local flat = math.cos(up) * place.ahead
    local x, y = -math.sin(way), math.cos(way)
    return x * flat + y * place.side, y * flat - x * place.side, math.sin(up) * place.ahead + place.up
end

return View
