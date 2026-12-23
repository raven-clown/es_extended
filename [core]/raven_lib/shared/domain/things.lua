RavenThings = {}

--@ What the configs of several resources have in common: items, weapons and money in a list, hours a thing is open, jobs, effects,
--@ and whether something fits in the bag. No natives and no framework

local Things = RavenThings
--@ The days as os.date counts them
Things.DAYS = { sun = 1, mon = 2, tue = 3, wed = 4, thu = 5, fri = 6, sat = 7 }
--@ What a prop without an animation of its own can do, see adapters/effects.lua
local MOVES <const> = { shake = true, press = true, lift = true, spin = true, sway = true }
local COUNT_MOST <const> = 1000000000

function Things.isList(value)
    return type(value) == "table" and (value[1] ~= nil or next(value) == nil)
end

--@ Plain byte order. The < operator follows the language of the machine, which can differ between server and player
function Things.before(a, b)
    for i = 1, math.min(#a, #b) do
        local x, y = a:byte(i), b:byte(i)
        if x ~= y then
            return x < y
        end
    end
    return #a < #b
end

--@ One entry or a list of them
function Things.listOf(value)
    if value == nil or value == false then
        return {}
    end
    return Things.isList(value) and value or { value }
end

function Things.whole(value, least, most)
    value = math.tointeger(tonumber(value))
    return value and value >= least and value <= (most or COUNT_MOST) and value or nil
end

--@ { item = "bread", count = 2 }, { weapon = "WEAPON_PISTOL", ammo = 24 }, { account = "money", count = 500 } or
--@ { custom = "exp", count = 50 }
---@param customs table|nil Things of other scripts: { [name] = { label } }
function Things.thing(raw, say, customs)
    if type(raw) ~= "table" then
        return say("has to look like { item = \"bread\", count = 1 }")
    end
    local kind = raw.item and "item" or raw.weapon and "weapon" or raw.account and "account" or customs and raw.custom and "custom"
    local name = kind and raw[kind]
    if type(name) ~= "string" or name == "" then
        return say("names no item, weapon or account")
    end
    local out = { kind = kind, name = name, label = raw.label }
    if kind == "custom" then
        if type(customs[name]) ~= "table" then
            return say("there is no %s in Config.Customs of config.general.lua", name)
        end
        out.label = out.label or customs[name].label
    end
    if kind == "weapon" then
        out.name, out.count, out.ammo = name:upper(), 1, Things.whole(raw.ammo or 0, 0)
        if not out.ammo then
            return say("%s: ammo has to be 0 or more", out.name)
        end
        return out
    end
    out.count = Things.whole(raw.count == nil and 1 or raw.count, 1)
    if not out.count then
        return say("%s: count has to be a whole number from 1", name)
    end
    return out
end

function Things.things(raw, say, what, customs)
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        out[#out + 1] = Things.thing(entry, function(text, ...)
            say(("%s %d "):format(what, i) .. text, ...)
        end, customs)
    end
    return out
end

function Things.percent(value)
    value = tonumber(value)
    return value and value > 0 and value <= 100 and value or nil
end

function Things.secondsOf(raw)
    return math.floor((tonumber(raw.days) or 0) * 86400 + (tonumber(raw.hours) or 0) * 3600 + (tonumber(raw.minutes) or 0) * 60 + (tonumber(raw.seconds) or 0))
end

--@ "18:30" as minutes of the day
function Things.clockOf(raw)
    local hour, minute = tostring(raw):match("^(%d%d?):(%d%d)$")
    hour, minute = tonumber(hour), tonumber(minute)
    return hour and minute < 60 and hour * 60 + minute <= 1440 and hour * 60 + minute or nil
end

--@ "2026-12-24" or "2026-12-24 18:00"
function Things.dateOf(raw)
    local year, month, day, clock = tostring(raw):match("^(%d%d%d%d)%-(%d%d)%-(%d%d) ?(.*)$")
    local at = year and Things.clockOf(clock == "" and "0:00" or clock)
    month, day = tonumber(month), tonumber(day)
    if not at or month < 1 or month > 12 or day < 1 or day > 31 then
        return nil
    end
    return { year = tonumber(year), month = month, day = day, hour = at // 60, min = at % 60 }
end

--@ { from = "20:00", to = "23:00", days = { "fri", "sat" }, after = "2026-12-24", before = "2027-01-01" } or a list of them
function Things.readOpen(raw, say)
    if not raw then
        return nil
    end
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        local from, to = type(entry) == "table" and Things.clockOf(entry.from or "0:00"), type(entry) == "table" and Things.clockOf(entry.to or "24:00")
        local slot = { from = from, to = to }
        if not from or not to or from == to then
            return say("open %d has to look like { from = \"20:00\", to = \"23:00\" }", i)
        end
        if entry.days then
            slot.days = {}
            for _, day in ipairs(Things.listOf(entry.days)) do
                if not Things.DAYS[day] then
                    return say("open %d: %s is no day, write sun, mon, tue, wed, thu, fri or sat", i, tostring(day))
                end
                slot.days[Things.DAYS[day]] = true
            end
        end
        for _, edge in ipairs({ "after", "before" }) do
            slot[edge] = entry[edge] and Things.dateOf(entry[edge])
            if entry[edge] and not slot[edge] then
                return say("open %d: %s has to look like \"2026-12-24\" or \"2026-12-24 18:00\"", i, edge)
            end
        end
        out[i] = slot
    end
    return #out > 0 and out or nil
end

--@ Which of the points are there, and for how long
local IDLE_LEAST <const> = 5
--@ A point for a few people has to give the place away some time
local IDLE_USUAL <const> = 60
local TURN_LEAST <const> = 3

--@ The options of base, with the ones of own on top of them. known are the names there are
---@return table
function Things.over(base, own, known, say, what)
    local out = {}
    for _, name in ipairs(known) do
        if type(base) == "table" then
            out[name] = base[name]
        end
    end
    if own ~= nil and type(own) ~= "table" then
        say("%s has to be a table", what)
        return out
    end
    for name, value in pairs(own or {}) do
        local found = false
        for i = 1, #known do
            found = found or known[i] == name
        end
        if found then
            out[name] = value
        else
            say("%s: there is no option %s", what, tostring(name))
        end
    end
    return out
end

--@ 120, or { seconds = 120, waiting = true }
local function readTime(raw, say)
    if not raw then
        return nil
    end
    local seconds = Things.whole(type(raw) == "table" and raw.seconds or raw, IDLE_LEAST)
    if not seconds then
        return say("time has to be a whole number of seconds from %d, or look like { seconds = 120, waiting = true }", IDLE_LEAST)
    end
    return { seconds = seconds, waiting = type(raw) == "table" and raw.waiting == true or nil }
end

--@ How many can use a point at once, the line of the others, and when it closes by itself. Writes people, idle, time and queue
--@ into out. Everything a point does not say comes from the config of the resource
---@param queue table|nil { enable, turn, open }
---@param window table|nil { idle, time }
function Things.readPlace(out, raw, say, queue, window)
    window = type(window) == "table" and window or {}
    out.people = raw.people and (Things.whole(raw.people, 1) or say("people has to be a whole number from 1")) or nil
    local idle = raw.idle
    if idle == nil and out.people then
        idle = IDLE_USUAL
    elseif idle == nil then
        idle = window.idle
    end
    if idle then
        idle = Things.whole(idle, IDLE_LEAST) or say("idle has to be a whole number of seconds from %d", IDLE_LEAST)
    end
    out.idle = idle
    local time = raw.time
    if time == nil then
        time = window.time
    end
    out.time = readTime(time, say)
    local own = raw.queue
    if type(own) == "boolean" then
        own = { enable = own }
    end
    out.queue = Things.over(queue, own, { "enable", "turn", "open" }, say, "queue")
    out.queue.enable = out.queue.enable ~= false
    out.queue.open = out.queue.open == true
    out.queue.turn = Things.whole(out.queue.turn or 15, TURN_LEAST) or say("queue: turn has to be a whole number of seconds from %d", TURN_LEAST) or 15
end

function Things.readRoam(raw, points, say)
    if not raw then
        return nil
    end
    local seconds = type(raw) == "table" and Things.secondsOf(raw) or 0
    local show = type(raw) == "table" and Things.whole(raw.show == nil and 1 or raw.show, 1)
    if not show or seconds < 60 then
        return say("roam has to look like { show = 1, minutes = 30 }, a minute is the least")
    end
    if #points <= show then
        return say("roam shows %d points, it needs more points than that to move between", show)
    end
    return { show = show, seconds = seconds, tell = raw.tell == true }
end

function Things.readGame(raw, say)
    if not raw then
        return nil
    end
    if type(raw) == "string" then
        raw = { name = raw }
    end
    if type(raw) ~= "table" or type(raw.name) ~= "string" then
        return say("game has to be the name of a game or { name = \"ring\", difficulty = \"hard\" }")
    end
    if raw.lost ~= nil and raw.lost ~= "fail" and raw.lost ~= "stop" then
        say("game: lost has to be \"fail\" or \"stop\"")
    end
    local options = {}
    for key, value in pairs(raw) do
        if key ~= "name" and key ~= "lost" then
            options[key] = value
        end
    end
    return { name = raw.name, options = options, lost = raw.lost or "fail" }
end

--@ A name is an entry of the config, a table is written down on the spot. many = true also takes a list of them
function Things.named(raw, set, say, what, many)
    if not raw then
        return nil
    end
    if many and type(raw) == "table" and raw[1] ~= nil then
        local out = {}
        for i = 1, #raw do
            out[#out + 1] = Things.named(raw[i], set, say, what)
        end
        return out[1] and out or nil
    end
    if type(raw) == "string" then
        if type(set) ~= "table" or type(set[raw]) ~= "table" then
            return say("%s: there is no %s in config.effects.lua", what, raw)
        end
        return set[raw]
    end
    return type(raw) == "table" and raw or say("%s has to be a name or a table", what)
end

--@ The parts of an effect that would do nothing without a word
function Things.checkEffect(name, effect, say)
    if type(effect) ~= "table" then
        return say("effect %s has to be a table", name)
    end
    for _, part in ipairs({ "object", "ped", "anim", "light", "particles" }) do
        if effect[part] and type(effect[part]) ~= "table" then
            say("effect %s: %s has to be a table", name, part)
            effect[part] = nil
        end
    end
    local object, ped = effect.object, effect.ped
    if object and not MOVES[object.move] and not (object.dict and object.clip) then
        say("effect %s: object needs move = \"shake\", \"press\", \"lift\", \"spin\" or \"sway\", or dict and clip", name)
    end
    if ped and not ped.scenario and not (ped.dict and ped.clip) then
        say("effect %s: ped needs a scenario, or dict and clip", name)
    end
    if effect.anim and not (effect.anim.dict and effect.anim.clip) then
        say("effect %s: anim needs dict and clip", name)
    end
    if effect.every and not tonumber(effect.every) then
        say("effect %s: every has to be a number of ms", name)
    end
end

--@ Whether players close by see any of an effect
---@param effect table|false|nil One of config.effects.lua or a list of them
function Things.seen(effect)
    for _, one in ipairs(type(effect) == "table" and (effect[1] and effect or { effect }) or {}) do
        if one.nearby ~= false then
            return true
        end
    end
    return false
end

--@ jobs = { police = 2 } is grade 2 and up, { police = { 2, 4 } } only these grades, { police = true } everyone in the job
---@param jobs table|nil nil lets everyone in
function Things.jobOk(jobs, job, grade)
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

--@ Whether the player can carry what comes out once what goes in is gone
---@param room table { weight, max, item = function(name) returns { weight, limit } or nil }
---@return string|nil code, string|nil name
function Things.fits(own, gives, held, room)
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

Things.at = at

local FAR <const> = 9

--@ Whether one of the slots is open now
---@param slots table|nil nil is always open
---@return boolean open, integer|nil seconds Until that changes, nil when it does not within the next days or never does
function Things.open(slots, now)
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

return Things
