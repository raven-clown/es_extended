AgencySpan = {}

--@ Days, weeks and months of the server clock, and how much of a span lies in another. A span has its first moment in it and its last one not

local Span = AgencySpan

--@ Midnight of the day so many days before. Also right on days that have 23 or 25 hours
---@return integer
function Span.day(now, back)
    local date = os.date("*t", now)
    return os.time({ year = date.year, month = date.month, day = date.day - (back or 0), hour = 0 })
end

--@ The midnights around the last days, today is the last one: count + 1 moments
---@return integer[]
function Span.days(now, count)
    local out = {}
    for i = 1, count + 1 do
        out[i] = Span.day(now, count - i)
    end
    return out
end

---@param first integer the day a week begins with, 1 is Monday
---@return integer
function Span.week(now, first)
    local wday = (os.date("*t", now).wday + 5) % 7 + 1
    return Span.day(now, (wday - first) % 7)
end

---@return integer
function Span.month(now)
    local date = os.date("*t", now)
    return os.time({ year = date.year, month = date.month, day = 1, hour = 0 })
end

--@ How many seconds of [from, to) are in [start, stop)
---@return integer
function Span.within(from, to, start, stop)
    return math.max(0, math.min(to, stop) - math.max(from, start))
end

return Span
