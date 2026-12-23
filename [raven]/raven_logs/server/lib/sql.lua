local Sql = {}
LogSql = Sql

local COLUMNS <const> = { "id", "category", "event", "title", "message", "actor_license", "actor_identifier", "target_license", "target_identifier", "actor", "target", "data", "shot", "clip", "sent" }
local SELECT <const> = "SELECT `id`, `category`, `event`, `title`, `message`, `actor`, `target`, `data`, `shot`, `clip`, `sent` FROM `raven_logs`"
local DAY <const> = 86400

Sql.COLUMNS = COLUMNS
Sql.SELECT = SELECT

local function quoted()
    local out = {}
    for i = 1, #COLUMNS do
        out[i] = "`" .. COLUMNS[i] .. "`"
    end
    return table.concat(out, ", ")
end

local NULLABLE <const> = { message = true, actor_license = true, actor_identifier = true, target_license = true, target_identifier = true, actor = true, target = true, data = true, shot = true, clip = true }

local function placeholders()
    local out = {}
    for i = 1, #COLUMNS do
        out[i] = NULLABLE[COLUMNS[i]] and "NULLIF(?, '')" or "?"
    end
    return "(" .. table.concat(out, ", ") .. ")"
end

local HEAD <const> = "INSERT INTO `raven_logs` (" .. quoted() .. ") VALUES "
local HEAD_IGNORE <const> = "INSERT IGNORE INTO `raven_logs` (" .. quoted() .. ") VALUES "
local ROW <const> = placeholders()

local function encoded(value, encode)
    if value == nil then
        return ""
    end
    return encode(value)
end

function Sql.row(entry, encode)
    local actor, target = entry.actor, entry.target
    local extra
    if entry.fields or entry.data or entry.color or entry.public or entry.image or entry.refs then
        extra = { f = entry.fields, d = entry.data, c = entry.color, p = entry.public, i = entry.image, r = entry.refs }
    end
    return {
        entry.id,
        entry.category,
        entry.event,
        entry.title or "",
        entry.message or "",
        actor and actor.license or "",
        actor and actor.identifier or "",
        target and target.license or "",
        target and target.identifier or "",
        encoded(actor, encode),
        encoded(target, encode),
        encoded(extra, encode),
        entry.shot or "",
        entry.clip or "",
        entry.sent or 0,
    }
end

function Sql.insert(entries, encode, ignore)
    local params, n = {}, 0
    local rows = {}
    for i = 1, #entries do
        local row = Sql.row(entries[i], encode)
        for j = 1, #COLUMNS do
            params[n + j] = row[j]
        end
        n = n + #COLUMNS
        rows[i] = ROW
    end
    return (ignore and HEAD_IGNORE or HEAD) .. table.concat(rows, ", "), params, n
end

---One row per name in refs, so the logs around a vault, a plate or a job are found without reading the rest
function Sql.links(entries)
    local params, rows = {}, {}
    for i = 1, #entries do
        local refs = entries[i].refs
        for j = 1, refs and #refs or 0 do
            params[#params + 1] = refs[j]
            params[#params + 1] = entries[i].id
            rows[#rows + 1] = "(?, ?)"
        end
    end
    if #rows == 0 then
        return nil
    end
    return "INSERT IGNORE INTO `raven_logs_links` (`ref`, `id`) VALUES " .. table.concat(rows, ", "), params
end

function Sql.entry(row, decode)
    local extra = row.data and decode(row.data) or {}
    return {
        id = math.tointeger(row.id) or row.id,
        category = row.category,
        event = row.event,
        title = row.title,
        message = row.message,
        actor = row.actor and decode(row.actor) or nil,
        target = row.target and decode(row.target) or nil,
        fields = extra.f,
        data = extra.d,
        color = extra.c,
        public = extra.p,
        image = extra.i,
        refs = extra.r,
        shot = row.shot,
        clip = row.clip,
        sent = row.sent,
    }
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

    local limit = math.tointeger(tonumber(f.limit) or 50) or 50
    limit = math.max(1, math.min(200, limit))

    local q = type(f.q) == "string" and f.q:sub(1, 100) or ""
    local from, to = tonumber(f.from), tonumber(f.to)
    if not from and q ~= "" and not f.player then
        from = now - 7 * DAY
    end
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
    if type(f.category) == "string" and f.category ~= "" then
        add("`category` = ?", f.category:lower():sub(1, 32))
    end
    if type(f.event) == "string" and f.event ~= "" then
        add("`event` = ?", f.event:sub(1, 64))
    end
    local sent = math.tointeger(tonumber(f.sent))
    if sent and sent >= 0 and sent <= 4 then
        add("`sent` = ?", sent)
    end
    if f.player then
        local licenses = #f.licenses > 0 and f.licenses or { "" }
        local identifiers = #f.identifiers > 0 and f.identifiers or { "" }
        add("(`actor_license` IN (?) OR `target_license` IN (?) OR `actor_identifier` IN (?) OR `target_identifier` IN (?))", licenses, licenses, identifiers, identifiers)
    end
    if q ~= "" then
        local pattern = like(q)
        add("(`title` LIKE ? OR `message` LIKE ? OR `event` LIKE ?)", pattern, pattern, pattern)
    end

    local sql = SELECT
    if #where > 0 then
        sql = sql .. " WHERE " .. table.concat(where, " AND ")
    end
    sql = sql .. (after and " ORDER BY `id` ASC" or " ORDER BY `id` DESC") .. " LIMIT " .. limit
    return sql, params, limit
end

return Sql
