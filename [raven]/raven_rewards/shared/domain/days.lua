RewardDays = {}

--@ Days of the server. A day is a whole number that counts from 1970, it begins at the hour of the config in the time zone of the config,
--@ whatever the computer and the players think what day it is

local Days = RewardDays

local DAY <const> = 86400

--@ The number of a date, and back
---@return integer
function Days.civil(year, month, day)
    year = month <= 2 and year - 1 or year
    local era = year // 400
    local inEra = year - era * 400
    local inYear = (153 * (month + (month > 2 and -3 or 9)) + 2) // 5 + day - 1
    return era * 146097 + inEra * 365 + inEra // 4 - inEra // 100 + inYear - 719468
end

---@return integer year, integer month, integer day
function Days.date(number)
    number = number + 719468
    local era = number // 146097
    local inEra = number - era * 146097
    local years = (inEra - inEra // 1460 + inEra // 36524 - inEra // 146096) // 365
    local inYear = inEra - (365 * years + years // 4 - years // 100)
    local shifted = (5 * inYear + 2) // 153
    local month = shifted < 10 and shifted + 3 or shifted - 9
    return years + era * 400 + (month <= 2 and 1 or 0), month, inYear - (153 * shifted + 2) // 5 + 1
end

local function lengthOf(year, month)
    return Days.civil(month == 12 and year + 1 or year, month == 12 and 1 or month + 1, 1) - Days.civil(year, month, 1)
end

--@ Seconds the clock of this computer is ahead of UTC at a time
local function machine(at)
    local here, there = os.date("*t", at), os.date("!*t", at)
    return (Days.civil(here.year, here.month, here.day) - Days.civil(there.year, there.month, there.day)) * DAY + (here.hour - there.hour) * 3600 + (here.min - there.min) * 60
end

--@ "+07:00", "-3:30" or "server"
---@return integer|nil seconds, boolean|nil server
function Days.zone(raw)
    if raw == "server" then
        return 0, true
    end
    local sign, hour, minute = tostring(raw):match("^([+-]?)(%d%d?):(%d%d)$")
    hour, minute = tonumber(hour), tonumber(minute)
    if not hour or hour > 14 or minute > 59 then
        return nil
    end
    return (hour * 3600 + minute * 60) * (sign == "-" and -1 or 1)
end

---@param raw table|nil Config.Day
---@param say fun(text: string, ...)
---@return table clock { of(at), from(day), left(at), round(day) }
function Days.new(raw, round, say)
    raw = type(raw) == "table" and raw or {}
    local zone, server = Days.zone(raw.zone == nil and "server" or raw.zone)
    if not zone then
        say("Config.Day.zone has to look like \"+07:00\" or be \"server\", \"server\" is used")
        zone, server = 0, true
    end
    local cut = RavenThings.clockOf(raw.cut == nil and "0:00" or raw.cut)
    if not cut or cut >= 1440 then
        say("Config.Day.cut has to look like \"05:00\", midnight is used")
        cut = 0
    end
    local rule = Days.rule(round, say)
    local self = { round = nil }

    local function shift(at)
        return (server and machine(at) or zone) - cut * 60
    end

    ---@param at integer seconds since 1970
    ---@return integer day
    function self.of(at)
        return (at + shift(at)) // DAY
    end

    --@ The second a day begins
    function self.from(day)
        local at = day * DAY
        at = at - shift(at)
        return day * DAY - shift(at)
    end

    --@ Seconds until the next day
    function self.left(at)
        return math.max(1, self.from(self.of(at) + 1) - at)
    end

    --@ The round of the calendar a day is in
    ---@return integer first, integer days
    function self.roundOf(day)
        if rule.every == "month" then
            local year, month, date = Days.date(day)
            return day - date + 1, lengthOf(year, month)
        end
        return day - (day - rule.start) % rule.every, rule.every
    end

    self.longest = rule.every == "month" and 31 or rule.every
    return self
end

--@ A Monday
local MONDAY <const> = 4

--@ Config.Round: every = "month", "week" or a number of days with a first one
---@return table { every, start }
function Days.rule(raw, say)
    raw = type(raw) == "table" and raw or {}
    local every = raw.every
    if every == nil or every == "month" then
        return { every = "month" }
    elseif every == "week" then
        return { every = 7, start = MONDAY }
    end
    local days = RavenThings.whole(every, 1, 92)
    if not days then
        say("Config.Round.every has to be \"month\", \"week\" or a number of days from 1 to 92, \"month\" is used")
        return { every = "month" }
    end
    local start = MONDAY
    if raw.start ~= nil then
        local date = RavenThings.dateOf(raw.start)
        if date then
            start = Days.civil(date.year, date.month, date.day)
        else
            say("Config.Round.start has to look like \"2026-12-01\", a Monday is used")
        end
    end
    return { every = days, start = start }
end

return Days
