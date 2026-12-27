--@ Queries of the player history. Every part reads one index from its newest end, so a player with
--@ years of records costs the same as a new one
local Sql = {}
LogHistorySql = Sql

local MOVES <const> = "raven_logs_vehicle_moves"
local CARS <const> = "raven_logs_vehicles"
local HOUR <const> = 3600

local function like(q)
    return "%" .. q:gsub("[\\%%_]", "\\%0") .. "%"
end

Sql.like = like

local function window(f, where, params)
    if f.fromId then
        where[#where + 1] = "`id` >= ?"
        params[#params + 1] = f.fromId
    end
    if f.toId then
        where[#where + 1] = "`id` < ?"
        params[#params + 1] = f.toId
    end
end

---@param parts { where: string, params: any[] }[]
local function newest(select, from, parts, limit)
    local params, sql = {}, {}
    for i = 1, #parts do
        sql[i] = ("SELECT `id` FROM %s WHERE %s ORDER BY `id` DESC LIMIT %d"):format(from, parts[i].where, limit)
        for _, value in ipairs(parts[i].params) do
            params[#params + 1] = value
        end
    end
    local inner = sql[1]
    if #sql > 1 then
        inner = ("(%s) ORDER BY `id` DESC LIMIT %d"):format(table.concat(sql, ") UNION ("), limit)
    end
    return ("%s JOIN (%s) `k` USING (`id`) ORDER BY `id` DESC"):format(select, inner), params
end

local function part(first, value, f, more)
    local where, params = { first }, { value }
    window(f, where, params)
    if more then
        more(where, params)
    end
    return { where = table.concat(where, " AND "), params = params }
end

local function eachPerson(who, columns, fn)
    if who.license and not who.only then
        for _, column in ipairs(columns.license or {}) do
            fn(column, who.license)
        end
    end
    for _, identifier in ipairs(who.identifiers) do
        for _, column in ipairs(columns.identifier or {}) do
            fn(column, identifier)
        end
    end
end

local function logRules(f, skip)
    return function(where, params)
        if f.category then
            where[#where + 1] = "`category` = ?"
            params[#params + 1] = f.category
        elseif skip and f.skip and #f.skip > 0 then
            where[#where + 1] = "`event` NOT IN (?)"
            params[#params + 1] = f.skip
        end
        if f.q then
            where[#where + 1] = "(`title` LIKE ? OR `message` LIKE ? OR `event` LIKE ?)"
            for _ = 1, 3 do
                params[#params + 1] = like(f.q)
            end
        end
    end
end

---@param who { license: string|nil, identifiers: string[], only: boolean|nil } only leaves out the other characters
---@param f { fromId: integer|nil, toId: integer|nil, category: string|nil, skip: string[]|nil, q: string|nil }
function Sql.logs(who, f, limit)
    local parts = {}
    eachPerson(who, { license = { "actor_license", "target_license" }, identifier = { "actor_identifier", "target_identifier" } }, function(column, value)
        parts[#parts + 1] = part(("`%s` = ?"):format(column), value, f, logRules(f, column:sub(1, 5) == "actor"))
    end)
    if #parts == 0 then
        return nil
    end
    return newest(LogSql.SELECT, "`raven_logs`", parts, limit)
end

local function itemRules(f, who)
    return function(where, params)
        if who and who.only and who.license then
            where[#where + 1] = "`identifier` IN (?)"
            params[#params + 1] = who.identifiers
        end
        if f.kinds then
            where[#where + 1] = "`kind` IN (?)"
            params[#params + 1] = f.kinds
        end
        if f.q then
            where[#where + 1] = "(`name` LIKE ? OR `reason` LIKE ? OR `resource` LIKE ? OR `peer_char` LIKE ? OR `place` LIKE ?)"
            for _ = 1, 5 do
                params[#params + 1] = like(f.q)
            end
        end
    end
end

function Sql.items(who, f, limit)
    local parts = {}
    if who.license then
        parts[1] = part("`license` = ?", who.license, f, itemRules(f, who))
    else
        for i, identifier in ipairs(who.identifiers) do
            parts[i] = part("`identifier` = ?", identifier, f, itemRules(f))
        end
    end
    if #parts == 0 then
        return nil
    end
    return newest(LogItemSql.SELECT, "`raven_logs_items`", parts, limit)
end

local function carRules(f)
    return function(where, params)
        if f.q then
            where[#where + 1] = "(`plate` LIKE ? OR `model_name` LIKE ? OR `car_name` LIKE ? OR `action` LIKE ?)"
            for _ = 1, 4 do
                params[#params + 1] = like(f.q)
            end
        end
    end
end

---Two statements, what happened to the cars of a player and where they were taken out or stored
function Sql.cars(who, f, limit)
    local parts = {}
    eachPerson(who, { identifier = { "owner", "other" } }, function(column, value)
        parts[#parts + 1] = part(("`%s` = ?"):format(column), value, f, carRules(f))
    end)
    if #parts == 0 then
        return {}
    end
    local out = {}
    for i, name in ipairs({ CARS, MOVES }) do
        out[i] = { newest((LogCarSql.SELECT:gsub(CARS, name)), ("`%s`"):format(name), parts, limit) }
    end
    return out
end

function Sql.linkLogs(refs, f, limit)
    local parts = {}
    for i, ref in ipairs(refs) do
        parts[i] = part("`ref` = ?", ref, f)
    end
    return newest(LogSql.SELECT, "`raven_logs_links`", parts, limit)
end

---What players put in or took out. The rows of the storage itself have the storage as their holder and are left out
function Sql.linkItems(refs, f, limit)
    local parts = {}
    for i, ref in ipairs(refs) do
        parts[i] = part("`place` = ?", ref, f, function(where, params)
            where[#where + 1] = "`identifier` <> ?"
            params[#params + 1] = ref
        end)
    end
    return newest(LogItemSql.SELECT, "`raven_logs_items`", parts, limit)
end

function Sql.linkCars(plate, f, limit)
    return newest(LogCarSql.SELECT, ("`%s`"):format(CARS), { part("`plate` = ?", plate, f) }, limit)
end

--@ People

local PEOPLE <const> = "SELECT `license`, `name`, `char_name`, `identifier`, `steam`, `discord`, `fivem`, `ip`, `first_seen`, `last_seen` FROM `raven_logs_people`"

function Sql.person(license)
    return PEOPLE .. " WHERE `license` = ?", { license }
end

function Sql.characters(license)
    return "SELECT `identifier`, `char_name`, `first_seen`, `last_seen` FROM `raven_logs_chars` WHERE `license` = ? ORDER BY `last_seen` DESC LIMIT 20", { license }
end

function Sql.characterOwner(identifier)
    return "SELECT `license`, `char_name` FROM `raven_logs_chars` WHERE `identifier` = ?", { identifier }
end

---@param q string "" for the players seen last
---@param license string|nil of the player who is online under the server id that was typed
function Sql.players(q, license, limit)
    if q == "" then
        return ("%s ORDER BY `last_seen` DESC LIMIT %d"):format(PEOPLE, limit), {}
    end
    local pattern = like(q)
    local discord = q:match("^%d+$") and "discord:" .. q or q
    --@ + 0 keeps the index of the list above out of this, going through it is slower when few players match
    return ("%s WHERE `license` IN (?) OR `steam` = ? OR `discord` = ? OR `fivem` = ? OR `name` LIKE ? OR `char_name` LIKE ? "
        .. "OR `license` IN (SELECT `license` FROM `raven_logs_chars` WHERE `identifier` = ? OR `char_name` LIKE ?) "
        .. "ORDER BY `last_seen` + 0 DESC LIMIT %d"):format(PEOPLE, limit), { { license or q, q, "license:" .. q }, q, discord, q, pattern, pattern, q, pattern }
end

---Accounts with another license that share something with this one
function Sql.sameAs(person)
    local where, params = {}, {}
    for _, column in ipairs({ "steam", "discord", "fivem", "ip" }) do
        if person[column] and person[column] ~= "" then
            where[#where + 1] = ("`%s` = ?"):format(column)
            params[#params + 1] = person[column]
        end
    end
    if #where == 0 then
        return nil
    end
    params[#params + 1] = person.license
    return ("%s WHERE (%s) AND `license` <> ? ORDER BY `last_seen` + 0 DESC LIMIT 20"):format(PEOPLE, table.concat(where, " OR ")), params
end

--@ Sums of a time window

local function held(who, f)
    local where, params = {}, {}
    if who.license then
        where[1], params[1] = "`license` = ?", who.license
        if who.only then
            where[2], params[2] = "`identifier` IN (?)", who.identifiers
        end
    else
        where[1], params[1] = "`identifier` IN (?)", who.identifiers
    end
    window(f, where, params)
    return table.concat(where, " AND "), params
end

---Money that only went from one wallet of the player to another counts for nothing
local OWN <const> = "(`peer` IS NULL OR `peer` <> `identifier`)"

local function acted(who, f)
    local where, params = {}, {}
    if who.license and not who.only then
        where[1], params[1] = "`actor_license` = ?", who.license
    else
        where[1], params[1] = "`actor_identifier` IN (?)", who.identifiers
    end
    window(f, where, params)
    return where, params
end

---How often one of these events is in the logs of the player, those of the anti-cheat are counted by their category
---@param names string[]
function Sql.events(who, f, names)
    if #names == 0 then
        return nil
    end
    local where, params = acted(who, f)
    where[#where + 1] = "`event` IN (?) AND `category` <> 'anticheat'"
    params[#params + 1] = names
    return ("SELECT `event`, MAX(`title`) AS `title`, COUNT(*) AS `n`, MAX(`id`) AS `last` FROM `raven_logs` WHERE %s GROUP BY `event` ORDER BY `n` DESC LIMIT 20"):format(table.concat(where, " AND ")), params
end

---Some events of one character, those they did and those that happened to them
---@param did string[]
---@param got string[] also when somebody else did it
function Sql.told(identifier, did, got, limit)
    local parts = { part("`actor_identifier` = ?", identifier, {}, function(where, params)
        where[2], params[2] = "`event` IN (?)", did
    end) }
    if #got > 0 then
        parts[2] = part("`target_identifier` = ?", identifier, {}, function(where, params)
            where[2], params[2] = "`event` IN (?)", got
        end)
    end
    return newest(LogSql.SELECT, "`raven_logs`", parts, limit)
end

---What the models of some vehicles are called
---@param vids string[]
function Sql.modelNames(vids)
    return "SELECT `vid`, MAX(`model_name`) AS `model` FROM `raven_logs_vehicles` WHERE `vid` IN (?) AND `model_name` IS NOT NULL GROUP BY `vid`", { vids }
end

function Sql.counts(who, f)
    local where, params = acted(who, f)
    return ("SELECT `category`, COUNT(*) AS `n`, MAX(`id`) AS `last` FROM `raven_logs` WHERE %s GROUP BY `category` ORDER BY `n` DESC LIMIT 40"):format(table.concat(where, " AND ")), params
end

function Sql.flows(who, f)
    local where, params = held(who, f)
    return ("SELECT `kind`, `name`, `resource`, SUM(GREATEST(`delta`, 0)) AS `got`, SUM(GREATEST(-`delta`, 0)) AS `gave`, MAX(`delta`) AS `most`, COUNT(*) AS `n` "
        .. "FROM `raven_logs_items` WHERE %s AND %s GROUP BY `kind`, `name`, `resource` ORDER BY `n` DESC LIMIT 200"):format(where, OWN), params
end

function Sql.peers(who, f)
    local where, params = held(who, f)
    return ("SELECT `peer`, MAX(`peer_char`) AS `char`, `kind`, COUNT(*) AS `n`, SUM(GREATEST(`delta`, 0)) AS `got`, SUM(GREATEST(-`delta`, 0)) AS `gave` "
        .. "FROM `raven_logs_items` WHERE %s AND `peer` IS NOT NULL AND `peer` <> `identifier` GROUP BY `peer`, `kind` ORDER BY `n` DESC LIMIT 60"):format(where), params
end

---The hours in which the most money came in
---@param step integer how many ids one second has
function Sql.hours(who, f, names, step, limit)
    local where, params = held(who, f)
    params[#params + 1] = names
    return ("SELECT `id` DIV %d AS `hour`, SUM(`delta`) AS `got`, COUNT(*) AS `n` FROM `raven_logs_items` "
        .. "WHERE %s AND %s AND `kind` = 'account' AND `delta` > 0 AND `name` IN (?) GROUP BY `hour` ORDER BY `got` DESC LIMIT %d"):format(HOUR * step, where, OWN, limit), params
end

return Sql
