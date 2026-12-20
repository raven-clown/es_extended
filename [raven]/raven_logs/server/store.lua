Store = {}

local ready = false
local buffer, head, tail = {}, 1, 0
local marks = {}
local clips = {}
local fails = 0
local CHUNK <const> = 250
local MAX_BUFFER <const> = 50000
local MARK_CHUNK <const> = 500
local RESOURCE <const> = GetCurrentResourceName()
local batch = LogBatch.new(CHUNK)

local SCHEMA <const> = {
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs` (
            `id` BIGINT UNSIGNED NOT NULL,
            `category` VARCHAR(32) NOT NULL,
            `event` VARCHAR(64) NOT NULL,
            `title` VARCHAR(256) NOT NULL DEFAULT '',
            `message` TEXT NULL,
            `actor_license` VARCHAR(64) NULL,
            `actor_identifier` VARCHAR(64) NULL,
            `target_license` VARCHAR(64) NULL,
            `target_identifier` VARCHAR(64) NULL,
            `actor` TEXT NULL,
            `target` TEXT NULL,
            `data` MEDIUMTEXT NULL,
            `shot` VARCHAR(40) NULL,
            `clip` VARCHAR(40) NULL,
            `sent` TINYINT NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `category` (`category`),
            KEY `event` (`event`),
            KEY `actor_license` (`actor_license`),
            KEY `actor_identifier` (`actor_identifier`),
            KEY `target_license` (`target_license`),
            KEY `target_identifier` (`target_identifier`),
            KEY `sent` (`sent`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_people` (
            `license` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NULL,
            `char_name` VARCHAR(64) NULL,
            `identifier` VARCHAR(64) NULL,
            `steam` VARCHAR(64) NULL,
            `discord` VARCHAR(64) NULL,
            `fivem` VARCHAR(64) NULL,
            `ip` VARCHAR(64) NULL,
            `first_seen` INT NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`license`),
            KEY `name` (`name`),
            KEY `char_name` (`char_name`),
            KEY `identifier` (`identifier`),
            KEY `steam` (`steam`),
            KEY `discord` (`discord`),
            KEY `fivem` (`fivem`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_items` (
            `id` BIGINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NULL,
            `license` VARCHAR(64) NULL,
            `char_name` VARCHAR(64) NULL,
            `kind` VARCHAR(16) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `delta` DOUBLE NOT NULL,
            `after` DOUBLE NOT NULL,
            `resource` VARCHAR(64) NOT NULL,
            `event` VARCHAR(64) NULL,
            `by_src` INT NOT NULL DEFAULT 0,
            `location` VARCHAR(128) NULL,
            `reason` VARCHAR(128) NULL,
            `place` VARCHAR(64) NULL,
            `move` VARCHAR(32) NULL,
            `peer` VARCHAR(64) NULL,
            `peer_char` VARCHAR(64) NULL,
            PRIMARY KEY (`id`),
            KEY `player` (`identifier`, `name`, `id`),
            KEY `license` (`license`),
            KEY `peer` (`peer`),
            KEY `item` (`name`, `id`),
            KEY `place` (`place`, `name`, `id`),
            KEY `move` (`move`),
            KEY `resource` (`resource`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_chars` (
            `identifier` VARCHAR(64) NOT NULL,
            `license` VARCHAR(64) NOT NULL,
            `char_name` VARCHAR(64) NULL,
            `first_seen` INT NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`identifier`),
            KEY `license` (`license`),
            KEY `char_name` (`char_name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_vehicles` (
            `id` BIGINT UNSIGNED NOT NULL,
            `vid` BIGINT UNSIGNED NOT NULL,
            `plate` VARCHAR(12) NOT NULL,
            `model` INT UNSIGNED NOT NULL DEFAULT 0,
            `model_name` VARCHAR(32) NULL,
            `car_name` VARCHAR(50) NULL,
            `action` VARCHAR(16) NOT NULL,
            `owner` VARCHAR(64) NULL,
            `other` VARCHAR(64) NULL,
            `prev` VARCHAR(64) NULL,
            `by_src` INT NOT NULL DEFAULT 0,
            `resource` VARCHAR(64) NOT NULL,
            `event` VARCHAR(64) NULL,
            `reason` VARCHAR(128) NULL,
            `price` BIGINT NOT NULL DEFAULT 0,
            `detail` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            KEY `vid` (`vid`, `id`),
            KEY `plate` (`plate`, `id`),
            KEY `owner` (`owner`, `id`),
            KEY `other` (`other`, `id`),
            KEY `model` (`model`, `id`),
            KEY `model_name` (`model_name`, `id`),
            KEY `car_name` (`car_name`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_vehicle_moves` (
            `id` BIGINT UNSIGNED NOT NULL,
            `vid` BIGINT UNSIGNED NOT NULL,
            `plate` VARCHAR(12) NOT NULL,
            `model` INT UNSIGNED NOT NULL DEFAULT 0,
            `model_name` VARCHAR(32) NULL,
            `car_name` VARCHAR(50) NULL,
            `action` VARCHAR(16) NOT NULL,
            `owner` VARCHAR(64) NULL,
            `other` VARCHAR(64) NULL,
            `prev` VARCHAR(64) NULL,
            `by_src` INT NOT NULL DEFAULT 0,
            `resource` VARCHAR(64) NOT NULL,
            `event` VARCHAR(64) NULL,
            `reason` VARCHAR(128) NULL,
            `price` BIGINT NOT NULL DEFAULT 0,
            `detail` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            KEY `vid` (`vid`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
}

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

local function scalar(sql)
    local ok, value = LogDb.bounded(MySQL.scalar.await, sql)
    if not ok then
        print(("^1[raven_logs] query failed: %s^7"):format(tostring(value)))
        return nil
    end
    return value
end

local MAX_ID_SQL <const> = "SELECT GREATEST(COALESCE((SELECT MAX(`id`) FROM `raven_logs`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_items`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_vehicles`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_vehicle_moves`), 0))"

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
    return { id = e.id, category = e.category, event = e.event, title = e.title, message = e.message, actor = e.actor, target = e.target, fields = e.fields, data = e.data, color = e.color, shot = e.shot, clip = e.clip, sent = e.sent == 4 and 4 or nil }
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
        print(("^1[raven_logs] SQL is failing, %d logs were moved out of memory to disk and are written to SQL once it works again^7"):format(count - lost))
    end
    if lost > 0 then
        print(("^1[raven_logs] SQL is failing and the resource folder cannot be written, %d logs were lost^7"):format(lost))
    end
end

local function advance(to)
    head = to
    if head > tail then
        buffer, head, tail = {}, 1, 0
    end
end

local function stored(e)
    e.stored = true
    Journal.done(e)
end

local function deliver(e)
    if e.sent == 0 then
        local url = Logs.route(e.category)
        if url then
            Discord.push(url, e)
        end
    end
end

---A Duplicate error can mean the last commit worked and only its reply was lost.
---Rows already there with the same content count as stored, only real id clashes get a new id.
local function settle(last)
    local ids = {}
    for i = head, last do
        ids[#ids + 1] = buffer[i].id
    end
    local ok, rows = LogDb.bounded(MySQL.query.await, "SELECT `id`, `category`, `event`, `title` FROM `raven_logs` WHERE `id` IN (?)", { ids })
    if not ok or not rows then
        return false
    end
    local found = {}
    for i = 1, #rows do
        found[math.tointeger(tonumber(rows[i].id))] = rows[i]
    end
    local maxId = tonumber(scalar(MAX_ID_SQL))
    if maxId then
        LogId.seed(maxId)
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
    local ok, result = LogDb.bounded(MySQL.query.await, sql, params)
    if not ok or not result then
        fails = fails + 1
        if fails == 1 or fails % 30 == 0 then
            print(("^1[raven_logs] insert failed (%d in a row): %s^7"):format(fails, tostring(result)))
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

local function flushClips()
    if #clips == 0 then
        return
    end
    local list = clips
    clips = {}
    local failed
    for i = 1, #list do
        local c = list[i]
        if not failed and LogDb.bounded(MySQL.update.await, "UPDATE `raven_logs` SET `clip` = ? WHERE `id` = ?", { c.name, c.id }) then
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
            local ok = not failed and LogDb.bounded(MySQL.update.await, "UPDATE `raven_logs` SET `sent` = ? WHERE `id` IN (?)", { status, ids })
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
        flushClips()
        flushMarks()
    end)
    busy = false
    if not ok then
        print(("^1[raven_logs] store cycle failed: %s^7"):format(tostring(err)))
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
    local ok, rows = LogDb.bounded(MySQL.query.await, sql .. " ORDER BY `id` LIMIT ?", params)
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
    for i = head, tail, CHUNK do
        local sql, params = LogSql.insert(table.move(buffer, i, math.min(tail, i + CHUNK - 1), 1, {}), json.encode, true)
        MySQL.query(sql, params)
    end
    for i = 1, #clips do
        MySQL.update("UPDATE `raven_logs` SET `clip` = ? WHERE `id` = ?", { clips[i].name, clips[i].id })
    end
    for i = 1, #marks do
        MySQL.update("UPDATE `raven_logs` SET `sent` = ? WHERE `id` = ?", { marks[i].status, marks[i].id })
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
    local rows = MySQL.query.await(sql, params) or {}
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
        local ok, rows = LogDb.bounded(MySQL.query.await, "SELECT `id`, `shot`, `clip`, `sent` FROM `raven_logs` WHERE " .. where .. " ORDER BY `id` LIMIT 2000", params)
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
        local deleted, err = LogDb.bounded(MySQL.update.await, "DELETE FROM `raven_logs` WHERE `id` IN (?)", { ids })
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
        print(("^3[raven_logs] %d logs reached their keep days without ever reaching Discord and were removed^7"):format(unsent))
    end
end

function Store.purge()
    local now = os.time()
    local own = {}
    for name, cat in pairs(Config.Categories) do
        local keep = tonumber(cat.keep)
        if keep then
            own[#own + 1] = name
            if keep > 0 then
                purgeWhere("`category` = ? AND `id` < ?", { name, LogId.floor(now - keep * 86400) })
            end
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

MySQL.ready(function()
    for i = 1, #SCHEMA do
        local ok, err = pcall(MySQL.query.await, SCHEMA[i])
        if not ok then
            print(("^1[raven_logs] could not create tables: %s^7"):format(tostring(err)))
        end
    end
    Journal.recover()
    local maxId = tonumber(scalar(MAX_ID_SQL))
    while not maxId do
        Wait(5000)
        maxId = tonumber(scalar(MAX_ID_SQL))
    end
    LogId.seed(maxId)
    reid(maxId)
    ready = true

    CreateThread(function()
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
                    if from then
                        Discord.catchUp(from)
                    end
                end
            end)
            if not ok then
                print(("^1[raven_logs] flush loop error: %s^7"):format(tostring(err)))
            end
            Wait(Config.FlushInterval or 1000)
        end
    end)

    CreateThread(function()
        while true do
            local ok, err = pcall(Store.purge)
            if not ok then
                print(("^1[raven_logs] purge failed: %s^7"):format(tostring(err)))
            end
            ok, err = pcall(Items.purge)
            if not ok then
                print(("^1[raven_logs] item purge failed: %s^7"):format(tostring(err)))
            end
            ok, err = pcall(Cars.purge)
            if not ok then
                print(("^1[raven_logs] vehicle purge failed: %s^7"):format(tostring(err)))
            end
            Wait(6 * 3600 * 1000)
        end
    end)

    TriggerEvent("raven_logs:ready")
end)
