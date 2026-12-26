--@ Every database call of raven_police goes through this file. Change a query here to use other tables or columns
local CASES <const>, CREW <const>, CUFFS <const> = "raven_police_cases", "raven_police_crew", "raven_police_cuffs"
local RECORDS <const>, JAIL <const>, WANTED <const> = "raven_police_records", "raven_police_jail", "raven_police_wanted"

--@ Where the framework keeps its characters, for looking up who is not here. The marks of raven_police are in their metadata
local USERS <const> = {
    table = "users", identifier = "identifier", first = "firstname", last = "lastname", birth = "dateofbirth", sex = "sex", job = "job", metadata = "metadata",
}
local MARKS <const> = "raven_police"
local JOBS <const> = { table = "jobs", name = "name", label = "label" }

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
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `who` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `charges` TEXT NOT NULL,
            `fine` INT UNSIGNED NOT NULL DEFAULT 0,
            `minutes` INT UNSIGNED NOT NULL DEFAULT 0,
            `place` VARCHAR(40) NOT NULL DEFAULT '',
            `note` VARCHAR(120) NOT NULL DEFAULT '',
            `case` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `step` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `bill` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `paid` INT UNSIGNED NOT NULL DEFAULT 0,
            `owed` INT UNSIGNED NOT NULL DEFAULT 0,
            `changed` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `who` (`who`, `id`),
            KEY `changed` (`changed`),
            KEY `bill` (`bill`),
            KEY `step` (`step`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(RECORDS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `inside` TINYINT UNSIGNED NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `place` VARCHAR(40) NOT NULL,
            `charges` TEXT NOT NULL,
            `left` INT UNSIGNED NOT NULL,
            `total` INT UNSIGNED NOT NULL,
            `seen` INT UNSIGNED NOT NULL,
            `since` INT UNSIGNED NOT NULL,
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `rev` BIGINT UNSIGNED NOT NULL,
            PRIMARY KEY (`identifier`),
            KEY `inside` (`inside`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(JAIL))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `who` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `reason` VARCHAR(120) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            `till` INT UNSIGNED NOT NULL DEFAULT 0,
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `ended` INT UNSIGNED NOT NULL DEFAULT 0,
            `ended_by` VARCHAR(64) NOT NULL DEFAULT '',
            `ended_name` VARCHAR(100) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `who` (`who`, `id`),
            KEY `ended` (`ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WANTED))
end

--@ The highest number that was ever used, also when a crash left only the officers of a case. Throws while the database is away
function Config.DatabaseLast()
    local parts = {}
    for i, entry in ipairs({ { "id", CASES }, { "case", CREW }, { "id", RECORDS }, { "rev", JAIL }, { "id", WANTED } }) do
        parts[i] = ("(SELECT COALESCE(MAX(`%s`), 0) FROM `%s`)"):format(entry[1], entry[2])
    end
    return int(ask("scalar", ("SELECT GREATEST(%s)"):format(table.concat(parts, ", "))))
end

--@ Throws while nothing can be written into one of the tables: it is locked, read only or away. Changes nothing
function Config.DatabaseWrites()
    ask("update", ("DELETE FROM `%s` WHERE `id` = 0"):format(CASES))
    ask("update", ("DELETE FROM `%s` WHERE `case` = 0"):format(CREW))
    ask("update", ("DELETE FROM `%s` WHERE `identifier` = ''"):format(CUFFS))
    ask("update", ("DELETE FROM `%s` WHERE `id` = 0"):format(RECORDS))
    ask("update", ("DELETE FROM `%s` WHERE `identifier` = ''"):format(JAIL))
    ask("update", ("DELETE FROM `%s` WHERE `id` = 0"):format(WANTED))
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

--@ Deletes some of what is too old. Records of people are never deleted
---@param before integer os.time
---@return boolean more there is still something left, ask again
function Config.DatabaseClean(before)
    local most = 0
    for _, name in ipairs({ CREW, CASES }) do
        most = math.max(most, int(ask("update", ("DELETE FROM `%s` WHERE `ended` < ? LIMIT 5000"):format(name), { before })))
    end
    return most >= 5000
end

--@ A sentence. rev grows with every change, so an answer that comes late never brings an older one back
---@param row table { identifier, inside, name, place, charges = string[], left, total, seen, since, byName, rev }
local function jailQuery(row)
    local change = {}
    for i, name in ipairs({ "inside", "name", "place", "charges", "left", "total", "seen", "since", "by_name", "rev" }) do
        change[i] = ("`%s` = IF(VALUES(`rev`) >= `rev`, VALUES(`%s`), `%s`)"):format(name, name, name)
    end
    return {
        ("INSERT INTO `%s` (`identifier`, `inside`, `name`, `place`, `charges`, `left`, `total`, `seen`, `since`, `by_name`, `rev`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE %s")
            :format(JAIL, table.concat(change, ", ")),
        { row.identifier, row.inside and 1 or 0, row.name, row.place, table.concat(row.charges, ","), row.left, row.total, row.seen, row.since, row.byName, row.rev },
    }
end

--@ A line in the records together with the sentence it changes: both of them are written or none. Writing it twice is the same as once
---@param record table|nil { id, kind, who, name, at, by, byName, charges = string[], fine, minutes, place, note, case, step, owed }
---@param sentences table[]
function Config.DatabaseRecord(record, sentences)
    local queries = {}
    if record then
        queries[1] = { ([[
            INSERT IGNORE INTO `%s` (`id`, `kind`, `who`, `name`, `at`, `by`, `by_name`, `charges`, `fine`, `minutes`, `place`, `note`, `case`, `step`, `owed`, `changed`)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ]]):format(RECORDS), {
            record.id, record.kind, record.who, record.name, record.at, record.by, record.byName, table.concat(record.charges, ","), record.fine, record.minutes, record.place, record.note, record.case,
            record.step, record.owed, record.at,
        } }
    end
    for _, row in ipairs(sentences) do
        queries[#queries + 1] = jailQuery(row)
    end
    if ask("transaction", queries) ~= true then
        error("a sentence could not be written", 0)
    end
end

local function codes(text)
    local out = {}
    for code in (text or ""):gmatch("[^,]+") do
        out[#out + 1] = code
    end
    return out
end

---@return table[] everybody who still has a sentence, also those who are only let out when they come back
function Config.DatabaseJailed()
    local rows = ask("query", ([[
        SELECT `identifier`, `name`, `place`, `charges`, `left`, `total`, `seen`, `since`, `by_name` AS `byName`, `rev` FROM `%s` WHERE `inside` = 1
    ]]):format(JAIL)) or {}
    for _, row in ipairs(rows) do
        ints(row, { "left", "total", "seen", "since", "rev" })
        row.charges = codes(row.charges)
    end
    return rows
end

local RECORD <const> = [[`id`, `kind`, `who`, `name`, `at`, `by`, `by_name` AS `byName`, `charges`, `fine`, `minutes`, `place`, `note`, `case`, `step`, `bill`, `paid`, `owed`, `changed`]]

local function readRecords(rows)
    for _, row in ipairs(rows or {}) do
        ints(row, { "id", "kind", "at", "fine", "minutes", "case", "step", "bill", "paid", "owed", "changed" })
        row.charges = codes(row.charges)
    end
    return rows or {}
end

--@ The records of one person, the newest first
---@param before integer|nil id of the last one of the page before
function Config.DatabaseRecords(identifier, before, limit)
    return readRecords(ask("query", ("SELECT %s FROM `%s` WHERE `who` = ? AND `id` < ? ORDER BY `id` DESC LIMIT ?"):format(RECORD, RECORDS), { identifier, before or 9007199254740991, limit }))
end

---@param list string[] identifiers
---@return table<string, table> { [identifier] = { times, jailed, fines, owed } } only of who has a record
function Config.DatabaseTotals(list)
    local out = {}
    if #list == 0 then
        return out
    end
    local rows = ask("query", ([[
        SELECT `who`, SUM(`kind` = 1) AS `times`, SUM(`kind` = 1 AND `minutes` > 0) AS `jailed`, SUM(`fine`) AS `fines`, SUM(`owed`) AS `owed` FROM `%s` WHERE `who` IN (%s) GROUP BY `who`
    ]]):format(RECORDS, ("?,"):rep(#list):sub(1, -2)), list) or {}
    for _, row in ipairs(rows) do
        out[row.who] = ints(row, { "times", "jailed", "fines", "owed" })
    end
    return out
end

--@ Who was charged last
---@return table[] { identifier, name }
function Config.DatabaseLately(limit)
    return ask("query", ([[
        SELECT `who` AS `identifier`, SUBSTRING_INDEX(GROUP_CONCAT(`name` ORDER BY `id` DESC SEPARATOR '\n'), '\n', 1) AS `name`
        FROM (SELECT `id`, `who`, `name` FROM `%s` WHERE `kind` = 1 ORDER BY `id` DESC LIMIT 200) `lately` GROUP BY `who` ORDER BY MAX(`id`) DESC LIMIT ?
    ]]):format(RECORDS), { limit }) or {}
end

--@ Characters with a name like this, the ones that begin with it first
---@return table[] { identifier, name }
function Config.DatabaseSearch(text, limit)
    local name = ("CONCAT(COALESCE(`%s`, ''), ' ', COALESCE(`%s`, ''))"):format(USERS.first, USERS.last)
    local safe = text:gsub("[\\%%_]", "\\%0")
    --@ The limit inside keeps the names in the index of raven_core, sorting right there would read every whole row
    return ask("query", ([[
        SELECT `identifier`, `name` FROM (SELECT `%s` AS `identifier`, %s AS `name` FROM `%s` WHERE %s LIKE ? LIMIT 1000000) `found`
        ORDER BY `name` LIKE ? DESC, `name` LIMIT ?
    ]]):format(USERS.identifier, name, USERS.table, name), { "%" .. safe .. "%", safe .. "%", limit }) or {}
end

---@return table|nil { name, birth, sex, job, jobLabel } of a character
function Config.DatabasePerson(identifier)
    local rows = ask("query", ("SELECT `%s` AS `first`, `%s` AS `last`, `%s` AS `birth`, `%s` AS `sex`, `%s` AS `job` FROM `%s` WHERE `%s` = ?")
        :format(USERS.first, USERS.last, USERS.birth, USERS.sex, USERS.job, USERS.table, USERS.identifier), { identifier })
    local row = rows and rows[1]
    if not row then
        return nil
    end
    local name = ("%s %s"):format(row.first or "", row.last or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local label = ask("scalar", ("SELECT `%s` FROM `%s` WHERE `%s` = ?"):format(JOBS.label, JOBS.table, JOBS.name), { row.job or "" })
    return { name = name, birth = row.birth, sex = row.sex, job = row.job, jobLabel = label or row.job }
end

--@ The charges between two moments, or whose money changed, with the officers of their case
---@param from integer this moment counts
---@param to integer this one does not
function Config.DatabaseCharged(from, to)
    local rows, ids, known = readRecords(ask("query", ("SELECT %s FROM `%s` WHERE `changed` >= ? AND `changed` < ? AND `kind` = 1 ORDER BY `id`"):format(RECORD, RECORDS), { from, to })), {}, {}
    for _, row in ipairs(rows) do
        row.crew = {}
        if row.case > 0 and not known[row.case] then
            known[row.case], ids[#ids + 1] = {}, row.case
        end
        if row.case > 0 then
            table.insert(known[row.case], row)
        end
    end
    for at = 1, #ids, 500 do
        local some = table.move(ids, at, math.min(at + 499, #ids), 1, {})
        for _, member in ipairs(ask("query", ("SELECT `case`, `member`, `name` FROM `%s` WHERE `case` IN (%s) ORDER BY `case`, `place`"):format(CREW, ("?,"):rep(#some):sub(1, -2)), some) or {}) do
            for _, row in ipairs(known[int(member.case)]) do
                row.crew[#row.crew + 1] = { member = member.member, name = member.name }
            end
        end
    end
    return rows
end

--@ One step of a fine. Only from the step it is known to be at
---@return boolean done false when the row was somewhere else already
function Config.DatabaseFine(id, from, to, bill, paid, owed, now)
    return ask("update", ("UPDATE `%s` SET `step` = ?, `bill` = ?, `paid` = ?, `owed` = ?, `changed` = ? WHERE `id` = ? AND `step` = ?"):format(RECORDS), { to, bill, paid, owed, now, id, from }) == 1
end

---@return table|nil { step, bill, paid, owed }
function Config.DatabaseFineOf(id)
    local rows = ask("query", ("SELECT `step`, `bill`, `paid`, `owed` FROM `%s` WHERE `id` = ?"):format(RECORDS), { id })
    return rows and rows[1] and ints(rows[1], { "step", "bill", "paid", "owed" }) or nil
end

--@ Fines that are not where they belong yet
function Config.DatabaseFinesOpen()
    return readRecords(ask("query", ("SELECT %s FROM `%s` WHERE `step` > 0 ORDER BY `id`"):format(RECORD, RECORDS)))
end

--@ Bills that are not paid yet, the oldest first
---@param after integer id of the last one
---@return table[] { id, bill, owed }
function Config.DatabaseUnpaid(after, limit)
    local rows = ask("query", ("SELECT `id`, `bill`, `owed` FROM `%s` WHERE `id` > ? AND `bill` > 0 AND `owed` > 0 ORDER BY `id` LIMIT ?"):format(RECORDS), { after, limit }) or {}
    for _, row in ipairs(rows) do
        ints(row, { "id", "bill", "owed" })
    end
    return rows
end

--@ raven_billing says what was paid of a bill and what is left of it
function Config.DatabaseBilled(bill, paid, owed, now)
    ask("update", ("UPDATE `%s` SET `paid` = ?, `owed` = ?, `changed` = ? WHERE `bill` = ? AND `bill` > 0 AND (`paid` <> ? OR `owed` <> ?)"):format(RECORDS), { paid, owed, now, bill, paid, owed })
end

--@ The marks in the saved row of a player, see shared/domain/marks.lua of raven_lib
---@return integer[]|nil nil without a row
function Config.DatabaseMarks(identifier)
    local text = ask("scalar", ("SELECT COALESCE(`%s`, '') FROM `%s` WHERE `%s` = ?"):format(USERS.metadata, USERS.table, USERS.identifier), { identifier })
    if text == nil then
        return nil
    end
    local ok, data = pcall(json.decode, text == "" and "{}" or text)
    if not ok then
        error(("the metadata of %s can not be read"):format(identifier), 0)
    end
    return RavenMarks.read(type(data) == "table" and data[MARKS] or nil)
end

--@ Everybody officers look for
---@return table[] { id, kind, who, name, reason, at, till, by, byName }
function Config.DatabaseWanted(now)
    local rows = ask("query", ([[
        SELECT `id`, `kind`, `who`, `name`, `reason`, `at`, `till`, `by`, `by_name` AS `byName` FROM `%s` WHERE `ended` = 0 AND (`till` = 0 OR `till` > ?) ORDER BY `id`
    ]]):format(WANTED), { now }) or {}
    for _, row in ipairs(rows) do
        ints(row, { "id", "kind", "at", "till" })
    end
    return rows
end

function Config.DatabaseWantedOn(row)
    ask("query", ("INSERT IGNORE INTO `%s` (`id`, `kind`, `who`, `name`, `reason`, `at`, `till`, `by`, `by_name`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(WANTED),
        { row.id, row.kind, row.who, row.name, row.reason, row.at, row.till, row.by, row.byName })
end

--@ It ends, the line stays with who ended it
function Config.DatabaseWantedOff(id, now, by, byName)
    ask("query", ("UPDATE `%s` SET `ended` = ?, `ended_by` = ?, `ended_name` = ? WHERE `id` = ? AND `ended` = 0"):format(WANTED), { now, by, byName, id })
end

---@return string|nil
function Config.DatabaseName(identifier)
    local rows = ask("query", ("SELECT `%s` AS `first`, `%s` AS `last` FROM `%s` WHERE `%s` = ?"):format(USERS.first, USERS.last, USERS.table, USERS.identifier), { identifier })
    local row = rows and rows[1]
    local name = row and ("%s %s"):format(row.first or "", row.last or ""):gsub("^%s+", ""):gsub("%s+$", "") or ""
    return name ~= "" and name or nil
end
