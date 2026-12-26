PoliceHistory = {}

--@ Reading what is over: for the window, for other scripts, and for the pay of raven_agency

local History, Officers, Cases, Numbers, Wire, Writer = PoliceHistory, PoliceOfficers, PoliceCases, PoliceNumbers, PoliceWire, PoliceWriter

local settings <const> = Officers.book.settings
--@ ms that is waited for what still has to be written
local SETTLE <const> = 10000

--@ When a span of the page starts: today, this week, this month, or everything
---@param code any 1 to 4
---@return integer|nil
function History.since(code)
    local now = os.date("*t", os.time())
    local day = now.day
    if code == 2 then
        day = day - (now.wday + 5) % 7
    elseif code == 3 then
        day = 1
    elseif code ~= 1 then
        return nil
    end
    return os.time({ year = now.year, month = now.month, day = day, hour = 0, min = 0, sec = 0 })
end

local kindAt = {}
for _, kind in ipairs(settings.kinds) do
    kindAt[kind.id] = kind.index
end

--@ A row for the window. A kind that is not in the config any more travels as its name
function History.pack(row)
    local names, who = {}, {}
    for i, member in ipairs(row.crew) do
        names[i], who[i] = member.name, Numbers.of(member.member)
    end
    return Wire.old.pack({
        id = row.id, at = row.ended, kind = kindAt[row.kind] or row.kind, title = row.title ~= "" and row.title or nil, x = row.x, y = row.y, result = row.result, crew = #names > 0 and names or nil,
        who = #who > 0 and who or nil, by = row.byName ~= "" and row.byName or nil, taken = row.taken > 0 and row.ended - row.taken or nil, count = row.count > 1 and row.count or nil,
    })
end

---@param playerId integer who looks
---@param ask table { kind, span, mine, who, ended, id } from the page
---@return table { rows, more }
function History.page(playerId, ask)
    local player, kind = Config.FrameworkPlayer(playerId), settings.kinds[math.tointeger(ask.kind) or 0]
    local member = ask.mine == true and player.identifier or nil
    if not member and ask.who ~= nil then
        --@ A number of before a restart is nobody
        member = Numbers.who(ask.who) or "?"
    end
    local rows, more = Config.DatabaseHistory({
        kind = kind and kind.id, member = member, from = History.since(ask.span), ended = math.tointeger(ask.ended), id = math.tointeger(ask.id), limit = settings.history.page + 1,
    }), false
    if #rows > settings.history.page then
        rows[#rows], more = nil, true
    end
    for i, row in ipairs(rows) do
        rows[i] = History.pack(row)
    end
    return { rows = rows, more = more }
end

--@ For scripts. Waits for the database
---@param filter table|nil { kind, officer, by, result, from, to, limit } officer and by are identifiers, from and to moments of os.time
---@return table[]
function History.find(filter)
    filter = type(filter) == "table" and filter or {}
    local function text(value)
        return type(value) == "string" and value or nil
    end
    local rows = Config.DatabaseHistory({
        kind = text(filter.kind), member = text(filter.officer), by = text(filter.by), result = filter.result ~= nil and (Wire.END[filter.result] or 0) or nil,
        from = math.tointeger(tonumber(filter.from)), to = math.tointeger(tonumber(filter.to)), limit = math.max(1, math.min(500, math.tointeger(tonumber(filter.limit)) or 100)),
    })
    for i, row in ipairs(rows) do
        rows[i] = Cases.public(row)
    end
    return rows
end

--@ Every case that ended between two moments, or whose money changed. Two spans next to each other never have a change twice
---@param since integer os.time, this moment counts
---@param to integer os.time, this one does not
---@return table[]|nil work, string|nil why
function History.work(since, to)
    since, to = math.tointeger(tonumber(since)), math.tointeger(tonumber(to))
    if not since or not to then
        return nil, "since and to have to be moments"
    elseif to > os.time() then
        return nil, "to is not over yet"
    elseif not Cases.ready() or not Writer.settled(SETTLE) then
        return nil, "database"
    end
    local ok, rows = pcall(Config.DatabaseWork, since, to)
    local read, charged = pcall(Config.DatabaseCharged, since, to)
    if not ok or not read then
        return nil, "database"
    end
    local out = {}
    for i, row in ipairs(rows) do
        local crew = {}
        for n, member in ipairs(row.crew) do
            crew[n] = { member = member.member, name = member.name, counts = member.counts, seconds = member.seconds }
        end
        out[i] = { id = row.id, at = row.ended, paid = row.paid, about = row.about, crew = crew }
    end
    --@ A charge is no case, so it never counts as one. What was paid of its fine belongs to the officers of the case, or to who charged
    for _, row in ipairs(charged) do
        local crew = {}
        for n, member in ipairs(row.crew) do
            crew[n] = { member = member.member, name = member.name, counts = false }
        end
        if #crew == 0 and row.by ~= "" then
            crew[1] = { member = row.by, name = row.byName, counts = false }
        end
        if #crew > 0 then
            out[#out + 1] = { id = row.id, at = row.at, paid = row.paid, about = row.who, crew = crew }
        end
    end
    return out
end

return History
