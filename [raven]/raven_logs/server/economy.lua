Economy = {}

local cfg = Config.Economy or {}
local counting = type(cfg.Held) == "table" and cfg.Held or { Enabled = cfg.Held }
local MONEY <const> = (Config.Items or {}).MoneyNames or { "money", "bank", "black_money" }
local MOVES <const> = type(cfg.Moves) == "table" and #cfg.Moves > 0 and cfg.Moves or { "" }

local function number(value, default, least, most)
    local n = math.floor(tonumber(value) or default)
    return math.max(least, math.min(most or n, n))
end

local EVERY <const> = number(cfg.Every, 60, 10)
local MOST_DAYS <const> = number(cfg.MaxDays, 366, 1)
local DAYS <const> = number(cfg.Days, 7, 1, MOST_DAYS)
local HOURS_UP_TO <const> = number(cfg.HoursUpTo, 3, 1, 14)
local HOUR_DAYS <const> = number(cfg.HourDays, 90, 0)
local PEOPLE_DAYS <const> = number(cfg.PeopleDays, 180, 0)
local RECORD_DAYS <const> = number((Config.Items or {}).KeepDays or Config.KeepDays, 0, 0)
local LINES <const> = { scripts = number(cfg.Scripts, 60, 5, 500), names = number(cfg.Names, 200, 5, 1000), pairs = number(cfg.Pairs, 400, 5, 2000) }
local PEOPLE <const> = number(cfg.People, 25, 5, 200)
local TOP <const> = number(counting.Top, 20, 1, 200)
local PAGE <const> = number(counting.PageRows, 200, 10, 1000)
local STEP <const> = 50
local HOUR <const> = 3600
local DAY <const> = 86400
local KEEP_MS <const> = 20000
local CACHED <const> = 60
local MOST_CHARACTERS <const> = 50
--@ Up to this many days the time before ends at the same minute, above it one day more or less hardly shows
local EXACT_DAYS <const> = 31

Economy.enabled = false
Economy.days, Economy.maxDays, Economy.hoursUpTo = DAYS, MOST_DAYS, HOURS_UP_TO

local upto, through = 0, nil
local held, heldAt = nil, nil
local cache, cached = {}, 0

local function run(sql, params)
    return Config.DatabaseQuery(sql, params) or {}
end

local function offsetNow()
    return LogEconomy.offset(os.time(), cfg.UtcOffset)
end

function Economy.clock()
    local offset = offsetNow()
    return offset, LogEconomy.day(os.time(), offset)
end

---Adds what was written since the last time, one hour of it per round
function Economy.roll()
    upto = tonumber(Config.DatabaseEconomyMark()) or 0
    while true do
        --@ Records that wait on disk still get written with their old ids
        if Journal.waiting() then
            return
        end
        local limit, now = Items.written(), os.time()
        local first = tonumber(Config.DatabaseEconomyNext(upto))
        if not first or first >= limit then
            through = now
            return
        end
        through = LogId.time(first)
        local offset = offsetNow()
        local hour = LogEconomy.hour(LogId.time(first), offset)
        local to = math.min(LogId.floor((hour + 1) * HOUR - offset), limit)
        local ok, done = LogDb.bounded(Config.DatabaseTransaction, LogEconomySql.roll({ upto = upto, from = first, to = to, hour = hour }, MOVES))
        if not ok or not done then
            error(ok and "the transaction was refused" or done, 0)
        end
        --@ One that answered too late can have moved the mark already
        local mark = tonumber(Config.DatabaseEconomyMark()) or 0
        if mark <= upto then
            error("the totals did not move on", 0)
        end
        upto = mark
        Wait(25)
    end
end

local function decode(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local ok, out = pcall(json.decode, value)
    return ok and type(out) == "table" and out or nil
end

local function keyOf(place, r)
    if place.name == "players" then
        return tostring(r.key)
    elseif place.ref and r.ref then
        return ("%s:%s"):format(place.ref[1], tostring(math.tointeger(tonumber(r.ref)) or r.ref))
    end
    return ("%s:%s"):format(place.table, r.key)
end

---Reads every player and storage in small parts and keeps what there is of everything
function Economy.count()
    local found = LogEconomy.held(TOP, MONEY)
    for _, place in ipairs(Config.EconomyPlaces or {}) do
        local after = ""
        while true do
            local ok, rows = LogDb.bounded(Config.DatabaseEconomyHeld, place, after, PAGE)
            if not ok then
                error(rows, 0)
            end
            for i = 1, #(rows or {}) do
                local r = rows[i]
                after = r.key
                found:add(place.name, keyOf(place, r),
                    { items = decode(r.items), accounts = place.as and { [place.as] = tonumber(r.money) } or decode(r.accounts), weapons = decode(r.weapons) })
                if i % STEP == 0 then
                    Wait(0)
                end
            end
            if #(rows or {}) < PAGE then
                break
            end
            Wait(50)
        end
    end
    held, heldAt = found, os.time()
    local rows, hour = found:rows(), LogEconomy.hour(heldAt, (offsetNow()))
    local ok, done = LogDb.bounded(Config.DatabaseTransaction, LogEconomySql.saveHeld(rows, hour, PAGE))
    if not ok or not done then
        error(ok and "the transaction was refused" or done, 0)
    end
end

local function drain(delete, ...)
    while true do
        local ok, affected = LogDb.bounded(delete, ...)
        if not ok then
            error(affected, 0)
        end
        if (tonumber(affected) or 0) < 5000 then
            return
        end
        Wait(250)
    end
end

function Economy.purge()
    local _, today = Economy.clock()
    local keep = number(cfg.KeepDays, 730, 0)
    for _, span in ipairs({ { 0, HOUR_DAYS, 24 }, { 1, keep, 1 } }) do
        if span[2] > 0 then
            local before = (today - span[2]) * span[3]
            for _, kind in pairs(LogEconomy.KINDS) do
                drain(Config.DatabaseDeleteTotals, kind, span[1], before)
            end
            drain(Config.DatabaseDeleteTotalsHeld, span[1], before)
        end
    end
    if PEOPLE_DAYS > 0 then
        drain(Config.DatabaseDeleteTotalsPeople, today - PEOPLE_DAYS)
        drain(Config.DatabaseDeleteTotalsPlayers, today - PEOPLE_DAYS)
    end
end

local function text(value)
    return type(value) == "string" and value ~= "" and value or nil
end

local function names(identifiers)
    local out = {}
    if #identifiers > 0 then
        for _, r in ipairs(Config.DatabaseCharNames(identifiers) or {}) do
            out[r.identifier] = r.char_name
        end
    end
    return out
end

---One character when it is asked for by its identifier, else every character of who was found
local function player(value)
    if run(LogHistorySql.characterOwner(value))[1] then
        return { value }
    end
    local licenses, found = People.find(value)
    local list, known = {}, {}
    local function take(id)
        if id and not known[id] and #list < MOST_CHARACTERS then
            known[id] = true
            list[#list + 1] = id
        end
    end
    for i = 1, #licenses do
        for _, c in ipairs(run(LogHistorySql.characters(licenses[i]))) do
            take(c.identifier)
        end
    end
    for i = 1, #found do
        if found[i] ~= value or #found == 1 then
            take(found[i])
        end
    end
    return #list > 0 and list or { value }
end

---@param people boolean? the numbers of the characters are read, which are kept for a shorter time
local function read(f, people)
    local offset, today = Economy.clock()
    local from, to = LogEconomy.range(f, today, DAYS, MOST_DAYS)
    local kind = LogEconomy.KINDS[f.kind] and f.kind or "money"
    local name, kept = text(f.name), nil
    if (people or text(f.player)) and PEOPLE_DAYS > 0 and from < today - PEOPLE_DAYS then
        kept = today - PEOPLE_DAYS
        from = math.min(kept, to)
    end
    return {
        offset = offset, today = today, from = from, to = to, days = to - from + 1, kept = kept,
        --@ The first day that still has every hour, and the first one that still has every record
        hoursFrom = HOUR_DAYS > 0 and today - HOUR_DAYS or 0,
        recordsFrom = RECORD_DAYS > 0 and today - RECORD_DAYS + 1 or 0,
        view = kind, kind = LogEconomy.KINDS[kind], name = name,
        names = name and { LogText.cut(name, 64) } or kind == "money" and MONEY or nil,
        resource = text(f.resource) and LogText.cut(f.resource, 64) or nil,
        identifiers = text(f.player) and player(LogText.cut(f.player, 64)) or nil,
    }
end

local function with(q, from, to, hours)
    return { kind = q.kind, names = q.names, resource = q.resource, identifiers = q.identifiers, from = from, to = to, hours = hours }
end

local function records(q, from, to)
    return {
        kind = q.kind, names = q.names, resource = q.resource, identifiers = q.identifiers,
        fromTime = from * DAY - q.offset, toTime = to,
    }
end

---The same length of time before, up to the same minute when today is still running. nil when it is not kept as a whole
local function before(q, now)
    local first = run("SELECT MIN(`slot`) AS `slot` FROM `raven_logs_totals` WHERE `span` = 1 AND `kind` = ?", { q.kind })[1]
    first = first and tonumber(first.slot)
    local from, to = q.from - q.days, q.from - 1
    --@ The first day of all has only a part of its records
    if not first or from <= first or q.kept or q.identifiers and PEOPLE_DAYS > 0 and from < q.today - PEOPLE_DAYS then
        return nil, first
    end
    if q.to == q.today then
        if q.identifiers and q.days <= EXACT_DAYS then
            if from < q.recordsFrom then
                return nil, first
            end
            return LogEconomy.sum(run(LogEconomySql.playerHours(records(q, from, now - q.days * DAY), q.offset, MOVES))), first
        elseif not q.identifiers and from >= q.hoursFrom then
            local hour = LogEconomy.hour(now, q.offset) - q.days * 24
            local full = run(LogEconomySql.total(with(q, from * 24, hour - 1, true)))
            local running = run(LogEconomySql.total(with(q, hour, hour, true)))
            return LogEconomy.sum(full, running, (now + q.offset) % HOUR / HOUR), first
        elseif q.days <= EXACT_DAYS then
            return nil, first
        end
    end
    local out = LogEconomy.sum(run(LogEconomySql.total(with(q, from, to))))
    out.whole = true
    return out, first
end

local function heldNow(q)
    if not held then
        return nil
    end
    local now = held:now(q.kind, q.names)
    local ids = {}
    for i, h in ipairs(now.top or {}) do
        --@ A vault of one character has the identifier in its id
        ids[i] = h.place ~= "players" and h.key:match("char%d+:%w+") or h.key
    end
    local known = names(ids)
    local top = {}
    for i, h in ipairs(now.top or {}) do
        top[i] = { key = h.key, place = h.place, amount = h.amount, char = known[ids[i]] }
    end
    return { time = heldAt, amount = now.amount, holders = now.holders, places = now.places, top = top }, now.names
end

local function build(f)
    local q = read(f)
    local now = os.time()
    local lastHour = math.min(q.to * 24 + 23, LogEconomy.hour(now, q.offset))
    local kept = q.identifiers and q.recordsFrom or q.hoursFrom
    local hours = q.days <= HOURS_UP_TO and q.from >= kept
    local out = LogEconomy.shape(run(LogEconomySql.combos(with(q, q.from, q.to))), LINES)
    out.from, out.to, out.today, out.offset = q.from, q.to, q.today, q.offset
    out.kind, out.name, out.resource = q.view, q.name, q.resource
    out.step = hours and "hour" or "day"
    out.upto = through or LogId.time(upto)
    out.before, out.first = before(q, now)
    out.kept = q.kept

    --@ An average only counts the days that have records
    local known = math.max(q.from, kept, out.first or 0)
    local firstHour = known * 24
    local byHour = {}
    if lastHour >= firstHour then
        byHour = LogEconomy.series(q.identifiers and run(LogEconomySql.playerHours(records(q, known, (q.to + 1) * DAY - q.offset), q.offset, MOVES))
            or run(LogEconomySql.series(with(q, firstHour, lastHour, true))))
        out.week = LogEconomy.week(byHour, firstHour, lastHour)
    end
    out.series = hours and byHour or LogEconomy.series(run(LogEconomySql.series(with(q, q.from, q.to))))

    if q.identifiers then
        local chars = names(q.identifiers)
        out.player = {}
        for i, id in ipairs(q.identifiers) do
            out.player[i] = { identifier = id, char = chars[id] }
        end
        if q.names and known <= q.to then
            local size = hours and HOUR or DAY
            out.held = LogEconomy.balance(run(LogEconomySql.balance(records(q, known, (q.to + 1) * DAY - q.offset), q.offset, size)),
                hours and firstHour or known, hours and lastHour or q.to)
        end
    elseif not q.resource then
        local amounts
        out.now, amounts = heldNow(q)
        for _, entry in ipairs(amounts and out.names or {}) do
            entry.held = amounts[entry.name] and amounts[entry.name][1] or 0
        end
        if q.names then
            local first = hours and q.from * 24 or q.from
            local span = { kind = q.kind, names = q.names, from = first, to = hours and lastHour or q.to, hours = hours }
            out.held = LogEconomy.lines(run(LogEconomySql.held(span)), run(LogEconomySql.heldSlots(span)))
        end
    end
    return out
end

---Who had the most of one measure
local function people(f)
    local q = read(f, true)
    local rows = run(LogEconomySql.people(with(q, q.from, q.to), f.by, PEOPLE))
    local ids = {}
    for i = 1, #rows do
        ids[i] = rows[i].identifier
    end
    local known = names(ids)
    for i = 1, #rows do
        local r = rows[i]
        for _, m in ipairs(LogEconomy.MEASURES) do
            r[m] = tonumber(r[m]) or 0
        end
        r.n, r.char = tonumber(r.n) or 0, known[r.identifier]
    end
    return { rows = rows, kept = q.kept }
end

--@ A page that is opened again within a few seconds, or by a second member of the staff, reads nothing
local function once(kind, f, make)
    local key = { kind }
    for _, name in ipairs({ "from", "to", "kind", "name", "resource", "player", "by" }) do
        key[#key + 1] = tostring(f[name] or "")
    end
    key = table.concat(key, "\0")
    local now = GetGameTimer()
    local hit = cache[key]
    if hit and now - hit.at < KEEP_MS then
        return hit.value
    end
    if cached >= CACHED then
        cache, cached = {}, 0
    end
    local value = make(f)
    if not cache[key] then
        cached = cached + 1
    end
    cache[key] = { at = now, value = value }
    return value
end

---@param f table from, to (days since 1970), kind, name, resource, player
function Economy.view(f)
    return once("view", f, build)
end

function Economy.people(f)
    return once("people", f, people)
end

local function ready()
    local needed = { "DatabaseEconomyMark", "DatabaseEconomyNext", "DatabaseEconomyHeld", "DatabaseTransaction", "DatabaseDeleteTotals", "DatabaseDeleteTotalsPeople", "DatabaseDeleteTotalsPlayers", "DatabaseDeleteTotalsHeld" }
    for i = 1, #needed do
        if not Config[needed[i]] then
            return false, "config/config.database.lua is from an older version"
        end
    end
    for _, tbl in ipairs({ "raven_logs_totals", "raven_logs_totals_people", "raven_logs_totals_players", "raven_logs_totals_held", "raven_logs_totals_state" }) do
        local ok, err = pcall(Config.DatabaseQuery, ("SELECT 1 FROM `%s` LIMIT 1"):format(tbl))
        if not ok then
            return false, tostring(err)
        end
    end
    return true
end

local function every(seconds, first, what, fn)
    CreateThread(function()
        Wait(first)
        local failed = 0
        while true do
            local ok, err = pcall(fn)
            failed = ok and 0 or failed + 1
            if failed == 1 or failed > 0 and failed % 30 == 0 then
                Console.error("economy", "%s failed, it is tried again: %s", what, tostring(err))
            end
            Wait(seconds * 1000)
        end
    end)
end

AddEventHandler("raven_logs:ready", function()
    if cfg.Enabled == false or (Config.Items or {}).Enabled == false then
        return
    end
    CreateThread(function()
        local ok, why = ready()
        if not ok then
            return Console.warning("economy", "the Economy view is off: %s", why)
        end
        Economy.enabled = true
        every(EVERY, 0, "adding up the item history", Economy.roll)
        every(6 * HOUR, 60000, "removing old totals", Economy.purge)
        if counting.Enabled ~= false then
            every(number(counting.Minutes, 60, 10) * 60, 5000, "counting what everybody has", Economy.count)
        end
    end)
end)

exports("economy", function(filters)
    return Economy.enabled and Economy.view(type(filters) == "table" and filters or {}) or nil
end)
