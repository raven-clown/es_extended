History = {}

local cfg = Config.History or {}
local PAGE <const> = math.max(20, math.min(200, math.tointeger(tonumber(cfg.PageSize) or 60) or 60))
local MOST_DAYS <const> = math.max(1, tonumber(cfg.MaxDays) or 90)
local DAYS <const> = math.max(1, math.min(MOST_DAYS, tonumber(cfg.Days) or 7))
local PEOPLE <const> = 40
local HOURS <const> = 5
local HOUR <const> = 3600
local STEP <const> = LogId.floor(1)

History.enabled = cfg.Enabled ~= false
History.days, History.maxDays = DAYS, MOST_DAYS

local KINDS <const> = { items = { "item" }, money = { "account" }, weapons = { "weapon" } }

local function run(sql, params)
    return sql and Config.DatabaseQuery(sql, params) or {}
end

local function whole(value)
    local n = tonumber(value)
    return n and math.tointeger(n) or nil
end

local function text(value)
    return type(value) == "string" and value ~= "" and value or nil
end

local function span(f)
    local from, to = whole(f.from), whole(f.to)
    local fromId, toId = from and LogId.floor(from), to and LogId.floor(to + 1)
    local before = whole(f.before)
    if before and (not toId or before < toId) then
        toId = before
    end
    return fromId, toId
end

---The player behind a license or the identifier of one of their characters
---@return table|nil who, table[] characters
local function whoIs(key, char)
    key = text(key)
    if not key then
        return nil, {}
    end
    local license = key:find("^license2?:") and key or nil
    if not license then
        local owner = run(LogHistorySql.characterOwner(key))[1]
        license = owner and owner.license
    end
    if not license then
        return { identifiers = { key } }, { { identifier = key } }
    end
    local list = run(LogHistorySql.characters(license))
    local who = { license = license, identifiers = {} }
    for i = 1, #list do
        who.identifiers[i] = list[i].identifier
        if list[i].identifier == char then
            who.identifiers, who.only = { char }, true
            break
        end
    end
    return who, list
end

local function convert(rows, kind, entry)
    for i = 1, #rows do
        local e = entry(rows[i])
        e.type, e.time = kind, LogId.time(e.id)
        rows[i] = e
    end
    return rows
end

local function logs(rows)
    return convert(rows, "log", function(r)
        return LogSql.entry(r, json.decode)
    end)
end

---Every list is the newest PAGE of its table, so the newest PAGE of all of them together is complete
local function merge(lists)
    local all, more = {}, false
    for _, list in ipairs(lists) do
        more = more or #list >= PAGE
        table.move(list, 1, #list, #all + 1, all)
    end
    table.sort(all, function(a, b)
        return a.id > b.id
    end)
    more = more or #all > PAGE
    for i = #all, PAGE + 1, -1 do
        all[i] = nil
    end
    return all, more
end

---@param f table q
function History.players(f)
    local q = LogText.cut(f.q or "", 64)
    local rows = run(LogHistorySql.players(q, People.license(whole(q)), PEOPLE))
    for i = 1, #rows do
        rows[i].online = People.online(rows[i].license)
        rows[i].ip = nil
    end
    return rows
end

---@param f table player, char, kind, category, q, from, to, before
function History.timeline(f)
    local who = whoIs(f.player, f.char)
    if not who then
        return nil
    end
    local kind, category = text(f.kind) or "all", text(f.category)
    local filter = { q = text(f.q) }
    filter.fromId, filter.toId = span(f)
    local every = kind == "all"
    local lists = {}
    if every or kind == "logs" then
        local covered = (Config.Items or {}).Enabled ~= false and cfg.Covered or nil
        lists[#lists + 1] = logs(run(LogHistorySql.logs(who, {
            q = filter.q, fromId = filter.fromId, toId = filter.toId,
            category = category, skip = every and covered or nil,
        }, PAGE)))
    end
    if not category and (every or KINDS[kind]) then
        filter.kinds = KINDS[kind]
        lists[#lists + 1] = convert(run(LogHistorySql.items(who, filter, PAGE)), "item", LogItemSql.entry)
    end
    if not category and (every or kind == "cars") then
        for _, query in ipairs(LogHistorySql.cars(who, filter, PAGE)) do
            lists[#lists + 1] = convert(run(query[1], query[2]), "car", LogCarSql.entry)
        end
    end
    local rows, more = merge(lists)
    return { rows = rows, more = more, names = Cars.names(rows) }
end

---@param f table ref, from, to, before
function History.link(f)
    local refs, plate = LogLinks.related(f.ref)
    if #refs == 0 then
        return nil
    end
    local filter = {}
    filter.fromId, filter.toId = span(f)
    local lists = {
        Store.linking() and logs(run(LogHistorySql.linkLogs(refs, filter, PAGE))) or {},
        convert(run(LogHistorySql.linkItems(refs, filter, PAGE)), "item", LogItemSql.entry),
    }
    if plate then
        lists[3] = convert(run(LogHistorySql.linkCars(plate, filter, PAGE)), "car", LogCarSql.entry)
    end
    local rows, more = merge(lists)
    return { ref = refs[1], rows = rows, more = more, names = Cars.names(rows) }
end

local function numbers(rows, keys)
    for i = 1, #rows do
        for _, key in ipairs(keys) do
            rows[i][key] = tonumber(rows[i][key]) or 0
        end
    end
    return rows
end

---@param f table player, char, days
function History.person(f)
    local who, characters = whoIs(f.player, f.char)
    if not who then
        return nil
    end
    local days = math.max(1, math.min(MOST_DAYS, tonumber(f.days) or DAYS))
    local filter = { fromId = LogId.floor(os.time() - math.floor(days * 86400)) }
    local person = who.license and run(LogHistorySql.person(who.license))[1] or nil
    local out = {
        key = who.license or who.identifiers[1],
        license = who.license,
        days = days,
        person = person,
        characters = characters,
        online = People.online(who.license or who.identifiers[1]),
        same = person and run(LogHistorySql.sameAs(person)) or {},
        counts = numbers(run(LogHistorySql.counts(who, filter)), { "n" }),
        flows = numbers(run(LogHistorySql.flows(who, filter)), { "got", "gave", "most", "n" }),
        peers = numbers(run(LogHistorySql.peers(who, filter)), { "got", "gave", "n" }),
        hours = numbers(run(LogHistorySql.hours(who, filter, (Config.Items or {}).MoneyNames or { "money", "bank" }, STEP, HOURS)), { "hour", "got", "n" }),
    }
    local wanted = type(cfg.Watch) == "table" and cfg.Watch.Events
    out.events = type(wanted) == "table" and numbers(run(LogHistorySql.events(who, filter, wanted)), { "n" }) or {}
    for _, list in ipairs({ out.counts, out.events }) do
        for _, c in ipairs(list) do
            c.last = LogId.time(whole(c.last) or 0)
        end
    end
    for _, h in ipairs(out.hours) do
        h.time = h.hour * HOUR
        h.hour = nil
    end
    out.watch = LogWatch.look(out, cfg.Watch)
    out.events = nil
    return out
end

exports("history", function(filters)
    return Store.ready() and History.timeline(filters or {}) or nil
end)

exports("around", function(ref, filters)
    local f = {}
    for k, v in pairs(type(filters) == "table" and filters or {}) do
        f[k] = v
    end
    f.ref = ref
    return Store.ready() and History.link(f) or nil
end)
