--@ Every database call of raven_gangsystem goes through this file. Change a query here to use other tables or columns
local GANGS <const> = "raven_gangsystem"
local MEMBERS <const> = "raven_gangsystem_members"
local PAST <const> = "raven_gangsystem_past"
local HISTORY <const> = "raven_gangsystem_history"
local CARDS <const> = "raven_gangsystem_cards"
local STORIES <const> = "raven_gangsystem_stories"
local POINTS <const> = "raven_gangsystem_points"
local CARS <const> = "raven_gangsystem_cars"
local RIDES <const> = "raven_gangsystem_rides"
local TOOK <const> = "raven_gangsystem_took"
local STORE <const> = "raven_gangsystem_store"
local CLAIMS <const> = "raven_gangsystem_claims"
local RANKS <const> = "raven_gangsystem_ranks"
local RANKLOG <const> = "raven_gangsystem_ranklog"
local MONTHS <const> = "raven_gangsystem_months"
local PRIZES <const> = "raven_gangsystem_prizes"
local REWARDS <const> = "raven_gangsystem_rewards"
local PEOPLE <const> = "raven_gangsystem_people"
local PAID <const> = "raven_gangsystem_paid"
local FIELDS <const> = "raven_gangsystem_fields"
local DUES <const> = "raven_gangsystem_dues"
--@ Only read once, for servers that come from before 1.9.0
local LOGOS <const> = "raven_gangsystem_logos"
local FILES <const> = "raven_gangsystem_files"
local USERS <const> = "users"

local function sql(text)
    return (text:gsub("%$(%w+)", { logos = LOGOS, fields = FIELDS, dues = DUES, files = FILES, ranks = RANKS, ranklog = RANKLOG, months = MONTHS, prizes = PRIZES, rewards = REWARDS, people = PEOPLE, paid = PAID, store = STORE, claims = CLAIMS, took = TOOK, gangs = GANGS, members = MEMBERS, past = PAST, history = HISTORY, cards = CARDS, stories = STORIES, points = POINTS, cars = CARS, rides = RIDES, users = USERS }))
end

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_gangsystem.sql has the same statements
function Config.DatabaseCreate()
    --@ gone is when it was disbanded, roster who was in it then. A gang that is gone for good keeps its row for the past of players
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$gangs` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `type` VARCHAR(20) NOT NULL,
            `name` VARCHAR(60) NOT NULL,
            `tag` VARCHAR(8) NOT NULL,
            `tier` VARCHAR(20) NOT NULL,
            `most` SMALLINT UNSIGNED NULL,
            `color` CHAR(6) CHARACTER SET ascii NOT NULL,
            `shape` VARCHAR(10) NOT NULL,
            `logo` VARCHAR(255) NULL,
            `notice` VARCHAR(500) NULL,
            `notice_by` VARCHAR(80) NULL,
            `notice_at` INT UNSIGNED NULL,
            `marks` VARCHAR(255) NULL,
            `protect` INT UNSIGNED NULL,
            `ranks` TEXT NULL,
            `created` INT UNSIGNED NOT NULL,
            `edited` INT UNSIGNED NULL,
            `gone` INT UNSIGNED NULL,
            `removed` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `roster` MEDIUMTEXT NULL,
            PRIMARY KEY (`id`),
            KEY `removed` (`removed`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ slot is empty, or the type with Config.OnePerType, so the database refuses a second gang as well
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$members` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `slot` VARCHAR(20) NOT NULL DEFAULT '',
            `gang` INT UNSIGNED NOT NULL,
            `name` VARCHAR(80) NOT NULL,
            `sex` CHAR(1) NULL,
            `rank` VARCHAR(20) NOT NULL,
            `reserve` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `joined` INT UNSIGNED NOT NULL,
            `by_name` VARCHAR(80) NULL,
            `seen` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `character` (`identifier`, `slot`),
            KEY `gang` (`gang`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ wait is until when somebody can not join another gang, 0 is not at all
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$past` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `name` VARCHAR(80) NOT NULL,
            `joined` INT UNSIGNED NOT NULL,
            `left_at` INT UNSIGNED NOT NULL,
            `why` TINYINT UNSIGNED NOT NULL,
            `by_name` VARCHAR(80) NULL,
            `reason` VARCHAR(255) NULL,
            `wait` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`, `id`),
            KEY `wait` (`wait`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$history` (
            `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            `gang` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `what` TINYINT UNSIGNED NOT NULL,
            `council` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `actor` VARCHAR(64) NULL,
            `actor_name` VARCHAR(80) NULL,
            `target` VARCHAR(80) NULL,
            `before` VARCHAR(500) NULL,
            `after` VARCHAR(500) NULL,
            PRIMARY KEY (`id`),
            KEY `gang` (`gang`, `id`),
            KEY `council` (`council`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What a character got from a gang and has not given back
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$cards` (
            `identifier` VARCHAR(64) NOT NULL,
            `item` VARCHAR(60) NOT NULL,
            `count` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`identifier`, `item`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ a and b are the gangs, sa and sb their points. need is empty when only the time ends it, at is when it was over
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$stories` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `a` INT UNSIGNED NOT NULL,
            `b` INT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `sa` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `sb` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `name` VARCHAR(60) NOT NULL,
            `fights` SMALLINT UNSIGNED NOT NULL,
            `need` SMALLINT UNSIGNED NULL,
            `count` VARCHAR(255) NOT NULL,
            `place` VARCHAR(255) NOT NULL,
            `stake` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `from` INT UNSIGNED NOT NULL,
            `till` INT UNSIGNED NOT NULL,
            `paused` INT UNSIGNED NULL,
            `by_name` VARCHAR(80) NULL,
            `created` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Every change of the points. ref is the number a script gave it, so the same one never counts twice
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$points` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `story` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `sa` SMALLINT UNSIGNED NOT NULL,
            `sb` SMALLINT UNSIGNED NOT NULL,
            `council` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `by_name` VARCHAR(80) NULL,
            `ref` VARCHAR(80) NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`story`, `ref`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Vehicles of a gang. The garage keeps the vehicle itself. least is the rank from which on somebody may take it, people who else
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$cars` (
            `plate` VARCHAR(20) NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `given` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `by_name` VARCHAR(80) NULL,
            `least` VARCHAR(20) NULL,
            `people` TEXT NULL,
            `locked` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`plate`),
            KEY `gang` (`gang`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What happened to each of them, with its condition in percent
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$rides` (
            `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            `gang` INT UNSIGNED NOT NULL,
            `plate` VARCHAR(20) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `what` TINYINT UNSIGNED NOT NULL,
            `by_name` VARCHAR(80) NULL,
            `who` VARCHAR(80) NULL,
            `place` VARCHAR(80) NULL,
            `fuel` TINYINT UNSIGNED NULL,
            `engine` TINYINT UNSIGNED NULL,
            `body` TINYINT UNSIGNED NULL,
            PRIMARY KEY (`id`),
            KEY `car` (`gang`, `plate`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What a member took out of the vaults of the gang on one day, only with vaultLimit = true. day looks like 20261225
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$took` (
            `gang` INT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `day` INT UNSIGNED NOT NULL,
            `items` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `weapons` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `accounts` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`day`, `gang`, `identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What a gang has. kind 0 are its tickets, 1 items, 2 money and 3 weapons of the welfare store, 9 the level its welfare
    --@ reached in the round that name says
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$store` (
            `gang` INT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `name` VARCHAR(60) NOT NULL DEFAULT '',
            `count` BIGINT UNSIGNED NOT NULL,
            PRIMARY KEY (`gang`, `kind`, `name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Who signed for the welfare in which round, so the database refuses a second time as well. slot is as in the members, till is
    --@ when the round is over, 0 is never
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$claims` (
            `round` INT UNSIGNED NOT NULL,
            `slot` VARCHAR(20) NOT NULL DEFAULT '',
            `identifier` VARCHAR(64) NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `type` VARCHAR(20) NOT NULL,
            `name` VARCHAR(80) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `till` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`round`, `slot`, `identifier`),
            KEY `till` (`till`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Citizens with points. The board of the citizens has type * and their number here, the others the type and number of a gang
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$people` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(80) NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `identifier` (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ month looks like 202612, 0 is all of them together. group is a name of Config.Ranking.groups, empty is the sum. place is written
    --@ on the sum when the month is over
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$ranks` (
            `month` INT UNSIGNED NOT NULL,
            `type` VARCHAR(20) NOT NULL,
            `holder` INT UNSIGNED NOT NULL,
            `group` VARCHAR(20) NOT NULL DEFAULT '',
            `points` INT UNSIGNED NOT NULL DEFAULT 0,
            `at` INT UNSIGNED NOT NULL,
            `place` SMALLINT UNSIGNED NULL,
            PRIMARY KEY (`month`, `type`, `holder`, `group`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What everybody can read about them. what is 1 for points, 2 for a reset and 3 for new prizes, who is 0 for a script, 1 for the
    --@ council and 2 for an admin. holder 0 is everybody on the board of the type
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$ranklog` (
            `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            `type` VARCHAR(20) NOT NULL,
            `holder` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `month` INT UNSIGNED NOT NULL,
            `what` TINYINT UNSIGNED NOT NULL,
            `group` VARCHAR(20) NULL,
            `points` INT NOT NULL DEFAULT 0,
            `who` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `by_name` VARCHAR(80) NULL,
            `reason` VARCHAR(255) NULL,
            `ref` VARCHAR(80) NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`type`, `holder`, `ref`),
            KEY `type` (`type`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ The months that are over and whose prizes are given
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$months` (
            `month` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`month`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Prizes set in the game, they count instead of the ones of the config
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$prizes` (
            `type` VARCHAR(20) NOT NULL,
            `list` TEXT NOT NULL,
            PRIMARY KEY (`type`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What was won, a line for each thing. month 0 is one apart from the places. taken is empty while it waits, till 0 is no end
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$rewards` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `type` VARCHAR(20) NOT NULL,
            `holder` INT UNSIGNED NOT NULL,
            `month` INT UNSIGNED NOT NULL DEFAULT 0,
            `place` SMALLINT UNSIGNED NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `name` VARCHAR(60) NOT NULL,
            `count` INT UNSIGNED NOT NULL,
            `ammo` SMALLINT UNSIGNED NULL,
            `vehicle` VARCHAR(20) NULL,
            `garage` VARCHAR(60) NULL,
            `label` VARCHAR(80) NULL,
            `at` INT UNSIGNED NOT NULL,
            `till` INT UNSIGNED NOT NULL DEFAULT 0,
            `who` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `by_name` VARCHAR(80) NULL,
            `reason` VARCHAR(255) NULL,
            `taken` INT UNSIGNED NULL,
            `taken_by` VARCHAR(64) NULL,
            `taken_name` VARCHAR(80) NULL,
            PRIMARY KEY (`id`),
            KEY `type` (`type`, `id`),
            KEY `holder` (`type`, `holder`),
            KEY `taken` (`taken`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Tickets another resource took for something it sells, by the number it gave them. back is when they were returned
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$paid` (
            `ref` VARCHAR(80) NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `tickets` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `back` INT UNSIGNED NULL,
            PRIMARY KEY (`ref`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ field is name, tag, color, shape or logo. changed is when members changed it last, wanted what waits for the council and
    --@ price and pay_from what it cost when it was asked for
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$fields` (
            `gang` INT UNSIGNED NOT NULL,
            `field` VARCHAR(10) CHARACTER SET ascii NOT NULL,
            `changed` INT UNSIGNED NULL,
            `wanted` VARCHAR(255) NULL,
            `asked` INT UNSIGNED NULL,
            `asked_by` VARCHAR(64) NULL,
            `asked_name` VARCHAR(80) NULL,
            `price` BIGINT NULL,
            `pay_from` VARCHAR(20) CHARACTER SET ascii NULL,
            PRIMARY KEY (`gang`, `field`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ What a gang has to pay for a change it has already. A row is here for a moment, or until the bank answered
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$dues` (
            `ref` VARCHAR(80) NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `fields` VARCHAR(60) CHARACTER SET ascii NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`ref`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
    --@ Before 1.9.0 only logos had this, in a table of their own. It stays empty and can be deleted
    if MySQL.scalar.await("SELECT 1 FROM `information_schema`.`TABLES` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ?", { LOGOS }) then
        MySQL.transaction.await({
            { query = sql("INSERT IGNORE INTO `$fields` (`gang`, `field`, `changed`, `wanted`, `asked`, `asked_by`, `asked_name`) SELECT `gang`, 'logo', `changed`, `wanted`, `asked`, `asked_by`, `asked_name` FROM `$logos`"), values = {} },
            { query = sql("DELETE FROM `$logos`"), values = {} },
        })
    end
    --@ Every uploaded logo that is in the folder or the store
    MySQL.query.await(sql([[
        CREATE TABLE IF NOT EXISTS `$files` (
            `name` CHAR(12) CHARACTER SET ascii NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]))
end

--@ Follows Config.OnePerType after it was changed. Who is in two gangs already stays in both
function Config.DatabaseSlots(perType)
    MySQL.query.await(sql("UPDATE IGNORE `$members` m JOIN `$gangs` g ON g.`id` = m.`gang` SET m.`slot` = IF(?, g.`type`, '') WHERE m.`slot` <> IF(?, g.`type`, '')"), { perType, perType })
end

function Config.DatabaseLoad(now)
    return {
        gangs = MySQL.query.await(sql("SELECT * FROM `$gangs` WHERE `removed` = 0")) or {},
        members = MySQL.query.await(sql("SELECT `id`, `identifier`, `gang`, `name`, `sex`, `rank`, `reserve`, `joined`, `by_name`, `seen` FROM `$members`")) or {},
        waits = MySQL.query.await(sql("SELECT `identifier`, `gang`, `name`, `why`, `left_at`, `wait` FROM `$past` WHERE `wait` > ? ORDER BY `wait`"), { now }) or {},
    }
end

---@param gang table { type, name, tag, tier, most, color, shape, logo, created }
---@return integer|nil id
function Config.DatabaseAddGang(gang)
    return MySQL.insert.await(sql("INSERT INTO `$gangs` (`type`, `name`, `tag`, `tier`, `most`, `color`, `shape`, `logo`, `created`) VALUES (?, ?, ?, ?, NULLIF(?, 0), ?, ?, NULLIF(?, ''), ?)"), {
        gang.type, gang.name, gang.tag, gang.tier, gang.most or 0, gang.color, gang.shape, gang.logo or "", gang.created,
    })
end

--@ Only for a gang whose first member could not be saved
function Config.DatabaseUndoGang(id)
    MySQL.query.await(sql("DELETE FROM `$gangs` WHERE `id` = ?"), { id })
end

--@ The columns the server changes, so a wrong name can never reach a query
local COLUMNS <const> = {
    name = true, tag = true, tier = true, most = true, color = true, shape = true, logo = true, notice = true, notice_by = true,
    notice_at = true, marks = true, protect = true, ranks = true, edited = true,
}

---@return string query, table values
local function setGang(id, changes)
    local sets, values = {}, {}
    for i, change in ipairs(changes) do
        assert(COLUMNS[change[1]], change[1])
        if change[2] == nil then
            sets[i] = ("`%s` = NULL"):format(change[1])
        else
            sets[i] = ("`%s` = ?"):format(change[1])
            values[#values + 1] = change[2]
        end
    end
    values[#values + 1] = id
    return sql("UPDATE `$gangs` SET ") .. table.concat(sets, ", ") .. " WHERE `id` = ?", values
end

---@param changes table[] { { column, value }, ... }, value nil empties it
---@return boolean
function Config.DatabaseSetGang(id, changes)
    return MySQL.update.await(setGang(id, changes)) ~= nil
end

---@param member table { identifier, gang, name, sex, rankName, reserve, joined, by, seen }
---@param slot string
---@return integer|nil id nil when this character is in a gang already
function Config.DatabaseAddMember(member, slot)
    local id = MySQL.insert.await(sql("INSERT IGNORE INTO `$members` (`identifier`, `slot`, `gang`, `name`, `sex`, `rank`, `reserve`, `joined`, `by_name`, `seen`) VALUES (?, ?, ?, ?, NULLIF(?, ''), ?, ?, ?, NULLIF(?, ''), ?)"), {
        member.identifier, slot, member.gang, member.name, member.sex or "", member.rankName, member.reserve and 1 or 0, member.joined, member.by or "", member.seen,
    })
    return id and id > 0 and id or nil
end

function Config.DatabaseSetMember(id, rankName, reserve)
    return MySQL.update.await(sql("UPDATE `$members` SET `rank` = ?, `reserve` = ? WHERE `id` = ?"), { rankName, reserve and 1 or 0, id }) ~= nil
end

--@ The old leader and the new one change together or not at all
function Config.DatabaseSetLeader(oldId, oldRank, newId, newRank)
    local queries = { { query = sql("UPDATE `$members` SET `rank` = ?, `reserve` = 0 WHERE `id` = ?"), values = { newRank, newId } } }
    if oldId then
        queries[2] = { query = sql("UPDATE `$members` SET `rank` = ? WHERE `id` = ?"), values = { oldRank, oldId } }
    end
    return MySQL.transaction.await(queries) == true
end

function Config.DatabaseMemberName(id, name, sex)
    MySQL.update(sql("UPDATE `$members` SET `name` = ?, `sex` = NULLIF(?, '') WHERE `id` = ?"), { name, sex or "", id })
end

--@ When many members were here last, in one query. Nothing waits for it, it also runs while the server stops
function Config.DatabaseSeen(ids, now)
    MySQL.update(sql("UPDATE `$members` SET `seen` = ? WHERE `id` IN (?)"), { now, ids })
end

---@param past table { at, why, by, reason, wait }
function Config.DatabaseTakeMember(member, past)
    return MySQL.transaction.await({
        { query = sql("DELETE FROM `$members` WHERE `id` = ?"), values = { member.id } },
        {
            query = sql("INSERT INTO `$past` (`identifier`, `gang`, `name`, `joined`, `left_at`, `why`, `by_name`, `reason`, `wait`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"),
            values = { member.identifier, member.gang, member.name, member.joined, past.at, past.why, past.by or "", past.reason or "", past.wait or 0 },
        },
    }) == true
end

--@ roster is text, it brings the members back when the council restores the gang
function Config.DatabaseDisband(id, now, roster, why, by, wait)
    return MySQL.transaction.await({
        { query = sql("UPDATE `$gangs` SET `gone` = ?, `roster` = ? WHERE `id` = ?"), values = { now, roster, id } },
        {
            query = sql([[INSERT INTO `$past` (`identifier`, `gang`, `name`, `joined`, `left_at`, `why`, `by_name`, `reason`, `wait`)
                SELECT `identifier`, `gang`, `name`, `joined`, ?, ?, ?, '', ? FROM `$members` WHERE `gang` = ?]]),
            values = { now, why, by or "", wait or 0, id },
        },
        { query = sql("DELETE FROM `$members` WHERE `gang` = ?"), values = { id } },
    }) == true
end

--@ Members who are in another gang by now are skipped by the database as well
---@param back table[] { { member, slot }, ... } the first one is the leader
---@return table[] rows of the members who are back
function Config.DatabaseRestore(id, gone, back)
    local queries = { { query = sql("UPDATE `$gangs` SET `gone` = NULL, `roster` = NULL WHERE `id` = ?"), values = { id } } }
    for _, entry in ipairs(back) do
        local m = entry[1]
        queries[#queries + 1] = {
            query = sql("INSERT IGNORE INTO `$members` (`identifier`, `slot`, `gang`, `name`, `rank`, `reserve`, `joined`, `by_name`, `seen`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"),
            values = { m.identifier, entry[2], id, m.name, m.rankName, m.reserve and 1 or 0, m.joined, m.by or "", m.seen or 0 },
        }
        queries[#queries + 1] = {
            query = sql("DELETE FROM `$past` WHERE `identifier` = ? AND `gang` = ? AND `left_at` = ?"),
            values = { m.identifier, id, gone },
        }
    end
    if MySQL.transaction.await(queries) ~= true then
        return nil
    end
    return MySQL.query.await(sql("SELECT `id`, `identifier`, `gang`, `name`, `sex`, `rank`, `reserve`, `joined`, `by_name`, `seen` FROM `$members` WHERE `gang` = ?"), { id })
end

--@ An uploaded logo goes with it, one from a link or the folder of the config stays for the past of players
function Config.DatabaseRemoveGang(id)
    return MySQL.transaction.await({
        { query = sql("UPDATE `$gangs` SET `removed` = 1, `roster` = NULL, `logo` = IF(`logo` LIKE '/%', NULL, `logo`) WHERE `id` = ?"), values = { id } },
        { query = sql("DELETE FROM `$fields` WHERE `gang` = ?"), values = { id } },
        { query = sql("DELETE FROM `$dues` WHERE `gang` = ?"), values = { id } },
    }) == true
end

---@return table[] rows { gang, field, changed, wanted, asked, asked_by, asked_name, price, pay_from }
function Config.DatabaseLoadFields()
    return MySQL.query.await(sql("SELECT `gang`, `field`, `changed`, `wanted`, `asked`, `asked_by`, `asked_name`, `price`, `pay_from` FROM `$fields`")) or {}
end

--@ All of it or nothing
---@param changes table[] As for DatabaseSetGang
---@param states table<string, table> { [field] = { changed, wanted, asked, by, name, price, from } }
---@param due table|nil { ref, gang, amount, fields, at } The gang still has to pay this
---@param over string|nil The ref of a payment that does not happen
---@return boolean
function Config.DatabaseSetFields(id, changes, states, due, over)
    local queries = {}
    if #changes > 0 then
        local query, values = setGang(id, changes)
        queries[1] = { query = query, values = values }
    end
    for field, entry in pairs(states) do
        queries[#queries + 1] = {
            query = sql([[INSERT INTO `$fields` (`gang`, `field`, `changed`, `wanted`, `asked`, `asked_by`, `asked_name`, `price`, `pay_from`)
                VALUES (?, ?, NULLIF(?, 0), NULLIF(?, ''), NULLIF(?, 0), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, -1), NULLIF(?, ''))
                ON DUPLICATE KEY UPDATE `changed` = VALUES(`changed`), `wanted` = VALUES(`wanted`), `asked` = VALUES(`asked`), `asked_by` = VALUES(`asked_by`), `asked_name` = VALUES(`asked_name`), `price` = VALUES(`price`), `pay_from` = VALUES(`pay_from`)]]),
            values = { id, field, entry.changed or 0, entry.wanted or "", entry.asked or 0, entry.by or "", entry.name or "", entry.price or -1, entry.from or "" },
        }
    end
    if due then
        queries[#queries + 1] = { query = sql("INSERT INTO `$dues` (`ref`, `gang`, `amount`, `fields`, `at`) VALUES (?, ?, ?, ?, ?)"), values = { due.ref, due.gang, due.amount, due.fields, due.at } }
    end
    if over then
        queries[#queries + 1] = { query = sql("DELETE FROM `$dues` WHERE `ref` = ?"), values = { over } }
    end
    return MySQL.transaction.await(queries) == true
end

---@return table[] rows { ref, gang, amount, fields, at }
function Config.DatabaseLoadDues()
    return MySQL.query.await(sql("SELECT `ref`, `gang`, `amount`, `fields`, `at` FROM `$dues`")) or {}
end

function Config.DatabaseDropDue(ref)
    MySQL.query.await(sql("DELETE FROM `$dues` WHERE `ref` = ?"), { ref })
end

--@ Written down before the file is saved, so one that is left over is found again
---@return boolean
function Config.DatabaseAddLogoFile(name, gang, now)
    return MySQL.query.await(sql("INSERT INTO `$files` (`name`, `gang`, `at`) VALUES (?, ?, ?)"), { name, gang, now }) ~= nil
end

--@ Files that are neither the logo of a gang nor waiting for the council. A gang that can come back still has its logo
---@return string[] names
function Config.DatabaseLooseLogos(limit)
    local rows = MySQL.query.await(sql([[SELECT f.`name` FROM `$files` f
        LEFT JOIN `$gangs` g ON g.`id` = f.`gang` AND g.`logo` = CONCAT('/', f.`name`)
        LEFT JOIN `$fields` l ON l.`gang` = f.`gang` AND l.`field` = 'logo' AND l.`wanted` = CONCAT('/', f.`name`)
        WHERE g.`id` IS NULL AND l.`gang` IS NULL ORDER BY f.`at` LIMIT ?]]), { limit }) or {}
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = row.name
    end
    return out
end

function Config.DatabaseDropLogoFile(name)
    MySQL.query.await(sql("DELETE FROM `$files` WHERE `name` = ?"), { name })
end

function Config.DatabaseClearWait(identifier, now)
    return MySQL.update.await(sql("UPDATE `$past` SET `wait` = 0 WHERE `identifier` = ? AND `wait` > ?"), { identifier, now }) ~= nil
end

--@ council is 1 for what the council did and 2 for the same deed in the history of the second gang, so its log has it once
---@param entry table { gang, at, what, council, actor, actorName, target, before, after }
function Config.DatabaseWrite(entry)
    MySQL.insert(sql("INSERT INTO `$history` (`gang`, `at`, `what`, `council`, `actor`, `actor_name`, `target`, `before`, `after`) VALUES (?, ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))"), {
        entry.gang, entry.at, entry.what, entry.council or 0, entry.actor or "", entry.actorName or "", entry.target or "", entry.before or "", entry.after or "",
    })
end

--@ One page, the newest first. gang nil is everything the council did
---@param whats integer[] What the filter lets through
---@param before integer|nil Only what is older than this number
function Config.DatabaseHistory(gang, whats, before, limit)
    local where, values = "h.`council` = 1", {}
    if gang then
        where, values = "h.`gang` = ?", { gang }
    end
    where = where .. " AND h.`what` IN (?)"
    values[#values + 1] = whats
    if before then
        where = where .. " AND h.`id` < ?"
        values[#values + 1] = before
    end
    values[#values + 1] = limit
    return MySQL.query.await(sql("SELECT h.`id`, h.`at`, h.`what`, h.`council`, h.`actor_name`, h.`target`, h.`before`, h.`after`, g.`tag`, g.`name` AS gang_name FROM `$history` h LEFT JOIN `$gangs` g ON g.`id` = h.`gang` WHERE ")
        .. where .. " ORDER BY h.`id` DESC LIMIT ?", values) or {}
end

--@ The gangs somebody was in before, the last one first
function Config.DatabasePast(identifier, limit)
    return MySQL.query.await(sql([[SELECT p.`gang`, p.`joined`, p.`left_at`, p.`why`, p.`by_name`, p.`reason`, g.`type`, g.`name`, g.`tag`, g.`color`, g.`shape`, g.`logo`
        FROM `$past` p JOIN `$gangs` g ON g.`id` = p.`gang` WHERE p.`identifier` = ? ORDER BY p.`id` DESC LIMIT ?]]), { identifier, limit }) or {}
end

--@ Everybody with a job of the council, also while they are away
function Config.DatabaseWorkers(jobs, limit)
    return MySQL.query.await(sql("SELECT `identifier`, `firstname`, `lastname`, `job`, `job_grade` FROM `$users` WHERE `job` IN (?) ORDER BY `job_grade` DESC LIMIT ?"), { jobs, limit }) or {}
end

--@ The last thing each of them did for the council
function Config.DatabaseLastDone(identifiers)
    if #identifiers == 0 then
        return {}
    end
    return MySQL.query.await(sql([[SELECT h.`actor`, h.`at`, h.`what`, h.`target`, h.`before`, h.`after`, g.`tag` FROM `$history` h
        JOIN (SELECT MAX(`id`) AS id FROM `$history` WHERE `council` = 1 AND `actor` IN (?) GROUP BY `actor`) last ON last.id = h.`id`
        LEFT JOIN `$gangs` g ON g.`id` = h.`gang`]]), { identifiers }) or {}
end

--@ The name of a character who is away
function Config.DatabaseName(identifier)
    local row = MySQL.single.await(sql("SELECT `firstname`, `lastname`, `sex` FROM `$users` WHERE `identifier` = ?"), { identifier })
    if not row then
        return nil
    end
    local name = ("%s %s"):format(row.firstname or "", row.lastname or ""):gsub("^%s+", ""):gsub("%s+$", "")
    return name, row.sex
end

--@ Deletes old history bit by bit
---@return integer rows
function Config.DatabaseCleanHistory(council, before, limit)
    return MySQL.update.await(sql("DELETE FROM `$history` WHERE `council` ") .. (council and "> 0" or "= 0") .. " AND `at` < ? LIMIT ?", { before, limit }) or 0
end

function Config.DatabaseLoadCars()
    return MySQL.query.await(sql("SELECT `plate`, `gang`, `given`, `by_name`, `least`, `people`, `locked` FROM `$cars`")) or {}
end

--@ A new one, also when the same vehicle was in a gang before
---@param car table { plate, gang, given, by }
function Config.DatabaseAddCar(car)
    MySQL.query(sql("REPLACE INTO `$cars` (`plate`, `gang`, `given`, `by_name`) VALUES (?, ?, ?, NULLIF(?, ''))"), { car.plate, car.gang, car.given and 1 or 0, car.by or "" })
end

---@param people string|nil
---@return boolean
function Config.DatabaseSetCar(plate, least, people, locked)
    return MySQL.update.await(sql("UPDATE `$cars` SET `least` = NULLIF(?, ''), `people` = NULLIF(?, ''), `locked` = ? WHERE `plate` = ?"), { least or "", people or "", locked and 1 or 0, plate }) ~= nil
end

function Config.DatabaseDropCar(plate, gang)
    MySQL.query(sql("DELETE FROM `$cars` WHERE `plate` = ? AND `gang` = ?"), { plate, gang })
end

function Config.DatabaseDropCars(gang)
    MySQL.query(sql("DELETE FROM `$cars` WHERE `gang` = ?"), { gang })
end

---@param ride table { gang, plate, at, what, by, who, place, fuel, engine, body }
function Config.DatabaseRide(ride)
    local function percent(value)
        return math.max(-1, math.min(100, math.floor(tonumber(value) or -1)))
    end
    MySQL.insert(sql([[INSERT INTO `$rides` (`gang`, `plate`, `at`, `what`, `by_name`, `who`, `place`, `fuel`, `engine`, `body`)
        VALUES (?, ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, -1), NULLIF(?, -1), NULLIF(?, -1))]]), {
        ride.gang, ride.plate, ride.at, ride.what, ride.by or "", ride.who or "", ride.place or "", percent(ride.fuel), percent(ride.engine), percent(ride.body),
    })
end

--@ One page of the history of a vehicle, the newest first
---@param before integer|nil Only what is older than this number
function Config.DatabaseRides(gang, plate, before, limit)
    return MySQL.query.await(sql("SELECT `id`, `at`, `what`, `by_name`, `who`, `place`, `fuel`, `engine`, `body` FROM `$rides` WHERE `gang` = ? AND `plate` = ? AND (? = 0 OR `id` < ?) ORDER BY `id` DESC LIMIT ?"), {
        gang, plate, before or 0, before or 0, limit,
    }) or {}
end

---@return integer rows
function Config.DatabaseCleanRides(before, limit)
    return MySQL.update.await(sql("DELETE FROM `$rides` WHERE `at` < ? LIMIT ?"), { before, limit }) or 0
end

function Config.DatabaseLoadTook(day)
    return MySQL.query.await(sql("SELECT `gang`, `identifier`, `items`, `weapons`, `accounts` FROM `$took` WHERE `day` = ?"), { day }) or {}
end

--@ The whole of the day until now. Two at once can arrive in the wrong order, the higher one stays
---@param entry table { items, weapons, accounts }
function Config.DatabaseTook(gang, identifier, day, entry)
    MySQL.query(sql([[INSERT INTO `$took` (`gang`, `identifier`, `day`, `items`, `weapons`, `accounts`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE
        `items` = GREATEST(`items`, VALUES(`items`)), `weapons` = GREATEST(`weapons`, VALUES(`weapons`)), `accounts` = GREATEST(`accounts`, VALUES(`accounts`))]]), {
        gang, identifier, day, entry.items, entry.weapons, entry.accounts,
    })
end

function Config.DatabaseDropTook(gang)
    MySQL.query(sql("DELETE FROM `$took` WHERE `gang` = ?"), { gang })
end

--@ Every day before this one
function Config.DatabaseCleanTook(day)
    MySQL.query(sql("DELETE FROM `$took` WHERE `day` < ?"), { day })
end

---@return table[] rows { gang, kind, name, count }
function Config.DatabaseLoadStore()
    return MySQL.query.await(sql("SELECT `gang`, `kind`, `name`, `count` FROM `$store`")) or {}
end

--@ The rounds that still run, the first who signed first
function Config.DatabaseLoadClaims(now)
    return MySQL.query.await(sql("SELECT `round`, `identifier`, `gang`, `type`, `name`, `at`, `till` FROM `$claims` WHERE `till` = 0 OR `till` > ? ORDER BY `at`"), { now }) or {}
end

--@ How many there are now, all of them or nothing. With claim a signature is saved with them, which fails when there is one already
---@param lines table[] { { kind, name, count }, ... } count false takes the line away
---@param claim table|nil { round, slot, identifier, gang, type, name, at, till }
---@param paid table|nil { ref, tickets, at, back } what another resource sold, or with back that it returns the tickets
---@return boolean
function Config.DatabaseStore(gang, lines, claim, paid)
    local queries = {}
    if claim then
        queries[1] = {
            query = sql("INSERT INTO `$claims` (`round`, `slot`, `identifier`, `gang`, `type`, `name`, `at`, `till`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"),
            values = { claim.round, claim.slot, claim.identifier, claim.gang, claim.type, claim.name, claim.at, claim.till },
        }
    end
    if paid and paid.back then
        queries[#queries + 1] = { query = sql("UPDATE `$paid` SET `back` = ? WHERE `ref` = ?"), values = { paid.back, paid.ref } }
    elseif paid then
        queries[#queries + 1] = {
            query = sql("INSERT INTO `$paid` (`ref`, `gang`, `tickets`, `at`) VALUES (?, ?, ?, ?)"),
            values = { paid.ref, gang, paid.tickets, paid.at },
        }
    end
    for _, line in ipairs(lines) do
        if line[3] then
            queries[#queries + 1] = {
                query = sql("INSERT INTO `$store` (`gang`, `kind`, `name`, `count`) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `count` = VALUES(`count`)"),
                values = { gang, line[1], line[2], line[3] },
            }
        else
            queries[#queries + 1] = { query = sql("DELETE FROM `$store` WHERE `gang` = ? AND `kind` = ? AND `name` = ?"), values = { gang, line[1], line[2] } }
        end
    end
    return #queries == 0 or MySQL.transaction.await(queries) == true
end

function Config.DatabaseDropStore(gang)
    MySQL.query(sql("DELETE FROM `$store` WHERE `gang` = ?"), { gang })
end

--@ Rounds that are over
function Config.DatabaseCleanClaims(now)
    MySQL.query(sql("DELETE FROM `$claims` WHERE `till` > 0 AND `till` <= ?"), { now })
end

---@return table<string, integer>
function Config.DatabaseCards(identifier)
    local out = {}
    for _, row in ipairs(MySQL.query.await(sql("SELECT `item`, `count` FROM `$cards` WHERE `identifier` = ?"), { identifier }) or {}) do
        out[row.item] = row.count
    end
    return out
end

function Config.DatabaseSetCard(identifier, item, count)
    if count > 0 then
        MySQL.query.await(sql("INSERT INTO `$cards` (`identifier`, `item`, `count`) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE `count` = VALUES(`count`)"), { identifier, item, count })
    else
        MySQL.query.await(sql("DELETE FROM `$cards` WHERE `identifier` = ? AND `item` = ?"), { identifier, item })
    end
end

local COLUMNS_STORY <const> = {
    state = true, sa = true, sb = true, name = true, fights = true, need = true, count = true, place = true, stake = true, from = true, till = true, paused = true, at = true,
}
local STORY <const> = "`id`, `a`, `b`, `state`, `sa`, `sb`, `name`, `fights`, `need`, `count`, `place`, `stake`, `from`, `till`, `paused`, `by_name`, `created`, `at`"

--@ Open stories whole, the others only with what the win rate needs, and the gangs that are gone for good but fought in one
function Config.DatabaseLoadStories()
    return {
        open = MySQL.query.await(sql("SELECT " .. STORY .. " FROM `$stories` WHERE `state` < 4")) or {},
        over = MySQL.query.await(sql("SELECT `id`, `a`, `b`, `state`, `sa`, `sb`, `need`, `at` FROM `$stories` WHERE `state` > 3 ORDER BY `at`, `id`")) or {},
        gone = MySQL.query.await(sql([[SELECT `id`, `type`, `name`, `tag`, `tier`, `color`, `shape`, `logo` FROM `$gangs`
            WHERE `removed` = 1 AND `id` IN (SELECT `a` FROM `$stories` UNION SELECT `b` FROM `$stories`)]])) or {},
    }
end

---@param ids integer[]
function Config.DatabaseStories(ids)
    if #ids == 0 then
        return {}
    end
    return MySQL.query.await(sql("SELECT " .. STORY .. " FROM `$stories` WHERE `id` IN (?)"), { ids }) or {}
end

---@param story table { a, b, state, name, fights, need, count, place, stake, from, till, by, created }
---@return integer|nil id
function Config.DatabaseAddStory(story)
    return MySQL.insert.await(sql([[INSERT INTO `$stories` (`a`, `b`, `state`, `name`, `fights`, `need`, `count`, `place`, `stake`, `from`, `till`, `by_name`, `created`)
        VALUES (?, ?, ?, ?, ?, NULLIF(?, 0), ?, ?, ?, ?, ?, NULLIF(?, ''), ?)]]), {
        story.a, story.b, story.state, story.name, story.fights, story.need or 0, story.count, story.place, story.stake, story.from, story.till, story.by or "", story.created,
    })
end

local function storyChanges(id, changes)
    local sets, values = {}, {}
    for key, value in pairs(changes) do
        assert(COLUMNS_STORY[key], key)
        sets[#sets + 1] = ("`%s` = %s"):format(key, value == false and "NULL" or "?")
        if value ~= false then
            values[#values + 1] = value
        end
    end
    values[#values + 1] = id
    return sql("UPDATE `$stories` SET ") .. table.concat(sets, ", ") .. " WHERE `id` = ?", values
end

---@param changes table { [column] = value }, false empties it
---@return boolean
function Config.DatabaseSetStory(id, changes)
    local query, values = storyChanges(id, changes)
    return MySQL.update.await(query, values) ~= nil
end

--@ The points and who set them are saved together or not at all
---@param entry table { at, sa, sb, council, by, ref }
---@param changes table As in DatabaseSetStory
---@return boolean
function Config.DatabaseScore(id, entry, changes)
    local query, values = storyChanges(id, changes)
    return MySQL.transaction.await({
        {
            query = sql("INSERT INTO `$points` (`story`, `at`, `sa`, `sb`, `council`, `by_name`, `ref`) VALUES (?, ?, ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''))"),
            values = { id, entry.at, entry.sa, entry.sb, entry.council and 1 or 0, entry.by or "", entry.ref or "" },
        },
        { query = query, values = values },
    }) == true
end

---@return boolean counted Whether points with this number of a script are in already
function Config.DatabaseScored(id, ref)
    return MySQL.single.await(sql("SELECT `id` FROM `$points` WHERE `story` = ? AND `ref` = ?"), { id, ref }) ~= nil
end

--@ The last changes of the points, the newest first
function Config.DatabasePoints(id, limit)
    return MySQL.query.await(sql("SELECT `at`, `sa`, `sb`, `council`, `by_name` FROM `$points` WHERE `story` = ? ORDER BY `id` DESC LIMIT ?"), { id, limit }) or {}
end

---@return table|nil paid { gang, tickets, back } What was paid under this number
function Config.DatabasePaid(ref)
    return MySQL.single.await(sql("SELECT `gang`, `tickets`, `back` FROM `$paid` WHERE `ref` = ?"), { ref })
end

function Config.DatabaseCleanPaid(before)
    MySQL.query(sql("DELETE FROM `$paid` WHERE `at` < ?"), { before })
end

---@return table[] rows { id, identifier, name }
function Config.DatabaseLoadPeople()
    return MySQL.query.await(sql("SELECT `id`, `identifier`, `name` FROM `$people`")) or {}
end

---@return integer|nil id
function Config.DatabaseAddPerson(identifier, name)
    return MySQL.insert.await(sql("INSERT INTO `$people` (`identifier`, `name`) VALUES (?, ?)"), { identifier, name })
end

function Config.DatabasePersonName(id, name)
    MySQL.update(sql("UPDATE `$people` SET `name` = ? WHERE `id` = ?"), { name, id })
end

--@ The points of this month and of all months together, also of gangs that are disbanded
---@return table[] rows { month, type, holder, group, points, at }
function Config.DatabaseLoadRanks(month)
    return MySQL.query.await(sql("SELECT `month`, `type`, `holder`, `group`, `points`, `at` FROM `$ranks` WHERE `month` IN (0, ?) AND `points` > 0"), { month }) or {}
end

--@ Months before this one that nobody closed yet, the oldest first. More than one after a long pause
---@return integer[]
function Config.DatabaseOpenMonths(month)
    local out = {}
    for i, row in ipairs(MySQL.query.await(sql("SELECT DISTINCT `month` FROM `$ranks` WHERE `month` > 0 AND `month` < ? AND `month` NOT IN (SELECT `month` FROM `$months`) ORDER BY `month`"), { month }) or {}) do
        out[i] = row.month
    end
    return out
end

--@ The newest first
---@return integer[]
function Config.DatabaseMonths(limit)
    local out = {}
    for i, row in ipairs(MySQL.query.await(sql("SELECT `month` FROM `$months` ORDER BY `month` DESC LIMIT ?"), { limit }) or {}) do
        out[i] = row.month
    end
    return out
end

--@ The sums of a month that is over
---@return table[] rows { type, holder, points, at }
function Config.DatabaseRankSums(month)
    return MySQL.query.await(sql("SELECT `type`, `holder`, `points`, `at` FROM `$ranks` WHERE `month` = ? AND `group` = '' AND `points` > 0"), { month }) or {}
end

--@ Everybody with a place in a month that was closed, also gangs that are gone for good
---@return table[] rows { holder, group, points, at, place, name, tag, color, shape, logo }
function Config.DatabaseRankMonth(type, month)
    return MySQL.query.await(sql([[SELECT r.`holder`, r.`group`, r.`points`, r.`at`, t.`place`, IFNULL(p.`name`, g.`name`) AS `name`, g.`tag`, g.`color`, g.`shape`, g.`logo`
        FROM `$ranks` t JOIN `$ranks` r ON r.`month` = t.`month` AND r.`type` = t.`type` AND r.`holder` = t.`holder`
        LEFT JOIN `$gangs` g ON t.`type` <> '*' AND g.`id` = t.`holder` LEFT JOIN `$people` p ON t.`type` = '*' AND p.`id` = t.`holder`
        WHERE t.`month` = ? AND t.`type` = ? AND t.`group` = '' AND t.`place` IS NOT NULL AND r.`points` > 0]]), { month, type }) or {}
end

local function rankLog(entry)
    return {
        query = sql([[INSERT INTO `$ranklog` (`type`, `holder`, `at`, `month`, `what`, `group`, `points`, `who`, `by_name`, `reason`, `ref`)
            VALUES (?, ?, ?, ?, ?, NULLIF(?, ''), ?, ?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''))]]),
        values = { entry.type, entry.holder, entry.at, entry.month, entry.what, entry.group or "", entry.points or 0, entry.who, entry.by or "", entry.reason or "", entry.ref or "" },
    }
end

--@ The new points and their line in the log together or not at all. A ref that is there already for this holder makes it fail
---@param entry table { type, holder, at, month, what, group, points, who, by, reason, ref }
---@param lines table[] { { month, group, points }, ... } how many there are now
---@return boolean
function Config.DatabaseRank(entry, lines)
    local queries = { rankLog(entry) }
    for _, line in ipairs(lines) do
        queries[#queries + 1] = {
            query = sql("INSERT INTO `$ranks` (`month`, `type`, `holder`, `group`, `points`, `at`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `points` = VALUES(`points`), `at` = VALUES(`at`)"),
            values = { line[1], entry.type, entry.holder, line[2], line[3], entry.at },
        }
    end
    return MySQL.transaction.await(queries) == true
end

--@ Points back to zero: of a type or one holder of it, of one group or all
---@param entry table As in DatabaseRank. holder 0 is the whole type, without a group it is every group
---@return boolean
function Config.DatabaseRankReset(entry)
    local where, values = "r.`month` = ? AND r.`type` = ?", { entry.month, entry.type }
    if entry.holder > 0 then
        where = where .. " AND r.`holder` = ?"
        values[3] = entry.holder
    end
    local queries = { rankLog(entry) }
    if entry.group then
        queries[2] = {
            query = sql([[UPDATE `$ranks` t JOIN `$ranks` r ON r.`month` = t.`month` AND r.`type` = t.`type` AND r.`holder` = t.`holder`
                SET t.`points` = IF(t.`points` > r.`points`, t.`points` - r.`points`, 0) WHERE t.`group` = '' AND r.`group` = ? AND ]]) .. where,
            values = { entry.group, table.unpack(values) },
        }
        where = where .. " AND r.`group` = ?"
        values[#values + 1] = entry.group
    end
    queries[#queries + 1] = { query = sql("UPDATE `$ranks` r SET r.`points` = 0 WHERE ") .. where, values = values }
    return MySQL.transaction.await(queries) == true
end

---@return boolean counted Whether points with this number are in already
function Config.DatabaseRanked(type, holder, ref)
    return MySQL.single.await(sql("SELECT `id` FROM `$ranklog` WHERE `type` = ? AND `holder` = ? AND `ref` = ?"), { type, holder, ref }) ~= nil
end

--@ One page of the log, the newest first
---@param before integer|nil Only what is older than this number
function Config.DatabaseRankLog(type, before, limit)
    return MySQL.query.await(sql([[SELECT l.`id`, l.`holder`, l.`at`, l.`month`, l.`what`, l.`group`, l.`points`, l.`who`, l.`by_name`, l.`reason`, IFNULL(p.`name`, g.`name`) AS `name`, g.`tag`, g.`color`, g.`shape`
        FROM `$ranklog` l LEFT JOIN `$gangs` g ON l.`type` <> '*' AND g.`id` = l.`holder` LEFT JOIN `$people` p ON l.`type` = '*' AND p.`id` = l.`holder`
        WHERE l.`type` = ? AND (? = 0 OR l.`id` < ?) ORDER BY l.`id` DESC LIMIT ?]]), { type, before or 0, before or 0, limit }) or {}
end

---@return integer rows
function Config.DatabaseCleanRankLog(before, limit)
    return MySQL.update.await(sql("DELETE FROM `$ranklog` WHERE `at` < ? LIMIT ?"), { before, limit }) or 0
end

---@param entry table A line of the log
---@param list string|nil Text for DatabaseLoadPrizes, nil goes back to the config
---@return boolean
function Config.DatabaseSetPrizes(entry, list)
    return MySQL.transaction.await({
        rankLog(entry),
        list and { query = sql("REPLACE INTO `$prizes` (`type`, `list`) VALUES (?, ?)"), values = { entry.type, list } }
            or { query = sql("DELETE FROM `$prizes` WHERE `type` = ?"), values = { entry.type } },
    }) == true
end

---@return table[] rows { type, list }
function Config.DatabaseLoadPrizes()
    return MySQL.query.await(sql("SELECT `type`, `list` FROM `$prizes`")) or {}
end

local function rewardQuery(reward)
    return {
        query = sql([[INSERT INTO `$rewards` (`type`, `holder`, `month`, `place`, `kind`, `name`, `count`, `ammo`, `vehicle`, `garage`, `label`, `at`, `till`, `who`, `by_name`, `reason`)
            VALUES (?, ?, ?, NULLIF(?, 0), ?, ?, ?, NULLIF(?, 0), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), ?, ?, ?, NULLIF(?, ''), NULLIF(?, ''))]]),
        values = {
            reward.type, reward.holder, reward.month or 0, reward.place or 0, reward.kind, reward.name, reward.count, reward.ammo or 0, reward.vehicle or "", reward.garage or "",
            reward.label or "", reward.at, reward.till or 0, reward.who or 0, reward.by or "", reward.reason or "",
        },
    }
end

--@ A month is over: its places and what they won, once and together
---@param places table[] { { type, holder, place }, ... }
---@param rewards table[] { type, holder, month, place, kind, name, count, ammo, vehicle, garage, label, at, till }
---@return boolean
function Config.DatabaseCloseMonth(month, now, places, rewards)
    local queries = { { query = sql("INSERT INTO `$months` (`month`, `at`) VALUES (?, ?)"), values = { month, now } } }
    for _, entry in ipairs(places) do
        queries[#queries + 1] = { query = sql("UPDATE `$ranks` SET `place` = ? WHERE `month` = ? AND `type` = ? AND `holder` = ? AND `group` = ''"), values = { entry[3], month, entry[1], entry[2] } }
    end
    for _, reward in ipairs(rewards) do
        queries[#queries + 1] = rewardQuery(reward)
    end
    return MySQL.transaction.await(queries) == true
end

---@return boolean
function Config.DatabaseAddRewards(rewards)
    local queries = {}
    for i, reward in ipairs(rewards) do
        queries[i] = rewardQuery(reward)
    end
    return MySQL.transaction.await(queries) == true
end

local REWARD <const> = "w.`id`, w.`type`, w.`holder`, w.`month`, w.`place`, w.`kind`, w.`name`, w.`count`, w.`ammo`, w.`vehicle`, w.`garage`, w.`label`, w.`at`, w.`till`, w.`who`, w.`by_name`, w.`reason`, w.`taken`, w.`taken_name`"

--@ What nobody took yet and still can
function Config.DatabaseLoadRewards(now)
    return MySQL.query.await(sql("SELECT " .. REWARD .. " FROM `$rewards` w WHERE w.`taken` IS NULL AND (w.`till` = 0 OR w.`till` > ?) ORDER BY w.`id`"), { now }) or {}
end

--@ One page of everything a type won, the newest first
---@param before integer|nil Only what is older than this number
function Config.DatabaseRewards(type, before, limit)
    return MySQL.query.await(sql("SELECT " .. REWARD .. [[, IFNULL(p.`name`, g.`name`) AS winner, g.`tag`, g.`color`, g.`shape`
        FROM `$rewards` w LEFT JOIN `$gangs` g ON w.`type` <> '*' AND g.`id` = w.`holder` LEFT JOIN `$people` p ON w.`type` = '*' AND p.`id` = w.`holder` WHERE w.`type` = ? AND (? = 0 OR w.`id` < ?) ORDER BY w.`id` DESC LIMIT ?]]), { type, before or 0, before or 0, limit }) or {}
end

--@ How much the council gave one holder apart from the places since then
---@return table[] rows { kind, count }
function Config.DatabaseGiven(type, holder, since)
    return MySQL.query.await(sql("SELECT `kind`, SUM(`count`) AS `count` FROM `$rewards` WHERE `type` = ? AND `holder` = ? AND `month` = 0 AND `who` = 1 AND `at` >= ? GROUP BY `kind`"), { type, holder, since }) or {}
end

---@param again boolean|nil It may stand there as taken already, although nobody got it
---@return boolean taken false when somebody else was first
function Config.DatabaseTakeReward(id, now, identifier, name, again)
    return MySQL.update.await(sql("UPDATE `$rewards` SET `taken` = ?, `taken_by` = ?, `taken_name` = ? WHERE `id` = ? AND (? = 1 OR `taken` IS NULL)"), { now, identifier, name, id, again and 1 or 0 }) == 1
end

--@ It could not be handed over and waits again
---@return boolean
function Config.DatabaseLeaveReward(id)
    return MySQL.update.await(sql("UPDATE `$rewards` SET `taken` = NULL, `taken_by` = NULL, `taken_name` = NULL WHERE `id` = ?"), { id }) == 1
end
