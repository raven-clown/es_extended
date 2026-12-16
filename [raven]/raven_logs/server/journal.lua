Journal = {}

local RESOURCE <const> = GetCurrentResourceName()
local DIR <const> = GetResourcePath(RESOURCE) .. "/journal/"
local INDEX <const> = DIR .. "index"
local REPLAY_CHUNK <const> = 250

local enabled = Config.Journal ~= false and io ~= nil and io.open ~= nil
local first, last = 1, 0
local current
local segments = {}

local function path(n)
    return ("%sseg_%d.jsonl"):format(DIR, n)
end

local function readIndex()
    local file = io.open(INDEX, "r")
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
    local file = io.open(INDEX, "w")
    if file then
        file:write(("%d %d\n"):format(first, last))
        file:close()
    end
end

local function open()
    last = last + 1
    local file = io.open(path(last), "a")
    if not file then
        enabled = false
        print("^1[raven_logs] cannot write the journal folder, crash protection is off^7")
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
                shot = e.shot, clip = e.clip, sent = e.sent == 4 and 4 or nil,
            }
        end,
        valid = function(e)
            return e.category ~= nil and e.event ~= nil
        end,
        write = function(part)
            for j = 1, #part do
                if part[j].sent ~= 4 then
                    part[j].sent = Logs.route(part[j].category) and 0 or 2
                end
            end
            local sql, params = LogSql.insert(part, json.encode, true)
            return pcall(MySQL.query.await, sql, params)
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
                local ok, err = pcall(MySQL.update.await, "UPDATE `raven_logs` SET `sent` = ? WHERE `id` IN (?)", { s, ids })
                if not ok then
                    return false, err
                end
            end
            return true
        end,
    },
}
local ORDER <const> = { "log", "item", "mark" }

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
    seg.file:write(line, "\n")
    seg.file:flush()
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

local function insertAll(list, def)
    for i = 1, #list, REPLAY_CHUNK do
        local part = table.move(list, i, math.min(#list, i + REPLAY_CHUNK - 1), 1, {})
        local ok, err = def.write(part)
        if not ok then
            return false, err
        end
    end
    return true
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
            local ok, err = insertAll(list, kinds[order[i]])
            if not ok then
                return false, err
            end
        end
    end
    os.remove(p)
    return true, total - (groups.mark and #groups.mark or 0)
end

function Journal.recover()
    if not enabled then
        return 0
    end
    local total = 0
    for n = first, bootLast do
        local ok, count = replayFile(path(n))
        if not ok then
            print(("^1[raven_logs] could not replay the journal, it is kept for the next start: %s^7"):format(tostring(count)))
            return total
        end
        total = total + count
    end
    local ok, count = replayFile(GetResourcePath(RESOURCE) .. "/fallback.jsonl")
    if ok then
        total = total + count
    end
    first = bootLast + 1
    writeIndex()
    if total > 0 then
        print(("^3[raven_logs] %d logs written before the last stop or crash were saved to SQL^7"):format(total))
    end
    return total
end

function Journal.retryOrphans()
    for n, seg in pairs(segments) do
        if seg.orphan and seg ~= current and seg.outstanding <= (seg.spilled or 0) then
            if seg.file then
                seg.file:close()
                seg.file = nil
            end
            local ok = replayFile(path(n))
            if not ok then
                return
            end
            segments[n] = nil
        end
    end
end

function Journal.orphans()
    for _, seg in pairs(segments) do
        if seg.orphan and seg ~= current and seg.outstanding <= (seg.spilled or 0) then
            return true
        end
    end
    return false
end
