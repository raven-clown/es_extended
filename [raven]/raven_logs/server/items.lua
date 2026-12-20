Items = {}

local cfg = Config.Items or {}
local buffer, head, tail = {}, 1, 0
local fails = 0
local CHUNK <const> = 500
local batch = LogBatch.new(CHUNK)
local MAX_BUFFER <const> = cfg.MaxBuffer or 100000
local MAX_DEPTH <const> = cfg.TraceDepth or 12

Journal.kind("item", {
    record = function(r)
        return {
            id = r.id, identifier = r.identifier, license = r.license, char = r.char, kind = r.kind, name = r.name,
            delta = r.delta, after = r.after, resource = r.resource, event = r.event, by = r.by, where = r.where,
            reason = r.reason, place = r.place, move = r.move, peer = r.peer, peerChar = r.peerChar,
        }
    end,
    valid = function(r)
        return r.kind ~= nil and r.name ~= nil
    end,
    write = function(part)
        local sql, params = LogItemSql.insert(part, true)
        return LogDb.bounded(MySQL.query.await, sql, params)
    end,
})

function Items.backlog()
    return tail - head + 1
end

function Items.add(rows)
    if cfg.Enabled == false or type(rows) ~= "table" then
        return
    end
    for i = 1, #rows do
        local r = rows[i]
        if type(r) == "table" and type(r.name) == "string" and type(r.kind) == "string" then
            r.id = LogId.next(math.tointeger(tonumber(r.time)) or os.time())
            Journal.append(r, "item")
            tail = tail + 1
            buffer[tail] = r
        end
    end
end

local function advance(to)
    head = to
    if head > tail then
        buffer, head, tail = {}, 1, 0
    end
end

---A Duplicate error can mean the last commit worked and only its reply was lost.
local function settle(last)
    local ids = {}
    for i = head, last do
        ids[#ids + 1] = buffer[i].id
    end
    local ok, rows = LogDb.bounded(MySQL.query.await, "SELECT `id`, `identifier`, `name`, `delta` FROM `raven_logs_items` WHERE `id` IN (?)", { ids })
    if not ok or not rows then
        return false
    end
    local found = {}
    for i = 1, #rows do
        found[math.tointeger(tonumber(rows[i].id))] = rows[i]
    end
    local got, value = LogDb.bounded(MySQL.scalar.await, "SELECT GREATEST(COALESCE((SELECT MAX(`id`) FROM `raven_logs`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_items`), 0))")
    LogId.seed(got and tonumber(value) or LogId.last())
    local kept, done, clashed = {}, {}, false
    for i = head, last do
        local r = buffer[i]
        local row = found[r.id]
        if row and (row.identifier or "") == LogText.cut(r.identifier or "", 64) and row.name == LogText.cut(r.name, 64) and tonumber(row.delta) == (tonumber(r.delta) or 0) then
            done[#done + 1] = r
        else
            if row then
                Journal.done(r)
                r.id = LogId.next(os.time())
                Journal.append(r, "item")
                clashed = true
            end
            kept[#kept + 1] = r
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
        Journal.done(done[i])
    end
    return clashed or #done > 0
end

local function insert()
    local last = math.min(tail, head + batch.size - 1)
    local chunk = table.move(buffer, head, last, 1, {})
    local sql, params = LogItemSql.insert(chunk, false)
    local ok, err = LogDb.bounded(MySQL.query.await, sql, params)
    if not ok then
        fails = fails + 1
        if fails == 1 or fails % 30 == 0 then
            print(("^1[raven_logs] item insert failed (%d in a row): %s^7"):format(fails, tostring(err)))
        end
        if LogBatch.message(err):find("Duplicate entry", 1, true) and settle(last) then
            fails = 0
            return true
        end
        if LogBatch.failed(batch, err, #chunk) then
            LogBatch.shelve("item", chunk[1], err)
            Journal.done(chunk[1])
            buffer[head] = nil
            advance(head + 1)
            fails = 0
            return true
        end
        local over = Items.backlog() - MAX_BUFFER
        if over > 0 then
            local lost = 0
            for i = head, head + over - 1 do
                if not Journal.orphan(buffer[i]) then
                    lost = lost + 1
                end
                buffer[i] = nil
            end
            advance(head + over)
            print(("^1[raven_logs] SQL is failing, %d item records were moved out of memory to disk and %d were lost^7"):format(over - lost, lost))
        end
        return false
    end
    fails = 0
    LogBatch.ok(batch)
    for i = head, last do
        Journal.done(buffer[i])
        buffer[i] = nil
    end
    advance(last + 1)
    return true
end

local busy = false

function Items.flush(maxRounds)
    if busy then
        return fails
    end
    busy = true
    local ok, err = pcall(function()
        local rounds = 0
        while Items.backlog() > 0 and rounds < (maxRounds or 8) and insert() do
            rounds = rounds + 1
        end
    end)
    busy = false
    if not ok then
        print(("^1[raven_logs] item flush failed: %s^7"):format(tostring(err)))
    end
    return fails
end

function Items.search(filters)
    if not Store.ready() then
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
    local sql, params = LogItemSql.search(f, os.time(), LogId.floor)
    local rows = MySQL.query.await(sql, params) or {}
    for i = 1, #rows do
        rows[i] = LogItemSql.entry(rows[i])
    end
    return rows
end

local function one(sql, params)
    local rows = MySQL.query.await(sql, params) or {}
    return rows[1] and LogItemSql.entry(rows[1]) or nil
end

function Items.trace(id, dir)
    id = math.tointeger(tonumber(id))
    if not id or not Store.ready() then
        return nil
    end
    local start = one(LogItemSql.SELECT .. " WHERE `id` = ?", { id })
    if not start then
        return nil
    end
    local function walk(direction)
        local steps, seen, cur = {}, { [start.id] = true }, start
        for _ = 1, MAX_DEPTH do
            local sql, params = LogItemSql.step(cur, direction)
            if not sql then
                break
            end
            local nxt = one(sql, params)
            if not nxt or seen[nxt.id] then
                break
            end
            seen[nxt.id] = true
            steps[#steps + 1] = nxt
            cur = nxt
        end
        return steps, cur
    end
    local back, origin = {}, start
    local forward, sink = {}, start
    if dir ~= "forward" then
        back, origin = walk("back")
    end
    if dir ~= "back" then
        forward, sink = walk("forward")
    end
    return { start = start, back = back, forward = forward, origin = origin, sink = sink }
end

local MONEY <const> = cfg.MoneyNames or { "money", "bank", "black_money" }
local DAY <const> = 86400
local graphBusy = false

local function entries(rows)
    rows = rows or {}
    for i = 1, #rows do
        rows[i] = LogItemSql.entry(rows[i])
    end
    return rows
end

local function holderSeed(key)
    if type(key) ~= "string" then
        return nil
    end
    local kind, id = key:match("^([ps]):(.+)$")
    if not kind or #id > 64 then
        return nil
    end
    return { holder = kind .. ":" .. id, kind = kind == "s" and "storage" or "player", id = id }
end

local function idText(list)
    local out = {}
    for i = 1, #list do
        out[i] = tostring(list[i])
    end
    return out
end

function Items.graph(f)
    if not Store.ready() then
        return nil, "not_ready"
    end
    if graphBusy and GetGameTimer() - graphBusy < 60000 then
        return nil, "busy"
    end
    graphBusy = GetGameTimer()
    local ok, result, err = pcall(function()
        local asset = type(f.asset) == "string" and f.asset:sub(1, 64) or ""
        local seeds, center = {}, nil

        local recordId = math.tointeger(tonumber(f.id))
        if recordId then
            local rows = entries(MySQL.query.await(LogItemSql.byIds({ recordId })))
            local r = rows[1]
            if not r then
                return nil, "not_found"
            end
            center = LogId.time(r.id)
            if asset == "" then
                asset = r.kind == "account" and "money" or r.name
            end
            local storage = r.place ~= nil and r.place == r.identifier
            seeds[1] = storage and { holder = "s:" .. r.place, kind = "storage", id = r.place } or { holder = "p:" .. r.identifier, kind = "player", id = r.identifier, label = r.char }
        end

        if type(f.seeds) == "string" then
            for key in f.seeds:gmatch("[^\n]+") do
                local s = holderSeed(key)
                if s and #seeds < 10 then
                    seeds[#seeds + 1] = s
                end
            end
        end

        if asset == "" then
            asset = "money"
        end
        local money = asset == "money"
        local names = money and MONEY or { asset }

        if type(f.player) == "string" and f.player ~= "" then
            local licenses, identifiers = People.find(f.player)
            local found = MySQL.query.await("SELECT DISTINCT `identifier` FROM `raven_logs_items` WHERE (`identifier` IN (?) OR `license` IN (?)) AND `name` IN (?) LIMIT 10",
                { #identifiers > 0 and identifiers or { "" }, #licenses > 0 and licenses or { "" }, names }) or {}
            for i = 1, #found do
                if #seeds < 10 then
                    seeds[#seeds + 1] = { holder = "p:" .. found[i].identifier, kind = "player", id = found[i].identifier }
                end
            end
        end
        if type(f.place) == "string" and f.place ~= "" and #seeds < 10 then
            seeds[#seeds + 1] = { holder = "s:" .. f.place:sub(1, 64), kind = "storage", id = f.place:sub(1, 64) }
        end
        if #seeds == 0 then
            return nil, "no_seed"
        end

        local days = math.max(1, math.min(90, tonumber(f.days) or 7))
        local from, to = tonumber(f.from), tonumber(f.to)
        if not from or not to then
            local mid = center or os.time()
            from = mid - days * DAY
            to = center and mid + days * DAY or mid + 60
        end
        local fromId, toId = LogId.floor(from), LogId.floor(to + 1)
        local perNode = cfg.GraphRowsPerNode or 2000

        local q = {
            player = function(id)
                return entries(MySQL.query.await(LogItemSql.byHolder(id, names, fromId, toId, perNode)))
            end,
            storage = function(place)
                return entries(MySQL.query.await(LogItemSql.byPlace(place, names, fromId, toId, perNode)))
            end,
            moves = function(moves)
                local out = {}
                for i = 1, #moves, 500 do
                    local part = table.move(moves, i, math.min(#moves, i + 499), 1, {})
                    local rows = entries(MySQL.query.await(LogItemSql.byMoves(part)))
                    table.move(rows, 1, #rows, #out + 1, out)
                end
                return out
            end,
        }

        local depth = math.max(0, math.min(cfg.GraphMaxDepth or 4, math.tointeger(tonumber(f.depth)) or 2))
        local g = LogGraph.new({ money = money, maxNodes = cfg.GraphMaxNodes or 150, maxRows = cfg.GraphMaxRows or 20000, perNode = perNode })
        LogGraph.build(g, seeds, q, depth)
        LogGraph.prune(g, f.min)

        local edges = {}
        for i, e in ipairs(g.edgeList) do
            edges[i] = {
                from = e.from, to = e.to, name = e.name, kind = e.kind, amount = e.amount, count = e.count,
                first = LogId.time(e.first), last = LogId.time(e.last), ids = idText(e.ids),
            }
        end
        local nodes = {}
        for i, n in ipairs(g.nodeList) do
            nodes[i] = {
                key = n.key, type = n.type, owner = n.owner, label = n.label, wallet = n.wallet, depth = n.depth,
                seed = n.seed == true, open = n.open == true, amountIn = n.amountIn, amountOut = n.amountOut,
            }
        end
        local seedKeys = {}
        for i = 1, #seeds do
            seedKeys[i] = seeds[i].holder
        end
        return {
            asset = asset, money = money, from = from, to = to, depth = depth, seeds = seedKeys,
            rows = g.rows, truncated = g.truncated, nodes = nodes, edges = edges,
        }
    end)
    graphBusy = false
    if not ok then
        print(("^1[raven_logs] graph failed: %s^7"):format(tostring(result)))
        return nil, "failed"
    end
    return result, err
end

function Items.rows(ids)
    local list = {}
    for id in tostring(ids or ""):gmatch("%d+") do
        local n = math.tointeger(tonumber(id))
        if n and #list < 50 then
            list[#list + 1] = n
        end
    end
    if #list == 0 or not Store.ready() then
        return {}
    end
    return entries(MySQL.query.await(LogItemSql.byIds(list)))
end

function Items.purge()
    local days = tonumber(cfg.KeepDays) or tonumber(Config.KeepDays) or 0
    if days <= 0 then
        return
    end
    local floor = LogId.floor(os.time() - days * 86400)
    while true do
        local ok, affected = LogDb.bounded(MySQL.update.await, "DELETE FROM `raven_logs_items` WHERE `id` < ? ORDER BY `id` LIMIT 5000", { floor })
        if not ok then
            error(affected, 0)
        end
        if (affected or 0) < 5000 then
            return
        end
        Wait(250)
    end
end

---With the journal off a stop would drop what is still in memory, so send it without waiting.
function Items.lastWrite()
    if Journal.enabled() then
        return
    end
    for i = head, tail, CHUNK do
        MySQL.query(LogItemSql.insert(table.move(buffer, i, math.min(tail, i + CHUNK - 1), 1, {}), true))
    end
end

exports("items", function(rows)
    Items.add(rows)
end)

exports("traceItem", function(id, dir)
    return Items.trace(id, dir)
end)

exports("searchItems", function(filters)
    return Items.search(filters)
end)

exports("itemGraph", function(filters)
    return Items.graph(filters or {})
end)
