local Sql = {}
LogItemSql = Sql

local COLUMNS <const> = { "id", "identifier", "license", "char_name", "kind", "name", "delta", "after", "resource", "event", "by_src", "location", "reason", "place", "move", "peer", "peer_char" }
local NULLABLE <const> = { identifier = true, license = true, char_name = true, event = true, location = true, reason = true, place = true, move = true, peer = true, peer_char = true }
local DAY <const> = 86400

local function build()
    local cols, marks = {}, {}
    for i = 1, #COLUMNS do
        cols[i] = "`" .. COLUMNS[i] .. "`"
        marks[i] = NULLABLE[COLUMNS[i]] and "NULLIF(?, '')" or "?"
    end
    return table.concat(cols, ", "), "(" .. table.concat(marks, ", ") .. ")"
end

local COLS, ROW = build()

Sql.COLUMNS = COLUMNS
Sql.SELECT = "SELECT " .. COLS .. " FROM `raven_logs_items`"

local function text(v, n)
    if v == nil then
        return ""
    end
    return tostring(v):sub(1, n)
end

function Sql.row(r)
    return {
        r.id,
        text(r.identifier, 64),
        text(r.license, 64),
        text(r.char, 64),
        text(r.kind, 16),
        text(r.name, 64),
        tonumber(r.delta) or 0,
        tonumber(r.after) or 0,
        text(r.resource, 64),
        text(r.event, 64),
        math.tointeger(tonumber(r.by)) or 0,
        text(r.where, 128),
        text(r.reason, 128),
        text(r.place, 64),
        text(r.move, 32),
        text(r.peer, 64),
        text(r.peerChar, 64),
    }
end

function Sql.insert(rows, ignore)
    local params, n, marks = {}, 0, {}
    for i = 1, #rows do
        local row = Sql.row(rows[i])
        for j = 1, #COLUMNS do
            params[n + j] = row[j]
        end
        n = n + #COLUMNS
        marks[i] = ROW
    end
    return (ignore and "INSERT IGNORE INTO" or "INSERT INTO") .. " `raven_logs_items` (" .. COLS .. ") VALUES " .. table.concat(marks, ", "), params, n
end

local function like(q)
    return "%" .. q:gsub("[\\%%_]", "\\%0") .. "%"
end

function Sql.search(f, now, floor)
    local where, params = {}, {}
    local function add(clause, ...)
        where[#where + 1] = clause
        local values = { ... }
        for i = 1, select("#", ...) do
            params[#params + 1] = values[i]
        end
    end

    local limit = math.max(1, math.min(200, math.tointeger(tonumber(f.limit) or 50) or 50))
    local from, to = tonumber(f.from), tonumber(f.to)
    if from then
        add("`id` >= ?", floor(from))
    end
    if to then
        add("`id` < ?", floor(to + 1))
    end
    local before, after = math.tointeger(tonumber(f.before)), math.tointeger(tonumber(f.after))
    if before then
        add("`id` < ?", before)
    end
    if after then
        add("`id` > ?", after)
    end
    if type(f.item) == "string" and f.item ~= "" then
        add("`name` = ?", f.item:sub(1, 64))
    end
    if type(f.kind) == "string" and (f.kind == "item" or f.kind == "account" or f.kind == "weapon") then
        add("`kind` = ?", f.kind)
    end
    if type(f.resource) == "string" and f.resource ~= "" then
        add("`resource` = ?", f.resource:sub(1, 64))
    end
    if type(f.event) == "string" and f.event ~= "" then
        add("`event` = ?", f.event:sub(1, 64))
    end
    if type(f.place) == "string" and f.place ~= "" then
        add("`place` = ?", f.place:sub(1, 64))
    end
    if type(f.move) == "string" and f.move ~= "" then
        add("`move` = ?", f.move:sub(1, 32))
    end
    if f.player then
        local identifiers = f.identifiers and #f.identifiers > 0 and f.identifiers or { "" }
        local licenses = f.licenses and #f.licenses > 0 and f.licenses or { "" }
        add("(`identifier` IN (?) OR `license` IN (?) OR `peer` IN (?))", identifiers, licenses, identifiers)
    end
    if type(f.q) == "string" and f.q ~= "" then
        if not from and not f.player and not f.item then
            add("`id` >= ?", floor(now - 7 * DAY))
        end
        local pattern = like(f.q:sub(1, 100))
        add("(`reason` LIKE ? OR `event` LIKE ? OR `location` LIKE ?)", pattern, pattern, pattern)
    end

    local sql = Sql.SELECT
    if #where > 0 then
        sql = sql .. " WHERE " .. table.concat(where, " AND ")
    end
    sql = sql .. (after and " ORDER BY `id` ASC" or " ORDER BY `id` DESC") .. " LIMIT " .. limit
    return sql, params, limit
end

function Sql.step(row, dir)
    local id = math.tointeger(tonumber(row.id))
    local delta = tonumber(row.delta) or 0
    local name = row.name
    if dir == "back" then
        if delta > 0 then
            if row.move then
                return Sql.SELECT .. " WHERE `move` = ? AND `id` <> ? LIMIT 1", { row.move, id }
            end
            if row.place then
                return Sql.SELECT .. " WHERE `place` = ? AND `name` = ? AND `delta` < 0 AND `id` < ? ORDER BY `id` DESC LIMIT 1", { row.place, name, id }
            end
            return nil
        end
        if not row.identifier then
            return nil
        end
        return Sql.SELECT .. " WHERE `identifier` = ? AND `name` = ? AND `delta` > 0 AND `id` < ? ORDER BY `id` DESC LIMIT 1", { row.identifier, name, id }
    end
    if delta < 0 then
        if row.move then
            return Sql.SELECT .. " WHERE `move` = ? AND `id` <> ? LIMIT 1", { row.move, id }
        end
        if row.place then
            return Sql.SELECT .. " WHERE `place` = ? AND `name` = ? AND `delta` > 0 AND `id` > ? ORDER BY `id` ASC LIMIT 1", { row.place, name, id }
        end
        return nil
    end
    if not row.identifier then
        return nil
    end
    return Sql.SELECT .. " WHERE `identifier` = ? AND `name` = ? AND `delta` < 0 AND `id` > ? ORDER BY `id` ASC LIMIT 1", { row.identifier, name, id }
end

local function window(sql, params, fromId, toId, limit)
    if fromId then
        sql = sql .. " AND `id` >= ?"
        params[#params + 1] = fromId
    end
    if toId then
        sql = sql .. " AND `id` < ?"
        params[#params + 1] = toId
    end
    params[#params + 1] = math.max(1, math.min(5000, math.tointeger(limit) or 2000))
    return sql .. " ORDER BY `id` DESC LIMIT ?", params
end

function Sql.byHolder(identifier, names, fromId, toId, limit)
    return window(Sql.SELECT .. " WHERE `identifier` = ? AND `name` IN (?)", { identifier, names }, fromId, toId, limit)
end

function Sql.byPlace(place, names, fromId, toId, limit)
    return window(Sql.SELECT .. " WHERE `place` = ? AND `name` IN (?)", { place, names }, fromId, toId, limit)
end

function Sql.byMoves(moves)
    return Sql.SELECT .. " WHERE `move` IN (?)", { moves }
end

function Sql.byIds(ids)
    return Sql.SELECT .. " WHERE `id` IN (?) ORDER BY `id` DESC", { ids }
end

function Sql.entry(row)
    return {
        id = math.tointeger(row.id) or row.id,
        identifier = row.identifier,
        license = row.license,
        char = row.char_name,
        kind = row.kind,
        name = row.name,
        delta = tonumber(row.delta),
        after = tonumber(row.after),
        resource = row.resource,
        event = row.event,
        by = row.by_src ~= 0 and row.by_src or nil,
        where = row.location,
        reason = row.reason,
        place = row.place,
        move = row.move,
        peer = row.peer,
        peerChar = row.peer_char,
    }
end

return Sql
