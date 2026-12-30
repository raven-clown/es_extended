RewardRules = {}

--@ What a person has reached. person = { days = { [day] = seconds }, streak = { start, last, count }, claims = { [key] = state } }

local Rules, Book = RewardRules, RewardBook

local DAY <const> = 86400
--@ Nobody plays longer than that without the server looking at them
local SPAN <const> = 8

function Rules.key(kind, period, slot, track)
    return ("%d:%d:%d:%d"):format(kind, period, slot, track)
end

--@ Which days the last seconds belong to, the oldest first. Whoever plays over the hour a new day begins gets a part in each of them
---@param clock table of RewardDays.new
---@param seconds integer played up to now
---@return table[] { { day, seconds }, ... }
function Rules.spread(clock, now, seconds)
    local out, day, stop = {}, clock.of(now), now
    for _ = 1, SPAN do
        local part = math.min(seconds, math.max(0, stop - clock.from(day)))
        table.insert(out, 1, { day, part })
        seconds = seconds - part
        if seconds <= 0 then
            break
        end
        stop, day = clock.from(day), day - 1
    end
    return out
end

--@ A day somebody was there. Counting a day again changes nothing, so a clock that goes back gives nobody a day twice
---@param streak table { start, last, count }
---@param forgive integer days in a row somebody may miss
---@return boolean changed
function Rules.count(streak, day, today, forgive)
    if streak.last > today + 1 then
        --@ The clock was far ahead once. Without this nothing would count until that day comes. The days it counted ahead come again
        streak.count, streak.last = math.max(1, streak.count - (streak.last - today)), today
        return true
    elseif day <= streak.last then
        return false
    end
    if streak.count > 0 and day - streak.last - 1 <= forgive then
        streak.count = streak.count + 1
    else
        streak.start, streak.count = day, 1
    end
    streak.last = day
    return true
end

--@ Adds what was played since the last look
---@return table<integer, boolean>|nil days that changed, nil when none did
---@return boolean streak Whether the streak changed
function Rules.add(book, person, now, seconds)
    local today, changed, streak = book.clock.of(now), nil, false
    for _, part in ipairs(Rules.spread(book.clock, now, seconds)) do
        local day, more = part[1], part[2]
        local had = person.days[day]
        if more > 0 or not had and book.least == 0 and day == today then
            person.days[day] = math.min(DAY, (had or 0) + more)
            changed = changed or {}
            changed[day] = true
        end
        if person.days[day] and person.days[day] >= book.least then
            streak = Rules.count(person.streak, day, today, book.streak.forgive) or streak
        end
    end
    return changed, streak
end

--@ Days that count and seconds of this round
---@return integer days, integer seconds, integer first, integer length
function Rules.round(book, person, today)
    local first, length = book.clock.roundOf(today)
    local days, seconds = 0, 0
    for day, played in pairs(person.days) do
        if day >= first and day < first + length and day <= today then
            seconds = seconds + played
            days = days + (played >= book.least and 1 or 0)
        end
    end
    return days, seconds, first, length
end

--@ How long the streak is now, 0 when too many days are missing since the last one
---@return integer
function Rules.streak(book, person, today)
    local streak = person.streak
    return today - streak.last - 1 <= book.streak.forgive and streak.count or 0
end

--@ The step of the streak a number of days belongs to. After the last one it starts again when the config says so
---@return table|nil entry
function Rules.step(streak, days)
    if streak.length == 0 or days < 1 then
        return nil
    elseif days > streak.length and not streak.again then
        return nil
    end
    return streak.bySlot[(days - 1) % streak.length + 1]
end

--@ Days before the steps that are shown. When the steps begin again, the ones from before stay until all of them are taken
---@return integer
function Rules.base(book, person, today)
    local streak, days = book.streak, Rules.streak(book, person, today)
    if streak.length == 0 or days < 1 or not streak.again then
        return 0
    end
    local last = (days - 1) // streak.length * streak.length
    for base = 0, last, streak.length do
        for _, entry in ipairs(streak.list) do
            local slot = base + entry.slot
            if slot <= days and not person.claims[Rules.key(Book.STREAK, person.streak.start, slot, Book.NORMAL)] then
                return base
            end
        end
    end
    return last
end

--@ Whether a reward is theirs now
---@param premium boolean
---@return table|nil entry, integer|string period_or_why, string|nil key
function Rules.look(book, person, today, kind, slot, track, premium)
    local entry, period, reached
    if kind == Book.TODAY then
        entry, period = track == Book.NORMAL and book.today.bySlot[slot] or nil, today
        reached = (person.days[today] or 0) >= slot * 60
    elseif kind == Book.CALENDAR then
        local list = book.calendar[track]
        local days, seconds, first = Rules.round(book, person, today)
        entry, period = list and list.bySlot[slot], first
        reached = entry and (entry.days and days >= entry.days or entry.hours and seconds >= entry.hours * 3600)
    elseif kind == Book.STREAK then
        entry, period = track == Book.NORMAL and Rules.step(book.streak, slot) or nil, person.streak.start
        reached = Rules.streak(book, person, today) >= slot
    end
    if not entry then
        return nil, "not_here"
    end
    local key = Rules.key(kind, period, slot, track)
    if person.claims[key] then
        return nil, "had", key
    elseif not reached then
        return nil, "not_yet", key
    elseif (entry.premium or track == Book.PREMIUM) and not premium then
        return nil, "no_premium", key
    end
    return entry, period, key
end

return Rules
