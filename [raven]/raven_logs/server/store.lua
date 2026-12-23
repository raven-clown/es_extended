Store = {}

local ready = false
local buffer, head, tail = {}, 1, 0
local marks = {}
local clips = {}
local links = {}
local linking = true
local fails, linkFails = 0, 0
local CHUNK <const> = 250
local MAX_BUFFER <const> = 50000
local MAX_LINKS <const> = 5000
local MARK_CHUNK <const> = 500
local RECOVER_MS <const> = 60000
local RESOURCE <const> = GetCurrentResourceName()
local batch = LogBatch.new(CHUNK)

function Store.ready()
    return ready
end

function Store.backlog()
    return tail - head + 1
end

function Store.add(entry)
    tail = tail + 1
    buffer[tail] = entry
end

local marked = {}

function Store.mark(id, status)
    local m = { id = id, status = status }
    Journal.append(m, "mark")
    marks[#marks + 1] = m
    marked[id] = status
end

function Store.marked(id)
    return marked[id] ~= nil
end

local function renumber(e, now)
    e.id = LogId.next(now)
    e.embed = nil
    Journal.done(e)
    Journal.append(e)
end

local function reid(maxId)
    local now = os.time()
    for i = head, tail do
        if buffer[i].id <= maxId then
            renumber(buffer[i], now)
        end
    end
end

local function record(e)
    return { id = e.id, category = e.category, event = e.event, title = e.title, message = e.message, actor = e.actor, target = e.target, fields = e.fields, data = e.data, color = e.color, shot = e.shot, clip = e.clip, sent = (e.sent == 4 and 4) or (e.quiet and 2) or nil, public = e.public, image = e.image, refs = e.refs, quiet = e.quiet }
end

local function spill(count)
    local path = GetResourcePath(RESOURCE) .. "/fallback.jsonl"
    local file
    local lost, written = 0, 0
    for i = head, head + count - 1 do
        local e = buffer[i]
        if not Journal.orphan(e) then
            file = file or (io and io.open and io.open(path, "a"))
            if file and file:write(json.encode(record(e)), "\n") then
                written = written + 1
            else
                lost = lost + 1
            end
        end
        buffer[i] = nil
    end
    if file and not file:close() then
        lost = lost + written
    end
    head = head + count
    if count > lost then
        Console.error("sql", "the database keeps failing, %d logs were moved to disk and are written once it works again", count - lost)
    end
    if lost > 0 then
        Console.error("sql", "the database keeps failing and the resource folder cannot be written, %d logs were lost", lost)
    end
end

local function advance(to)
    head = to
    if head > tail then
        buffer, head, tail = {}, 1, 0
    end
end

---False without the table, which an older config.database.lua does not make
function Store.linking()
    return linking
end

---Logs that are stored already and only miss their links
function Store.relink(list)
    for i = 1, #list do
        if list[i].refs then
            links[#links + 1] = list[i]
        end
    end
end

local function checkLinks()
    local ok, err = LogDb.bounded(Config.DatabaseQuery, "SELECT 1 FROM `raven_logs_links` LIMIT 1", {})
    linking = ok or not LogBatch.message(err):find("doesn't exist", 1, true)
    if not linking then
        Console.warning("sql", "the table %s is missing, take the new config/config.database.lua. Logs are kept, but not listed under their vault, plate or job", "raven_logs_links")
    end
end

--@ The journal keeps a log until its links are written too
local function stored(e)
    e.stored = true
    if e.refs and linking then
        links[#links + 1] = e
    else
        Journal.done(e)
    end
end

local function deliver(e)
    if e.sent == 0 then
        local url = Logs.route(e.category)
        if url then
            Discord.push(url, e)
        end
    end
end

local function maxId()
    local ok, value = LogDb.bounded(Config.DatabaseMaxId)
    if not ok then
        Console.error("sql", "a query failed: %s", tostring(value))
        return nil
    end
    return value
end

---A Duplicate error can mean the last commit worked and only its reply was lost.
---Rows already there with the same content count as stored, only real id clashes get a new id.
local function settle(last)
    local ids = {}
    for i = head, last do
        ids[#ids + 1] = buffer[i].id
    end
    local ok, rows = LogDb.bounded(Config.DatabaseLogsById, ids)
    if not ok or not rows then
        return false
    end
    local found = {}
    for i = 1, #rows do
        found[math.tointeger(tonumber(rows[i].id))] = rows[i]
    end
    local highest = tonumber(maxId())
    if highest then
        LogId.seed(highest)
    end
    local now = os.time()
    local kept, done, clashed = {}, {}, false
    for i = head, last do
        local e = buffer[i]
        local row = found[e.id]
        if row and row.category == e.category and row.event == e.event and row.title == (e.title or "") then
            done[#done + 1] = e
        else
            if row then
                renumber(e, now)
                clashed = true
            end
            kept[#kept + 1] = e
        end
    end
    local start = last - #kept + 1
    for i = head, start - 1 do
        buffer[i] = nil
    end
    for j = 1, #kept do
        buffer[start + j - 1] = kept[j]
    end
    advance(start)
    for i = 1, #done do
        stored(done[i])
        if done[i].clip then
            Store.setClip(done[i].id, done[i].clip)
        end
        deliver(done[i])
    end
    return clashed or #done > 0
end

local function insert()
    local last = math.min(tail, head + batch.size - 1)
    local chunk, clipAt = {}, {}
    for i = head, last do
        local e = buffer[i]
        chunk[#chunk + 1] = e
        clipAt[#clipAt + 1] = e.clip or false
    end
    local sql, params = LogSql.insert(chunk, json.encode)
    local ok, result = LogDb.bounded(Config.DatabaseQuery, sql, params)
    if not ok or not result then
        fails = fails + 1
        if fails == 1 or fails % 30 == 0 then
            Console.error("sql", "logs could not be written, %d times in a row: %s", fails, tostring(result))
        end
        if LogBatch.message(result):find("Duplicate entry", 1, true) and settle(last) then
            fails = 0
            return true
        end
        if LogBatch.failed(batch, result, #chunk) then
            LogBatch.shelve("log", record(chunk[1]), result)
            Journal.done(chunk[1])
            buffer[head] = nil
            advance(head + 1)
            fails = 0
            return true
        end
        local over = Store.backlog() - MAX_BUFFER
        if over > 0 then
            spill(over)
        end
        return false
    end
    fails = 0
    LogBatch.ok(batch)
    for i = 1, #chunk do
        local e = chunk[i]
        stored(e)
        if (e.clip or false) ~= clipAt[i] then
            Store.setClip(e.id, e.clip)
        end
        buffer[head + i - 1] = nil
    end
    advance(last + 1)
    for i = 1, #chunk do
        deliver(chunk[i])
    end
    return true
end

local function flushLinks()
    while #links > 0 do
        local part = table.move(links, 1, math.min(#links, CHUNK), 1, {})
        local ok, result = LogDb.bounded(Config.DatabaseQuery, LogSql.links(part))
        if not ok or not result then
            linkFails = linkFails + 1
            if linkFails == 1 or linkFails % 30 == 0 then
                Console.error("sql", "the links of logs could not be written, %d times in a row: %s", linkFails, tostring(result))
            end
            if #links <= MAX_LINKS then
                return
            end
        else
            linkFails = 0
        end
        for i = 1, #part do
            Journal.done(part[i])
        end
        links = table.move(links, #part + 1, #links, 1, {})
    end
end

local function flushClips()
    if #clips == 0 then
        return
    end
    local list = clips
    clips = {}
    local failed
    for i = 1, #list do
        local c = list[i]
        if not failed and LogDb.bounded(Config.DatabaseSetClip, c.name, c.id) then
            Journal.done(c)
        else
            failed = true
            clips[#clips + 1] = c
        end
    end
end

local function flushMarks()
    if #marks == 0 then
        return
    end
    local list = marks
    marks = {}
    local byStatus = {}
    for i = 1, #list do
        local m = list[i]
        local group = byStatus[m.status]
        if not group then
            group = {}
            byStatus[m.status] = group
        end
        group[#group + 1] = m
    end
    local failed
    for status, group in pairs(byStatus) do
        for i = 1, #group, MARK_CHUNK do
            local last = math.min(#group, i + MARK_CHUNK - 1)
            local ids = {}
            for j = i, last do
                ids[#ids + 1] = group[j].id
            end
            local ok = not failed and LogDb.bounded(Config.DatabaseSetSent, status, ids)
            for j = i, last do
                local m = group[j]
                if ok then
                    if marked[m.id] == m.status then
                        marked[m.id] = nil
                    end
                    Journal.done(m)
                else
                    failed = true
                    marks[#marks + 1] = m
                end
            end
        end
    end
end

local busy = false

local function cycle(maxRounds)
    if busy then
        return false
    end
    busy = true
    local ok, err = pcall(function()
        local rounds = 0
        while Store.backlog() > 0 and rounds < maxRounds and insert() do
            rounds = rounds + 1
        end
        flushLinks()
        flushClips()
        flushMarks()
    end)
    busy = false
    if not ok then
        Console.error("sql", "writing logs failed: %s", tostring(err))
    end
    return true
end

function Store.drain()
    if not ready then
        return
    end
    while not cycle(200) do
        Wait(50)
    end
    Items.flush(200)
    Cars.flush(50)
end

function Store.pending(fromId, limit, op, cats)
    local sql = LogSql.SELECT .. " WHERE `sent` = 0 AND `id` >= ?"
    local params = { fromId }
    if op == "IN" or op == "NOT IN" then
        sql = sql .. " AND `category` " .. op .. " (?)"
        params[2] = cats
    end
    params[#params + 1] = limit
    local ok, rows = LogDb.bounded(Config.DatabaseQuery, sql .. " ORDER BY `id` LIMIT ?", params)
    if not ok then
        error(rows, 0)
    end
    return rows or {}
end

function Store.setClip(id, name)
    local c = { id = id, name = name }
    Journal.append(c, "clip")
    clips[#clips + 1] = c
end

---With the journal off nothing else survives a stop, so send what is still in memory without waiting.
function Store.lastWrite()
    if not ready or Journal.enabled() then
        return
    end
    local function sendLinks(part)
        local sql, params = LogSql.links(part)
        if sql and linking then
            Config.DatabaseSend(sql, params)
        end
    end
    sendLinks(links)
    for i = head, tail, CHUNK do
        local part = table.move(buffer, i, math.min(tail, i + CHUNK - 1), 1, {})
        local sql, params = LogSql.insert(part, json.encode, true)
        Config.DatabaseSend(sql, params)
        sendLinks(part)
    end
    for i = 1, #clips do
        Config.DatabaseSetClip(clips[i].name, clips[i].id, true)
    end
    for i = 1, #marks do
        Config.DatabaseSetSent(marks[i].status, { marks[i].id }, true)
    end
end

function Store.search(filters)
    if not ready then
        return {}
    end
    local f = {}
    for k, v in pairs(filters or {}) do
        f[k] = v
    end
    if type(f.player) == "string" and f.player ~= "" then
        f.licenses, f.identifiers = People.find(f.player)
    else
        f.player = nil
    end
    local sql, params = LogSql.search(f, os.time(), LogId.floor)
    local rows = Config.DatabaseQuery(sql, params) or {}
    local out = {}
    for i = 1, #rows do
        out[i] = LogSql.entry(rows[i], json.decode)
    end
    return out
end

local function mediaPath(name)
    return GetResourcePath(RESOURCE) .. "/media/" .. name
end

Store.mediaPath = mediaPath

local function purgeWhere(where, params)
    local unsent = 0
    while true do
        local ok, rows = LogDb.bounded(Config.DatabaseExpiredLogs, where, params)
        if not ok then
            error(rows, 0)
        end
        rows = rows or {}
        if #rows == 0 then
            break
        end
        local ids, waiting = {}, 0
        for i = 1, #rows do
            ids[i] = rows[i].id
            if rows[i].sent == 0 then
                waiting = waiting + 1
            end
            if os and os.remove then
                if rows[i].shot then
                    pcall(os.remove, mediaPath(rows[i].shot))
                end
                if rows[i].clip then
                    pcall(os.remove, mediaPath(rows[i].clip))
                end
            end
        end
        local deleted, err = LogDb.bounded(Config.DatabaseDeleteLogs, ids)
        if not deleted then
            error(err, 0)
        end
        unsent = unsent + waiting
        if #rows < 2000 then
            break
        end
        Wait(250)
    end
    if unsent > 0 then
        Console.warning("discord", "%d logs reached their keep days without ever reaching Discord and were removed", unsent)
    end
end

function Store.purge()
    local now = os.time()
    local own, keeps = {}, {}
    --@ Read in one go: categories can be added while a delete is waiting on the database
    for name, cat in pairs(Config.Categories) do
        local keep = tonumber(cat.keep)
        if keep then
            own[#own + 1] = name
            keeps[#own] = keep
        end
    end
    for i = 1, #own do
        if keeps[i] > 0 then
            purgeWhere("`category` = ? AND `id` < ?", { own[i], LogId.floor(now - keeps[i] * 86400) })
        end
    end
    local days = tonumber(Config.KeepDays) or 0
    if days > 0 then
        if #own > 0 then
            purgeWhere("`category` NOT IN (?) AND `id` < ?", { own, LogId.floor(now - days * 86400) })
        else
            purgeWhere("`id` < ?", { LogId.floor(now - days * 86400) })
        end
    end
end

Config.DatabaseReady(function()
    Config.DatabaseCreate()
    checkLinks()
    Journal.recover()
    local highest = tonumber(maxId())
    while not highest do
        Wait(5000)
        highest = tonumber(maxId())
    end
    LogId.seed(highest)
    reid(highest)
    ready = true

    local categories = 0
    for _ in pairs(Config.Categories) do
        categories = categories + 1
    end
    Console.loaded(categories, "categories")

    CreateThread(function()
        local recoverAt = GetGameTimer() + RECOVER_MS
        while true do
            local ok, err = pcall(function()
                Journal.rotate()
                cycle(8)
                local itemFails = Items.flush()
                local carFails = Cars.flush()
                if fails == 0 and itemFails == 0 and carFails == 0 then
                    local from = Journal.orphans() and Journal.retryOrphans() or nil
                    local older = Journal.retryFallback()
                    if older and (not from or older < from) then
                        from = older
                    end
                    if Journal.unread() and GetGameTimer() >= recoverAt then
                        recoverAt = GetGameTimer() + RECOVER_MS
                        local _, oldest = Journal.recover()
                        if oldest and (not from or oldest < from) then
                            from = oldest
                        end
                    end
                    if from then
                        Discord.catchUp(from)
                    end
                end
            end)
            if not ok then
                Console.error("sql", "the write loop failed, it goes on: %s", tostring(err))
            end
            Wait(Config.FlushInterval or 1000)
        end
    end)

    CreateThread(function()
        while true do
            local ok, err = pcall(Store.purge)
            if not ok then
                Console.error("sql", "removing old logs failed: %s", tostring(err))
            end
            ok, err = pcall(Items.purge)
            if not ok then
                Console.error("sql", "removing old item records failed: %s", tostring(err))
            end
            ok, err = pcall(Cars.purge)
            if not ok then
                Console.error("sql", "removing old vehicle records failed: %s", tostring(err))
            end
            Wait(6 * 3600 * 1000)
        end
    end)

    TriggerEvent("raven_logs:ready")
end)
