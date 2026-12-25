--@ Every database call of raven_ambulance goes through this file. Change a query here to use other tables or columns
local DOWNS <const>, CASES <const> = "raven_ambulance_downs", "raven_ambulance_cases"
local CREW <const>, DAYS <const>, MARKED <const> = "raven_ambulance_crew", "raven_ambulance_days", "raven_ambulance_blacklist"

--@ Where the framework keeps its characters, the marks of raven_ambulance are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_ambulance"

--@ How long an answer is waited for, in ms. Without a connection there would never be one
local PATIENCE <const> = 20000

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

---@return boolean
local function hasColumn(name)
    return ask("scalar", "SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `COLUMN_NAME` = ?", { CASES, name }) ~= nil
end

--@ The columns 1.0.0 did not have, and its cases in the tables that are new. The columns come last: as long as one is missing all of it runs
--@ again, and running it twice changes nothing
local function upgradeCrew()
    local missing = {}
    for _, column in ipairs({ { "taken", "INT UNSIGNED NOT NULL DEFAULT 0" }, { "arrived", "INT UNSIGNED NOT NULL DEFAULT 0" }, { "zone", "VARCHAR(40) NOT NULL DEFAULT '', ADD KEY `zone` (`zone`, `ended`)" } }) do
        if not hasColumn(column[1]) then
            missing[#missing + 1] = column
        end
    end
    if #missing == 0 then
        return
    end
    ask("query", ("INSERT IGNORE INTO `%s` (`case`, `medic`, `name`, `role`, `ended`, `counts`) SELECT `id`, `medic`, `medic_name`, 3, `ended`, `counts` FROM `%s` WHERE `medic` <> ''"):format(CREW, CASES))
    ask("query", ([[
        INSERT IGNORE INTO `%s` (`day`, `medic`, `name`, `cases`, `fees`)
        SELECT FROM_UNIXTIME(`ended`, '%%Y%%m%%d') + 0, `medic`, MAX(`medic_name`), SUM(`counts`), SUM(`fee`) FROM `%s` WHERE `medic` <> '' GROUP BY 1, 2
    ]]):format(DAYS, CASES))
    for _, column in ipairs(missing) do
        ask("query", ("ALTER TABLE `%s` ADD COLUMN `%s` %s"):format(CASES, column[1], column[2]))
    end
end

--@ The column 1.1.0 did not have. An old case changed the last time when it ended, as far as anybody knows. New ones never have a 0, so a
--@ start that stopped halfway goes on here
local function upgradeChanged()
    if not hasColumn("changed") then
        ask("query", ("ALTER TABLE `%s` ADD COLUMN `changed` INT UNSIGNED NOT NULL DEFAULT 0, ADD KEY `changed` (`changed`)"):format(CASES))
    end
    repeat
        local rows = int(ask("update", ("UPDATE `%s` SET `changed` = GREATEST(`ended`, 1) WHERE `changed` = 0 LIMIT 10000"):format(CASES)))
    until rows < 10000
end

--@ Runs once when the resource starts. sql/raven_ambulance.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `kind` TINYINT UNSIGNED NOT NULL,
            `since` INT UNSIGNED NOT NULL,
            `till` INT UNSIGNED NOT NULL,
            `seen` INT UNSIGNED NOT NULL,
            `here` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `away` INT UNSIGNED NOT NULL DEFAULT 0,
            `called` INT UNSIGNED NOT NULL DEFAULT 0,
            `cause` BIGINT NOT NULL DEFAULT 0,
            `mode` VARCHAR(60) NOT NULL DEFAULT '',
            `x` FLOAT NOT NULL DEFAULT 0,
            `y` FLOAT NOT NULL DEFAULT 0,
            `z` FLOAT NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`),
            KEY `here` (`here`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(DOWNS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `how` TINYINT UNSIGNED NOT NULL,
            `patient` VARCHAR(64) NOT NULL,
            `patient_name` VARCHAR(100) NOT NULL DEFAULT '',
            `medic` VARCHAR(64) NOT NULL DEFAULT '',
            `medic_name` VARCHAR(100) NOT NULL DEFAULT '',
            `since` INT UNSIGNED NOT NULL,
            `called` INT UNSIGNED NOT NULL DEFAULT 0,
            `ended` INT UNSIGNED NOT NULL,
            `cause` BIGINT NOT NULL DEFAULT 0,
            `mode` VARCHAR(60) NOT NULL DEFAULT '',
            `place` VARCHAR(60) NOT NULL DEFAULT '',
            `x` FLOAT NOT NULL DEFAULT 0,
            `y` FLOAT NOT NULL DEFAULT 0,
            `z` FLOAT NOT NULL DEFAULT 0,
            `fee` INT UNSIGNED NOT NULL DEFAULT 0,
            `paid` INT UNSIGNED NOT NULL DEFAULT 0,
            `step` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `bill` INT UNSIGNED NOT NULL DEFAULT 0,
            `counts` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `taken` INT UNSIGNED NOT NULL DEFAULT 0,
            `arrived` INT UNSIGNED NOT NULL DEFAULT 0,
            `zone` VARCHAR(40) NOT NULL DEFAULT '',
            `changed` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `step` (`step`),
            KEY `ended` (`ended`),
            KEY `changed` (`changed`),
            KEY `bill` (`bill`),
            KEY `patient` (`patient`, `ended`),
            KEY `medic` (`medic`, `ended`),
            KEY `zone` (`zone`, `ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CASES))
    --@ Who went to a case. role: 1 took it, 2 came to help, 3 treated without taking it. arrived 0 never got there. counts: it is one of their
    --@ cases, the same medic and patient again shortly after is not
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `case` BIGINT UNSIGNED NOT NULL,
            `medic` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `role` TINYINT UNSIGNED NOT NULL,
            `taken` INT UNSIGNED NOT NULL DEFAULT 0,
            `arrived` INT UNSIGNED NOT NULL DEFAULT 0,
            `ended` INT UNSIGNED NOT NULL,
            `counts` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`case`, `medic`),
            KEY `medic` (`medic`, `ended`),
            KEY `ended` (`ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CREW))
    --@ What each medic did on each day, kept when the cases are deleted. day is a number like 20261225
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `day` INT UNSIGNED NOT NULL,
            `medic` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `cases` INT UNSIGNED NOT NULL DEFAULT 0,
            `arrivals` INT UNSIGNED NOT NULL DEFAULT 0,
            `arrive` INT UNSIGNED NOT NULL DEFAULT 0,
            `finish` INT UNSIGNED NOT NULL DEFAULT 0,
            `fees` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `skips` INT UNSIGNED NOT NULL DEFAULT 0,
            `duty` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`day`, `medic`),
            KEY `medic` (`medic`, `day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(DAYS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `patient` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `reason` VARCHAR(100) NOT NULL DEFAULT '',
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`patient`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MARKED))
    upgradeCrew()
    upgradeChanged()
end

--@ The highest number there is, so new ones never meet an old one
---@return integer
function Config.DatabaseLast()
    return int(ask("scalar", ("SELECT GREATEST((SELECT COALESCE(MAX(`id`), 0) FROM `%s`), (SELECT COALESCE(MAX(`id`), 0) FROM `%s`))"):format(CASES, DOWNS)))
end

--@ Somebody went down
---@param down table { identifier, id, name, kind, since, till, called, cause, label, x, y, z }
---@param now integer
function Config.DatabaseDown(down, now)
    ask("query", ([[
        REPLACE INTO `%s` (`identifier`, `id`, `name`, `kind`, `since`, `till`, `seen`, `here`, `called`, `cause`, `mode`, `x`, `y`, `z`) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?, ?, ?)
    ]]):format(DOWNS), { down.identifier, down.id, down.name, down.kind, down.since, down.till, now, down.called, down.cause, down.label or "", down.x, down.y, down.z })
end

--@ What was saved of somebody who comes back, nil when they were not down
---@return table|nil
function Config.DatabaseDownOf(identifier)
    local rows = ask("query", ("SELECT * FROM `%s` WHERE `identifier` = ?"):format(DOWNS), { identifier })
    local row = rows and rows[1]
    if not row then
        return nil
    end
    for _, field in ipairs({ "id", "kind", "since", "till", "seen", "away", "called", "cause" }) do
        row[field] = int(row[field])
    end
    for _, field in ipairs({ "x", "y", "z" }) do
        row[field] = (tonumber(row[field]) or 0) + 0.0
    end
    row.label = row.mode ~= "" and row.mode or nil
    row.mode = nil
    return row
end

--@ The time or the call of somebody changed, or they are here again
function Config.DatabaseDownChange(down, now)
    ask("update", ("UPDATE `%s` SET `till` = ?, `kind` = ?, `called` = ?, `away` = ?, `seen` = ?, `here` = 1 WHERE `identifier` = ? AND `id` = ?"):format(DOWNS),
        { down.till, down.kind, down.called, down.away, now, down.identifier, down.id })
end

--@ They left while they were down
function Config.DatabaseDownAway(down, now)
    ask("update", ("UPDATE `%s` SET `till` = ?, `kind` = ?, `called` = ?, `away` = ?, `seen` = ?, `here` = 0 WHERE `identifier` = ? AND `id` = ?"):format(DOWNS),
        { down.till, down.kind, down.called, down.away, now, down.identifier, down.id })
end

--@ Everybody who is here and down was seen now, so a crash costs them no time
function Config.DatabaseDownsSeen(now)
    ask("update", ("UPDATE `%s` SET `seen` = ? WHERE `here` = 1"):format(DOWNS), { now })
end

--@ After a start nobody is known yet
function Config.DatabaseDownsAway()
    ask("update", ("UPDATE `%s` SET `here` = 0 WHERE `here` = 1"):format(DOWNS))
end

--@ Everything of a case. The case comes first: when it is there already nothing of the transaction counts, so writing it twice counts it once.
--@ Nothing here reads before it writes, and the days are in the order of their key, otherwise many at once lock each other out
---@param queries table[] of one transaction
---@param case table { id, how, patient, patientName, medic, medicName, since, called, ended, cause, mode, place, x, y, z, fee, step, counts, taken, arrived, zone,
--- day, crew = { { medic, name, role, taken, arrived, counts, sums = { cases, arrivals, arrive, finish, fees } or nil }, ... } }
local function insertCase(queries, case)
    queries[#queries + 1] = { ([[
        INSERT INTO `%s` (`id`, `how`, `patient`, `patient_name`, `medic`, `medic_name`, `since`, `called`, `ended`, `cause`, `mode`, `place`, `x`, `y`, `z`, `fee`, `step`, `counts`,
            `taken`, `arrived`, `zone`, `changed`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(CASES), {
        case.id, case.how, case.patient, case.patientName, case.medic or "", case.medicName or "", case.since, case.called or 0, case.ended, case.cause or 0, case.mode or "", case.place or "",
        case.x, case.y, case.z, case.fee or 0, case.step or 0, case.counts and 1 or 0, case.taken or 0, case.arrived or 0, case.zone or "", case.changed or case.ended,
    } }
    local crew = { table.unpack(case.crew or {}) }
    table.sort(crew, function(a, b)
        return a.medic < b.medic
    end)
    for _, member in ipairs(crew) do
        queries[#queries + 1] = { ("INSERT IGNORE INTO `%s` (`case`, `medic`, `name`, `role`, `taken`, `arrived`, `ended`, `counts`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"):format(CREW),
            { case.id, member.medic, member.name, member.role, member.taken, member.arrived, case.ended, member.counts and 1 or 0 } }
    end
    for _, member in ipairs(crew) do
        local sums = member.sums
        if sums then
            queries[#queries + 1] = { ([[
                INSERT INTO `%s` (`day`, `medic`, `name`, `cases`, `arrivals`, `arrive`, `finish`, `fees`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `cases` = `cases` + VALUES(`cases`), `arrivals` = `arrivals` + VALUES(`arrivals`), `arrive` = `arrive` + VALUES(`arrive`),
                    `finish` = `finish` + VALUES(`finish`), `fees` = `fees` + VALUES(`fees`)
            ]]):format(DAYS), { case.day, member.medic, member.name, sums.cases, sums.arrivals, sums.arrive, sums.finish, sums.fees } }
        end
    end
end

---@return boolean
local function hasCase(id)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `id` = ?"):format(CASES), { id }) ~= nil
end

--@ Somebody is up again: their case is written and they are not down any more, both or neither
---@param case table|nil nil when it is not kept
---@param again boolean|nil it was tried before, and maybe only the answer got lost
function Config.DatabaseUp(identifier, id, case, again)
    local queries = { { ("DELETE FROM `%s` WHERE `identifier` = ? AND `id` = ?"):format(DOWNS), { identifier, id } } }
    if case and not (again and hasCase(case.id)) then
        insertCase(queries, case)
    end
    if ask("transaction", queries) ~= true then
        error("the case could not be written", 0)
    end
end

--@ A treatment of somebody who was not down
---@param again boolean|nil it was tried before, and maybe only the answer got lost
function Config.DatabaseCase(case, again)
    if again and hasCase(case.id) then
        return
    end
    local queries = {}
    insertCase(queries, case)
    if ask("transaction", queries) ~= true then
        error("the case could not be written", 0)
    end
end

--@ Old cases, the newest first
---@param filter table { medic, patient, zone, from, to, hows = integer[], ended, id, limit } ended and id are the last case that was seen
---@return table[]
function Config.DatabaseHistory(filter)
    local from, where, values = ("`%s` c"):format(CASES), { "(c.`called` > 0 OR c.`medic` <> '')" }, {}
    local function only(text, ...)
        where[#where + 1] = text
        for _, value in ipairs({ ... }) do
            values[#values + 1] = value
        end
    end
    if filter.medic then
        from = ("`%s` r JOIN `%s` c ON c.`id` = r.`case`"):format(CREW, CASES)
        only("r.`medic` = ?", filter.medic)
    end
    if filter.patient then
        only("c.`patient` = ?", filter.patient)
    end
    if filter.zone then
        only("c.`zone` = ?", filter.zone)
    end
    if filter.from then
        only("c.`ended` >= ?", filter.from)
    end
    if filter.to then
        only("c.`ended` <= ?", filter.to)
    end
    if filter.hows then
        only(("c.`how` IN (%s)"):format(("?,"):rep(#filter.hows):sub(1, -2)), table.unpack(filter.hows))
    end
    if filter.ended and filter.id then
        --@ Not as two ranges with OR: MariaDB 12.1 finds nothing when it reads those backwards
        only("c.`ended` <= ? AND (c.`ended` < ? OR c.`id` < ?)", filter.ended, filter.ended, filter.id)
    end
    values[#values + 1] = filter.limit
    local rows = ask("query", ([[
        SELECT c.`id`, c.`how`, c.`patient`, c.`patient_name` AS `patientName`, c.`medic`, c.`medic_name` AS `medicName`, c.`since`, c.`called`, c.`taken`, c.`arrived`, c.`ended`,
            c.`place`, c.`zone`, c.`fee`, c.`paid`, c.`step`, c.`bill`, c.`counts`, c.`mode`
        FROM %s WHERE %s ORDER BY c.`ended` DESC, c.`id` DESC LIMIT ?
    ]]):format(from, table.concat(where, " AND ")), values) or {}
    local ids, known = {}, {}
    for i, row in ipairs(rows) do
        for _, field in ipairs({ "id", "how", "since", "called", "taken", "arrived", "ended", "fee", "paid", "step", "bill", "counts" }) do
            row[field] = int(row[field])
        end
        row.crew, row.counts = {}, row.counts == 1
        ids[i], known[row.id] = row.id, row
    end
    if #ids > 0 then
        local crew = ask("query", ("SELECT `case`, `medic`, `name`, `role`, `taken`, `arrived` FROM `%s` WHERE `case` IN (%s) ORDER BY `role`, `taken`"):format(CREW, ("?,"):rep(#ids):sub(1, -2)), ids)
        for _, member in ipairs(crew or {}) do
            local row = known[int(member.case)]
            row.crew[#row.crew + 1] = { medic = member.medic, name = member.name, role = int(member.role), taken = int(member.taken), arrived = int(member.arrived) }
        end
    end
    return rows
end

local SUMS <const> = "SUM(`cases`) AS `cases`, SUM(`arrivals`) AS `arrivals`, SUM(`arrive`) AS `arrive`, SUM(`finish`) AS `finish`, SUM(`fees`) AS `fees`, SUM(`skips`) AS `skips`, SUM(`duty`) AS `duty`"

local function sums(row)
    for _, field in ipairs({ "cases", "arrivals", "arrive", "finish", "fees", "skips", "duty" }) do
        row[field] = int(row[field])
    end
    return row
end

--@ What medics did between two days, both included. The most cases first
---@param medic string|nil only one of them
---@return table[] { medic, name, cases, arrivals, arrive, finish, fees, skips, duty }
function Config.DatabaseSums(from, to, medic, limit)
    local values = { from, to, limit or 500 }
    if medic then
        table.insert(values, 3, medic)
    end
    local rows = ask("query", ([[
        SELECT `medic`, SUBSTRING_INDEX(GROUP_CONCAT(`name` ORDER BY `day` DESC SEPARATOR '\n'), '\n', 1) AS `name`, %s
        FROM `%s` WHERE `day` BETWEEN ? AND ? %s GROUP BY `medic` ORDER BY `cases` DESC, `medic` LIMIT ?
    ]]):format(SUMS, DAYS, medic and "AND `medic` = ?" or ""), values) or {}
    for _, row in ipairs(rows) do
        sums(row)
    end
    return rows
end

--@ All of them together today. A case is one case here, no matter how many went there
---@param day integer
---@param from integer when the day started
function Config.DatabaseDay(day, from)
    local rows = ask("query", ("SELECT %s FROM `%s` WHERE `day` = ?"):format(SUMS, DAYS), { day })
    local row = sums(rows and rows[1] or {})
    row.cases = int(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `ended` >= ? AND `counts` = 1 AND `medic` <> ''"):format(CASES), { from }))
    return row
end

--@ The cases that count for each medic between two moments. The most cases first
---@param from integer this moment counts
---@param to integer this one does not
---@param medic string|nil only one of them
---@return table[] { medic, name, cases, treated } treated are the ones of cases where they did the treatment
function Config.DatabaseCount(from, to, medic)
    local values = { from, to, medic }
    local rows = ask("query", ([[
        SELECT r.`medic`, SUBSTRING_INDEX(GROUP_CONCAT(r.`name` ORDER BY r.`ended` DESC SEPARATOR '\n'), '\n', 1) AS `name`, COUNT(*) AS `cases`, SUM(r.`medic` = c.`medic`) AS `treated`
        FROM `%s` r JOIN `%s` c ON c.`id` = r.`case`
        WHERE r.`ended` >= ? AND r.`ended` < ? AND r.`counts` = 1 %s GROUP BY r.`medic` ORDER BY `cases` DESC, r.`medic`
    ]]):format(CREW, CASES, medic and "AND r.`medic` = ?" or ""), values) or {}
    for _, row in ipairs(rows) do
        row.cases, row.treated = int(row.cases), int(row.treated)
    end
    return rows
end

--@ Who worked on the cases that ended or whose fee moved between two moments. Not in it: who never arrived, and who treated themself.
--@ Only a fee that is through counts as paid
---@param since integer this moment counts
---@param to integer this one does not
---@return table[] { id, at, paid, about, member, name, counts, taken, arrived } the ones of a case next to each other, who took it first
function Config.DatabaseWork(since, to)
    local rows = ask("query", ([[
        SELECT c.`id`, c.`ended` AS `at`, IF(c.`step` = 0, c.`paid`, 0) AS `paid`, c.`patient` AS `about`, r.`medic` AS `member`, r.`name`, r.`counts`, r.`taken`, r.`arrived`
        FROM `%s` c JOIN `%s` r ON r.`case` = c.`id`
        WHERE c.`changed` >= ? AND c.`changed` < ? AND r.`medic` <> c.`patient` AND (r.`arrived` > 0 OR r.`medic` = c.`medic`)
        ORDER BY c.`id`, r.`role`, r.`taken`, r.`medic`
    ]]):format(CASES, CREW), { since, to }) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "at", "paid", "counts", "taken", "arrived" }) do
            row[field] = int(row[field])
        end
        row.counts = row.counts == 1
    end
    return rows
end

--@ How long a medic was on duty on a day, and how often they did not take a case
---@return integer duty, integer skips
function Config.DatabaseDuty(day, medic)
    local rows = ask("query", ("SELECT `duty`, `skips` FROM `%s` WHERE `day` = ? AND `medic` = ?"):format(DAYS), { day, medic })
    local row = rows and rows[1]
    return row and int(row.duty) or 0, row and int(row.skips) or 0
end

--@ Both numbers of the day so far, not what came on top, so writing them twice is the same as once
function Config.DatabaseDutySave(day, medic, name, duty, skips)
    ask("query", ([[
        INSERT INTO `%s` (`day`, `medic`, `name`, `duty`, `skips`) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `duty` = GREATEST(`duty`, VALUES(`duty`)), `skips` = GREATEST(`skips`, VALUES(`skips`))
    ]]):format(DAYS), { day, medic, name, duty, skips })
end

---@return table[] { patient, name, reason, by, byName, at }
function Config.DatabaseMarked()
    local rows = ask("query", ("SELECT `patient`, `name`, `reason`, `by`, `by_name` AS `byName`, `at` FROM `%s`"):format(MARKED)) or {}
    for _, row in ipairs(rows) do
        row.at = int(row.at)
    end
    return rows
end

function Config.DatabaseMark(entry)
    ask("query", ("REPLACE INTO `%s` (`patient`, `name`, `reason`, `by`, `by_name`, `at`) VALUES (?, ?, ?, ?, ?, ?)"):format(MARKED),
        { entry.patient, entry.name, entry.reason, entry.by, entry.byName, entry.at })
end

function Config.DatabaseUnmark(patient)
    ask("query", ("DELETE FROM `%s` WHERE `patient` = ?"):format(MARKED), { patient })
end

--@ The way of a fee, see server/fees.lua
---@param from integer
---@param now integer os.time
---@return boolean changed false when somebody else did it already
function Config.DatabaseFee(id, from, to, paid, bill, now)
    return ask("update", ("UPDATE `%s` SET `step` = ?, `paid` = ?, `bill` = ?, `changed` = GREATEST(`changed`, ?) WHERE `id` = ? AND `step` = ?"):format(CASES),
        { to, paid, bill, now, id, from }) == 1
end

---@return table|nil { step, paid, bill }
function Config.DatabaseFeeOf(id)
    local rows = ask("query", ("SELECT `step`, `paid`, `bill` FROM `%s` WHERE `id` = ?"):format(CASES), { id })
    local row = rows and rows[1]
    return row and { step = int(row.step), paid = int(row.paid), bill = int(row.bill) } or nil
end

--@ Fees that are not where they belong yet
---@return table[]
function Config.DatabaseFeesOpen()
    local rows = ask("query", ("SELECT `id`, `patient`, `patient_name`, `ended`, `place`, `how`, `fee`, `paid`, `step`, `bill` FROM `%s` WHERE `step` > 0 ORDER BY `id`"):format(CASES)) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "ended", "how", "fee", "paid", "step", "bill" }) do
            row[field] = int(row[field])
        end
        row.patientName, row.patient_name = row.patient_name, nil
    end
    return rows
end

--@ The case comes again for whoever asks what changed
---@param now integer os.time
function Config.DatabaseTouch(id, now)
    ask("update", ("UPDATE `%s` SET `changed` = GREATEST(`changed`, ?) WHERE `id` = ?"):format(CASES), { now, id })
end

--@ raven_billing says what a bill costs now and what was paid of it
---@param now integer os.time
function Config.DatabaseBill(bill, fee, paid, now)
    ask("update", ("UPDATE `%s` SET `fee` = ?, `paid` = ?, `changed` = GREATEST(`changed`, ?) WHERE `bill` = ? AND `bill` > 0"):format(CASES), { fee, paid, now, bill })
end

--@ Cases with a bill that may have changed while nobody listened, in the order of their id
---@param after integer the last id that was seen
---@param since integer everything that ended from then on, older ones only when they are not paid
---@return table[] { id, bill, fee, paid }
function Config.DatabaseBills(after, since, limit)
    local rows = ask("query", ("SELECT `id`, `bill`, `fee`, `paid` FROM `%s` WHERE `id` > ? AND `bill` > 0 AND (`ended` >= ? OR `paid` < `fee`) ORDER BY `id` LIMIT ?"):format(CASES),
        { after, since, limit }) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "bill", "fee", "paid" }) do
            row[field] = int(row[field])
        end
    end
    return rows
end

--@ Deletes some of what is too old
---@param before integer os.time
---@return boolean more there is still something left, ask again
function Config.DatabaseClean(before)
    local most = 0
    for _, query in ipairs({
        ("DELETE FROM `%s` WHERE `here` = 0 AND `seen` < ? LIMIT 5000"):format(DOWNS),
        ("DELETE FROM `%s` WHERE `ended` < ? LIMIT 5000"):format(CREW),
        ("DELETE FROM `%s` WHERE `ended` < ? AND `step` = 0 LIMIT 5000"):format(CASES),
    }) do
        most = math.max(most, int(ask("update", query, { before })))
    end
    return most >= 5000
end

--@ What the saved row of a player says, nil without a row
---@return integer[]|nil marks
function Config.DatabaseMarks(identifier)
    local text = ask("scalar", ("SELECT COALESCE(`%s`, '') FROM `%s` WHERE `%s` = ?"):format(USERS.metadata, USERS.table, USERS.identifier), { identifier })
    if text == nil then
        return nil
    end
    local ok, data = pcall(json.decode, text == "" and "{}" or text)
    if not ok then
        error(("the metadata of %s can not be read"):format(identifier))
    end
    return RavenMarks.read(type(data) == "table" and data[MARKS] or nil)
end
