ExpireTime = {}

local UNITS <const> = { s = 1, sec = 1, m = 60, min = 60, h = 3600, hour = 3600, d = 86400, day = 86400 }
local MAX <const> = 315360000

local function whole(n)
    if type(n) ~= "number" or n ~= n or n == math.huge or n == -math.huge then
        return nil
    end
    n = math.floor(n)
    if n < 1 or n > MAX then
        return nil
    end
    return n
end

function ExpireTime.seconds(spec)
    local t = type(spec)
    if t == "number" then
        return whole(spec)
    end
    if t == "string" then
        local n, unit = spec:lower():match("^%s*([%d%.]+)%s*(%a+)%s*$")
        local mul = unit and UNITS[unit]
        return mul and whole(tonumber(n) * mul) or nil
    end
    if t == "table" then
        local mul, n = UNITS[spec[1]], tonumber(spec[2])
        return mul and n and whole(n * mul) or nil
    end
    return nil
end

function ExpireTime.date(unix)
    return os.date("%d/%m/%Y %H:%M", math.floor(unix))
end

function ExpireTime.left(unix, now)
    local s = math.max(0, math.floor(unix - now))
    local d, h, m = s // 86400, (s % 86400) // 3600, (s % 3600) // 60
    if d > 0 then
        return ("%dd %dh"):format(d, h)
    end
    if h > 0 then
        return ("%dh %dm"):format(h, m)
    end
    if m > 0 then
        return ("%dm"):format(m)
    end
    return "<1m"
end
