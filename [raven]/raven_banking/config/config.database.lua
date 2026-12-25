--@ Every database call of raven_banking goes through this file. Change a query here to use other tables or columns.
--@ Steps that belong together are one transaction: either all of it is written or nothing
local ACCOUNTS <const> = "raven_banking_accounts"
local PEOPLE <const> = "raven_banking_people"
local MOVES <const> = "raven_banking_moves"
local HISTORY <const> = "raven_banking_history"
local PLACES <const> = "raven_banking_places"
local MEMBERS <const> = "raven_banking_members"
local GRADES <const> = "raven_banking_grades"
local LOG <const> = "raven_banking_log"
local ENVELOPES <const> = "raven_banking_envelopes"
local PARTS <const> = "raven_banking_parts"
local APPROVALS <const> = "raven_banking_approvals"
local PAYROLLS <const> = "raven_banking_payrolls"
local WAGES <const> = "raven_banking_wages"
local SCHEDULES <const> = "raven_banking_schedules"
local FAVORITES <const> = "raven_banking_favorites"
local SLIPS <const> = "raven_banking_slips"

--@ Where the framework keeps its characters, the marks of raven_banking are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata", accounts = "accounts", job = "job", grade = "job_grade" }
local MARKS <const> = "raven_banking"

local M <const> = BankMove
local R <const> = BankRights
local E <const> = BankEnvelope
local O <const> = BankOffice

local function whole(value)
    return math.tointeger(tonumber(value))
end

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

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_banking.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `number` BIGINT UNSIGNED NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `owner` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NOT NULL DEFAULT '',
            `color` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `balance` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `base` BIGINT NOT NULL DEFAULT 0,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `created` INT UNSIGNED NOT NULL,
            `frozen` INT UNSIGNED NOT NULL DEFAULT 0,
            `reason` VARCHAR(255) NOT NULL DEFAULT '',
            `notice` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `asker` INT UNSIGNED NOT NULL DEFAULT 0,
            `asked` INT UNSIGNED NOT NULL DEFAULT 0,
            `pin` VARCHAR(128) NOT NULL DEFAULT '',
            `tries` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `locked` INT UNSIGNED NOT NULL DEFAULT 0,
            `goal` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `number` (`number`),
            KEY `owner` (`owner`, `kind`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ACCOUNTS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `ask` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `envelope` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`uid`),
            UNIQUE KEY `identifier` (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PEOPLE))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `source` INT UNSIGNED NULL,
            `target` INT UNSIGNED NULL,
            `payer` INT UNSIGNED NULL,
            `payer_cash` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `payee` INT UNSIGNED NULL,
            `payee_cash` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `amount` BIGINT UNSIGNED NOT NULL,
            `fee` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `uid` INT UNSIGNED NULL,
            `channel` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `place` VARCHAR(48) NOT NULL DEFAULT '',
            `x` SMALLINT NOT NULL DEFAULT 0,
            `y` SMALLINT NOT NULL DEFAULT 0,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `ref` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `state` (`state`, `id`),
            KEY `payer` (`payer`, `state`),
            KEY `payee` (`payee`, `state`),
            KEY `target` (`target`, `state`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MOVES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `account` INT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `amount` BIGINT NOT NULL,
            `after` BIGINT NULL,
            `uid` INT UNSIGNED NULL,
            `other` INT UNSIGNED NULL,
            `channel` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `place` VARCHAR(48) NOT NULL DEFAULT '',
            `x` SMALLINT NOT NULL DEFAULT 0,
            `y` SMALLINT NOT NULL DEFAULT 0,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `move` BIGINT UNSIGNED NULL,
            PRIMARY KEY (`account`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(HISTORY))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `place` VARCHAR(32) NOT NULL,
            `x` DOUBLE NOT NULL,
            `y` DOUBLE NOT NULL,
            `z` DOUBLE NOT NULL,
            `identifier` VARCHAR(64) NOT NULL DEFAULT '',
            `heading` DOUBLE NOT NULL DEFAULT 0,
            `model` VARCHAR(64) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PLACES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `account` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `rights` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `once` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `day` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `till` INT UNSIGNED NOT NULL DEFAULT 0,
            `bound` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `giver` INT UNSIGNED NOT NULL DEFAULT 0,
            `since` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`account`, `uid`),
            KEY `uid` (`uid`, `state`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MEMBERS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `account` INT UNSIGNED NOT NULL,
            `grade` INT UNSIGNED NOT NULL,
            `rights` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `once` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `day` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`account`, `grade`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(GRADES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `account` INT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL DEFAULT 0,
            `person` INT UNSIGNED NOT NULL DEFAULT 0,
            `rights` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `text` VARCHAR(255) NOT NULL DEFAULT '',
            PRIMARY KEY (`account`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LOG))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `ref` VARCHAR(128) NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `account` INT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `shares` SMALLINT UNSIGNED NOT NULL,
            `random` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `own` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `wish` VARCHAR(255) NOT NULL DEFAULT '',
            `design` VARCHAR(32) NOT NULL DEFAULT '',
            `till` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `state` (`state`, `till`),
            KEY `uid` (`uid`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ENVELOPES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `envelope` BIGINT UNSIGNED NOT NULL,
            `place` SMALLINT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `uid` INT UNSIGNED NULL,
            `at` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`envelope`, `place`),
            UNIQUE KEY `once` (`envelope`, `uid`),
            KEY `state` (`state`, `envelope`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PARTS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `account` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `target` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `about` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `channel` VARCHAR(32) NOT NULL DEFAULT '',
            `place` VARCHAR(48) NOT NULL DEFAULT '',
            `till` INT UNSIGNED NOT NULL,
            `judge` INT UNSIGNED NOT NULL DEFAULT 0,
            `ref` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `account` (`account`, `state`),
            KEY `state` (`state`, `till`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(APPROVALS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `account` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `channel` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `state` (`state`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PAYROLLS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `payroll` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`payroll`, `uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WAGES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `account` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `target` BIGINT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `every` TINYINT UNSIGNED NOT NULL,
            `first` INT UNSIGNED NOT NULL,
            `due` INT UNSIGNED NOT NULL,
            `times` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `misses` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `away` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `channel` VARCHAR(32) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `due` (`state`, `away`, `due`),
            KEY `account` (`account`, `state`),
            KEY `uid` (`uid`, `state`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SCHEDULES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `uid` INT UNSIGNED NOT NULL,
            `account` INT UNSIGNED NOT NULL,
            `name` VARCHAR(64) NOT NULL DEFAULT '',
            `nameless` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`uid`, `account`),
            KEY `account` (`account`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(FAVORITES))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `uid` INT UNSIGNED NOT NULL,
            `row` BIGINT UNSIGNED NOT NULL,
            `made` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `uid` (`uid`, `at`, `id`),
            KEY `made` (`made`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SLIPS))
end

--@ Columns that came with a later version, for tables that are there already
function Config.DatabaseUpgrade()
    for _, column in ipairs({
        { ACCOUNTS, "frozen", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { ACCOUNTS, "reason", "VARCHAR(255) NOT NULL DEFAULT ''" },
        { ACCOUNTS, "notice", "BIGINT UNSIGNED NOT NULL DEFAULT 0" },
        { ACCOUNTS, "asker", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { ACCOUNTS, "asked", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { ACCOUNTS, "pin", "VARCHAR(128) NOT NULL DEFAULT ''" },
        { ACCOUNTS, "tries", "TINYINT UNSIGNED NOT NULL DEFAULT 0" },
        { ACCOUNTS, "locked", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { ACCOUNTS, "goal", "BIGINT UNSIGNED NOT NULL DEFAULT 0" },
        { PEOPLE, "ask", "TINYINT UNSIGNED NOT NULL DEFAULT 0" },
        { PEOPLE, "envelope", "TINYINT UNSIGNED NOT NULL DEFAULT 0" },
        { PLACES, "heading", "DOUBLE NOT NULL DEFAULT 0" },
        { PLACES, "model", "VARCHAR(64) NOT NULL DEFAULT ''" },
    }) do
        local there = ask("scalar", "SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `COLUMN_NAME` = ?", { column[1], column[2] })
        if not there then
            ask("query", ("ALTER TABLE `%s` ADD COLUMN `%s` %s"):format(column[1], column[2], column[3]))
        end
    end
end

--@ The highest number given to a move or a row of the history
function Config.DatabaseLast()
    local each = {}
    for i, name in ipairs({ MOVES, HISTORY, LOG, ENVELOPES, APPROVALS, PAYROLLS, SCHEDULES }) do
        each[i] = ("COALESCE((SELECT MAX(`id`) FROM `%s`), 0)"):format(name)
    end
    return whole(ask("scalar", ("SELECT GREATEST(%s)"):format(table.concat(each, ", ")))) or 0
end

--@ People

--@ { uid, name, ask, envelope } or nil. The last two are who they want to hear from, 0 when they never chose
function Config.DatabasePerson(identifier)
    return ask("single", ("SELECT `uid`, `name`, `ask`, `envelope` FROM `%s` WHERE `identifier` = ?"):format(PEOPLE), { identifier })
end

function Config.DatabaseAddPerson(identifier, name)
    ask("update", ("INSERT INTO `%s` (`identifier`, `name`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `name` = VALUES(`name`)"):format(PEOPLE), { identifier, name })
    return Config.DatabasePerson(identifier)
end

function Config.DatabaseNamePerson(uid, name)
    ask("update", ("UPDATE `%s` SET `name` = ? WHERE `uid` = ?"):format(PEOPLE), { name, uid })
end

--@ { identifier, name, ask, envelope } or nil
function Config.DatabasePersonOf(uid)
    return ask("single", ("SELECT `identifier`, `name`, `ask`, `envelope` FROM `%s` WHERE `uid` = ?"):format(PEOPLE), { uid })
end

function Config.DatabasePrivacy(uid, asks, envelope)
    ask("update", ("UPDATE `%s` SET `ask` = ?, `envelope` = ? WHERE `uid` = ?"):format(PEOPLE), { asks, envelope, uid })
end

--@ Whether somebody paid the other one before, pinned one of their accounts, or is in an account together with them
---@param who table { uid, identifier } Who has to know them
---@param other table { uid, identifier }
function Config.DatabaseKnown(who, other)
    --@ The history comes last. For a stranger it reads all of it
    return ask("scalar", ("SELECT 1 FROM `%s` f JOIN `%s` a ON a.`id` = f.`account` WHERE f.`uid` = ? AND a.`owner` = ? LIMIT 1"):format(FAVORITES, ACCOUNTS), { who.uid, other.identifier }) ~= nil
        or ask("scalar", ([[
            SELECT 1 FROM `%s` m JOIN `%s` a ON a.`id` = m.`account` LEFT JOIN `%s` n ON n.`account` = m.`account` AND n.`uid` = ? AND n.`state` = %d
            WHERE m.`uid` = ? AND m.`state` = %d AND a.`state` = %d AND (a.`owner` = ? OR n.`uid` IS NOT NULL) LIMIT 1
        ]]):format(MEMBERS, ACCOUNTS, MEMBERS, R.MEMBER, R.MEMBER, M.OPEN), { other.uid, who.uid, other.identifier }) ~= nil
        or ask("scalar", ([[
            SELECT 1 FROM `%s` m JOIN `%s` a ON a.`id` = m.`account` WHERE m.`uid` = ? AND m.`state` = %d AND a.`state` = %d AND a.`owner` = ? LIMIT 1
        ]]):format(MEMBERS, ACCOUNTS, R.MEMBER, M.OPEN), { other.uid, who.identifier }) ~= nil
        or ask("scalar", ([[
            SELECT 1 FROM `%s` h JOIN `%s` a ON a.`id` = h.`account` JOIN `%s` o ON o.`id` = h.`other`
            WHERE a.`owner` = ? AND o.`owner` = ? AND h.`uid` = ? AND h.`kind` = ? AND h.`amount` < 0 LIMIT 1
        ]]):format(HISTORY, ACCOUNTS, ACCOUNTS), { who.identifier, other.identifier, who.uid, M.KIND.transfer }) ~= nil
end

--@ Who a player pinned: { number, owner, title, person, name = what the player calls them, nameless = they never saw whose it is }
function Config.DatabaseFavorites(uid)
    local rows = ask("query", ([[
        SELECT a.`number`, a.`owner`, a.`name` AS `title`, p.`name` AS `person`, f.`name`, f.`nameless`
        FROM `%s` f JOIN `%s` a ON a.`id` = f.`account` LEFT JOIN `%s` p ON p.`identifier` = a.`owner`
        WHERE f.`uid` = ? AND a.`state` = %d ORDER BY f.`at`, f.`account`
    ]]):format(FAVORITES, ACCOUNTS, PEOPLE, M.OPEN), { uid }) or {}
    for i = 1, #rows do
        rows[i].number, rows[i].nameless = whole(rows[i].number), whole(rows[i].nameless) == 1
    end
    return rows
end

--@ Pins an account or gives it another name. Whoever saw the name once keeps it
function Config.DatabaseSetFavorite(uid, account, name, nameless, at)
    ask("update", ([[
        INSERT INTO `%s` (`uid`, `account`, `name`, `nameless`, `at`) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `nameless` = LEAST(`nameless`, VALUES(`nameless`))
    ]]):format(FAVORITES), { uid, account, name, nameless and 1 or 0, at })
end

function Config.DatabaseDropFavorite(uid, account)
    ask("update", ("DELETE FROM `%s` WHERE `uid` = ? AND `account` = ?"):format(FAVORITES), { uid, account })
end

---@return table|nil data nil without a row
local function metadataOf(identifier)
    local text = ask("scalar", ("SELECT COALESCE(`%s`, '') FROM `%s` WHERE `%s` = ?"):format(USERS.metadata, USERS.table, USERS.identifier), { identifier })
    if text == nil then
        return nil
    end
    local ok, data = pcall(json.decode, text == "" and "{}" or text)
    if not ok then
        error(("the metadata of %s can not be read"):format(identifier))
    end
    return type(data) == "table" and data or {}
end

--@ The marks in the saved row of a player: the numbers of the moves whose money is in that row, or missing from it. nil without a row.
--@ This is the only proof that a change to the money of a player was written
function Config.DatabaseMarks(identifier)
    local data = metadataOf(identifier)
    return data and M.read(data[MARKS]) or nil
end

--@ Whether the saved row of a player says that the bank was asked for this paycheck and is not done with it
---@param since integer Which one, see Config.FrameworkPaychecks
function Config.DatabaseNoted(identifier, since)
    local data = metadataOf(identifier)
    local paycheck = data and data.paycheck
    for _, open in ipairs(type(paycheck) == "table" and type(paycheck.open) == "table" and paycheck.open or {}) do
        if math.tointeger(tonumber(open.since)) == since then
            return true
        end
    end
    return false
end

--@ Whether there is such a character
function Config.DatabaseKnows(identifier)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `%s` = ?"):format(USERS.table, USERS.identifier), { identifier }) ~= nil
end

--@ The job somebody has who may not be here: { job, grade }, nil without a row
function Config.DatabaseJobOf(identifier)
    local row = ask("single", ("SELECT `%s` AS `job`, `%s` AS `grade` FROM `%s` WHERE `%s` = ?"):format(USERS.job, USERS.grade, USERS.table, USERS.identifier), { identifier })
    return row and { job = row.job, grade = whole(row.grade) or 0 } or nil
end

--@ Everybody with the job, also who is not here: { { uid, identifier }, ... }. Whoever never had an account gets a number first
function Config.DatabaseWorkers(job, most)
    ask("update", ("INSERT IGNORE INTO `%s` (`identifier`) SELECT `%s` FROM `%s` WHERE `%s` = ? LIMIT %d"):format(PEOPLE, USERS.identifier, USERS.table, USERS.job, most), { job })
    local rows = ask("query", ("SELECT p.`uid`, p.`identifier` FROM `%s` u JOIN `%s` p ON p.`identifier` = u.`%s` WHERE u.`%s` = ? LIMIT %d")
        :format(USERS.table, PEOPLE, USERS.identifier, USERS.job, most), { job }) or {}
    for _, row in ipairs(rows) do
        row.uid = whole(row.uid)
    end
    return rows
end

--@ Accounts

local ACCOUNT <const> = "`id`, `number`, `kind`, `owner`, `name`, `color`, `balance`, `state`, `frozen`, `reason`, `notice`, `asker`, `asked`, `goal`, (`pin` <> '') AS `coded`"
--@ The same with the owner as uid and person
local VIEW <const> = [[
    a.`id`, a.`number`, a.`kind`, a.`owner`, a.`name`, a.`color`, a.`balance`, a.`state`, a.`frozen`, a.`reason`, a.`notice`, a.`asker`, a.`asked`, a.`goal`,
    (a.`pin` <> '') AS `coded`, p.`uid`, p.`name` AS `person`
]]
--@ And with what the table says about one player: their row as a member, and the row of their grade
local REACH <const> = VIEW .. [[,
    m.`state` AS `m_state`, m.`rights` AS `m_rights`, m.`once` AS `m_once`, m.`day` AS `m_day`, m.`till` AS `m_till`, m.`bound` AS `m_bound`,
    g.`rights` AS `g_rights`, g.`once` AS `g_once`, g.`day` AS `g_day`
]]
local JOINS <const> = ([[
    LEFT JOIN `%s` p ON p.`identifier` = a.`owner`
    LEFT JOIN `%s` m ON m.`account` = a.`id` AND m.`uid` = ?
    LEFT JOIN `%s` g ON g.`account` = a.`id` AND g.`grade` = ? AND a.`owner` = ?
]]):format(PEOPLE, MEMBERS, GRADES)

--@ One row with member and grade as tables, nil when there is none
local function reachOf(row)
    if not row then
        return nil
    end
    if row.m_state then
        row.member = {
            state = whole(row.m_state), rights = whole(row.m_rights), once = whole(row.m_once), day = whole(row.m_day), till = whole(row.m_till), bound = whole(row.m_bound) == 1,
        }
    end
    if row.g_rights then
        row.grade = { rights = whole(row.g_rights), once = whole(row.g_once), day = whole(row.g_day) }
    end
    return row
end

--@ Every open account a player has something to do with: their own, the ones of their job and their gangs, and the ones they are a member of
---@param who table { identifier, uid, jobOwner = owner of the accounts of their job or "", grade }
---@param gangs string[] Owners of the accounts of their gangs
function Config.DatabaseReach(who, gangs)
    local marks, values = { "?", "?" }, { who.identifier, who.jobOwner }
    for i, owner in ipairs(gangs) do
        marks[i + 2], values[i + 2] = "?", owner
    end
    table.move({ who.uid, who.uid, who.grade, who.jobOwner, M.OPEN }, 1, 5, #values + 1, values)
    local rows = ask("query", ([[
        SELECT %s FROM (
            SELECT `id` FROM `%s` WHERE `owner` IN (%s)
            UNION SELECT `account` FROM `%s` WHERE `uid` = ? AND `state` = %d
        ) i JOIN `%s` a ON a.`id` = i.`id` %s WHERE a.`state` = ? ORDER BY a.`id`
    ]]):format(REACH, ACCOUNTS, table.concat(marks, ", "), MEMBERS, R.MEMBER, ACCOUNTS, JOINS), values) or {}
    for i = 1, #rows do
        reachOf(rows[i])
    end
    return rows
end

--@ One open account and what the table says about the player
function Config.DatabaseAccess(number, who)
    return reachOf(ask("single", ("SELECT %s FROM `%s` a %s WHERE a.`number` = ? AND a.`state` = ?"):format(REACH, ACCOUNTS, JOINS),
        { who.uid, who.grade, who.jobOwner, number, M.OPEN }))
end

--@ The open accounts that belong to a player or a job, the main one too
function Config.DatabaseAccounts(owner)
    return ask("query", ("SELECT %s FROM `%s` WHERE `owner` = ? AND `state` = ? ORDER BY `id`"):format(ACCOUNT, ACCOUNTS), { owner, M.OPEN }) or {}
end

--@ One open account by its number, with the name of its owner as person
function Config.DatabaseAccount(number)
    return ask("single", ("SELECT %s FROM `%s` a LEFT JOIN `%s` p ON p.`identifier` = a.`owner` WHERE a.`number` = ? AND a.`state` = ?")
        :format(VIEW, ACCOUNTS, PEOPLE), { number, M.OPEN })
end

--@ One open account by its id
function Config.DatabaseAccountOf(id)
    return ask("single", ("SELECT %s FROM `%s` WHERE `id` = ? AND `state` = ?"):format(ACCOUNT, ACCOUNTS), { id, M.OPEN })
end

--@ Whose account it is, closed ones too
---@return string|nil owner, integer|nil asker See DatabaseAsk
function Config.DatabaseOwnerOf(id)
    local row = ask("single", ("SELECT `owner`, `asker` FROM `%s` WHERE `id` = ?"):format(ACCOUNTS), { id })
    if row then
        return row.owner, whole(row.asker)
    end
end

--@ The open accounts of a kind with the name of their owner, a part at a time
function Config.DatabaseOfKind(kind, after, most)
    return ask("query", ("SELECT %s FROM `%s` a LEFT JOIN `%s` p ON p.`identifier` = a.`owner` WHERE a.`id` > ? AND a.`kind` = ? AND a.`state` = ? ORDER BY a.`id` LIMIT ?")
        :format(VIEW, ACCOUNTS, PEOPLE), { after, kind, M.OPEN, most }) or {}
end

function Config.DatabaseMain(owner)
    return ask("single", ("SELECT %s FROM `%s` WHERE `owner` = ? AND `kind` = 'main' ORDER BY `id` LIMIT 1"):format(ACCOUNT, ACCOUNTS), { owner })
end

--@ Accounts for staff, closed ones too, whoever fits exactly first. The names do not care about big and small letters
---@param want table|nil { text = part of a name or a whole identifier, digits = part of a number, number, owner = whose accounts come first,
---@   owners = whose come too }. nil is every frozen account
---@param kinds string[] Accounts of another kind are left out
---@return table[] rows Like DatabaseAccount, and created
function Config.DatabaseFind(want, kinds, most)
    local marks, values = {}, {}
    for i, kind in ipairs(kinds) do
        marks[i], values[i] = "?", kind
    end
    values[#values + 1] = M.PENDING
    local where, order = "a.`frozen` > 0 AND a.`state` = " .. M.OPEN, "a.`frozen` DESC"
    if want then
        local like = "%" .. want.text:gsub("[!%%_]", "!%0") .. "%"
        local owners = { "?" }
        table.move({ like, like, want.text }, 1, 3, #values + 1, values)
        for i, owner in ipairs(want.owners or {}) do
            owners[i + 1], values[#values + 1] = "?", owner
        end
        where = ("(p.`name` COLLATE utf8mb4_general_ci LIKE ? ESCAPE '!' OR a.`name` COLLATE utf8mb4_general_ci LIKE ? ESCAPE '!' OR a.`owner` IN (%s)")
            :format(table.concat(owners, ", "))
        if want.owner then
            where, values[#values + 1] = where .. " OR a.`owner` = ?", want.owner
        end
        if want.digits then
            where, values[#values + 1] = where .. " OR a.`number` LIKE ?", "%" .. want.digits .. "%"
        end
        where = where .. ")"
        order = "(a.`number` = ?) DESC, (a.`owner` = ?) DESC, a.`state` = " .. M.CLOSED .. ", p.`name`, a.`owner`, a.`kind` = 'main' DESC"
        values[#values + 1], values[#values + 2] = want.number or 0, want.owner or want.text
    end
    values[#values + 1] = most
    return ask("query", ("SELECT %s, a.`created` FROM `%s` a LEFT JOIN `%s` p ON p.`identifier` = a.`owner` WHERE a.`kind` IN (%s) AND a.`state` <> ? AND %s ORDER BY %s, a.`id` LIMIT ?")
        :format(VIEW, ACCOUNTS, PEOPLE, table.concat(marks, ", "), where, order), values) or {}
end

--@ One account by its number for staff, closed ones too
function Config.DatabaseSeen(number)
    return ask("single", ("SELECT %s, a.`created` FROM `%s` a LEFT JOIN `%s` p ON p.`identifier` = a.`owner` WHERE a.`number` = ? AND a.`state` <> ?")
        :format(VIEW, ACCOUNTS, PEOPLE), { number, M.PENDING })
end

--@ What is in the main accounts of characters who are not here, from their saved rows: { [identifier] = amount }
---@param identifiers string[]
function Config.DatabaseMoney(identifiers)
    local marks, out = {}, {}
    if #identifiers == 0 then
        return out
    end
    for i = 1, #identifiers do
        marks[i] = "?"
    end
    for _, row in ipairs(ask("query", ("SELECT `%s` AS `identifier`, `%s` AS `accounts` FROM `%s` WHERE `%s` IN (%s)")
        :format(USERS.identifier, USERS.accounts, USERS.table, USERS.identifier, table.concat(marks, ", ")), identifiers) or {}) do
        local ok, accounts = pcall(json.decode, row.accounts or "")
        local amount = ok and type(accounts) == "table" and tonumber(accounts[Config.Money.main])
        out[row.identifier] = amount and math.tointeger(math.floor(amount)) or nil
    end
    return out
end

--@ { id, owner } of whoever has the number, closed accounts too
function Config.DatabaseNumber(number)
    return ask("single", ("SELECT `id`, `owner` FROM `%s` WHERE `number` = ?"):format(ACCOUNTS), { number })
end

--@ How many accounts of the kind are open or about to be
function Config.DatabaseCountAccounts(owner, kind)
    return whole(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `owner` = ? AND `kind` = ? AND `state` <> ?"):format(ACCOUNTS), { owner, kind, M.CLOSED })) or 0
end

--@ The id of the new account. The number is unique in the table, so a number that was taken in the meantime is an error
function Config.DatabaseAddAccount(account)
    return whole(ask("insert", ("INSERT INTO `%s` (`number`, `kind`, `owner`, `name`, `color`, `state`, `created`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(ACCOUNTS),
        { account.number, account.kind, account.owner, account.name or "", account.color, account.state, os.time() }))
end

function Config.DatabaseSettings(id, name, color, notice)
    return ask("update", ("UPDATE `%s` SET `name` = ?, `color` = ?, `notice` = ? WHERE `id` = ?"):format(ACCOUNTS), { name, color, notice or 0, id }) ~= nil
end

--@ What they save for, 0 is nothing
function Config.DatabaseGoal(id, goal)
    ask("update", ("UPDATE `%s` SET `goal` = ? WHERE `id` = ?"):format(ACCOUNTS), { goal, id })
end

--@ at = 0 lets the money go again
function Config.DatabaseFreeze(id, at, reason)
    ask("update", ("UPDATE `%s` SET `frozen` = ?, `reason` = ? WHERE `id` = ?"):format(ACCOUNTS), { at, reason or "", id })
end

--@ Who wants to close an account of two, and since when. 0 and 0 take it back. In the account of a gang it is who led it last, and since
--@ when the gang is gone
function Config.DatabaseAsk(id, uid, at)
    ask("update", ("UPDATE `%s` SET `asker` = ?, `asked` = ? WHERE `id` = ?"):format(ACCOUNTS), { uid, at, id })
end

--@ Members

local function memberOf(row)
    if not row then
        return nil
    end
    for _, name in ipairs({ "uid", "state", "rights", "once", "day", "till", "giver", "since" }) do
        row[name] = whole(row[name])
    end
    row.bound = whole(row.bound) == 1
    return row
end

--@ { uid, state, rights, once, day, till, bound, giver, since, identifier, person }
function Config.DatabaseMembers(account)
    local rows = ask("query", ([[
        SELECT m.`uid`, m.`state`, m.`rights`, m.`once`, m.`day`, m.`till`, m.`bound`, m.`giver`, m.`since`, p.`identifier`, p.`name` AS `person`
        FROM `%s` m JOIN `%s` p ON p.`uid` = m.`uid` WHERE m.`account` = ? ORDER BY m.`state`, m.`since`, m.`uid`
    ]]):format(MEMBERS, PEOPLE), { account }) or {}
    for i = 1, #rows do
        memberOf(rows[i])
    end
    return rows
end

function Config.DatabaseMember(account, uid)
    return memberOf(ask("single", ("SELECT `uid`, `state`, `rights`, `once`, `day`, `till`, `bound`, `giver`, `since` FROM `%s` WHERE `account` = ? AND `uid` = ?"):format(MEMBERS), { account, uid }))
end

--@ Adds a member or changes them
---@param row table { uid, state, rights, once, day, till, bound, giver, since }
function Config.DatabaseSetMember(account, row)
    ask("update", ([[
        INSERT INTO `%s` (`account`, `uid`, `state`, `rights`, `once`, `day`, `till`, `bound`, `giver`, `since`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `state` = VALUES(`state`), `rights` = VALUES(`rights`), `once` = VALUES(`once`), `day` = VALUES(`day`), `till` = VALUES(`till`),
            `bound` = VALUES(`bound`), `giver` = VALUES(`giver`), `since` = VALUES(`since`)
    ]]):format(MEMBERS), { account, row.uid, row.state, row.rights, row.once or 0, row.day or 0, row.till or 0, row.bound and 1 or 0, row.giver or 0, row.since })
end

function Config.DatabaseRemoveMember(account, uid)
    return (ask("update", ("DELETE FROM `%s` WHERE `account` = ? AND `uid` = ?"):format(MEMBERS), { account, uid }) or 0) > 0
end

--@ Invitations a player did not answer yet, not older than since
function Config.DatabaseInvites(uid, since)
    local rows = ask("query", ([[
        SELECT %s, m.`rights`, m.`since` FROM `%s` m JOIN `%s` a ON a.`id` = m.`account` LEFT JOIN `%s` p ON p.`identifier` = a.`owner`
        WHERE m.`uid` = ? AND m.`state` = ? AND m.`since` > ? AND a.`state` = ? ORDER BY m.`since` LIMIT 20
    ]]):format(VIEW, MEMBERS, ACCOUNTS, PEOPLE), { uid, R.INVITED, since, M.OPEN }) or {}
    for i = 1, #rows do
        rows[i].rights, rows[i].since = whole(rows[i].rights), whole(rows[i].since)
    end
    return rows
end

--@ In how many open accounts of the kind a player is, their own and those of others
function Config.DatabaseCountJoined(identifier, uid, kind)
    return whole(ask("scalar", ([[
        SELECT (SELECT COUNT(*) FROM `%s` WHERE `owner` = ? AND `kind` = ? AND `state` <> ?)
            + (SELECT COUNT(*) FROM `%s` m JOIN `%s` a ON a.`id` = m.`account` WHERE m.`uid` = ? AND m.`state` = ? AND a.`kind` = ? AND a.`state` <> ?)
    ]]):format(ACCOUNTS, MEMBERS, ACCOUNTS), { identifier, kind, M.CLOSED, uid, R.MEMBER, kind, M.CLOSED })) or 0
end

--@ Rows somebody got as part of a job they do not have any more. jobOwner is the owner of the accounts of the job they have now
function Config.DatabaseUnbind(uid, jobOwner)
    ask("update", ("DELETE m FROM `%s` m JOIN `%s` a ON a.`id` = m.`account` WHERE m.`uid` = ? AND m.`bound` = 1 AND a.`owner` <> ?"):format(MEMBERS, ACCOUNTS), { uid, jobOwner })
end

--@ Invitations nobody answered, and members whose time was over long ago
function Config.DatabaseCleanMembers(since, till)
    ask("update", ("DELETE FROM `%s` WHERE `state` = ? AND `since` <= ? OR `till` > 0 AND `till` <= ?"):format(MEMBERS), { R.INVITED, since, till })
end

--@ Members and invitations of a closed account, what its grades had, and that somebody pinned it
function Config.DatabaseForget(account)
    ask("update", ("DELETE FROM `%s` WHERE `account` = ?"):format(FAVORITES), { account })
    ask("update", ("DELETE FROM `%s` WHERE `account` = ?"):format(MEMBERS), { account })
    ask("update", ("DELETE FROM `%s` WHERE `account` = ?"):format(GRADES), { account })
end

--@ What was changed for a grade in the game: { grade, rights, once, day }
function Config.DatabaseGrades(account)
    local rows = ask("query", ("SELECT `grade`, `rights`, `once`, `day` FROM `%s` WHERE `account` = ? ORDER BY `grade`"):format(GRADES), { account }) or {}
    for _, row in ipairs(rows) do
        for name, value in pairs(row) do
            row[name] = whole(value)
        end
    end
    return rows
end

function Config.DatabaseSetGrade(account, grade, row)
    ask("update", ([[
        INSERT INTO `%s` (`account`, `grade`, `rights`, `once`, `day`) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `rights` = VALUES(`rights`), `once` = VALUES(`once`), `day` = VALUES(`day`)
    ]]):format(GRADES), { account, grade, row.rights, row.once or 0, row.day or 0 })
end

--@ What happened to an account besides money
---@param entry table { id, kind, uid, person, rights, text }
function Config.DatabaseAddLog(account, entry)
    ask("update", ("INSERT INTO `%s` (`account`, `id`, `kind`, `uid`, `person`, `rights`, `text`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(LOG),
        { account, entry.id, entry.kind, entry.uid or 0, entry.person or 0, entry.rights or 0, entry.text or "" })
end

--@ The newest first: { id, kind, uid, about, rights, text, who, person }, who and person are the names of uid and about
function Config.DatabaseLogs(account, count)
    return ask("query", ([[
        SELECT l.`id`, l.`kind`, l.`uid`, l.`person` AS `about`, l.`rights`, l.`text`, w.`name` AS `who`, p.`name` AS `person`
        FROM `%s` l LEFT JOIN `%s` w ON w.`uid` = l.`uid` LEFT JOIN `%s` p ON p.`uid` = l.`person`
        WHERE l.`account` = ? ORDER BY l.`id` DESC LIMIT ?
    ]]):format(LOG, PEOPLE, PEOPLE), { account, count }) or {}
end

--@ What everybody paid in and took out since the given number: { [uid] = { into, out, person = name } }, 200 people at most
function Config.DatabaseShares(account, from)
    local out = {}
    for _, row in ipairs(ask("query", ([[
        SELECT h.`uid`, MAX(p.`name`) AS `person`, SUM(IF(h.`amount` > 0, h.`amount`, 0)) AS `into`, SUM(IF(h.`amount` < 0, -h.`amount`, 0)) AS `out`
        FROM `%s` h JOIN `%s` p ON p.`uid` = h.`uid` WHERE h.`account` = ? AND h.`id` >= ? GROUP BY h.`uid` ORDER BY `out` DESC LIMIT 200
    ]]):format(HISTORY, PEOPLE), { account, from }) or {}) do
        out[whole(row.uid)] = { into = whole(row.into) or 0, out = whole(row.out) or 0, person = row.person }
    end
    return out
end

--@ What payrolls that are under way still take out of an account
---@param by string Whose: "uid" or "channel"
local function owed(by, account, value)
    return whole(ask("scalar", ("SELECT COALESCE(SUM(p.`amount`), 0) FROM `%s` p JOIN `%s` w ON w.`payroll` = p.`id` AND w.`state` = ? WHERE p.`state` = ? AND p.`account` = ? AND p.`%s` = ?")
        :format(PAYROLLS, WAGES, by), { O.UNPAID, O.ON, account, value })) or 0
end

--@ What one person took out of an account since the given number, without fees. Wages that are still being paid count already
function Config.DatabaseTook(account, uid, from)
    return owed("uid", account, uid) + (whole(ask("scalar", ("SELECT COALESCE(SUM(-`amount`), 0) FROM `%s` WHERE `account` = ? AND `id` >= ? AND `uid` = ? AND `amount` < 0 AND `kind` <> ?"):format(HISTORY),
        { account, from, uid, M.KIND.fee })) or 0)
end

--@ Closes an empty account nothing is on the way to
---@return boolean closed
function Config.DatabaseClose(id)
    return (ask("update", ([[
        UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ? AND `balance` = 0
        AND NOT EXISTS (SELECT 1 FROM `%s` m WHERE m.`target` = ? AND m.`state` = ?)
    ]]):format(ACCOUNTS, MOVES), { M.CLOSED, id, M.OPEN, id, M.BEGUN }) or 0) > 0
end

--@ Accounts whose price was never paid: one of them, or every one that was made before the given time
function Config.DatabaseDropPending(id, before)
    local values = { M.PENDING, id or before }
    return ask("update", ([[
        DELETE FROM `%s` WHERE `state` = ? AND %s AND NOT EXISTS (SELECT 1 FROM `%s` m WHERE m.`target` = `%s`.`id` AND m.`state` = %d)
    ]]):format(ACCOUNTS, id and "`id` = ?" or "`created` < ?", MOVES, ACCOUNTS, M.BEGUN), values)
end

--@ Moves. The rules behind the states are in shared/domain/move.lua

local COLUMNS <const> = "`id`, `kind`, `state`, `source`, `target`, `payer`, `payer_cash`, `payee`, `payee_cash`, `amount`, `fee`, `uid`, `channel`, `place`, `x`, `y`, `note`, `ref`"
--@ Empty values travel as 0 and '', a list with holes would not arrive
local VALUES <const> = "?, ?, ?, NULLIF(?, 0), NULLIF(?, 0), NULLIF(?, 0), ?, NULLIF(?, 0), ?, ?, ?, NULLIF(?, 0), ?, ?, ?, ?, ?, NULLIF(?, '')"

local function valuesOf(move, state)
    return {
        move.id, move.kind, state, move.source or 0, move.target or 0, move.payer or 0, move.payer_cash and 1 or 0, move.payee or 0, move.payee_cash and 1 or 0,
        move.amount, move.fee or 0, move.uid or 0, move.channel or 0, move.place or "", move.x or 0, move.y or 0, move.note or "", move.ref or "",
    }
end

--@ A row of the history that takes everything from the move. side is the account it belongs to, other the one on the other end
local function record(side, sign, value, after, stamp, id, state, kind)
    return {
        query = ([[
            INSERT INTO `%s` (`account`, `id`, `kind`, `amount`, `after`, `uid`, `other`, `channel`, `place`, `x`, `y`, `note`, `move`)
            SELECT a.`id`, ?, %s, %sCAST(m.`%s` AS SIGNED), %s, m.`uid`, m.`%s`, m.`channel`, m.`place`, m.`x`, m.`y`, m.`note`, m.`id`
            FROM `%s` m JOIN `%s` a ON a.`id` = m.`%s` WHERE m.`id` = ? AND m.`state` = ?
        ]]):format(HISTORY, kind and tostring(kind) or "m.`kind`", sign, value, after, side == "source" and "target" or "source", MOVES, ACCOUNTS, side),
        values = { stamp, id, state },
    }
end

local function lock(list, source, target)
    if source and target and source > target then
        source, target = target, source
    end
    list[#list + 1] = {
        query = ("SELECT `id` FROM `%s` WHERE `id` IN (?, ?) ORDER BY `id` FOR UPDATE"):format(ACCOUNTS),
        values = { source or target or 0, target or source or 0 },
    }
end

--@ Money arrives in the table. An account that waited for its price is open from here on
local function credit(list, id, state)
    list[#list + 1] = {
        query = ("UPDATE `%s` a JOIN `%s` m ON m.`id` = ? AND m.`state` = ? AND a.`id` = m.`target` SET a.`balance` = a.`balance` + m.`amount`, a.`state` = IF(a.`state` = ?, ?, a.`state`)")
            :format(ACCOUNTS, MOVES),
        values = { id, state, M.PENDING, M.OPEN },
    }
end

--@ false when it was not written, or when nobody knows because there was no answer
local function run(list)
    local ok, done = pcall(ask, "transaction", list)
    return ok and done == true
end

--@ Another owner. The one before stays in it as a member with every right, both at once
---@param from table person who has it now
---@param to table person, a member of it
---@return boolean ok
function Config.DatabaseHandOver(id, from, to)
    local mine = ("EXISTS (SELECT 1 FROM `%s` a WHERE a.`id` = ? AND a.`owner` = ?)"):format(ACCOUNTS)
    run({
        { query = ("UPDATE `%s` SET `owner` = ?, `asker` = 0, `asked` = 0 WHERE `id` = ? AND `owner` = ? AND `state` = ?"):format(ACCOUNTS), values = { to.identifier, id, from.identifier, M.OPEN } },
        { query = ("DELETE FROM `%s` WHERE `account` = ? AND `uid` = ? AND %s"):format(MEMBERS, mine), values = { id, to.uid, id, to.identifier } },
        {
            query = ([[
                INSERT INTO `%s` (`account`, `uid`, `state`, `rights`, `giver`, `since`)
                SELECT a.`id`, ?, ?, ?, ?, ? FROM `%s` a WHERE a.`id` = ? AND a.`owner` = ?
                ON DUPLICATE KEY UPDATE `rights` = VALUES(`rights`)
            ]]):format(MEMBERS, ACCOUNTS),
            values = { from.uid, R.MEMBER, R.ALL, to.uid, os.time(), id, to.identifier },
        },
    })
    return ask("scalar", ("SELECT `owner` FROM `%s` WHERE `id` = ?"):format(ACCOUNTS), { id }) == to.identifier
end

--@ Whether money of somebody is still on its way to the account
function Config.DatabaseComing(id)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `target` = ? AND `state` = ? LIMIT 1"):format(MOVES), { id, M.BEGUN }) ~= nil
end

--@ A player pays: only the row of the move, the money is still with them. Nothing is written when the target is not there any more
---@return boolean written
function Config.DatabaseBegin(move)
    local values = valuesOf(move, M.BEGUN)
    if not move.target then
        return (ask("update", ("INSERT INTO `%s` (%s) VALUES (%s)"):format(MOVES, COLUMNS, VALUES), values) or 0) > 0
    end
    values[#values + 1] = move.target
    values[#values + 1] = M.CLOSED
    return (ask("update", ("INSERT INTO `%s` (%s) SELECT %s FROM `%s` WHERE `id` = ? AND `state` <> ?"):format(MOVES, COLUMNS, VALUES, ACCOUNTS), values) or 0) > 0
end

--@ Money that starts in the table or comes from a script. Takes it, brings it to an account of the table or leaves it owed to a player,
--@ and writes the history, all at once. Nothing happens when the money is not there.
--@ stamps = { source, fee, target } are the numbers of the rows in the history
---@return boolean ok false says nothing about what was written, ask DatabaseMove
function Config.DatabaseSend(move, stamps)
    local state = move.payee and M.OWED or M.DONE
    local list, inside = {}, move.target and not move.payee
    local values = valuesOf(move, M.TURNING)
    lock(list, move.source, inside and move.target or nil)

    local from, where = nil, {}
    if move.source then
        from = "a.`id` = ? AND a.`state` = ? AND a.`balance` >= ?"
        values[#values + 1], values[#values + 2], values[#values + 3] = move.source, M.OPEN, move.amount + (move.fee or 0)
        where[1] = from
        if move.whole then
            where[#where + 1] = ("a.`balance` = ? AND NOT EXISTS (SELECT 1 FROM `%s` w WHERE w.`target` = a.`id` AND w.`state` = %d)"):format(MOVES, M.BEGUN)
            values[#values + 1] = move.amount
        end
        if inside then
            where[#where + 1] = ("EXISTS (SELECT 1 FROM `%s` t WHERE t.`id` = ? AND t.`state` = ?)"):format(ACCOUNTS)
            values[#values + 1], values[#values + 2] = move.target, M.OPEN
        end
    elseif inside then
        where[1] = "a.`id` = ? AND a.`state` = ?"
        values[#values + 1], values[#values + 2] = move.target, M.OPEN
    end
    list[#list + 1] = {
        query = #where > 0 and ("INSERT INTO `%s` (%s) SELECT %s FROM `%s` a WHERE %s"):format(MOVES, COLUMNS, VALUES, ACCOUNTS, table.concat(where, " AND "))
            or ("INSERT INTO `%s` (%s) VALUES (%s)"):format(MOVES, COLUMNS, VALUES),
        values = values,
    }
    if move.source then
        list[#list + 1] = {
            query = ("UPDATE `%s` a JOIN `%s` m ON m.`id` = ? AND m.`state` = ? AND a.`id` = m.`source` SET a.`balance` = a.`balance` - (m.`amount` + m.`fee`)"):format(ACCOUNTS, MOVES),
            values = { move.id, M.TURNING },
        }
        list[#list + 1] = record("source", "-", "amount", "a.`balance` + m.`fee`", stamps.source, move.id, M.TURNING)
        if (move.fee or 0) > 0 then
            list[#list + 1] = record("source", "-", "fee", "a.`balance`", stamps.fee, move.id, M.TURNING, M.KIND.fee)
        end
        if move.whole then
            list[#list + 1] = {
                query = ("UPDATE `%s` a JOIN `%s` m ON m.`id` = ? AND m.`state` = ? AND a.`id` = m.`source` SET a.`state` = ? WHERE a.`balance` = 0"):format(ACCOUNTS, MOVES),
                values = { move.id, M.TURNING, M.CLOSED },
            }
        end
    end
    if inside then
        credit(list, move.id, M.TURNING)
        list[#list + 1] = record("target", "", "amount", "a.`balance`", stamps.target, move.id, M.TURNING)
    end
    list[#list + 1] = { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(MOVES), values = { state, move.id, M.TURNING } }
    return run(list)
end

--@ The money of the player is gone for sure: goes on to the account, or is owed to the player who gets it. Counts only once.
--@ after is what the main account had left, nil when nobody knows any more
---@return boolean ok
function Config.DatabaseTaken(move, stamps, after)
    local list, inside = {}, move.target and not move.payee
    if move.target then
        lock(list, nil, move.target)
    end
    --@ An account that is closed or deleted must not swallow the money, see DatabaseReturn
    list[#list + 1] = {
        query = ("UPDATE `%s` m SET m.`state` = ? WHERE m.`id` = ? AND m.`state` = ? AND (m.`target` IS NULL OR EXISTS (SELECT 1 FROM `%s` a WHERE a.`id` = m.`target` AND a.`state` <> ?))")
            :format(MOVES, ACCOUNTS),
        values = { M.TURNING, move.id, M.BEGUN, M.CLOSED },
    }
    if move.source and not move.payer_cash then
        local fee = move.fee or 0
        if move.amount > 0 then
            list[#list + 1] = record("source", "-", "amount", after and tostring(after + fee) or "NULL", stamps.source, move.id, M.TURNING)
        end
        if fee > 0 then
            list[#list + 1] = record("source", "-", "fee", after and tostring(after) or "NULL", stamps.fee, move.id, M.TURNING, move.amount > 0 and M.KIND.fee or nil)
        end
    end
    if inside then
        credit(list, move.id, M.TURNING)
        if move.amount > 0 then
            list[#list + 1] = record("target", "", "amount", "a.`balance`", stamps.target, move.id, M.TURNING)
        end
    end
    list[#list + 1] = { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(MOVES), values = { move.payee and M.OWED or M.DONE, move.id, M.TURNING } }
    return run(list)
end

--@ The player has the money for sure
---@return boolean ok
function Config.DatabaseGiven(move, stamps, after)
    local list = { { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(MOVES), values = { M.TURNING, move.id, M.OWED } } }
    if move.target and not move.payee_cash then
        list[#list + 1] = record("target", "", "amount", after and tostring(after) or "NULL", stamps.target, move.id, M.TURNING)
    end
    list[#list + 1] = { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(MOVES), values = { M.DONE, move.id, M.TURNING } }
    return run(list)
end

--@ The money never left the player. An account that waited for its price goes too, and the caller can use the ref again
---@return boolean ok
function Config.DatabaseCancel(id)
    return run({
        { query = ("UPDATE `%s` SET `state` = ?, `ref` = NULL WHERE `id` = ? AND `state` = ?"):format(MOVES), values = { M.CANCELLED, id, M.BEGUN } },
        {
            query = ("DELETE a FROM `%s` a JOIN `%s` m ON m.`target` = a.`id` WHERE m.`id` = ? AND m.`state` = ? AND a.`state` = ?"):format(ACCOUNTS, MOVES),
            values = { id, M.CANCELLED, M.PENDING },
        },
    })
end

--@ The money left the player, but the account it was for is closed or not in the table any more: it goes back to who paid
---@return boolean ok false when the account is there
function Config.DatabaseReturn(id)
    return (ask("update", ([[
        UPDATE `%s` m SET m.`state` = ?, m.`payee` = m.`payer`, m.`payee_cash` = m.`payer_cash`, m.`amount` = m.`amount` + m.`fee`, m.`fee` = 0, m.`target` = m.`source`
        WHERE m.`id` = ? AND m.`state` = ? AND NOT EXISTS (SELECT 1 FROM `%s` a WHERE a.`id` = m.`target` AND a.`state` <> ?)
    ]]):format(MOVES, ACCOUNTS), { M.OWED, id, M.BEGUN, M.CLOSED }) or 0) > 0
end

local function moveOf(row)
    if not row then
        return nil
    end
    for _, name in ipairs({ "id", "kind", "state", "source", "target", "payer", "payee", "amount", "fee", "uid", "channel", "x", "y" }) do
        row[name] = whole(row[name])
    end
    row.payer_cash, row.payee_cash = whole(row.payer_cash) == 1, whole(row.payee_cash) == 1
    return row
end

--@ A move as it is written right now, nil when it is not there
function Config.DatabaseMove(id)
    return moveOf(ask("single", ("SELECT %s FROM `%s` WHERE `id` = ?"):format(COLUMNS, MOVES), { id }))
end

function Config.DatabaseMoveOf(ref)
    return moveOf(ask("single", ("SELECT %s FROM `%s` WHERE `ref` = ?"):format(COLUMNS, MOVES), { ref }))
end

--@ The numbers of the moves of a player that are not finished
function Config.DatabaseUnfinishedOf(uid)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `id` FROM `%s` WHERE `payer` = ? AND `state` = ? UNION SELECT `id` FROM `%s` WHERE `payee` = ? AND `state` = ? ORDER BY `id`")
        :format(MOVES, MOVES), { uid, M.BEGUN, uid, M.OWED }) or {}) do
        out[#out + 1] = whole(row.id)
    end
    return out
end

--@ The numbers of payments that were begun and not finished, of everybody. Older than the given number
function Config.DatabaseUnfinished(before, most)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `id` FROM `%s` WHERE `state` = ? AND `id` < ? ORDER BY `id` LIMIT ?"):format(MOVES), { M.BEGUN, before, most }) or {}) do
        out[#out + 1] = whole(row.id)
    end
    return out
end

--@ History

--@ rows = { { account, id, kind, amount, after, uid, other, channel, place, x, y, note }, ... }, at most 200 at once
function Config.DatabaseWriteHistory(rows)
    local marks, values = {}, {}
    for i, row in ipairs(rows) do
        marks[i] = "(?, ?, ?, ?, ?, NULLIF(?, 0), NULLIF(?, 0), ?, ?, ?, ?, ?)"
        for c = 1, 12 do
            values[#values + 1] = row[c]
        end
    end
    return ask("update", ("INSERT IGNORE INTO `%s` (`account`, `id`, `kind`, `amount`, `after`, `uid`, `other`, `channel`, `place`, `x`, `y`, `note`) VALUES %s")
        :format(HISTORY, table.concat(marks, ", ")), values)
end

--@ One page, the newest first. before = nil begins at the top. number, title and person are of the other account, title is its name
--@ and person its owner. who is the name of uid
---@param uid integer|nil Only the rows of this person
function Config.DatabaseHistory(account, before, count, uid)
    local values = { account, before or 9007199254740991, count }
    if uid then
        table.insert(values, 3, uid)
    end
    return ask("query", ([[
        SELECT h.`id`, h.`kind`, h.`amount`, h.`after`, h.`uid`, h.`channel`, h.`place`, h.`x`, h.`y`, h.`note`, w.`name` AS `who`,
            o.`number`, o.`owner`, o.`name` AS `title`, p.`name` AS `person`
        FROM `%s` h
        LEFT JOIN `%s` w ON w.`uid` = h.`uid`
        LEFT JOIN `%s` o ON o.`id` = h.`other`
        LEFT JOIN `%s` p ON p.`identifier` = o.`owner`
        WHERE h.`account` = ? AND h.`id` < ? %s ORDER BY h.`id` DESC LIMIT ?
    ]]):format(HISTORY, PEOPLE, ACCOUNTS, PEOPLE, uid and "AND h.`uid` = ?" or ""), values) or {}
end

--@ Rows of the history by their numbers, with both sides: account, account_id, account_kind, account_name, holder and holder_person are the
--@ account of the row, number, owner, title and person the other one. fee is what the move cost on top, only for whoever paid
---@param ids integer[]
function Config.DatabaseRows(ids)
    local marks = {}
    for i = 1, #ids do
        marks[i] = "?"
    end
    return ask("query", ([[
        SELECT h.`id`, h.`kind`, h.`amount`, h.`after`, h.`uid`, h.`channel`, h.`place`, h.`x`, h.`y`, h.`note`, w.`name` AS `who`,
            IF(h.`amount` < 0 AND h.`kind` = m.`kind` AND m.`amount` > 0, m.`fee`, 0) AS `fee`,
            a.`id` AS `account_id`, a.`number` AS `account`, a.`kind` AS `account_kind`, a.`name` AS `account_name`, a.`owner` AS `holder`, b.`name` AS `holder_person`,
            o.`number`, o.`owner`, o.`name` AS `title`, p.`name` AS `person`
        FROM `%s` h
        JOIN `%s` a ON a.`id` = h.`account`
        LEFT JOIN `%s` b ON b.`identifier` = a.`owner`
        LEFT JOIN `%s` m ON m.`id` = h.`move`
        LEFT JOIN `%s` w ON w.`uid` = h.`uid`
        LEFT JOIN `%s` o ON o.`id` = h.`other`
        LEFT JOIN `%s` p ON p.`identifier` = o.`owner`
        WHERE h.`id` IN (%s) ORDER BY h.`id`
    ]]):format(HISTORY, ACCOUNTS, PEOPLE, MOVES, PEOPLE, ACCOUNTS, PEOPLE, table.concat(marks, ", ")), ids) or {}
end

--@ The row a move left in the account it came from. Rows are always younger than their move
---@return integer|nil
function Config.DatabaseRowOf(account, move)
    return whole(ask("scalar", ("SELECT `id` FROM `%s` WHERE `account` = ? AND `id` > ? AND `move` = ? ORDER BY `id` LIMIT 1"):format(HISTORY), { account, move, move }))
end

--@ What came in and went out on each day from one number to another, days without a row are left out
---@param long integer How far the numbers go on in one day
---@return integer[] { day, into, out, day, into, out, ... }, 0 is the first day
function Config.DatabaseDays(account, from, to, long)
    local out = {}
    for _, row in ipairs(ask("query", ([[
        SELECT (`id` - ?) DIV ? AS `day`, SUM(IF(`amount` > 0, `amount`, 0)) AS `into`, SUM(IF(`amount` < 0, -`amount`, 0)) AS `out`
        FROM `%s` WHERE `account` = ? AND `id` BETWEEN ? AND ? GROUP BY `day` ORDER BY `day`
    ]]):format(HISTORY), { from, long, account, from, to }) or {}) do
        local at = #out
        out[at + 1], out[at + 2], out[at + 3] = whole(row.day) or 0, whole(row["into"]) or 0, whole(row.out) or 0
    end
    return out
end

--@ How much one action moved over one channel since the given number. It is counted from the account that pays or gets it.
--@ An envelope counts like a transfer
function Config.DatabaseUsed(account, kind, channel, from)
    local sends = kind == M.KIND.transfer
    return (sends and owed("channel", account, channel) or 0)
        + (whole(ask("scalar", ("SELECT COALESCE(SUM(ABS(`amount`)), 0) FROM `%s` WHERE `account` = ? AND `id` >= ? AND `kind` IN (?, ?, ?) AND `channel` = ? AND (`amount` < 0 OR `kind` = %d)")
        :format(HISTORY, M.KIND.deposit), { account, from, kind, sends and M.KIND.envelope or kind, sends and M.KIND.wage or kind, channel })) or 0)
end

--@ Who got the last transfers of these accounts: { number, person, owner, title }, the newest first
function Config.DatabaseRecent(accounts, owner, most)
    local marks, values = {}, {}
    for i, id in ipairs(accounts) do
        marks[i], values[i] = "?", id
    end
    values[#values + 1], values[#values + 2], values[#values + 3], values[#values + 4] = M.KIND.transfer, M.OPEN, owner, most
    return ask("query", ([[
        SELECT o.`number`, o.`owner`, o.`name` AS `title`, p.`name` AS `person`, MAX(h.`id`) AS `last`
        FROM `%s` h JOIN `%s` o ON o.`id` = h.`other` LEFT JOIN `%s` p ON p.`identifier` = o.`owner`
        WHERE h.`account` IN (%s) AND h.`kind` = ? AND h.`amount` < 0 AND o.`state` = ? AND o.`owner` <> ?
        GROUP BY o.`number`, o.`owner`, o.`name`, p.`name` ORDER BY `last` DESC LIMIT ?
    ]]):format(HISTORY, ACCOUNTS, PEOPLE, table.concat(marks, ", ")), values) or {}
end

--@ Envelopes. The rules are in shared/domain/envelope.lua, the money waits in an account of the bank

local function envelopeOf(row)
    if not row then
        return nil
    end
    for _, name in ipairs({ "id", "state", "uid", "account", "amount", "shares", "till" }) do
        row[name] = whole(row[name])
    end
    row.random, row.own = whole(row.random) == 1, whole(row.own) == 1
    return row
end

--@ An envelope and its parts, both at once
---@param envelope table { id, ref, uid, account = id of the one it was paid from, amount, shares, random, own, wish, design, till }
---@param parts integer[]
---@return boolean ok false says nothing about what was written, ask DatabaseEnvelope
function Config.DatabaseAddEnvelope(envelope, parts)
    local marks, values = {}, {}
    for i, amount in ipairs(parts) do
        marks[i] = "(?, ?, ?)"
        values[#values + 1], values[#values + 2], values[#values + 3] = envelope.id, i, amount
    end
    return run({
        {
            query = ([[
                INSERT INTO `%s` (`id`, `ref`, `state`, `uid`, `account`, `amount`, `shares`, `random`, `own`, `wish`, `design`, `till`)
                VALUES (?, NULLIF(?, ''), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ]]):format(ENVELOPES),
            values = {
                envelope.id, envelope.ref or "", E.NEW, envelope.uid, envelope.account, envelope.amount, envelope.shares, envelope.random and 1 or 0, envelope.own and 1 or 0,
                envelope.wish or "", envelope.design or "", envelope.till,
            },
        },
        { query = ("INSERT INTO `%s` (`envelope`, `place`, `amount`) VALUES %s"):format(PARTS, table.concat(marks, ", ")), values = values },
    })
end

local ENVELOPE <const> = "e.`id`, e.`ref`, e.`state`, e.`uid`, e.`account`, e.`amount`, e.`shares`, e.`random`, e.`own`, e.`wish`, e.`design`, e.`till`"

--@ One envelope with the name of who sent it as person, nil when it is not there
function Config.DatabaseEnvelope(id)
    return envelopeOf(ask("single", ("SELECT %s, p.`name` AS `person` FROM `%s` e LEFT JOIN `%s` p ON p.`uid` = e.`uid` WHERE e.`id` = ?"):format(ENVELOPE, ENVELOPES, PEOPLE), { id }))
end

function Config.DatabaseEnvelopeOf(ref)
    return envelopeOf(ask("single", ("SELECT %s FROM `%s` e WHERE e.`ref` = ?"):format(ENVELOPE, ENVELOPES), { ref }))
end

function Config.DatabaseEnvelopeState(id, state)
    ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ?"):format(ENVELOPES), { state, id })
end

--@ One nobody paid for
function Config.DatabaseDropEnvelope(id)
    ask("update", ("DELETE e, p FROM `%s` e LEFT JOIN `%s` p ON p.`envelope` = e.`id` WHERE e.`id` = ? AND e.`state` = ?"):format(ENVELOPES, PARTS), { id, E.NEW })
end

--@ How many somebody made since the given number
function Config.DatabaseCountEnvelopes(uid, from)
    return whole(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `uid` = ? AND `id` >= ?"):format(ENVELOPES), { uid, from })) or 0
end

--@ The parts of an envelope in their order: { place, amount, state, uid, at, person }
function Config.DatabaseParts(id)
    local rows = ask("query", ([[
        SELECT s.`place`, s.`amount`, s.`state`, s.`uid`, s.`at`, p.`name` AS `person`
        FROM `%s` s LEFT JOIN `%s` p ON p.`uid` = s.`uid` WHERE s.`envelope` = ? ORDER BY s.`place`
    ]]):format(PARTS, PEOPLE), { id }) or {}
    for _, row in ipairs(rows) do
        for _, name in ipairs({ "place", "amount", "state", "uid", "at" }) do
            row[name] = row[name] and whole(row[name]) or nil
        end
    end
    return rows
end

--@ Somebody takes a part. The table lets nobody have two of the same envelope
---@return boolean ok
function Config.DatabaseTakePart(id, place, uid, at)
    return (ask("update", ("UPDATE `%s` SET `state` = ?, `uid` = ?, `at` = ? WHERE `envelope` = ? AND `place` = ? AND `state` = ?"):format(PARTS),
        { E.TAKEN, uid, at, id, place, E.FREE }) or 0) > 0
end

function Config.DatabasePaidPart(id, place)
    ask("update", ("UPDATE `%s` SET `state` = ? WHERE `envelope` = ? AND `place` = ? AND `state` = ?"):format(PARTS), { E.PAID, id, place, E.TAKEN })
end

--@ The numbers of envelopes something has to be done with: not paid yet, over, or with a part that did not arrive
function Config.DatabaseWaitingEnvelopes(now, most)
    local out = {}
    for _, row in ipairs(ask("query", ([[
        SELECT `id` FROM `%s` WHERE `state` IN (?, ?)
        UNION SELECT `id` FROM `%s` WHERE `state` = ? AND `till` <= ?
        UNION SELECT `envelope` FROM `%s` WHERE `state` = ?
        ORDER BY `id` LIMIT ?
    ]]):format(ENVELOPES, ENVELOPES, PARTS), { E.NEW, E.BACK, E.OPEN, now, E.TAKEN, most }) or {}) do
        out[#out + 1] = whole(row.id)
    end
    return out
end

--@ Clean up

--@ Envelopes that were over long ago, with their parts
function Config.DatabaseCleanEnvelopes(before, count)
    local ids = ask("query", ("SELECT `id` FROM `%s` WHERE `id` < ? AND `state` = ? ORDER BY `id` LIMIT ?"):format(ENVELOPES), { before, E.DONE, count }) or {}
    if #ids == 0 then
        return 0
    end
    local marks, values = {}, {}
    for i, row in ipairs(ids) do
        marks[i], values[i] = "?", row.id
    end
    local list = table.concat(marks, ", ")
    ask("update", ("DELETE FROM `%s` WHERE `envelope` IN (%s)"):format(PARTS, list), values)
    ask("update", ("DELETE FROM `%s` WHERE `id` IN (%s)"):format(ENVELOPES, list), values)
    return #ids
end

--@ Deletes rows of the history older than the given number, count at most. What they added up to stays in base, so the balance can
--@ still be checked
---@return integer deleted
function Config.DatabaseCleanHistory(before, count)
    local edge = whole(ask("scalar", ("SELECT `id` FROM `%s` WHERE `id` < ? ORDER BY `id` LIMIT 1 OFFSET ?"):format(HISTORY), { before, count })) or before
    local gone = whole(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `id` < ?"):format(HISTORY), { edge })) or 0
    if gone == 0 then
        return 0
    end
    local ok = run({
        {
            query = ("UPDATE `%s` a JOIN (SELECT `account`, SUM(`amount`) AS `sum` FROM `%s` WHERE `id` < ? GROUP BY `account`) h ON h.`account` = a.`id` SET a.`base` = a.`base` + h.`sum`")
                :format(ACCOUNTS, HISTORY),
            values = { edge },
        },
        { query = ("DELETE FROM `%s` WHERE `id` < ?"):format(HISTORY), values = { edge } },
    })
    return ok and gone or 0
end

--@ Finished moves nobody needs any more
function Config.DatabaseCleanMoves(before, count)
    return ask("update", ("DELETE FROM `%s` WHERE `id` < ? AND `state` IN (?, ?) ORDER BY `id` LIMIT %d"):format(MOVES, count), { before, M.DONE, M.CANCELLED }) or 0
end

--@ What happened to accounts long ago
function Config.DatabaseCleanLog(before, count)
    return ask("update", ("DELETE FROM `%s` WHERE `id` < ? ORDER BY `id` LIMIT %d"):format(LOG, count), { before }) or 0
end

--@ Accounts whose balance is not what their history says: { number, owner, balance, sum }. after and most go through the table in parts
---@return table rows, integer|nil last The id to go on from, nil at the end
function Config.DatabaseWrong(after, most)
    local ids = ask("query", ("SELECT `id` FROM `%s` WHERE `id` > ? AND `kind` <> 'main' ORDER BY `id` LIMIT ?"):format(ACCOUNTS), { after, most }) or {}
    if #ids == 0 then
        return {}, nil
    end
    local last = whole(ids[#ids].id)
    local rows = ask("query", ([[
        SELECT a.`number`, a.`owner`, a.`balance`, a.`base` + COALESCE(SUM(h.`amount`), 0) AS `sum`
        FROM `%s` a LEFT JOIN `%s` h ON h.`account` = a.`id`
        WHERE a.`id` > ? AND a.`id` <= ? AND a.`kind` <> 'main'
        GROUP BY a.`id` HAVING `sum` <> a.`balance`
    ]]):format(ACCOUNTS, HISTORY), { after, last }) or {}
    return rows, last
end

--@ Printed receipts. The item itself knows nothing, so the table says who has which

---@param row integer The row of the history it shows
---@return integer id Nobody can read it before DatabaseHandSlip
function Config.DatabaseAddSlip(uid, row, at)
    return whole(ask("insert", ("INSERT INTO `%s` (`uid`, `row`, `made`, `at`) VALUES (?, ?, 0, ?)"):format(SLIPS), { uid, row, at }))
end

--@ The player has the item for it now
function Config.DatabaseHandSlip(id, at)
    ask("update", ("UPDATE `%s` SET `made` = ? WHERE `id` = ?"):format(SLIPS), { at, id })
end

function Config.DatabaseDropSlip(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ?"):format(SLIPS), { id })
end

--@ The rows of the history on the slips somebody has, the one they got last first
---@param since integer Older ones can not be read any more
---@return integer[]
function Config.DatabaseSlips(uid, since, most)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `row` FROM `%s` WHERE `uid` = ? AND `made` > ? ORDER BY `at` DESC, `id` DESC LIMIT ?"):format(SLIPS), { uid, since, most }) or {}) do
        out[i] = whole(row.row)
    end
    return out
end

--@ The slips somebody got last belong to somebody else now
function Config.DatabaseGiveSlips(from, to, count, at)
    ask("update", ("UPDATE `%s` SET `uid` = ?, `at` = ? WHERE `uid` = ? AND `made` > 0 ORDER BY `at` DESC, `id` DESC LIMIT %d"):format(SLIPS, count), { to, at, from })
end

--@ Only the last ones of a player stay
function Config.DatabaseTrimSlips(uid, most)
    local edge = ask("single", ("SELECT `id`, `at` FROM `%s` WHERE `uid` = ? AND `made` > 0 ORDER BY `at` DESC, `id` DESC LIMIT 1 OFFSET ?"):format(SLIPS), { uid, most })
    if edge then
        ask("update", ("DELETE FROM `%s` WHERE `uid` = ? AND (`at` < ? OR `at` = ? AND `id` <= ?)"):format(SLIPS), { uid, edge.at, edge.at, edge.id })
    end
end

function Config.DatabaseCleanSlips(before, count)
    return ask("update", ("DELETE FROM `%s` WHERE `made` < ? AND `at` < ? LIMIT %d"):format(SLIPS, count), { before, before }) or 0
end

--@ PIN

--@ { pin = what server/pin.lua made of it, "" without one, tries = wrong ones in a row, locked = until when }
function Config.DatabasePin(id)
    local row = ask("single", ("SELECT `pin`, `tries`, `locked` FROM `%s` WHERE `id` = ?"):format(ACCOUNTS), { id })
    return row and { pin = row.pin, tries = whole(row.tries) or 0, locked = whole(row.locked) or 0 } or nil
end

function Config.DatabaseSavePin(id, pin)
    ask("update", ("UPDATE `%s` SET `pin` = ?, `tries` = 0, `locked` = 0 WHERE `id` = ?"):format(ACCOUNTS), { pin, id })
end

function Config.DatabaseSaveTries(id, tries, locked)
    ask("update", ("UPDATE `%s` SET `tries` = ?, `locked` = ? WHERE `id` = ?"):format(ACCOUNTS), { tries, locked, id })
end

--@ What a second person has to confirm

local function approvalOf(row)
    if row then
        for _, name in ipairs({ "id", "kind", "state", "account", "uid", "amount", "target", "about", "till", "judge", "number", "every" }) do
            row[name] = row[name] and whole(row[name]) or nil
        end
    end
    return row
end

---@param row table { id, kind, account, uid, amount, target, about, note, channel, place, till, ref }
function Config.DatabaseAddApproval(row)
    ask("insert", ([[
        INSERT INTO `%s` (`id`, `kind`, `state`, `account`, `uid`, `amount`, `target`, `about`, `note`, `channel`, `place`, `till`, `ref`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NULLIF(?, ''))
    ]]):format(APPROVALS), {
        row.id, row.kind, O.WAITING, row.account, row.uid, row.amount, row.target or 0, row.about or 0, row.note or "", row.channel or "", row.place or "", row.till, row.ref or "",
    })
end

function Config.DatabaseApproval(id)
    return approvalOf(ask("single", ("SELECT * FROM `%s` WHERE `id` = ?"):format(APPROVALS), { id }))
end

function Config.DatabaseApprovalOf(ref)
    return approvalOf(ask("single", ("SELECT * FROM `%s` WHERE `ref` = ?"):format(APPROVALS), { ref }))
end

--@ What waits for these accounts, with whose it is and where it goes
---@param accounts integer[]
function Config.DatabaseApprovals(accounts, now, most)
    local rows = ask("query", ([[
        SELECT o.`id`, o.`kind`, o.`account`, o.`uid`, o.`amount`, o.`target`, o.`note`, o.`till`, a.`number`, p.`name` AS `asker`,
            t.`kind` AS `to_kind`, t.`owner` AS `to_owner`, t.`name` AS `to_name`, q.`name` AS `to_person`, s.`every`
        FROM `%s` o JOIN `%s` a ON a.`id` = o.`account` LEFT JOIN `%s` p ON p.`uid` = o.`uid`
            LEFT JOIN `%s` t ON t.`number` = o.`target` LEFT JOIN `%s` q ON q.`identifier` = t.`owner` LEFT JOIN `%s` s ON s.`id` = o.`about`
        WHERE o.`account` IN (?) AND o.`state` = ? AND o.`till` > ? ORDER BY o.`id` LIMIT %d
    ]]):format(APPROVALS, ACCOUNTS, PEOPLE, ACCOUNTS, PEOPLE, SCHEDULES, most), { accounts, O.WAITING, now }) or {}
    for i = 1, #rows do
        approvalOf(rows[i])
    end
    return rows
end

function Config.DatabaseCountApprovals(account, uid, now)
    return whole(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `account` = ? AND `uid` = ? AND `state` = ? AND `till` > ?"):format(APPROVALS), { account, uid, O.WAITING, now })) or 0
end

---@return boolean first false when it was answered already
function Config.DatabaseJudge(id, state, uid)
    return whole(ask("update", ("UPDATE `%s` SET `state` = ?, `judge` = ? WHERE `id` = ? AND `state` = ?"):format(APPROVALS), { state, uid, id, O.WAITING })) == 1
end

--@ Paying everybody of a job

---@param row table { id, state, account, uid, amount = for each, note, channel }
---@param people integer[] uids
---@return boolean written
function Config.DatabaseAddPayroll(row, people)
    local marks, values = {}, {}
    for i, uid in ipairs(people) do
        marks[i] = "(?, ?)"
        values[#values + 1], values[#values + 2] = row.id, uid
    end
    return run({
        {
            query = ("INSERT INTO `%s` (`id`, `state`, `account`, `uid`, `amount`, `note`, `channel`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(PAYROLLS),
            values = { row.id, row.state, row.account, row.uid, row.amount, row.note or "", row.channel or 0 },
        },
        { query = ("INSERT INTO `%s` (`payroll`, `uid`) VALUES %s"):format(WAGES, table.concat(marks, ", ")), values = values },
    })
end

function Config.DatabasePayroll(id)
    local row = ask("single", ("SELECT * FROM `%s` WHERE `id` = ?"):format(PAYROLLS), { id })
    if row then
        for _, name in ipairs({ "id", "state", "account", "uid", "amount", "channel" }) do
            row[name] = whole(row[name])
        end
    end
    return row
end

--@ { [uid] = state }
function Config.DatabaseWages(id)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `uid`, `state` FROM `%s` WHERE `payroll` = ? ORDER BY `uid`"):format(WAGES), { id }) or {}) do
        out[#out + 1] = { uid = whole(row.uid), state = whole(row.state) }
    end
    return out
end

function Config.DatabaseWage(id, uid, state)
    ask("update", ("UPDATE `%s` SET `state` = ? WHERE `payroll` = ? AND `uid` = ?"):format(WAGES), { state, id, uid })
end

---@return boolean changed
function Config.DatabasePayrollState(id, from, to)
    return whole(ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(PAYROLLS), { to, id, from })) == 1
end

--@ The ones that are not finished
---@return integer[]
function Config.DatabasePayrolls()
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `id` FROM `%s` WHERE `state` = ? ORDER BY `id` LIMIT 100"):format(PAYROLLS), { O.ON }) or {}) do
        out[i] = whole(row.id)
    end
    return out
end

--@ Transfers that repeat

local function scheduleOf(row)
    if row then
        for _, name in ipairs({ "id", "state", "account", "uid", "target", "amount", "every", "first", "due", "times", "misses" }) do
            row[name] = row[name] and whole(row[name]) or nil
        end
    end
    return row
end

---@param row table { id, state, account, uid, target, amount, note, every, first, due, times, channel }
function Config.DatabaseAddSchedule(row)
    ask("insert", ([[
        INSERT INTO `%s` (`id`, `state`, `account`, `uid`, `target`, `amount`, `note`, `every`, `first`, `due`, `times`, `channel`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(SCHEDULES), { row.id, row.state, row.account, row.uid, row.target, row.amount, row.note or "", row.every, row.first, row.due, row.times or 0, row.channel or "" })
end

function Config.DatabaseSchedule(id)
    return scheduleOf(ask("single", ("SELECT * FROM `%s` WHERE `id` = ?"):format(SCHEDULES), { id }))
end

--@ The ones of an account that go on, with who made them and where they go
function Config.DatabaseSchedules(account)
    local rows = ask("query", ([[
        SELECT s.`id`, s.`uid`, s.`target`, s.`amount`, s.`note`, s.`every`, s.`due`, s.`times`, s.`misses`, p.`name` AS `maker`,
            t.`kind` AS `to_kind`, t.`owner` AS `to_owner`, t.`name` AS `to_name`, q.`name` AS `to_person`
        FROM `%s` s LEFT JOIN `%s` p ON p.`uid` = s.`uid` LEFT JOIN `%s` t ON t.`number` = s.`target` LEFT JOIN `%s` q ON q.`identifier` = t.`owner`
        WHERE s.`account` = ? AND s.`state` = ? ORDER BY s.`due` LIMIT 100
    ]]):format(SCHEDULES, PEOPLE, ACCOUNTS, PEOPLE), { account, O.ON }) or {}
    for i = 1, #rows do
        scheduleOf(rows[i])
    end
    return rows
end

--@ How many somebody has, also the ones that wait for a second person since then
function Config.DatabaseCountSchedules(uid, since)
    return whole(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `uid` = ? AND (`state` = ? OR `state` = ? AND `first` > ?)"):format(SCHEDULES), { uid, O.ON, O.ASKED, since })) or 0
end

--@ What one person sends from an account again and again, for each time
---@param before integer|nil Only what is due before that, in seconds
function Config.DatabaseSumSchedules(account, uid, before)
    return whole(ask("scalar", ("SELECT COALESCE(SUM(`amount`), 0) FROM `%s` WHERE `account` = ? AND `uid` = ? AND `state` = ? AND `due` < ?"):format(SCHEDULES),
        { account, uid, O.ON, before or 4294967295 })) or 0
end

--@ What is due, the oldest first and after the row { due, id }
---@return table[] rows { id, due }
function Config.DatabaseDue(now, after, most)
    local rows = ask("query", ([[
        SELECT `id`, `due` FROM `%s` WHERE `state` = ? AND `away` = 0 AND `due` <= ? AND (`due` > ? OR `due` = ? AND `id` > ?) ORDER BY `due`, `id` LIMIT %d
    ]]):format(SCHEDULES, most), { O.ON, now, after.due, after.due, after.id }) or {}
    for i = 1, #rows do
        scheduleOf(rows[i])
    end
    return rows
end

--@ One date is done, however it went
---@param was integer The date it stood at
---@param row table { state, due, times, misses }
function Config.DatabaseTurnSchedule(id, was, row)
    return whole(ask("update", ("UPDATE `%s` SET `state` = ?, `due` = ?, `times` = ?, `misses` = ? WHERE `id` = ? AND `state` = ? AND `due` = ?"):format(SCHEDULES),
        { row.state, row.due, row.times, row.misses, id, O.ON, was })) == 1
end

---@return boolean changed
function Config.DatabaseScheduleState(id, from, to)
    return whole(ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(SCHEDULES), { to, id, from })) == 1
end

--@ Money of a player who is not here can not be sent, so theirs wait until they come
function Config.DatabaseAway(uid, id)
    if id then
        ask("update", ("UPDATE `%s` SET `away` = 1 WHERE `id` = ?"):format(SCHEDULES), { id })
    else
        ask("update", ("UPDATE `%s` SET `away` = 0 WHERE `uid` = ? AND `away` = 1"):format(SCHEDULES), { uid })
    end
end

--@ What is over since long
function Config.DatabaseCleanOffice(before, count)
    local gone = 0
    for _, query in ipairs({
        ("DELETE FROM `%s` WHERE `id` < ? AND (`state` <> %d OR `till` < UNIX_TIMESTAMP()) LIMIT %d"):format(APPROVALS, O.WAITING, count),
        ("DELETE FROM `%s` WHERE `id` < ? AND `state` <> %d LIMIT %d"):format(SCHEDULES, O.ON, count),
        ("DELETE FROM `%s` WHERE `id` < ? AND `state` <> %d LIMIT %d"):format(PAYROLLS, O.ON, count),
    }) do
        gone = gone + (whole(ask("update", query, { before })) or 0)
    end
    ask("update", ("DELETE w FROM `%s` w LEFT JOIN `%s` p ON p.`id` = w.`payroll` WHERE p.`id` IS NULL AND w.`payroll` < ?"):format(WAGES, PAYROLLS), { before })
    return gone
end

--@ ATMs staff added in the game

function Config.DatabasePlaces()
    return ask("query", ("SELECT `id`, `place`, `x`, `y`, `z`, `heading`, `model` FROM `%s` ORDER BY `id`"):format(PLACES)) or {}
end

--@ model is the prop that has to stand there, "" for one the map has already
function Config.DatabaseAddPlace(place, x, y, z, identifier, heading, model)
    return whole(ask("insert", ("INSERT INTO `%s` (`place`, `x`, `y`, `z`, `identifier`, `heading`, `model`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(PLACES),
        { place, x, y, z, identifier or "", heading or 0.0, model or "" }))
end

function Config.DatabaseRemovePlace(id)
    return whole(ask("update", ("DELETE FROM `%s` WHERE `id` = ?"):format(PLACES), { id })) == 1
end
