EconomyPeriod = {}

local DAY <const> = 86400

--@ Seconds the server clock is ahead of UTC
function EconomyPeriod.localOffset(now)
    now = now or os.time()
    local here, utc = os.date("*t", now), os.date("!*t", now)
    here.isdst, utc.isdst = false, false
    return math.tointeger(os.time(here) - os.time(utc)) or 0
end

local function day(now, atMinutes, offset)
    return (now + offset - atMinutes * 60) // DAY
end

--@ Key of the period now falls in. Usage stored under another key counts as 0
function EconomyPeriod.key(reset, now, atMinutes, offset)
    if reset == "never" then
        return "n"
    end
    local d = day(now, atMinutes or 0, offset or 0)
    if reset == "weekly" then
        return "w" .. ((d + 3) // 7)
    end
    return "d" .. d
end

--@ Unix time of the next reset, nil for never
function EconomyPeriod.nextReset(reset, now, atMinutes, offset)
    if reset == "never" then
        return nil
    end
    atMinutes, offset = atMinutes or 0, offset or 0
    local d = day(now, atMinutes, offset)
    local nextDay
    if reset == "weekly" then
        nextDay = ((d + 3) // 7 + 1) * 7 - 3
    else
        nextDay = d + 1
    end
    return math.tointeger(nextDay * DAY - offset + atMinutes * 60)
end

local function hash(s)
    local h = 2166136261
    for i = 1, #s do
        h = ((h ~ s:byte(i)) * 16777619) & 0xffffffff
    end
    return h
end

--@ The same n entries for the same seed, a different set when the seed changes
function EconomyPeriod.pick(list, n, seed)
    local order = {}
    for i = 1, #list do
        order[i] = list[i]
    end
    local state = hash(seed)
    for i = #order, 2, -1 do
        state = (state * 1103515245 + 12345) & 0x7fffffff
        local j = state % i + 1
        order[i], order[j] = order[j], order[i]
    end
    local out = {}
    for i = 1, math.min(n, #order) do
        out[i] = order[i]
    end
    return out
end

--@ Offers of a shop on sale in this period. Offers with rotate = true take turns, rotation.pick at a time
function EconomyPeriod.active(shop, now, offset)
    if not shop.rotation then
        return shop.offers
    end
    local pool = {}
    for i = 1, #shop.offers do
        if shop.offers[i].rotate then
            pool[#pool + 1] = shop.offers[i]
        end
    end
    local r = shop.rotation
    local chosen = EconomyPeriod.pick(pool, r.pick, shop.id .. "|" .. EconomyPeriod.key(r.reset, now, r.resetAt, offset))
    local on = {}
    for i = 1, #chosen do
        on[chosen[i]] = true
    end
    local out = {}
    for i = 1, #shop.offers do
        local o = shop.offers[i]
        if not o.rotate or on[o] then
            out[#out + 1] = o
        end
    end
    return out, EconomyPeriod.nextReset(r.reset, now, r.resetAt, offset)
end

return EconomyPeriod
