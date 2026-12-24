--@ Every database call of raven_banking goes through this file. Change a query here to use other tables or columns.
--@ Steps that belong together are one transaction: either all of it is written or nothing
local ACCOUNTS <const> = "raven_banking_accounts"
local PEOPLE <const> = "raven_banking_people"
local MOVES <const> = "raven_banking_moves"
local HISTORY <const> = "raven_banking_history"
local PLACES <const> = "raven_banking_places"

--@ Where the framework keeps its characters, the marks of raven_banking are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_banking"

local M <const> = BankMove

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
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PLACES))
end

--@ The highest number given to a move or a row of the history
function Config.DatabaseLast()
    return whole(ask("scalar", ("SELECT GREATEST(COALESCE((SELECT MAX(`id`) FROM `%s`), 0), COALESCE((SELECT MAX(`id`) FROM `%s`), 0))"):format(MOVES, HISTORY))) or 0
end

--@ People

--@ { uid, name } or nil
function Config.DatabasePerson(identifier)
    return ask("single", ("SELECT `uid`, `name` FROM `%s` WHERE `identifier` = ?"):format(PEOPLE), { identifier })
end

function Config.DatabaseAddPerson(identifier, name)
    ask("update", ("INSERT INTO `%s` (`identifier`, `name`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `name` = VALUES(`name`)"):format(PEOPLE), { identifier, name })
    return Config.DatabasePerson(identifier)
end

function Config.DatabaseNamePerson(uid, name)
    ask("update", ("UPDATE `%s` SET `name` = ? WHERE `uid` = ?"):format(PEOPLE), { name, uid })
end

--@ { identifier, name } or nil
function Config.DatabasePersonOf(uid)
    return ask("single", ("SELECT `identifier`, `name` FROM `%s` WHERE `uid` = ?"):format(PEOPLE), { uid })
end

--@ The marks in the saved row of a player: the numbers of the moves whose money is in that row, or missing from it. nil without a row.
--@ This is the only proof that a change to the money of a player was written
function Config.DatabaseMarks(identifier)
    local text = ask("scalar", ("SELECT COALESCE(`%s`, '') FROM `%s` WHERE `%s` = ?"):format(USERS.metadata, USERS.table, USERS.identifier), { identifier })
    if text == nil then
        return nil
    end
    local ok, data = pcall(json.decode, text == "" and "{}" or text)
    if not ok then
        error(("the metadata of %s can not be read"):format(identifier))
    end
    return M.read(type(data) == "table" and data[MARKS] or nil)
end

--@ Whether there is such a character
function Config.DatabaseKnows(identifier)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `%s` = ?"):format(USERS.table, USERS.identifier), { identifier }) ~= nil
end

--@ Accounts

local ACCOUNT <const> = "`id`, `number`, `kind`, `owner`, `name`, `color`, `balance`, `state`"

--@ The open accounts of a player, the main one too
function Config.DatabaseAccounts(owner)
    return ask("query", ("SELECT %s FROM `%s` WHERE `owner` = ? AND `state` = ? ORDER BY `id`"):format(ACCOUNT, ACCOUNTS), { owner, M.OPEN }) or {}
end

--@ One open account by its number, with the name of its owner as person
function Config.DatabaseAccount(number)
    return ask("single", ([[
        SELECT a.`id`, a.`number`, a.`kind`, a.`owner`, a.`name`, a.`color`, a.`balance`, a.`state`, p.`uid`, p.`name` AS `person`
        FROM `%s` a LEFT JOIN `%s` p ON p.`identifier` = a.`owner` WHERE a.`number` = ? AND a.`state` = ?
    ]]):format(ACCOUNTS, PEOPLE), { number, M.OPEN })
end

function Config.DatabaseMain(owner)
    return ask("single", ("SELECT %s FROM `%s` WHERE `owner` = ? AND `kind` = 'main' ORDER BY `id` LIMIT 1"):format(ACCOUNT, ACCOUNTS), { owner })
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

function Config.DatabaseSettings(id, name, color)
    return ask("update", ("UPDATE `%s` SET `name` = ?, `color` = ? WHERE `id` = ?"):format(ACCOUNTS), { name, color, id }) ~= nil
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

--@ One page, the newest first. before = nil begins at the top. number and person are of the other account, who is the name of uid
function Config.DatabaseHistory(account, before, count)
    return ask("query", ([[
        SELECT h.`id`, h.`kind`, h.`amount`, h.`after`, h.`uid`, h.`channel`, h.`place`, h.`x`, h.`y`, h.`note`, w.`name` AS `who`,
            o.`number`, o.`owner`, p.`name` AS `person`
        FROM `%s` h
        LEFT JOIN `%s` w ON w.`uid` = h.`uid`
        LEFT JOIN `%s` o ON o.`id` = h.`other`
        LEFT JOIN `%s` p ON p.`identifier` = o.`owner`
        WHERE h.`account` = ? AND h.`id` < ? ORDER BY h.`id` DESC LIMIT ?
    ]]):format(HISTORY, PEOPLE, ACCOUNTS, PEOPLE), { account, before or 9007199254740991, count }) or {}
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

--@ How much one action moved over one channel since the given number. It is counted from the account that pays or gets it
function Config.DatabaseUsed(account, kind, channel, from)
    return whole(ask("scalar", ("SELECT COALESCE(SUM(ABS(`amount`)), 0) FROM `%s` WHERE `account` = ? AND `id` >= ? AND `kind` = ? AND `channel` = ? AND (`amount` < 0 OR `kind` = %d)")
        :format(HISTORY, M.KIND.deposit), { account, from, kind, channel })) or 0
end

--@ Who got the last transfers of these accounts: { number, person }, the newest first
function Config.DatabaseRecent(accounts, owner, most)
    local marks, values = {}, {}
    for i, id in ipairs(accounts) do
        marks[i], values[i] = "?", id
    end
    values[#values + 1], values[#values + 2], values[#values + 3], values[#values + 4] = M.KIND.transfer, M.OPEN, owner, most
    return ask("query", ([[
        SELECT o.`number`, p.`name` AS `person`, MAX(h.`id`) AS `last`
        FROM `%s` h JOIN `%s` o ON o.`id` = h.`other` LEFT JOIN `%s` p ON p.`identifier` = o.`owner`
        WHERE h.`account` IN (%s) AND h.`kind` = ? AND h.`amount` < 0 AND o.`state` = ? AND o.`owner` <> ?
        GROUP BY o.`number`, p.`name` ORDER BY `last` DESC LIMIT ?
    ]]):format(HISTORY, ACCOUNTS, PEOPLE, table.concat(marks, ", ")), values) or {}
end

--@ Clean up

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

--@ ATMs of added maps

function Config.DatabasePlaces()
    return ask("query", ("SELECT `id`, `place`, `x`, `y`, `z` FROM `%s` ORDER BY `id`"):format(PLACES)) or {}
end

function Config.DatabaseAddPlace(place, x, y, z, identifier)
    return whole(ask("insert", ("INSERT INTO `%s` (`place`, `x`, `y`, `z`, `identifier`) VALUES (?, ?, ?, ?, ?)"):format(PLACES), { place, x, y, z, identifier or "" }))
end
