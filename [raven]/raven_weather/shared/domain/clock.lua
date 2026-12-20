local Clock = {}
WeatherClock = Clock

local DAY <const> = 1440

local function whole(v, min, max)
    v = tonumber(v)
    if not v or v % 1 ~= 0 or v < min or v > max then
        return nil
    end
    return math.tointeger(v)
end

function Clock.normalize(c)
    c = type(c) == "table" and c or {}
    local day = math.max(100, tonumber(c.DayMs) or 2000)
    local night = math.max(100, tonumber(c.NightMs) or day)
    local dayStart = whole(c.DayStart, 0, DAY - 1) or 360
    local nightStart = whole(c.NightStart, 0, DAY - 1) or 1200
    if dayStart == nightStart then
        night = day
    end
    return { day = day, night = night, dayStart = dayStart, nightStart = nightStart }
end

local function inDay(m, r)
    if r.dayStart < r.nightStart then
        return m >= r.dayStart and m < r.nightStart
    elseif r.dayStart > r.nightStart then
        return m >= r.dayStart or m < r.nightStart
    end
    return true
end

function Clock.rate(minutes, r)
    return inDay(minutes % DAY, r) and r.day or r.night
end

local function segment(m, r)
    if r.dayStart == r.nightStart then
        return r.day, math.huge
    end
    if inDay(m, r) then
        return r.day, (r.nightStart - m) % DAY
    end
    return r.night, (r.dayStart - m) % DAY
end

local function cycleMs(r)
    if r.dayStart == r.nightStart then
        return DAY * r.day
    end
    local dayLen = (r.nightStart - r.dayStart) % DAY
    return dayLen * r.day + (DAY - dayLen) * r.night
end

function Clock.advance(minutes, ms, r)
    local m = minutes % DAY
    if ms <= 0 then
        return m
    end
    ms = ms % cycleMs(r)
    for _ = 1, 4 do
        local rate, left = segment(m, r)
        if left <= 0 then
            left = DAY
        end
        local need = left * rate
        if ms < need then
            return (m + ms / rate) % DAY
        end
        ms = ms - need
        m = (m + left) % DAY
    end
    return m
end

function Clock.minutes(s, now, r)
    if s.freeze then
        return s.minutes % DAY
    end
    return Clock.advance(s.minutes, (now - s.at) * 1000, r)
end

function Clock.split(m)
    local w = math.floor(m)
    local second = math.floor((m - w) * 60 + 0.5)
    if second >= 60 then
        second = 0
        w = (w + 1) % DAY
    end
    return w // 60, w % 60, second
end

function Clock.at(s, now, r)
    return Clock.split(Clock.minutes(s, now, r))
end

function Clock.rebase(s, now, r)
    return { minutes = Clock.minutes(s, now, r), at = now, freeze = s.freeze }
end

function Clock.set(s, now, hour, minute)
    hour, minute = whole(hour, 0, 23), whole(minute or 0, 0, 59)
    if not hour or not minute then
        return nil
    end
    return { minutes = hour * 60 + minute, at = now, freeze = s.freeze }
end

function Clock.drift(a, b)
    local d = (a - b) % DAY
    if d > DAY / 2 then
        d = d - DAY
    end
    return d
end

return Clock
