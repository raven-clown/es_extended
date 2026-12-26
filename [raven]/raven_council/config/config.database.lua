--@ Every database call of raven_council goes through this file. Change a query here to use other tables or columns
local SERVICE <const>, LOG <const> = "raven_council_service", "raven_council_log"

--@ Where the framework keeps the names of its characters
local USERS <const> = { table = "users", identifier = "identifier", firstname = "firstname", lastname = "lastname" }

--@ How long an answer is waited for, in ms. Without a connection there would never be one
Config.DatabasePatience = 20000

---@param method string of oxmysql
local function ask(method, query, values)
    local waiting, over = promise.new(), false
    local function finish(ok, result)
        if not over then
            over = true
            waiting:resolve({ ok = ok, result = result })
        end
    end
    Citizen.CreateThreadNow(function()
        finish(pcall(MySQL[method].await, query, values))
    end)
    if not over then
        SetTimeout(Config.DatabasePatience, function()
            finish(false, "the database did not answer")
        end)
    end
    local answer = Citizen.Await(waiting)
    if not answer.ok then
        error(answer.result or "the database did not answer", 0)
    end
    return answer.result
end

local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_council.sql has the same statements
function Config.DatabaseCreate()
    --@ ended is 0 while it goes on. rev goes up with every change, so a write that comes late never replaces a newer one
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `total` INT UNSIGNED NOT NULL,
            `done` INT UNSIGNED NOT NULL DEFAULT 0,
            `reason` VARCHAR(200) NOT NULL DEFAULT '',
            `place` VARCHAR(50) NOT NULL DEFAULT '',
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `at` BIGINT NOT NULL,
            `ended` BIGINT NOT NULL DEFAULT 0,
            `rev` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`),
            KEY `ended` (`ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SERVICE))
    --@ kind is in shared/domain/wire.lua
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `service` BIGINT UNSIGNED NOT NULL,
            `at` BIGINT NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `about` VARCHAR(64) NOT NULL,
            `about_name` VARCHAR(100) NOT NULL DEFAULT '',
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `count` INT NOT NULL DEFAULT 0,
            `reason` VARCHAR(200) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `about` (`about`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LOG))
end

--@ The highest numbers there are, so new ones never meet an old one
---@return integer service, integer line
function Config.DatabaseLast()
    return int(ask("scalar", ("SELECT GREATEST((SELECT COALESCE(MAX(`id`), 0) FROM `%s`), (SELECT COALESCE(MAX(`service`), 0) FROM `%s`))"):format(SERVICE, LOG))),
        int(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(LOG)))
end

--@ Every service that goes on
---@return table[] { id, identifier, name, total, done, reason, place, by, byName, at, rev }
function Config.DatabaseOpen()
    local rows = ask("query", ("SELECT `id`, `identifier`, `name`, `total`, `done`, `reason`, `place`, `by`, `by_name` AS `byName`, `at`, `rev` FROM `%s` WHERE `ended` = 0 ORDER BY `id`"):format(SERVICE)) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "total", "done", "at", "rev" }) do
            row[field] = int(row[field])
        end
    end
    return rows
end

--@ Writes a service as it is now. Twice changes nothing, and an older one changes nothing either
---@param row table like DatabaseOpen, with ended
function Config.DatabaseSave(row)
    ask("query", ([[
        INSERT INTO `%s` (`id`, `identifier`, `name`, `total`, `done`, `reason`, `place`, `by`, `by_name`, `at`, `ended`, `rev`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            `total` = IF(VALUES(`rev`) > `rev`, VALUES(`total`), `total`), `done` = IF(VALUES(`rev`) > `rev`, VALUES(`done`), `done`),
            `ended` = IF(VALUES(`rev`) > `rev`, VALUES(`ended`), `ended`), `place` = IF(VALUES(`rev`) > `rev`, VALUES(`place`), `place`),
            `name` = IF(VALUES(`rev`) > `rev`, VALUES(`name`), `name`), `rev` = GREATEST(`rev`, VALUES(`rev`))
    ]]):format(SERVICE), { row.id, row.identifier, row.name, row.total, row.done, row.reason, row.place, row.by or "", row.byName or "", row.at, row.ended or 0, row.rev })
end

---@param line table { id, service, at, kind, about, aboutName, by, byName, count, reason }
function Config.DatabaseLog(line)
    ask("query", ("INSERT IGNORE INTO `%s` (`id`, `service`, `at`, `kind`, `about`, `about_name`, `by`, `by_name`, `count`, `reason`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(LOG),
        { line.id, line.service, line.at, line.kind, line.about, line.aboutName, line.by or "", line.byName or "", line.count, line.reason or "" })
end

--@ Lines of the history, the newest first
---@param filter table { from, before = id, about, limit }
---@return table[]
function Config.DatabaseHistory(filter)
    local where, values = { "`at` >= ?" }, { filter.from }
    if filter.about then
        where[#where + 1] = "`about` = ?"
        values[#values + 1] = filter.about
    end
    if filter.before then
        where[#where + 1] = "`id` < ?"
        values[#values + 1] = filter.before
    end
    values[#values + 1] = filter.limit
    local rows = ask("query", ([[
        SELECT `id`, `service`, `at`, `kind`, `about`, `about_name` AS `aboutName`, `by`, `by_name` AS `byName`, `count`, `reason` FROM `%s` WHERE %s ORDER BY `id` DESC LIMIT ?
    ]]):format(LOG, table.concat(where, " AND ")), values) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "service", "at", "kind", "count" }) do
            row[field] = int(row[field])
        end
    end
    return rows
end

--@ Takes a pile of old lines away, and services that ended before this moment
---@param before integer
---@return boolean more there is another pile
function Config.DatabaseClean(before)
    local most <const> = 1000
    local lines = int(ask("update", ("DELETE FROM `%s` WHERE `at` < ? LIMIT %d"):format(LOG, most), { before }))
    local over = int(ask("update", ("DELETE FROM `%s` WHERE `ended` > 0 AND `ended` < ? LIMIT %d"):format(SERVICE, most), { before }))
    return lines >= most or over >= most
end

--@ The name of a character who is away, nil when there is no such character
---@return string|nil
function Config.DatabaseName(identifier)
    local row = (ask("query", ("SELECT `%s` AS `firstname`, `%s` AS `lastname` FROM `%s` WHERE `%s` = ?"):format(USERS.firstname, USERS.lastname, USERS.table, USERS.identifier), { identifier }) or {})[1]
    return row and ("%s %s"):format(row.firstname or "", row.lastname or "") or nil
end
