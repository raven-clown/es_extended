RavenLimits = {}

--@ How often something can be done: { count = 5, hours = 24 }, { count = 1, every = "day", at = "06:00" } or { count = 1, ever = true },
--@ for each player, job or the whole server. Needs shared/domain/things.lua

local Limits, Things = RavenLimits, RavenThings
local PERIODS <const> = { hour = true, day = true, week = true, month = true }
local OWNERS <const> = { player = true, job = true, server = true }
--@ The size of the column in the database, see adapters/counters.lua
local NAME_MOST <const> = 100

function Limits.named(name, say)
    return #name <= NAME_MOST or say("%s is too long to be saved, %d characters is the most", name, NAME_MOST)
end

---@param own string The name when the config gives none
function Limits.read(raw, say, own)
    local count = type(raw) == "table" and Things.whole(raw.count == nil and 1 or raw.count, 1)
    local seconds = count and Things.secondsOf(raw)
    if not count or seconds < 1 and not raw.every and raw.ever ~= true then
        return say("limit has to look like { count = 5, hours = 24 }")
    end
    local out = { name = "limit:" .. (raw.name or own), count = count, per = raw.per or "player" }
    Limits.named(out.name, say)
    if not OWNERS[out.per] then
        return say("limit: per has to be \"player\", \"job\" or \"server\"")
    end
    if raw.ever == true then
        out.ever = true
    elseif raw.every then
        if not PERIODS[raw.every] then
            return say("limit: every has to be \"hour\", \"day\", \"week\" or \"month\"")
        end
        out.every, out.at = raw.every, Things.clockOf(raw.at or "0:00")
        if not out.at or out.at == 1440 then
            return say("limit: at has to look like \"06:00\"")
        end
        out.on = raw.every == "week" and Things.DAYS[raw.on or "mon"] or raw.every == "month" and Things.whole(raw.on or 1, 1, 28) or nil
        if not out.on and (raw.every == "week" or raw.every == "month") then
            return say("limit: on has to be a day like \"mon\" for a week, 1 to 28 for a month")
        end
    else
        out.seconds = seconds
    end
    return out
end

--@ Who a limit counts for. The names of the others can not be the identifier of a player
function Limits.owner(limit, identifier, job)
    if limit.per == "server" then
        return "#server"
    end
    return limit.per == "job" and "#job:" .. tostring(job) or identifier
end

--@ When the hour, day, week or month that runs now began and when it is over
---@return integer from, integer to Unix times
function Limits.period(limit, now)
    local date = os.date("*t", now)
    if limit.every == "hour" then
        local from = now - date.min * 60 - date.sec
        return from, from + 3600
    end
    if limit.every == "month" then
        local function month(step)
            return os.time({ year = date.year, month = date.month + step, day = limit.on, hour = limit.at // 60, min = limit.at % 60, sec = 0 })
        end
        local step = month(0) > now and -1 or 0
        return month(step), month(step + 1)
    end
    local length = limit.every == "week" and 7 or 1
    local back = limit.every == "week" and (date.wday - limit.on) % 7 or 0
    if Things.at(date, -back, limit.at) > now then
        back = back + length
    end
    return Things.at(date, -back, limit.at), Things.at(date, length - back, limit.at)
end

--@ A limit counts from the first time until its time is over, or from the start of its day, week or month
---@param used integer|nil
---@param since integer|nil Unix time of the first one
---@return integer used, integer since, integer left Seconds until it starts over, 0 when it can be used, -1 when it never does
function Limits.used(limit, used, since, now)
    if limit.ever then
        used = used or 0
        return used, used > 0 and since or now, used >= limit.count and -1 or 0
    end
    if limit.every then
        local from, to = Limits.period(limit, now)
        if not since or since < from or since > now then
            return 0, now, 0
        end
        return used, since, used >= limit.count and to - now or 0
    end
    if not since or now - since >= limit.seconds or now < since then
        return 0, now, 0
    end
    return used, since, used >= limit.count and limit.seconds - (now - since) or 0
end

return Limits
