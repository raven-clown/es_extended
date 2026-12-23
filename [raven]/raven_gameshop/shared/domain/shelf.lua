GameshopShelf = {}

--@ What a set offers right now: prizes that change every day or week, an offer of its own for every player, and prizes that are only
--@ there for some time. Everything comes out of the clock and a seed, so nothing has to be saved and a restart changes nothing

local Things, Limits = RavenThings, RavenLimits
local Shelf = GameshopShelf
local OFF_MOST <const> = 95

--@ rotate = { show = 4, every = "week", on = "mon", at = "06:00", personal = true, off = { 10, 50 }, buy = 1 }
---@return table|nil rotate
function Shelf.read(raw, say, set)
    local show = type(raw) == "table" and Things.whole(raw.show, 1)
    if not show then
        return say("rotate has to look like { show = 4, every = \"week\" }")
    end
    if set.kind == "all" or set.pool then
        return say("rotate is for sets of the kind pick, and for draws without a pool")
    end
    local time = Limits.read({ every = raw.every, on = raw.on, at = raw.at, days = raw.days, hours = raw.hours, minutes = raw.minutes }, function(text, ...)
        return say("rotate: " .. text, ...)
    end, set.name)
    if not time then
        return nil
    end
    if time.seconds and (raw.at ~= nil or raw.on ~= nil) then
        return say("rotate: at and on go with every, days and hours count on their own")
    end
    if time.seconds and time.seconds < 60 then
        return say("rotate: a minute is the least")
    end
    local out = { show = show, every = time.every, on = time.on, at = time.at, seconds = time.seconds, personal = raw.personal == true, prizes = {} }
    if raw.off ~= nil then
        local least = Things.whole(type(raw.off) == "table" and (raw.off.min or raw.off[1]) or raw.off, 0, OFF_MOST)
        local most = type(raw.off) == "table" and Things.whole(raw.off.max or raw.off[2], 0, OFF_MOST) or least
        if not least or not most or most < least then
            return say("rotate: off is percent up to %d, 20 or { 10, 50 }", OFF_MOST)
        end
        out.off = { least = least, most = most }
    end
    if raw.buy ~= nil then
        out.buy = Things.whole(raw.buy, 1)
        if not out.buy then
            return say("rotate: buy has to be a whole number from 1")
        end
    end
    if (out.off or out.buy) and set.kind ~= "pick" then
        return say("rotate: off and buy are for sets of the kind pick")
    end
    for _, prize in ipairs(set.prizes) do
        if not prize.fixed and not prize.open then
            out.prizes[#out.prizes + 1] = prize
        end
    end
    if #out.prizes <= show then
        say("rotate shows %d prizes, it needs more than that to change between", show)
    end
    return out
end

--@ When the offer that runs now began and when it is over
---@return integer from, integer to Unix times
function Shelf.term(rotate, now)
    if rotate.every then
        return Limits.period(rotate, now)
    end
    local from = now - now % rotate.seconds
    return from, from + rotate.seconds
end

--@ The same numbers from 0 to 1 for the same text
local function dice(text)
    local x = GameshopBook.hash(text)
    return function()
        x = x ~ (x << 13) & 0xffffffff
        x = x ~ (x >> 17)
        x = x ~ (x << 5) & 0xffffffff
        return x / 4294967296
    end
end

--@ Which of the prizes are there, by their share, and what is off their price
---@return table off { [prize id] = percent }
function Shelf.draw(rotate, seed)
    local random, from, out = dice(seed), {}, {}
    --@ The first numbers of texts that are nearly the same are too close to each other
    for _ = 1, 4 do
        random()
    end
    for i, prize in ipairs(rotate.prizes) do
        from[i] = prize
    end
    for _ = 1, math.min(rotate.show, #from) do
        local total = 0
        for _, prize in ipairs(from) do
            total = total + prize.share
        end
        local at, place = random() * total, #from
        for i, prize in ipairs(from) do
            at = at - prize.share
            if at < 0 then
                place = i
                break
            end
        end
        local prize = table.remove(from, place)
        local off = rotate.off
        out[prize.id] = off and off.least + math.floor(random() * (off.most - off.least + 1)) or 0
    end
    return out
end

---@return table shelf { closed = { [prize id] = true }, off = { [prize id] = percent }, ends = { [prize id] = seconds }, term, over = seconds }
function Shelf.now(set, identifier, now)
    local out = { closed = {}, off = {}, ends = {} }
    for _, prize in ipairs(set.timed) do
        local open, seconds = Things.open(prize.open, now)
        if open then
            out.ends[prize.id] = seconds
        else
            out.closed[prize.id] = true
        end
    end
    local rotate = set.rotate
    if rotate then
        local from, to = Shelf.term(rotate, now)
        out.term, out.over = from, to - now
        out.off = Shelf.draw(rotate, ("%s:%d:%s"):format(set.name, from, rotate.personal and identifier or ""))
        for _, prize in ipairs(rotate.prizes) do
            out.closed[prize.id] = not out.off[prize.id] or nil
        end
    end
    return out
end

--@ How often the player had a prize already, and how often they still can
---@param get function (cap) returns points, since
---@return integer|nil left nil without a limit
function Shelf.left(set, prize, get, now)
    local least
    for _, cap in ipairs(prize.caps or {}) do
        local used = Shelf.used(set, cap, now, get(cap))
        least = math.min(least or cap.count, math.max(0, cap.count - used))
    end
    return least
end

---@return integer used, integer since
function Shelf.used(set, cap, now, points, since)
    if not cap.term then
        local used, from = Limits.used(cap, points, since, now)
        return used, from
    end
    local from = Shelf.term(set.rotate, now)
    if not since or since < from or since > now then
        return 0, now
    end
    return points, since
end

return Shelf
