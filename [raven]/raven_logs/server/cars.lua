Cars = {}

local cfg = Config.Vehicles or {}
local buffer, head, tail = {}, 1, 0
local fails = 0
local CHUNK <const> = 200
local batch = LogBatch.new(CHUNK)
local MAX_BUFFER <const> = cfg.MaxBuffer or 20000
local MOVES_SHOWN <const> = 300

Journal.kind("vehicle", {
    record = function(r)
        return {
            id = r.id, vid = r.vid, plate = r.plate, model = r.model, modelName = r.modelName, name = r.name, action = r.action,
            owner = r.owner, other = r.other, prev = r.prev, by = r.by, resource = r.resource, event = r.event,
            reason = r.reason, price = r.price, detail = r.detail,
        }
    end,
    valid = LogCarSql.valid,
    write = function(part)
        return Cars.write(part)
    end,
})

function Cars.write(rows)
    for _, w in ipairs(LogCarSql.writes(rows)) do
        local ok, err = LogDb.bounded(MySQL.query.await, w[1], w[2])
        if not ok then
            return false, err
        end
    end
    return true
end

function Cars.backlog()
    return tail - head + 1
end

function Cars.add(rows)
    if cfg.Enabled == false or type(rows) ~= "table" then
        return
    end
    for i = 1, #rows do
        local r = rows[i]
        if LogCarSql.valid(r) then
            r.id = LogId.next(math.tointeger(tonumber(r.time)) or os.time())
            Journal.append(r, "vehicle")
            tail = tail + 1
            buffer[tail] = r
        end
    end
end

local function insert()
    local last = math.min(tail, head + batch.size - 1)
    local chunk = table.move(buffer, head, last, 1, {})
    local ok, err = Cars.write(chunk)
    if not ok then
        fails = fails + 1
        if fails == 1 or fails % 30 == 0 then
            print(("^1[raven_logs] vehicle insert failed (%d in a row): %s^7"):format(fails, tostring(err)))
        end
        if LogBatch.failed(batch, err, #chunk) then
            LogBatch.shelve("vehicle", chunk[1], err)
            Journal.done(chunk[1])
            buffer[head] = nil
            head = head + 1
            if head > tail then
                buffer, head, tail = {}, 1, 0
            end
            fails = 0
            return true
        end
        local over = Cars.backlog() - MAX_BUFFER
        if over > 0 then
            local lost = 0
            for i = head, head + over - 1 do
                if not Journal.orphan(buffer[i]) then
                    lost = lost + 1
                end
                buffer[i] = nil
            end
            head = head + over
            print(("^1[raven_logs] SQL is failing, %d vehicle records were moved out of memory to disk and %d were lost^7"):format(over - lost, lost))
        end
        return false
    end
    fails = 0
    LogBatch.ok(batch)
    for i = head, last do
        Journal.done(buffer[i])
        buffer[i] = nil
    end
    head = last + 1
    if head > tail then
        buffer, head, tail = {}, 1, 0
    end
    return true
end

local busy = false

function Cars.flush(maxRounds)
    if busy then
        return fails
    end
    busy = true
    local ok, err = pcall(function()
        local rounds = 0
        while Cars.backlog() > 0 and rounds < (maxRounds or 8) and insert() do
            rounds = rounds + 1
        end
    end)
    busy = false
    if not ok then
        print(("^1[raven_logs] vehicle flush failed: %s^7"):format(tostring(err)))
    end
    return fails
end

local function entries(rows)
    local out = {}
    for i = 1, #(rows or {}) do
        out[i] = LogCarSql.entry(rows[i])
        out[i].time = LogId.time(out[i].id)
    end
    return out
end

local function names(list)
    local ids, seen = {}, {}
    for _, e in ipairs(list) do
        for _, k in ipairs({ e.owner, e.other }) do
            if k and not seen[k] and #ids < 500 then
                seen[k] = true
                ids[#ids + 1] = k
            end
        end
    end
    local out = {}
    if #ids == 0 then
        return out
    end
    local rows = MySQL.query.await("SELECT `identifier`, `char_name` FROM `raven_logs_chars` WHERE `identifier` IN (?)", { ids }) or {}
    for _, r in ipairs(rows) do
        out[r.identifier] = r.char_name
    end
    return out
end

local summarize = LogCarSql.summarize

local function lookup(f)
    local q = {}
    for k, v in pairs(f or {}) do
        q[k] = v
    end
    if type(q.player) == "string" and q.player ~= "" then
        local _, identifiers = People.find(q.player)
        q.identifiers = identifiers
    end
    if type(q.model) == "string" then
        local hex = q.model:match("^0[xX](%x+)$")
        if hex then
            q.model = tonumber(hex, 16)
        elseif q.model:match("^%-?%d+$") then
            q.model = tonumber(q.model)
        elseif q.model ~= "" then
            q.modelName, q.model = q.model:lower(), nil
        else
            q.model = nil
        end
    end
    return q
end

function Cars.search(f)
    if not Store.ready() then
        return {}
    end
    local sql, params = LogCarSql.find(lookup(f), LogId.floor)
    local hits = MySQL.query.await(sql, params) or {}
    if #hits == 0 then
        return { vehicles = {}, names = {} }
    end
    local vids = {}
    for i = 1, #hits do
        vids[i] = hits[i].vid
    end
    local rows = LogCarSql.fold(entries(MySQL.query.await(LogCarSql.history(vids))))
    local byVid = {}
    for _, e in ipairs(rows) do
        local list = byVid[e.vid]
        if not list then
            list = {}
            byVid[e.vid] = list
        end
        list[#list + 1] = e
    end
    local out, all = {}, {}
    for _, vid in ipairs(vids) do
        local list = byVid[vid]
        if list then
            local s = summarize(vid, list)
            out[#out + 1] = s
            all[#all + 1] = { owner = s.owner }
        end
    end
    return { vehicles = out, names = names(all) }
end

function Cars.detail(vid)
    vid = math.tointeger(tonumber(vid))
    if not vid or not Store.ready() then
        return nil
    end
    local list = LogCarSql.fold(entries(MySQL.query.await(LogCarSql.history({ vid }))))
    if #list == 0 then
        return nil
    end
    local summary = summarize(vid, list)
    local moves = entries(MySQL.query.await(LogCarSql.moves(vid, MOVES_SHOWN)))
    table.sort(moves, function(a, b) return a.id < b.id end)
    summary.moves = #moves
    summary.movesCut = #moves >= MOVES_SHOWN
    local lastMove = moves[#moves]
    if lastMove then
        summary.lastMove = { action = lastMove.action, time = lastMove.time, detail = lastMove.detail }
    end
    local shared = {}
    local rows = MySQL.query.await(LogCarSql.platesShared(summary.plates, vid)) or {}
    for _, r in ipairs(rows) do
        shared[#shared + 1] = { plate = r.plate, vid = r.vid, first = LogId.time(r.first), last = LogId.time(r.last) }
    end
    local payments = {}
    local sql, params = LogCarSql.payments(list, LogId.floor, LogId.time)
    if sql then
        for _, r in ipairs(MySQL.query.await(sql, params) or {}) do
            payments[#payments + 1] = {
                id = tostring(r.id), time = LogId.time(r.id), identifier = r.identifier, char = r.char_name,
                name = r.name, delta = r.delta, resource = r.resource, move = r.move, peer = r.peer,
            }
        end
    end
    local everyone = table.move(moves, 1, #moves, #list + 1, table.move(list, 1, #list, 1, {}))
    return { summary = summary, events = list, moves = moves, shared = shared, payments = payments, names = names(everyone) }
end

local function purge(sql, params)
    while true do
        local ok, changed = LogDb.bounded(MySQL.update.await, sql, params)
        if not ok then
            error(changed, 0)
        end
        if (changed or 0) < 5000 then
            return
        end
        Wait(250)
    end
end

function Cars.purge()
    local days = tonumber(cfg.KeepDays) or 0
    if days > 0 then
        purge("DELETE FROM `raven_logs_vehicles` WHERE `id` < ? LIMIT 5000", { LogId.floor(os.time() - days * 86400) })
    end
    local moveDays = tonumber(cfg.MoveKeepDays) or 30
    if days > 0 and (moveDays <= 0 or moveDays > days) then
        moveDays = days
    end
    if moveDays > 0 then
        purge(LogCarSql.purgeMoves(LogId.floor(os.time() - moveDays * 86400)))
    end
end

function Cars.lastWrite()
    if Journal.enabled() then
        return
    end
    for i = head, tail, CHUNK do
        for _, w in ipairs(LogCarSql.writes(table.move(buffer, i, math.min(tail, i + CHUNK - 1), 1, {}))) do
            MySQL.query(w[1], w[2])
        end
    end
end

exports("vehicles", function(rows)
    Cars.add(rows)
end)

exports("vehicleHistory", function(filters)
    return Cars.search(filters or {})
end)
