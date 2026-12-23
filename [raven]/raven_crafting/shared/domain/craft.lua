CraftRules = {}

--@ What one craft takes, what comes out of it and whether that fits. No natives and no framework, so all of it is tested

local Rules = CraftRules

--@ The order is the number that travels to the client. Add new ones at the end
Rules.OUTCOMES = { "success", "guaranteed", "failed", "protected" }
Rules.WON = { success = true, guaranteed = true }

--@ Whether players close by see any of an effect
---@param effect table|false|nil One of config.effects.lua or a list of them
function Rules.seen(effect)
    for _, one in ipairs(type(effect) == "table" and (effect[1] and effect or { effect }) or {}) do
        if one.nearby ~= false then
            return true
        end
    end
    return false
end

--@ jobs = { police = 2 } is grade 2 and up, { police = { 2, 4 } } only these grades, { police = true } everyone in the job
---@param jobs table|nil nil lets everyone in
function Rules.jobOk(jobs, job, grade)
    if not jobs then
        return true
    end
    local need = job and jobs[job]
    if type(need) == "number" then
        return (grade or 0) >= need
    end
    if type(need) == "table" then
        for i = 1, #need do
            if need[i] == grade then
                return true
            end
        end
        return false
    end
    return need == true
end

--@ How many times a booster can be used in one craft: until its own limit or until the chance is 100
function Rules.boostMost(method, index)
    local boost = method.boost[index]
    if not boost then
        return 0
    end
    local until100 = math.max(0, math.ceil((100 - method.chance) / boost.chance - 1e-9))
    return boost.most and math.min(boost.most, until100) or until100
end

--@ What a player picked, from the net: { [booster] = times }, the number of a protection. nil when it is not possible
---@return table|nil { boost = { [index] = times }, protect = index|nil }
function Rules.picks(method, boost, protect)
    local out = { boost = {} }
    if boost ~= nil and type(boost) ~= "table" then
        return nil
    end
    for index, times in pairs(boost or {}) do
        index, times = math.tointeger(index), math.tointeger(times)
        if not index or not times or times < 0 or times > Rules.boostMost(method, index) then
            return nil
        end
        out.boost[index] = times > 0 and times or nil
    end
    if protect ~= nil and protect ~= 0 then
        protect = math.tointeger(protect)
        if not protect or not method.protect[protect] then
            return nil
        end
        out.protect = protect
    end
    return out
end

function Rules.chance(method, picks)
    local chance = method.chance
    for index, times in pairs(picks.boost) do
        chance = chance + method.boost[index].chance * times
    end
    return math.min(100, chance)
end

--@ Enough failures were counted, this one can not fail
function Rules.due(method, points)
    return method.guarantee ~= nil and (points or 0) >= method.guarantee.after
end

---@param roll number 0 up to but not including 100
---@param lost boolean|nil The game of the recipe was lost
function Rules.outcome(method, picks, chance, points, roll, lost)
    if Rules.due(method, points) then
        return "guaranteed"
    end
    if not lost and roll < chance then
        return "success"
    end
    return picks.protect and "protected" or "failed"
end

--@ Everything that can happen in the next craft
function Rules.outcomes(method, picks, chance, points)
    if Rules.due(method, points) then
        return { "guaranteed" }
    end
    if chance >= 100 and not (method.game and method.game.lost == "fail") then
        return { "success" }
    end
    return { "success", picks.protect and "protected" or "failed" }
end

--@ The failures counted after this outcome
function Rules.points(method, points, outcome)
    points = points or 0
    if outcome == "guaranteed" then
        return method.guarantee.reset and 0 or math.max(0, points - method.guarantee.after)
    end
    if outcome == "success" then
        return method.guarantee.reset and 0 or points
    end
    return points + 1
end

--@ What a vault can hold. A weapon and what another script keeps are always with the player
local function storable(entry)
    return entry.kind == "item" or entry.kind == "account"
end

local function amount(entry, count, stored)
    return { kind = entry.kind, name = entry.name, count = count or entry.count, stored = stored }
end

--@ What this outcome takes. stored = true may come from a vault, everything else has to be on the player
function Rules.takes(method, picks, outcome)
    local out = {}
    local protect = picks.protect and method.protect[picks.protect]
    if outcome ~= "protected" or not protect.savesUses then
        for i = 1, #method.uses do
            out[#out + 1] = amount(method.uses[i], nil, storable(method.uses[i]))
        end
    end
    if outcome ~= "guaranteed" then
        for index, boost in ipairs(method.boost) do
            if picks.boost[index] then
                out[#out + 1] = amount(boost, boost.count * picks.boost[index])
            end
        end
        if protect then
            out[#out + 1] = amount(protect)
        end
    end
    for i = 1, #method.needs do
        if Rules.turnsInto(method.needs[i], outcome) then
            out[#out + 1] = amount(method.needs[i])
        end
    end
    return out
end

--@ nil when a needed item stays as it is
function Rules.turnsInto(need, outcome)
    if Rules.WON[outcome] then
        return need.onSuccess
    end
    return outcome == "failed" and need.onFail or nil
end

---@param random function|nil Answers 0 up to but not including 100 for extras with a chance. Without it every extra is in
function Rules.gives(method, picks, outcome, random)
    local out = {}
    local list = Rules.WON[outcome] and method.gives or method.onFail
    --@ Who kept the ingredients gets nothing for losing them
    if outcome == "protected" and method.protect[picks.protect].savesUses then
        list = {}
    end
    for i = 1, #list do
        local entry = list[i]
        if not entry.chance or not random or random() < entry.chance then
            out[#out + 1] = { kind = entry.kind, name = entry.name, count = entry.count, ammo = entry.ammo }
        end
    end
    for i = 1, #method.needs do
        for _, entry in ipairs(Rules.turnsInto(method.needs[i], outcome) or {}) do
            out[#out + 1] = { kind = entry.kind, name = entry.name, count = entry.count, ammo = entry.ammo }
        end
    end
    return out
end

local MISSING <const> = { uses = "missing_item", needs = "missing_need", boost = "missing_boost", protect = "missing_protect" }

--@ What the player has too little of, before anything is taken
---@param held function(kind, name) what the player carries
---@param stored function(kind, name) what is in the vault the player picked
---@return string|nil code, string|nil name, integer|nil count
function Rules.missing(method, picks, held, stored)
    local function lacks(role, entry, count, alsoStored)
        local have = held(entry.kind, entry.name)
        if have < count and alsoStored then
            have = have + stored(entry.kind, entry.name)
        end
        if have < count then
            return entry.kind == "account" and "missing_money" or MISSING[role], entry.name, count - have
        end
    end
    for i = 1, #method.uses do
        local entry = method.uses[i]
        local code, name, count = lacks("uses", entry, entry.count, storable(entry))
        if code then
            return code, name, count
        end
    end
    for i = 1, #method.needs do
        local code, name, count = lacks("needs", method.needs[i], method.needs[i].count)
        if code then
            return code, name, count
        end
    end
    for index, boost in ipairs(method.boost) do
        if picks.boost[index] then
            local code, name, count = lacks("boost", boost, boost.count * picks.boost[index])
            if code then
                return code, name, count
            end
        end
    end
    local protect = picks.protect and method.protect[picks.protect]
    if protect then
        return lacks("protect", protect, protect.count)
    end
    return nil
end

--@ The player pays first, the vault only what is missing
---@return table own, table vault Two lists of { kind, name, count }
function Rules.split(takes, held)
    local own, vault = {}, {}
    for i = 1, #takes do
        local entry = takes[i]
        local mine = entry.stored and math.min(entry.count, math.max(0, held(entry.kind, entry.name))) or entry.count
        if mine > 0 then
            own[#own + 1] = { kind = entry.kind, name = entry.name, count = mine }
        end
        if mine < entry.count then
            vault[#vault + 1] = { kind = entry.kind, name = entry.name, count = entry.count - mine }
        end
    end
    return own, vault
end

--@ Whether the player can carry what comes out once what goes in is gone
---@param room table { weight, max, item = function(name) returns { weight, limit } or nil }
---@return string|nil code, string|nil name
function Rules.fits(own, gives, held, room)
    local weight, change = room.weight, {}
    local function id(entry)
        return entry.kind .. ":" .. entry.name
    end
    for i = 1, #own do
        local entry = own[i]
        change[id(entry)] = (change[id(entry)] or 0) - entry.count
        if entry.kind == "item" then
            local item = room.item(entry.name)
            weight = weight - (item and item.weight or 0) * entry.count
        end
    end
    local heavy
    for i = 1, #gives do
        local entry = gives[i]
        change[id(entry)] = (change[id(entry)] or 0) + entry.count
        if entry.kind == "weapon" and held("weapon", entry.name) + change[id(entry)] > 1 then
            return "have_weapon", entry.name
        elseif entry.kind == "item" then
            local item = room.item(entry.name)
            if not item then
                return "unavailable", entry.name
            end
            weight = weight + item.weight * entry.count
            heavy = heavy or item.weight > 0 and entry.name or nil
            if item.limit and item.limit >= 0 and held("item", entry.name) + change[id(entry)] > item.limit then
                return "full", entry.name
            end
        end
    end
    --@ A player who carries too much already may still turn it into something lighter
    if heavy and weight > room.max and weight > room.weight then
        return "full", heavy
    end
    return nil
end

--@ Counts together in the time of the server, so a day is a day of the config and not of the player
local function at(date, days, minutes)
    return os.time({ year = date.year, month = date.month, day = date.day + days, hour = minutes // 60, min = minutes % 60, sec = 0 })
end

--@ When the hour, day, week or month that runs now began and when it is over
---@return integer from, integer to Unix times
function Rules.period(limit, now)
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
    if at(date, -back, limit.at) > now then
        back = back + length
    end
    return at(date, -back, limit.at), at(date, length - back, limit.at)
end

local FAR <const> = 9

--@ Whether one of the slots is open now
---@param slots table|nil nil is always open
---@return boolean open, integer|nil seconds Until that changes, nil when it does not within the next days or never does
function Rules.open(slots, now)
    if not slots then
        return true
    end
    local times = {}
    for i = 1, #slots do
        local slot = slots[i]
        local after, before = slot.after and os.time(slot.after) or nil, slot.before and os.time(slot.before) or nil
        local date = os.date("*t", after and after > now and after or now)
        for day = -1, FAR do
            local from = at(date, day, slot.from)
            if not slot.days or slot.days[os.date("*t", at(date, day, 720)).wday] then
                local to = at(date, slot.to <= slot.from and day + 1 or day, slot.to)
                from, to = math.max(from, after or from), math.min(to, before or to)
                if to > from and to > now then
                    times[#times + 1] = { from = from, to = to, last = day == FAR and to ~= before }
                end
            end
        end
    end
    table.sort(times, function(a, b)
        return a.from < b.from
    end)
    local first = times[1]
    if not first then
        return false
    end
    if first.from > now then
        return false, first.from - now
    end
    local ends, last = first.to, first.last
    for i = 2, #times do
        if times[i].from <= ends and times[i].to >= ends then
            ends, last = times[i].to, times[i].last
        end
    end
    return true, not last and ends - now or nil
end

--@ A limit counts from the first craft until its time is over, or from the start of its day, week or month
---@param used integer|nil
---@param since integer|nil Unix time of the first one
---@return integer used, integer since, integer left Seconds until it starts over, 0 when it can be used, -1 when it never does
function Rules.limit(limit, used, since, now)
    if limit.ever then
        used = used or 0
        return used, used > 0 and since or now, used >= limit.count and -1 or 0
    end
    if limit.every then
        local from, to = Rules.period(limit, now)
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

return Rules
