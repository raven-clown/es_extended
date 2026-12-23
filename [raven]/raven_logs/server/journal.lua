Journal = {}

local RESOURCE <const> = GetCurrentResourceName()
local DIR <const> = GetResourcePath(RESOURCE) .. "/journal/"
local INDEX <const> = DIR .. "index"
local FALLBACK <const> = GetResourcePath(RESOURCE) .. "/fallback.jsonl"
local REPLAY_CHUNK <const> = 250

local enabled = Config.Journal ~= false and io ~= nil and io.open ~= nil
local first, last = 1, 0
local current
local segments = {}
local unread = false

local function path(n)
    return ("%sseg_%d.jsonl"):format(DIR, n)
end

local function readIndex()
    local file = io.open(INDEX, "r") or io.open(INDEX .. ".tmp", "r")
    if not file then
        return
    end
    local text = file:read("a") or ""
    file:close()
    local a, b = text:match("^(%d+)%s+(%d+)")
    if a then
        first, last = tonumber(a), tonumber(b)
    end
end

if enabled then
    readIndex()
end
local bootLast = last

local function writeIndex()
    local file = io.open(INDEX .. ".tmp", "w")
    if file then
        file:write(("%d %d\n"):format(first, last))
        file:close()
        os.remove(INDEX)
        os.rename(INDEX .. ".tmp", INDEX)
    end
end

local function open()
    last = last + 1
    local file = io.open(path(last), "a")
    if not file then
        enabled = false
        Console.error("journal", "the journal folder cannot be written, logs are lost if the server crashes")
        return nil
    end
    writeIndex()
    current = { n = last, file = file, count = 0, outstanding = 0, orphan = false }
    segments[last] = current
    return current
end

local function release(seg)
    if seg.file then
        seg.file:close()
        seg.file = nil
    end
    os.remove(path(seg.n))
    segments[seg.n] = nil
end

local kinds = {
    log = {
        record = function(e)
            return {
                id = e.id, category = e.category, event = e.event, title = e.title, message = e.message,
                actor = e.actor, target = e.target, fields = e.fields, data = e.data, color = e.color,
                shot = e.shot, clip = e.clip, sent = (e.sent == 4 and 4) or (e.quiet and 2) or nil,
                public = e.public, image = e.image, refs = e.refs, quiet = e.quiet,
            }
        end,
        valid = function(e)
            return e.category ~= nil and e.event ~= nil
        end,
        write = function(part)
            for j = 1, #part do
                if part[j].sent ~= 4 and not part[j].quiet then
                    part[j].sent = Logs.status(part[j].category)
                end
            end
            local sql, params = LogSql.insert(part, json.encode, true)
            local ok, result = LogDb.bounded(Config.DatabaseQuery, sql, params)
            local links, names = LogSql.links(part)
            --@ The log is safe now, links that fail are tried again by the store
            if ok and links and Store.linking() and not LogDb.bounded(Config.DatabaseQuery, links, names) then
                Store.relink(part)
            end
            return ok, result
        end,
    },
    mark = {
        record = function(m)
            return { id = m.id, s = m.status }
        end,
        valid = function(m)
            return tonumber(m.s) ~= nil
        end,
        write = function(part)
            local byStatus = {}
            for j = 1, #part do
                local s = math.tointeger(tonumber(part[j].s))
                byStatus[s] = byStatus[s] or {}
                table.insert(byStatus[s], part[j].id)
            end
            for s, ids in pairs(byStatus) do
                local ok, err = LogDb.bounded(Config.DatabaseSetSent, s, ids)
                if not ok then
                    return false, err
                end
            end
            return true
        end,
    },
}
kinds.clip = {
    record = function(c)
        return { id = c.id, c = c.name }
    end,
    valid = function(c)
        return type(c.c) == "string"
    end,
    write = function(part)
        for j = 1, #part do
            local ok, err = LogDb.bounded(Config.DatabaseSetClip, part[j].c, part[j].id)
            if not ok then
                return false, err
            end
        end
        return true
    end,
}
local ORDER <const> = { "log", "item", "clip", "mark" }

function Journal.kind(name, def)
    kinds[name] = def
end

function Journal.enabled()
    return enabled
end

function Journal.append(entry, kind)
    if not enabled then
        return
    end
    local def = kinds[kind or "log"]
    if not def then
        return
    end
    local seg = current or open()
    if not seg then
        return
    end
    local rec = def.record(entry)
    if kind and kind ~= "log" then
        rec.k = kind
    end
    local ok, line = pcall(json.encode, rec)
    if not ok then
        return
    end
    if not (seg.file:write(line, "\n") and seg.file:flush()) then
        return
    end
    seg.count = seg.count + 1
    seg.outstanding = seg.outstanding + 1
    entry.seg = seg.n
end

function Journal.done(entry)
    local seg = entry.seg and segments[entry.seg]
    entry.seg = nil
    if not seg then
        return
    end
    seg.outstanding = seg.outstanding - 1
    if seg.outstanding <= 0 and seg ~= current and not seg.orphan then
        release(seg)
    end
end

function Journal.orphan(entry)
    local seg = entry.seg and segments[entry.seg]
    if seg then
        seg.orphan = true
        seg.spilled = (seg.spilled or 0) + 1
        return true
    end
    return false
end

function Journal.rotate()
    local seg = current
    if not seg or seg.count == 0 then
        return
    end
    current = nil
    seg.file:close()
    seg.file = nil
    if seg.outstanding <= 0 and not seg.orphan then
        release(seg)
    end
end

function Journal.close()
    for _, seg in pairs(segments) do
        if seg.file then
            seg.file:close()
            seg.file = nil
        end
    end
    current = nil
end

local function decodeFile(p)
    local file = io.open(p, "r")
    if not file then
        return nil
    end
    local groups, total = {}, 0
    for line in file:lines() do
        local ok, e = pcall(json.decode, line)
        if ok and type(e) == "table" and tonumber(e.id) then
            local name = e.k or "log"
            local def = kinds[name]
            if def and def.valid(e) then
                e.k = nil
                e.id = math.tointeger(tonumber(e.id))
                local list = groups[name]
                if not list then
                    list = {}
                    groups[name] = list
                end
                list[#list + 1] = e
                total = total + 1
            end
        end
    end
    file:close()
    return groups, total
end

local function writePart(part, def, name)
    local ok, err = def.write(part)
    if ok then
        return true
    end
    if not LogBatch.refused(err) then
        return false, err
    end
    if #part == 1 then
        LogBatch.shelve(name, part[1], err)
        return true
    end
    local mid = #part // 2
    local done, why = writePart(table.move(part, 1, mid, 1, {}), def, name)
    if not done then
        return false, why
    end
    return writePart(table.move(part, mid + 1, #part, 1, {}), def, name)
end

local function insertAll(list, def, name)
    for i = 1, #list, REPLAY_CHUNK do
        local part = table.move(list, i, math.min(#list, i + REPLAY_CHUNK - 1), 1, {})
        local ok, err = writePart(part, def, name)
        if not ok then
            return false, err
        end
    end
    return true
end

local function lower(a, b)
    if a and b then
        return math.min(a, b)
    end
    return a or b
end

local function replayFile(p)
    local groups, total = decodeFile(p)
    if not groups then
        return true, 0
    end
    local order = {}
    for i = 1, #ORDER do
        order[#order + 1] = ORDER[i]
    end
    for name in pairs(groups) do
        local known = false
        for i = 1, #ORDER do
            known = known or ORDER[i] == name
        end
        if not known then
            order[#order + 1] = name
        end
    end
    for i = 1, #order do
        local list = groups[order[i]]
        if list then
            local ok, err = insertAll(list, kinds[order[i]], order[i])
            if not ok then
                return false, err
            end
        end
    end
    os.remove(p)
    local lowest
    for i = 1, groups.log and #groups.log or 0 do
        lowest = lower(lowest, groups.log[i].id)
    end
    return true, total - (groups.mark and #groups.mark or 0), lowest
end

---Writes fallback.jsonl to SQL. It is renamed first so logs spilled meanwhile start a new file.
local function replayFallback()
    if not io or not io.open then
        return true, 0
    end
    local claimed = FALLBACK .. ".replay"
    local file = io.open(claimed, "r")
    if file then
        file:close()
    elseif not os.rename(FALLBACK, claimed) then
        return true, 0
    end
    return replayFile(claimed)
end

function Journal.retryFallback()
    local ok, _, lowest = replayFallback()
    return ok and lowest or nil
end

---@return integer total, integer|nil lowest the oldest log id it wrote
function Journal.recover()
    local total, lowest = 0, nil
    for n = first, enabled and bootLast or first - 1 do
        local ok, count, oldest = replayFile(path(n))
        if not ok then
            if not unread then
                Console.error("journal", "the journal could not be read back, it is tried again: %s", tostring(count))
            end
            unread = true
            return total, lowest
        end
        total, lowest = total + count, lower(lowest, oldest)
    end
    unread = false
    local ok, count, oldest = replayFallback()
    if ok then
        total, lowest = total + count, lower(lowest, oldest)
    end
    if enabled then
        first = bootLast + 1
        writeIndex()
    end
    if total > 0 then
        Console.start("journal", "%d logs from before the last stop or crash were saved to the database", total)
    end
    return total, lowest
end

---True when recover() could not write everything of the runs before
function Journal.unread()
    return unread
end

---Returns the oldest log id it wrote, so Discord can catch up from there.
function Journal.retryOrphans()
    local lowest
    for n, seg in pairs(segments) do
        if seg.orphan and seg ~= current and seg.outstanding <= (seg.spilled or 0) then
            if seg.file then
                seg.file:close()
                seg.file = nil
            end
            local ok, _, oldest = replayFile(path(n))
            if not ok then
                break
            end
            lowest = lower(lowest, oldest)
            segments[n] = nil
        end
    end
    return lowest
end

---True while a record with an older id can still come back from the disk
function Journal.waiting()
    if unread then
        return true
    end
    for _, seg in pairs(segments) do
        if seg.orphan then
            return true
        end
    end
    for _, name in ipairs({ FALLBACK, FALLBACK .. ".replay" }) do
        local file = io and io.open and io.open(name, "r")
        if file then
            file:close()
            return true
        end
    end
    return false
end

function Journal.orphans()
    for _, seg in pairs(segments) do
        if seg.orphan and seg ~= current and seg.outstanding <= (seg.spilled or 0) then
            return true
        end
    end
    return false
end
