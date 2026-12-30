HudValues = {}

--@ What the game tells, as the numbers on the screen

local Values = HudValues

local PER_UNIT <const> = { kmh = 3.6, mph = 2.236936 }
local FEET <const> = 3.28084
--@ m/s below which a vehicle stands
local STANDS <const> = 0.5
local STEP <const> = 40

local function round(value)
    return math.floor(value + 0.5)
end

---@return integer 0 to 100
function Values.share(value, most)
    local part = value / most
    if part ~= part or most <= 0 then
        return 0
    end
    return round(math.max(0, math.min(1, part)) * 100)
end

--@ A player dies at 100, so that is where the bar is empty
function Values.health(health, most)
    if most <= 100 then
        most = 200
    end
    local value = Values.share(health - 100, most - 100)
    return health > 100 and math.max(1, value) or value
end

---@param scale string "tank": level counts in liters of the tank, "percent": level goes to 100
function Values.fuel(level, tank, scale)
    if scale == "percent" or tank <= 0 then
        return Values.share(level, 100)
    end
    return Values.share(level, tank)
end

function Values.tyre(health, burst)
    return burst and 0 or math.max(1, Values.share(health, 1000))
end

---@param dead number The health at which it does not run any more
function Values.engine(health, dead)
    return Values.share(health - dead, 1000 - dead)
end

--@ -1 is R and 0 is N
---@param now table { engine, forward = m/s along the vehicle, gear }
---@return integer
function Values.gear(now)
    if not now.engine or math.abs(now.forward) < STANDS then
        return 0
    elseif now.forward < 0 then
        return -1
    end
    return math.max(1, now.gear)
end

---@return number 0.0 to 8.0
function Values.revs(value, engine)
    if not engine then
        return 0.0
    end
    return round(math.max(0, math.min(1, value)) * 80) / 10
end

function Values.speed(metres, units)
    return round(math.abs(metres) * PER_UNIT[units])
end

--@ Meters, or feet next to mph
function Values.height(metres, units)
    return round(units == "mph" and metres * FEET or metres)
end

--@ The end of the dial, longer when the vehicle is faster than the usual one
---@param usual integer
---@param fastest number|nil m/s
---@return integer
function Values.top(usual, fastest, units)
    local need = fastest and fastest * PER_UNIT[units] or 0
    if need <= usual then
        return usual
    end
    return usual + math.ceil((need - usual) / STEP) * STEP
end

---@param format string dd and d, mm and m, yyyy and yy
function Values.date(format, year, month, day)
    return (format:gsub("%a+", function(part)
        local kind = part:sub(1, 1):lower()
        local value = kind == "d" and day or kind == "m" and month or kind == "y" and year
        if not value then
            return part
        elseif kind == "y" then
            return #part > 2 and tostring(year) or ("%02d"):format(year % 100)
        end
        return #part > 1 and ("%02d"):format(value) or tostring(value)
    end))
end

function Values.clock(hours, minutes, twelve)
    if not twelve then
        return ("%02d:%02d"):format(hours, minutes)
    end
    return ("%d:%02d %s"):format((hours + 11) % 12 + 1, minutes, hours < 12 and "AM" or "PM")
end

--@ { true, false, true } as 5, the first one is bit 0
---@param list boolean[]
---@return integer
function Values.mask(list)
    local out = 0
    for i, on in ipairs(list) do
        if on then
            out = out | (1 << (i - 1))
        end
    end
    return out
end

function Values.has(mask, index)
    return mask & (1 << index) ~= 0
end

function Values.flip(mask, index)
    return mask ~ (1 << index)
end

--@ 1 left, 2 right, 3 both
function Values.turn(lights)
    return (tonumber(lights) or 0) & 3
end

return Values
