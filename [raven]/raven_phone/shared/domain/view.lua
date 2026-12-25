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

--@ A button that is held moves on with the time, not with the frames
---@param way integer -1, 0 or 1
---@param range table { least, most }
function View.move(now, way, speed, seconds, range)
    return within(now + way * speed * seconds, range[1], range[2])
end

--@ Where to look to have something in the middle
---@return number tilt, number heading Degrees
function View.towards(x, y, z)
    return math.deg(math.atan(z, math.sqrt(x * x + y * y))), math.deg(math.atan(-x, y)) % 360.0
end

local KEYS <const> = { ENTER = true, SPACE = true, TAB = true, BACKSPACE = true, ESCAPE = true, UP = true, DOWN = true, LEFT = true, RIGHT = true }
local ACTIONS <const> = { "take", "leave", "higher", "lower", "shape", "blur", "timer", "flash", "left", "right", "grid", "look", "front", "pose" }

--@ The keys the page can work with, and what is wrong with the others
---@param keys table Config.Camera.keys
---@return table keys { [action] = key }, string[] wrong
function View.keys(keys)
    local out, wrong, used = {}, {}, {}
    for _, action in ipairs(ACTIONS) do
        local key = keys[action]
        if key then
            local name = tostring(key):upper()
            if not (KEYS[name] or name:match("^[A-Z0-9]$")) then
                wrong[#wrong + 1] = ("%s is no key for %s"):format(name, action)
            elseif used[name] then
                wrong[#wrong + 1] = ("%s is there for %s and %s"):format(name, used[name], action)
            else
                out[action], used[name] = name, action
            end
        end
    end
    return out, wrong
end

--@ What does not work the way it is written in Config.Camera
---@return string[]
function View.problems(camera)
    local _, wrong = View.keys(camera.keys)
    local first = false
    for _, shape in ipairs(camera.shapes) do
        local w, h = tostring(shape):match("^(%d%d?%d?):(%d%d?%d?)$")
        if shape ~= "full" and not (w and tonumber(w) > 0 and tonumber(h) > 0) then
            wrong[#wrong + 1] = ("%s is no shape"):format(tostring(shape))
        end
        first = first or shape == camera.shape
    end
    if not first then
        wrong[#wrong + 1] = ("shape %s is not one of the shapes"):format(tostring(camera.shape))
    end
    return wrong
end

--@ What is sharp when something that far away is
---@return number near, number far
function View.sharp(distance)
    return distance * 0.55, distance * 1.6 + 0.2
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
