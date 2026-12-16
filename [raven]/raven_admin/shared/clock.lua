local Clock = {}
AdminClock = Clock

local DAY <const> = 1440

local function current(s, now)
    if s.freeze then
        return s.minutes % DAY
    end
    return (s.minutes + (now - s.at) * 1000 / s.rate) % DAY
end

function Clock.at(s, now)
    local m = current(s, now)
    local whole = math.floor(m)
    local second = math.floor((m - whole) * 60 + 0.5)
    if second >= 60 then
        second = 0
        whole = (whole + 1) % DAY
    end
    return whole // 60, whole % 60, second
end

function Clock.rebase(s, now)
    return { minutes = current(s, now), at = now, rate = s.rate, freeze = s.freeze }
end

local function int(v, min, max)
    v = tonumber(v)
    if not v or v % 1 ~= 0 or v < min or v > max then
        return nil
    end
    return math.tointeger(v)
end

function Clock.set(s, now, hour, minute)
    hour, minute = int(hour, 0, 23), int(minute, 0, 59)
    if not hour or not minute then
        return nil
    end
    return { minutes = hour * 60 + minute, at = now, rate = s.rate, freeze = s.freeze }
end

return Clock
