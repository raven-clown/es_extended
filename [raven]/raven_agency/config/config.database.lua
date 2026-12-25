--@ Every database call of raven_agency goes through this file. Change a query here to use other tables or columns
local SHIFTS <const>, LOG <const> = "raven_agency_shifts", "raven_agency_log"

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

---@param line table { id, shift, agency, identifier, from }
function Config.DatabaseShiftOpen(line)
    ask("query", ("INSERT IGNORE INTO `%s` (`id`, `shift`, `agency`, `identifier`, `started`, `ended`, `open`) VALUES (?, ?, ?, ?, ?, ?, 1)"):format(SHIFTS),
        { line.id, line.shift, line.agency, line.identifier, line.from, line.from })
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
