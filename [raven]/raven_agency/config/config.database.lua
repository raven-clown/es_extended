--@ Every database call of raven_agency goes through this file. Change a query here to use other tables or columns
local SHIFTS <const>, LOG <const> = "raven_agency_shifts", "raven_agency_log"
--@ The pay: how far each agency is, its runs and what everybody gets in them, what leaders added by hand, and what was counted of each piece of work
local PAY <const>, RUNS <const>, LINES <const>, EXTRAS <const>, WORK <const> = "raven_agency_pay", "raven_agency_runs", "raven_agency_run_lines", "raven_agency_extras", "raven_agency_work"

--@ Where the framework keeps its characters and their jobs
local USERS <const> = { table = "users", identifier = "identifier", job = "job", grade = "job_grade", firstname = "firstname", lastname = "lastname" }

--@ How long an answer is waited for, in ms. Without a connection there would never be one
Config.DatabasePatience = 20000

---@param method string of oxmysql
---@param inTheEnd fun(result: any)|nil gets an answer that comes when nobody waits any more
local function ask(method, query, values, inTheEnd)
    local waiting, over = promise.new(), false
    local function finish(ok, result)
        if not over then
            over = true
            waiting:resolve({ ok = ok, result = result })
        elseif ok and inTheEnd then
            inTheEnd(result)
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

local function name(row)
    return (("%s %s"):format(row.firstname or "", row.lastname or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_agency.sql has the same statements
function Config.DatabaseCreate()
    --@ A shift is one line, or several when the time stopped in between: what counts is always the time from started to ended, so any span can
    --@ be added up to the second. open lines are still running
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `shift` BIGINT UNSIGNED NOT NULL,
            `agency` VARCHAR(50) NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `started` BIGINT NOT NULL,
            `ended` BIGINT NOT NULL,
            `open` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `grade` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `agency` (`agency`, `ended`),
            KEY `member` (`agency`, `identifier`, `ended`),
            KEY `identifier` (`identifier`, `ended`),
            KEY `ended` (`ended`),
            KEY `open` (`open`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SHIFTS))
    --@ kind and what a and b mean are in shared/domain/wire.lua
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `agency` VARCHAR(50) NOT NULL,
            `at` BIGINT NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `about` VARCHAR(64) NOT NULL,
            `about_name` VARCHAR(100) NOT NULL DEFAULT '',
            `a` INT NOT NULL DEFAULT 0,
            `b` INT NOT NULL DEFAULT 0,
            `reason` VARCHAR(200) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `agency` (`agency`, `id`),
            KEY `about` (`agency`, `about`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LOG))
    --@ Tables of 1.0.0
    if not ask("scalar", "SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `COLUMN_NAME` = 'grade'", { SHIFTS }) then
        ask("query", ("ALTER TABLE `%s` ADD COLUMN `grade` SMALLINT UNSIGNED NOT NULL DEFAULT 0"):format(SHIFTS))
    end
    --@ since is where the next run begins. rules is what leaders changed, coming what counts from the next run on
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `agency` VARCHAR(50) NOT NULL,
            `since` BIGINT NOT NULL,
            `off` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `rules` TEXT NOT NULL,
            `coming` TEXT NULL,
            PRIMARY KEY (`agency`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PAY))
    --@ No two runs of an agency begin at the same moment, so none can be written twice
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `agency` VARCHAR(50) NOT NULL,
            `started` BIGINT NOT NULL,
            `ended` BIGINT NOT NULL,
            `made` BIGINT NOT NULL,
            `over` BIGINT NOT NULL DEFAULT 0,
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `rules` TEXT NOT NULL,
            `account` VARCHAR(100) NOT NULL DEFAULT '',
            `income` BIGINT NOT NULL DEFAULT 0,
            `cases` INT NOT NULL DEFAULT 0,
            `need` BIGINT NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `agency` (`agency`, `started`),
            KEY `over` (`over`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(RUNS))
    --@ state is in shared/domain/pay.lua
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `run` BIGINT UNSIGNED NOT NULL,
            `line` INT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `cases` INT NOT NULL DEFAULT 0,
            `share` BIGINT NOT NULL DEFAULT 0,
            `bonus` BIGINT NOT NULL DEFAULT 0,
            `seconds` BIGINT NOT NULL DEFAULT 0,
            `salary` BIGINT NOT NULL DEFAULT 0,
            `extra` BIGINT NOT NULL DEFAULT 0,
            `carried` BIGINT NOT NULL DEFAULT 0,
            `cut` BIGINT NOT NULL DEFAULT 0,
            `total` BIGINT NOT NULL DEFAULT 0,
            `pay` BIGINT NOT NULL DEFAULT 0,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`run`, `line`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LINES))
    --@ run is 0 until it was counted in one
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `agency` VARCHAR(50) NOT NULL,
            `run` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `amount` BIGINT NOT NULL,
            `reason` VARCHAR(200) NOT NULL DEFAULT '',
            `by` VARCHAR(64) NOT NULL DEFAULT '',
            `by_name` VARCHAR(100) NOT NULL DEFAULT '',
            `at` BIGINT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `agency` (`agency`, `run`, `identifier`),
            KEY `member` (`agency`, `identifier`, `at`),
            KEY `run` (`run`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(EXTRAS))
    --@ paid is what was paid for it when it was counted, shared what of it was given to those who did it
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `agency` VARCHAR(50) NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `at` BIGINT NOT NULL,
            `paid` BIGINT NOT NULL,
            `shared` BIGINT NOT NULL,
            `taker` TINYINT UNSIGNED NOT NULL,
            PRIMARY KEY (`agency`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WORK))
end

--@ The highest numbers there are, so new ones never meet an old one
---@return integer shift, integer line
function Config.DatabaseLast()
    return int(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(SHIFTS))), int(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(LOG)))
end

--@ After a start no shift is running. Whatever was open ended when it was seen last
function Config.DatabaseShiftsClose()
    ask("update", ("UPDATE `%s` SET `open` = 0 WHERE `open` = 1"):format(SHIFTS))
end

--@ Each of the next three can run twice, for example when only the answer got lost, and changes nothing the second time

---@param line table { id, shift, agency, identifier, grade, from }
function Config.DatabaseShiftOpen(line)
    ask("query", ("INSERT IGNORE INTO `%s` (`id`, `shift`, `agency`, `identifier`, `grade`, `started`, `ended`, `open`) VALUES (?, ?, ?, ?, ?, ?, ?, 1)"):format(SHIFTS),
        { line.id, line.shift, line.agency, line.identifier, line.grade, line.from, line.from })
end

function Config.DatabaseShiftEnd(id, till)
    ask("update", ("UPDATE `%s` SET `ended` = GREATEST(`started`, ?), `open` = 0 WHERE `id` = ?"):format(SHIFTS), { till, id })
end

--@ Everything that runs was seen now, one command for all of them
function Config.DatabaseShiftsSeen(now)
    ask("update", ("UPDATE `%s` SET `ended` = GREATEST(`ended`, ?) WHERE `open` = 1"):format(SHIFTS), { now })
end

--@ The seconds everybody was on duty in each span
---@param filter table { agency, identifier } one of them or both
---@param spans table[] { { from, to }, ... }
---@param skip integer[] lines that still run, whoever asks counts them
---@return table<string, integer[]> { [identifier] = { seconds of the first span, ... } }
function Config.DatabaseHours(filter, spans, skip)
    local sums, values, first, last = {}, {}, math.huge, 0
    for i, span in ipairs(spans) do
        sums[i] = ("COALESCE(SUM(GREATEST(0, LEAST(`ended`, ?) - GREATEST(`started`, ?))), 0) AS `s%d`"):format(i)
        values[#values + 1], values[#values + 2] = span[2], span[1]
        first, last = math.min(first, span[1]), math.max(last, span[2])
    end
    local where = { "`ended` > ?", "`started` < ?" }
    values[#values + 1], values[#values + 2] = first, last
    for _, field in ipairs({ "agency", "identifier" }) do
        if filter[field] then
            where[#where + 1] = ("`%s` = ?"):format(field)
            values[#values + 1] = filter[field]
        end
    end
    if #skip > 0 then
        where[#where + 1] = ("`id` NOT IN (%s)"):format(("?,"):rep(#skip):sub(1, -2))
        for _, id in ipairs(skip) do
            values[#values + 1] = id
        end
    end
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `identifier`, %s FROM `%s` WHERE %s GROUP BY `identifier`"):format(table.concat(sums, ", "), SHIFTS, table.concat(where, " AND ")), values) or {}) do
        local seconds = {}
        for i = 1, #spans do
            seconds[i] = int(row["s" .. i])
        end
        out[row.identifier] = seconds
    end
    return out
end

--@ The seconds everybody worked in an agency, each grade on its own
---@param skip integer[] lines that still run
---@return table[] { { member, grade, seconds }, ... }
function Config.DatabaseWorked(agency, from, to, skip)
    local values, without = { to, from, agency, from, to }, ""
    if #skip > 0 then
        without = (" AND `id` NOT IN (%s)"):format(("?,"):rep(#skip):sub(1, -2))
        table.move(skip, 1, #skip, #values + 1, values)
    end
    local rows = ask("query", ([[
        SELECT `identifier` AS `member`, `grade`, SUM(LEAST(`ended`, ?) - GREATEST(`started`, ?)) AS `seconds` FROM `%s`
        WHERE `agency` = ? AND `ended` > ? AND `started` < ?%s GROUP BY `identifier`, `grade`
    ]]):format(SHIFTS, without), values) or {}
    for i, row in ipairs(rows) do
        rows[i] = { member = row.member, grade = int(row.grade), seconds = int(row.seconds) }
    end
    return rows
end

--@ When everybody was on duty the last time
---@return table<string, integer>
function Config.DatabaseSeen(agency)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `identifier`, MAX(`ended`) AS `last` FROM `%s` WHERE `agency` = ? GROUP BY `identifier`"):format(SHIFTS), { agency }) or {}) do
        out[row.identifier] = int(row.last)
    end
    return out
end

---@param line table { id, agency, at, kind, by, byName, about, aboutName, a, b, reason }
function Config.DatabaseLog(line)
    ask("query", ("INSERT IGNORE INTO `%s` (`id`, `agency`, `at`, `kind`, `by`, `by_name`, `about`, `about_name`, `a`, `b`, `reason`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(LOG),
        { line.id, line.agency, line.at, line.kind, line.by or "", line.byName or "", line.about, line.aboutName or "", line.a or 0, line.b or 0, line.reason or "" })
end

--@ Lines of the history, the newest first
---@param filter table { agency, from, before = id, about, kinds = integer[], limit }
---@return table[]
function Config.DatabaseHistory(filter)
    local where, values = { "`agency` = ?", "`at` >= ?" }, { filter.agency, filter.from }
    if filter.about then
        where[#where + 1] = "`about` = ?"
        values[#values + 1] = filter.about
    end
    if filter.before then
        where[#where + 1] = "`id` < ?"
        values[#values + 1] = filter.before
    end
    if filter.kinds then
        where[#where + 1] = ("`kind` IN (%s)"):format(("?,"):rep(#filter.kinds):sub(1, -2))
        for _, kind in ipairs(filter.kinds) do
            values[#values + 1] = kind
        end
    end
    values[#values + 1] = filter.limit
    local rows = ask("query", ([[
        SELECT `id`, `at`, `kind`, `by`, `by_name` AS `byName`, `about`, `about_name` AS `aboutName`, `a`, `b`, `reason` FROM `%s` WHERE %s ORDER BY `id` DESC LIMIT ?
    ]]):format(LOG, table.concat(where, " AND ")), values) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "at", "kind", "a", "b" }) do
            row[field] = int(row[field])
        end
    end
    return rows
end

--@ When somebody joined and when their rank changed last. nil when it was before raven_agency was here
---@return integer|nil joined, integer|nil rank
function Config.DatabaseDates(agency, identifier, joined, rank)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `kind`, MAX(`at`) AS `at` FROM `%s` WHERE `agency` = ? AND `about` = ? AND `kind` IN (?, ?) GROUP BY `kind`"):format(LOG),
        { agency, identifier, joined, rank }) or {}) do
        out[int(row.kind)] = int(row.at)
    end
    return out[joined], out[rank]
end

--@ Takes a pile of old lines away
---@param shifts integer|nil shifts that ended before this moment, nil keeps them
---@param log integer lines older than this
---@param keep integer[] kinds that stay, so that it is still known when somebody joined. The history does not show them any more
---@return boolean more there is another pile
function Config.DatabaseClean(shifts, log, keep)
    local most <const> = 1000
    local gone = int(ask("update", ("DELETE FROM `%s` WHERE `at` < ? AND `kind` NOT IN (%s) LIMIT %d"):format(LOG, ("?,"):rep(#keep):sub(1, -2), most), { log, table.unpack(keep) }))
    local ended = shifts and int(ask("update", ("DELETE FROM `%s` WHERE `ended` < ? AND `open` = 0 LIMIT %d"):format(SHIFTS, most), { shifts })) or 0
    return gone >= most or ended >= most
end

--@ Everybody whose saved job this is
---@return table[] { identifier, name, grade }
function Config.DatabaseMembers(job)
    local rows = ask("query", ("SELECT `%s` AS `identifier`, `%s` AS `firstname`, `%s` AS `lastname`, `%s` AS `grade` FROM `%s` WHERE `%s` = ?"):format(
        USERS.identifier, USERS.firstname, USERS.lastname, USERS.grade, USERS.table, USERS.job), { job }) or {}
    for i, row in ipairs(rows) do
        rows[i] = { identifier = row.identifier, name = name(row), grade = int(row.grade) }
    end
    return rows
end

--@ The saved job of one character, nil when there is no such character
---@return table|nil { identifier, name, job, grade }
function Config.DatabaseMember(identifier)
    local row = (ask("query", ("SELECT `%s` AS `identifier`, `%s` AS `firstname`, `%s` AS `lastname`, `%s` AS `job`, `%s` AS `grade` FROM `%s` WHERE `%s` = ?"):format(
        USERS.identifier, USERS.firstname, USERS.lastname, USERS.job, USERS.grade, USERS.table, USERS.identifier), { identifier }) or {})[1]
    return row and { identifier = row.identifier, name = name(row), job = row.job, grade = int(row.grade) } or nil
end

--@ Gives a character who is not in the game another job. Only while Config.FrameworkHold keeps them out, see server/jobs.lua: without it
--@ somebody who joins at this moment is loaded with the old job, and saving them would bring it back
---@param before table { job, grade } what was read. When it is not that any more nothing is changed
---@param inTheEnd fun(changed: boolean) gets the answer when it comes after Config.DatabasePatience
---@return boolean changed
function Config.DatabaseJob(identifier, before, job, grade, inTheEnd)
    return int(ask("update", ("UPDATE `%s` SET `%s` = ?, `%s` = ? WHERE `%s` = ? AND `%s` = ? AND `%s` = ?"):format(
        USERS.table, USERS.job, USERS.grade, USERS.identifier, USERS.job, USERS.grade), { job, grade, identifier, before.job, before.grade }, function(result)
        inTheEnd(int(result) > 0)
    end)) > 0
end

--@ The pay

--@ How far every agency is, at the start
---@param names string[] the agencies that are paid. The others are marked, so that their time until they are paid again never counts
---@return table<string, table> { [agency] = { since, rules, coming } }
---@return integer run, integer extra the highest numbers there are
function Config.DatabasePayBegin(names, now)
    local marks = ("?,"):rep(#names):sub(1, -2)
    ask("update", ("UPDATE `%s` SET `off` = 1%s"):format(PAY, #names > 0 and (" WHERE `agency` NOT IN (%s)"):format(marks) or ""), names)
    local out = {}
    if #names > 0 then
        ask("update", ("UPDATE `%s` SET `since` = GREATEST(`since`, ?), `off` = 0 WHERE `off` = 1 AND `agency` IN (%s)"):format(PAY, marks), { now, table.unpack(names) })
        for _, name in ipairs(names) do
            ask("query", ("INSERT IGNORE INTO `%s` (`agency`, `since`, `rules`) VALUES (?, ?, '')"):format(PAY), { name, now })
        end
        for _, row in ipairs(ask("query", ("SELECT `agency`, `since`, `rules`, `coming` FROM `%s` WHERE `agency` IN (%s)"):format(PAY, marks), names) or {}) do
            out[row.agency] = { since = int(row.since), rules = row.rules, coming = row.coming }
        end
    end
    return out, int(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(RUNS))), int(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(EXTRAS)))
end

--@ The rules from the next run on
function Config.DatabasePayRules(agency, coming)
    ask("update", ("UPDATE `%s` SET `coming` = ? WHERE `agency` = ?"):format(PAY), { coming, agency })
end

--@ What was counted already of some pieces of work
---@param ids integer[]
---@return table<integer, table> { [id] = { paid, shared, taker } }
function Config.DatabasePayWork(agency, ids)
    local out, many <const> = {}, 500
    for from = 1, #ids, many do
        local part = table.move(ids, from, math.min(#ids, from + many - 1), 2, { agency })
        for _, row in ipairs(ask("query", ("SELECT `id`, `paid`, `shared`, `taker` FROM `%s` WHERE `agency` = ? AND `id` IN (%s)"):format(WORK, ("?,"):rep(#part - 1):sub(1, -2)), part) or {}) do
            out[int(row.id)] = { paid = int(row.paid), shared = int(row.shared), taker = int(row.taker) }
        end
    end
    return out
end

--@ What was added or taken by hand, the newest first
---@param run integer 0 is what no run has counted yet
---@param identifier string|nil of one member
---@return table[] { { id, member, name, amount, reason, by, byName, at }, ... }
function Config.DatabasePayExtras(agency, run, identifier)
    local rows = ask("query", ([[
        SELECT `id`, `identifier` AS `member`, `name`, `amount`, `reason`, `by`, `by_name` AS `byName`, `at` FROM `%s` WHERE `agency` = ? AND `run` = ?%s ORDER BY `id` DESC
    ]]):format(EXTRAS, identifier and " AND `identifier` = ?" or ""), { agency, run, identifier }) or {}
    for _, row in ipairs(rows) do
        row.id, row.amount, row.at = int(row.id), int(row.amount), int(row.at)
    end
    return rows
end

--@ How much one member got by hand since a moment, or how much was taken when less is true. What no run has counted yet is always in it
---@return integer sum never below 0
function Config.DatabasePayGiven(agency, identifier, from, less)
    return math.abs(int(ask("scalar", ("SELECT COALESCE(SUM(`amount`), 0) FROM `%s` WHERE `agency` = ? AND `identifier` = ? AND (`at` >= ? OR `run` = 0) AND `amount` %s 0"):format(EXTRAS, less and "<" or ">"),
        { agency, identifier, from })))
end

--@ Running it twice changes nothing
---@param line table { id, agency, member, name, amount, reason, by, byName, at }
function Config.DatabasePayExtra(line)
    ask("query", ("INSERT IGNORE INTO `%s` (`id`, `agency`, `identifier`, `name`, `amount`, `reason`, `by`, `by_name`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(EXTRAS),
        { line.id, line.agency, line.member, line.name or "", line.amount, line.reason or "", line.by or "", line.byName or "", line.at })
end

local RUN <const> = { "id", "started", "ended", "made", "over", "income", "cases", "need" }
local LINE <const> = { "cases", "share", "bonus", "seconds", "salary", "extra", "carried", "cut", "total", "pay", "state" }

--@ The last run of an agency with all of its lines
---@return table|nil { id, started, ended, made, over, by, byName, rules, account, income, cases, need, lines = { { line, member, name, cases, ... }, ... } }
function Config.DatabasePayRun(agency)
    local run = (ask("query", ([[
        SELECT `id`, `started`, `ended`, `made`, `over`, `by`, `by_name` AS `byName`, `rules`, `account`, `income`, `cases`, `need` FROM `%s` WHERE `agency` = ? ORDER BY `started` DESC LIMIT 1
    ]]):format(RUNS), { agency }) or {})[1]
    if not run then
        return nil
    end
    for _, field in ipairs(RUN) do
        run[field] = int(run[field])
    end
    run.lines = ask("query", ("SELECT `line`, `identifier` AS `member`, `name`, `%s` FROM `%s` WHERE `run` = ? ORDER BY `line`"):format(table.concat(LINE, "`, `"), LINES), { run.id }) or {}
    for _, line in ipairs(run.lines) do
        line.line = int(line.line)
        for _, field in ipairs(LINE) do
            line[field] = int(line[field])
        end
    end
    return run
end

--@ A whole run at once: all of it is written or nothing. Only the first one that begins at this moment can be, no matter how late it comes
---@param run table as Config.DatabasePayRun answers it, with agency, work = { { id, at, paid, shared, taker }, ... } and extras = { id, ... }
---@return boolean written false when it was not, or when nobody knows. Config.DatabasePayRun says which
function Config.DatabasePaySave(run)
    local list, many <const> = {}, 200
    local function add(query, values)
        list[#list + 1] = { query = query, values = values }
    end
    local function rows(query, width, all, fill, tail)
        for from = 1, #all, many do
            local values, to = {}, math.min(#all, from + many - 1)
            for i = from, to do
                fill(values, all[i], i)
            end
            add(("%s VALUES %s%s"):format(query, (("(%s),"):format(("?,"):rep(width):sub(1, -2))):rep(to - from + 1):sub(1, -2), tail or ""), values)
        end
    end
    add(("INSERT INTO `%s` (`id`, `agency`, `started`, `ended`, `made`, `over`, `by`, `by_name`, `rules`, `account`, `income`, `cases`, `need`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(RUNS),
        { run.id, run.agency, run.started, run.ended, run.made, run.over, run.by or "", run.byName or "", run.rules, run.account, run.income, run.cases, run.need })
    rows(("INSERT INTO `%s` (`run`, `line`, `identifier`, `name`, `%s`)"):format(LINES, table.concat(LINE, "`, `")), 4 + #LINE, run.lines, function(values, line)
        for _, value in ipairs({ run.id, line.line, line.member, line.name or "" }) do
            values[#values + 1] = value
        end
        for _, field in ipairs(LINE) do
            values[#values + 1] = line[field]
        end
    end)
    rows(("INSERT INTO `%s` (`agency`, `id`, `at`, `paid`, `shared`, `taker`)"):format(WORK), 6, run.work, function(values, work)
        for _, value in ipairs({ run.agency, work.id, work.at, work.paid, work.shared, work.taker }) do
            values[#values + 1] = value
        end
    end, " ON DUPLICATE KEY UPDATE `paid` = VALUES(`paid`), `shared` = VALUES(`shared`)")
    for from = 1, #run.extras, many do
        local part = table.move(run.extras, from, math.min(#run.extras, from + many - 1), 2, { run.id })
        add(("UPDATE `%s` SET `run` = ? WHERE `run` = 0 AND `id` IN (%s)"):format(EXTRAS, ("?,"):rep(#part - 1):sub(1, -2)), part)
    end
    add(("UPDATE `%s` SET `since` = ?, `rules` = COALESCE(`coming`, `rules`), `coming` = NULL WHERE `agency` = ?"):format(PAY), { run.ended, run.agency })
    local ok, done = pcall(ask, "transaction", list)
    return ok and done == true
end

--@ A line that was open is not any more
function Config.DatabasePayLine(run, line, state, before)
    ask("update", ("UPDATE `%s` SET `state` = ? WHERE `run` = ? AND `line` = ? AND `state` = ?"):format(LINES), { state, run, line, before })
end

function Config.DatabasePayOver(run, at)
    ask("update", ("UPDATE `%s` SET `over` = ? WHERE `id` = ? AND `over` = 0"):format(RUNS), { at, run })
end

--@ Takes a pile of what is too old away. The last run of an agency always stays, the next one goes on from it
---@param before integer runs that were over before this moment
---@param work integer work that was finished before this one
---@return boolean more
function Config.DatabasePayClean(before, work)
    local most <const> = 1000
    local ids = {}
    for _, row in ipairs(ask("query", ([[
        SELECT r.`id` FROM `%s` r WHERE r.`over` BETWEEN 1 AND ? AND r.`started` < (SELECT MAX(l.`started`) FROM `%s` l WHERE l.`agency` = r.`agency`) LIMIT 50
    ]]):format(RUNS, RUNS), { before }) or {}) do
        ids[#ids + 1] = int(row.id)
    end
    if #ids > 0 then
        local marks = ("?,"):rep(#ids):sub(1, -2)
        --@ The run itself goes last, so a crash in the middle leaves nothing behind
        ask("update", ("DELETE FROM `%s` WHERE `run` IN (%s)"):format(LINES, marks), ids)
        ask("update", ("DELETE FROM `%s` WHERE `run` IN (%s)"):format(EXTRAS, marks), ids)
        ask("update", ("DELETE FROM `%s` WHERE `id` IN (%s)"):format(RUNS, marks), ids)
    end
    return int(ask("update", ("DELETE FROM `%s` WHERE `at` < ? LIMIT %d"):format(WORK, most), { work })) >= most or #ids >= 50
end
