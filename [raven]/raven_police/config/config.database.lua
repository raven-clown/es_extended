--@ Every database call of raven_police goes through this file. Change a query here to use other tables or columns
local CASES <const>, CREW <const>, CUFFS <const> = "raven_police_cases", "raven_police_crew", "raven_police_cuffs"

--@ Where the framework keeps its characters, for the name of an owner who is not here
local USERS <const> = { table = "users", identifier = "identifier", first = "firstname", last = "lastname" }

--@ How long an answer is waited for, in ms. Without a connection there would never be one
local PATIENCE <const> = 20000
--@ The mistake for that. What was asked may still be done later
Config.DatabaseSilence = "the database did not answer"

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
        SetTimeout(PATIENCE, function()
            finish(false, Config.DatabaseSilence)
        end)
    end
    local answer = Citizen.Await(waiting)
    if not answer.ok then
        error(answer.result or Config.DatabaseSilence, 0)
    end
    return answer.result
end

local function int(value)
    return math.tointeger(tonumber(value)) or 0
end

local function ints(row, fields)
    for _, field in ipairs(fields) do
        row[field] = int(row[field])
    end
    return row
end

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_police.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` VARCHAR(40) NOT NULL,
            `title` VARCHAR(60) NOT NULL DEFAULT '',
            `x` INT NOT NULL,
            `y` INT NOT NULL,
            `z` INT NOT NULL DEFAULT 0,
            `at` INT UNSIGNED NOT NULL,
            `taken` INT UNSIGNED NOT NULL DEFAULT 0,
            `ended` INT UNSIGNED NOT NULL,
            `result` TINYINT UNSIGNED NOT NULL,
            `count` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `note` VARCHAR(120) NOT NULL DEFAULT '',
            `about` VARCHAR(64) NOT NULL DEFAULT '',
            `paid` INT UNSIGNED NOT NULL DEFAULT 0,
            `changed` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `ended` (`ended`, `id`),
            KEY `kind` (`kind`, `ended`),
            KEY `by` (`by`, `ended`),
            KEY `changed` (`changed`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CASES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `case` BIGINT UNSIGNED NOT NULL,
            `member` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `place` TINYINT UNSIGNED NOT NULL,
            `taken` INT UNSIGNED NOT NULL,
            `arrived` INT UNSIGNED NOT NULL DEFAULT 0,
            `ended` INT UNSIGNED NOT NULL,
            `counts` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`case`, `member`),
            KEY `member` (`member`, `ended`),
            KEY `ended` (`ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CREW))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `since` INT UNSIGNED NOT NULL,
            `till` INT UNSIGNED NOT NULL DEFAULT 0,
            `away` INT UNSIGNED NOT NULL DEFAULT 0,
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CUFFS))
end

--@ The highest number that was ever used, also when a crash left only the officers of a case. Throws while the database is away
function Config.DatabaseLast()
    return int(ask("scalar", ("SELECT GREATEST((SELECT COALESCE(MAX(`id`), 0) FROM `%s`), (SELECT COALESCE(MAX(`case`), 0) FROM `%s`))"):format(CASES, CREW)))
end

--@ Throws while nothing can be written into one of the tables: it is locked, read only or away. Changes nothing
function Config.DatabaseWrites()
    ask("update", ("DELETE FROM `%s` WHERE `id` = 0"):format(CASES))
    ask("update", ("DELETE FROM `%s` WHERE `case` = 0"):format(CREW))
    ask("update", ("DELETE FROM `%s` WHERE `identifier` = ''"):format(CUFFS))
end

---@return table[] { identifier, since, till, away, by }
function Config.DatabaseCuffs()
    local rows = ask("query", ("SELECT `identifier`, `since`, `till`, `away`, `by` FROM `%s`"):format(CUFFS)) or {}
    for _, row in ipairs(rows) do
        ints(row, { "since", "till", "away" })
    end
    return rows
end

function Config.DatabaseCuffsOn(row)
    ask("query", ("REPLACE INTO `%s` (`identifier`, `since`, `till`, `away`, `by`) VALUES (?, ?, ?, ?, ?)"):format(CUFFS), { row.identifier, row.since, row.till, row.away, row.by or "" })
end

function Config.DatabaseCuffsOff(identifier)
    ask("query", ("DELETE FROM `%s` WHERE `identifier` = ?"):format(CUFFS), { identifier })
end

--@ A case that is over. The case comes last, so whoever reads it finds all of its officers. Writing it twice is the same as once
function Config.DatabaseCase(case)
    if #case.crew > 0 then
        local places, values = {}, {}
        for i, member in ipairs(case.crew) do
            places[i] = "(?, ?, ?, ?, ?, ?, ?, ?)"
            for _, value in ipairs({ case.id, member.member, member.name, i, member.taken, member.arrived, case.ended, member.counts and 1 or 0 }) do
                values[#values + 1] = value
            end
        end
        ask("query", ("INSERT IGNORE INTO `%s` (`case`, `member`, `name`, `place`, `taken`, `arrived`, `ended`, `counts`) VALUES %s"):format(CREW, table.concat(places, ", ")), values)
    end
    ask("query", ([[
        INSERT IGNORE INTO `%s` (`id`, `kind`, `title`, `x`, `y`, `z`, `at`, `taken`, `ended`, `result`, `count`, `by`, `by_name`, `note`, `about`, `paid`, `changed`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(CASES), {
        case.id, case.kind, case.title, case.x, case.y, case.z, case.at, case.taken, case.ended, case.result, case.count, case.by, case.byName, case.note, case.about, case.paid, case.ended,
    })
end

--@ Puts the officers to their cases, the one who took it first comes first
local function withCrew(rows)
    local ids, known = {}, {}
    for i, row in ipairs(rows) do
        ints(row, { "id", "x", "y", "z", "at", "taken", "ended", "result", "count", "paid", "changed" })
        row.crew, ids[i], known[row.id] = {}, row.id, row
    end
    for from = 1, #ids, 500 do
        local some = table.move(ids, from, math.min(from + 499, #ids), 1, {})
        local crew = ask("query", ([[
            SELECT `case`, `member`, `name`, `taken`, `arrived`, `counts` FROM `%s` WHERE `case` IN (%s) ORDER BY `case`, `place`
        ]]):format(CREW, ("?,"):rep(#some):sub(1, -2)), some) or {}
        for _, member in ipairs(crew) do
            ints(member, { "taken", "arrived", "counts" })
            local row = known[int(member.case)]
            row.crew[#row.crew + 1] = {
                member = member.member, name = member.name, taken = member.taken, arrived = member.arrived, counts = member.counts == 1,
                seconds = member.arrived > 0 and math.max(0, member.arrived - member.taken) or nil,
            }
        end
    end
    return rows
end

local FIELDS <const> = [[c.`id`, c.`kind`, c.`title`, c.`x`, c.`y`, c.`z`, c.`at`, c.`taken`, c.`ended`, c.`result`, c.`count`, c.`by`, c.`by_name` AS `byName`, c.`note`, c.`about`,
    c.`paid`, c.`changed`]]

--@ Old cases, the newest first
---@param filter table { kind, member, by, result, from, to, ended, id, limit } ended and id are of the last row of the page before
function Config.DatabaseHistory(filter)
    local where, values, from = { "1 = 1" }, {}, ("`%s` c"):format(CASES)
    --@ The cases of one officer come sorted out of the key of that table
    local ended, id = "c.`ended`", "c.`id`"
    local function add(text, ...)
        where[#where + 1] = text
        for _, value in ipairs({ ... }) do
            values[#values + 1] = value
        end
    end
    if filter.member then
        from, ended, id = ("`%s` r JOIN `%s` c ON c.`id` = r.`case`"):format(CREW, CASES), "r.`ended`", "r.`case`"
        add("r.`member` = ?", filter.member)
    end
    if filter.kind then
        add("c.`kind` = ?", filter.kind)
    end
    if filter.by then
        add("c.`by` = ?", filter.by)
    end
    if filter.result then
        add("c.`result` = ?", filter.result)
    end
    if filter.from then
        add(ended .. " >= ?", filter.from)
    end
    if filter.to then
        add(ended .. " < ?", filter.to)
    end
    if filter.ended and filter.id then
        add(("%s <= ? AND (%s < ? OR %s < ?)"):format(ended, ended, id), filter.ended, filter.ended, filter.id)
    end
    values[#values + 1] = filter.limit
    return withCrew(ask("query", ("SELECT %s FROM %s WHERE %s ORDER BY %s DESC, %s DESC LIMIT ?"):format(FIELDS, from, table.concat(where, " AND "), ended, id), values) or {})
end

--@ Every case somebody went to that ended, or whose money changed, between two moments
---@param from integer this moment counts
---@param to integer this one does not
function Config.DatabaseWork(from, to)
    return withCrew(ask("query", ("SELECT %s FROM `%s` c WHERE c.`changed` >= ? AND c.`changed` < ? AND c.`taken` > 0 ORDER BY c.`id`"):format(FIELDS, CASES), { from, to }) or {})
end

--@ Deletes some of what is too old
---@param before integer os.time
---@return boolean more there is still something left, ask again
function Config.DatabaseClean(before)
    local most = 0
    for _, name in ipairs({ CREW, CASES }) do
        most = math.max(most, int(ask("update", ("DELETE FROM `%s` WHERE `ended` < ? LIMIT 5000"):format(name), { before })))
    end
    return most >= 5000
end

---@return string|nil
function Config.DatabaseName(identifier)
    local rows = ask("query", ("SELECT `%s` AS `first`, `%s` AS `last` FROM `%s` WHERE `%s` = ?"):format(USERS.first, USERS.last, USERS.table, USERS.identifier), { identifier })
    local row = rows and rows[1]
    local name = row and ("%s %s"):format(row.first or "", row.last or ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
    return name ~= "" and name or nil
end
