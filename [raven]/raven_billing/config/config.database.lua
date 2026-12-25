--@ Every database call of raven_billing goes through this file. Change a query here to use other tables or columns.
--@ Steps that belong together are one transaction: either all of it is written or nothing
local PEOPLE <const> = "raven_billing_people"
local BILLS <const> = "raven_billing_bills"
local PAYMENTS <const> = "raven_billing_payments"
local PARTS <const> = "raven_billing_parts"
local DISPUTES <const> = "raven_billing_disputes"

--@ Where the framework keeps its characters, the marks of raven_billing are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_billing"

local M <const> = RavenMarks
local B <const> = BillBill
local D <const> = BillDispute

local function whole(value)
    return math.tointeger(tonumber(value))
end

--@ How long an answer is waited for, in ms. Without a connection there would never be one
local PATIENCE <const> = 20000

---@param method string of oxmysql
---@param patient boolean|nil waits as long as it takes
local function ask(method, query, values, patient)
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
    if not over and not patient then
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

--@ false when it was not written, or when nobody knows because there was no answer
local function run(list)
    local ok, done = pcall(ask, "transaction", list)
    return ok and done == true
end

--@ "?, ?, ?" for a list
local function marksFor(list)
    return string.rep("?", #list, ", ")
end

local function join(...)
    local out = {}
    for _, list in ipairs({ ... }) do
        for _, value in ipairs(type(list) == "table" and list or { list }) do
            out[#out + 1] = value
        end
    end
    return out
end

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_billing.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `days` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `day` INT UNSIGNED NOT NULL DEFAULT 0,
            `plan_left` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `plan_next` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`uid`),
            UNIQUE KEY `identifier` (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PEOPLE))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `kind` TINYINT UNSIGNED NOT NULL,
            `agency` VARCHAR(48) NOT NULL DEFAULT '',
            `uid` INT UNSIGNED NOT NULL,
            `issuer` INT UNSIGNED NOT NULL DEFAULT 0,
            `amount` BIGINT UNSIGNED NOT NULL,
            `paid` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `state` TINYINT UNSIGNED NOT NULL,
            `back` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `left` INT UNSIGNED NOT NULL DEFAULT 0,
            `reasons` TEXT NOT NULL,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `x` SMALLINT NOT NULL DEFAULT 0,
            `y` SMALLINT NOT NULL DEFAULT 0,
            `created` INT UNSIGNED NOT NULL,
            `seen` INT UNSIGNED NOT NULL DEFAULT 0,
            `closed` INT UNSIGNED NOT NULL DEFAULT 0,
            `how` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `judge` INT UNSIGNED NOT NULL DEFAULT 0,
            `why` VARCHAR(255) NOT NULL DEFAULT '',
            `ref` VARCHAR(128) NULL,
            `fee` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `plan` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `turn` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `was_judge` INT UNSIGNED NOT NULL DEFAULT 0,
            `was_why` VARCHAR(255) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `uid` (`uid`, `state`),
            KEY `target` (`uid`, `created`),
            KEY `issuer` (`issuer`, `created`),
            KEY `agency` (`agency`, `state`, `id`),
            KEY `closed` (`closed`),
            KEY `written` (`agency`, `created`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(BILLS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL DEFAULT 0,
            `bill` INT UNSIGNED NOT NULL DEFAULT 0,
            `how` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `money` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `bank` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `account` VARCHAR(64) NOT NULL DEFAULT '',
            `ref` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `state` (`state`, `id`),
            KEY `uid` (`uid`, `state`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PAYMENTS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `payment` BIGINT UNSIGNED NOT NULL,
            `bill` INT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `released` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`payment`, `bill`),
            KEY `bill` (`bill`),
            KEY `released` (`released`, `bill`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PARTS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `bill` INT UNSIGNED NOT NULL,
            `agency` VARCHAR(48) NOT NULL DEFAULT '',
            `state` TINYINT UNSIGNED NOT NULL,
            `passed` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `text` VARCHAR(255) NOT NULL DEFAULT '',
            `judge` INT UNSIGNED NOT NULL DEFAULT 0,
            `answer` VARCHAR(255) NOT NULL DEFAULT '',
            `created` INT UNSIGNED NOT NULL,
            `closed` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`bill`),
            KEY `state` (`state`, `passed`, `created`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(DISPUTES))
    Config.DatabaseUpgrade()
end

--@ What came with a later version, for tables that are there already
function Config.DatabaseUpgrade()
    --@ A table with millions of rows needs its time
    local function change(query)
        ask("query", query, nil, true)
    end
    for _, column in ipairs({
        { PEOPLE, "days", "SMALLINT UNSIGNED NOT NULL DEFAULT 0" },
        { PEOPLE, "day", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { PEOPLE, "plan_left", "TINYINT UNSIGNED NOT NULL DEFAULT 0" },
        { PEOPLE, "plan_next", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { BILLS, "fee", "BIGINT UNSIGNED NOT NULL DEFAULT 0" },
        { BILLS, "plan", "TINYINT UNSIGNED NOT NULL DEFAULT 0" },
        { BILLS, "turn", "BIGINT UNSIGNED NOT NULL DEFAULT 0" },
        { BILLS, "was_judge", "INT UNSIGNED NOT NULL DEFAULT 0" },
        { BILLS, "was_why", "VARCHAR(255) NOT NULL DEFAULT ''" },
        { PAYMENTS, "ref", "VARCHAR(128) NULL" },
    }) do
        if not ask("scalar", "SELECT 1 FROM `information_schema`.`COLUMNS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `COLUMN_NAME` = ?", { column[1], column[2] }) then
            change(("ALTER TABLE `%s` ADD COLUMN `%s` %s"):format(column[1], column[2], column[3]))
        end
    end
    for _, key in ipairs({ { BILLS, "written", "KEY `written` (`agency`, `created`)" }, { PAYMENTS, "ref", "UNIQUE KEY `ref` (`ref`)" } }) do
        if not ask("scalar", "SELECT 1 FROM `information_schema`.`STATISTICS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `INDEX_NAME` = ? LIMIT 1", { key[1], key[2] }) then
            change(("ALTER TABLE `%s` ADD %s"):format(key[1], key[3]))
        end
    end
end

--@ The highest number given to a payment
function Config.DatabaseLast()
    return whole(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(PAYMENTS))) or 0
end

--@ People

--@ { uid, name } or nil
function Config.DatabasePerson(identifier)
    local row = ask("single", ("SELECT `uid`, `name` FROM `%s` WHERE `identifier` = ?"):format(PEOPLE), { identifier })
    return row and { uid = whole(row.uid), name = row.name } or nil
end

function Config.DatabaseAddPerson(identifier, name)
    ask("update", ("INSERT INTO `%s` (`identifier`, `name`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `name` = IF(VALUES(`name`) = '', `name`, VALUES(`name`))"):format(PEOPLE),
        { identifier, name })
    return Config.DatabasePerson(identifier)
end

--@ { identifier, name } or nil
function Config.DatabasePersonOf(uid)
    return ask("single", ("SELECT `identifier`, `name` FROM `%s` WHERE `uid` = ?"):format(PEOPLE), { uid })
end

--@ Whether there is such a character
function Config.DatabaseKnows(identifier)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `%s` = ?"):format(USERS.table, USERS.identifier), { identifier }) ~= nil
end

--@ The marks in the saved row of a player: the numbers of the payments whose money is in that row, or missing from it. nil without a
--@ row. This is the only proof that a change to the money of a player was written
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

--@ Bills

local BILL <const> = [[
    b.`id`, b.`kind`, b.`agency`, b.`uid`, b.`issuer`, b.`amount`, b.`paid`, b.`state`, b.`back`, b.`left`, b.`reasons`, b.`note`, b.`x`, b.`y`, b.`created`, b.`seen`,
    b.`closed`, b.`how`, b.`judge`, b.`why`, b.`fee`, b.`plan`, b.`turn`, w.`name` AS `issuer_name`, COALESCE(d.`state`, 0) AS `fight`, d.`answer` AS `verdict`
]]
--@ Money that is on its way counts as held, so nobody pays it a second time
local HELD <const> = ([[
    COALESCE((SELECT SUM(p.`amount`) FROM `%s` p JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = %d WHERE p.`bill` = b.`id`), 0) AS `held`
]]):format(PARTS, PAYMENTS, M.BEGUN)
local WRITER <const> = ("LEFT JOIN `%s` w ON w.`uid` = b.`issuer` LEFT JOIN `%s` d ON d.`bill` = b.`id`"):format(PEOPLE, DISPUTES)

local function billOf(row)
    if not row then
        return nil
    end
    for _, name in ipairs({ "id", "kind", "uid", "issuer", "amount", "paid", "state", "back", "left", "x", "y", "created", "seen", "closed", "how", "judge", "held", "fee", "turn", "fight" }) do
        row[name] = whole(row[name]) or 0
    end
    row.plan = whole(row.plan) == 1
    local ok, reasons = pcall(json.decode, row.reasons)
    row.lines, row.reasons = B.lines(ok and reasons or nil), nil
    return row
end

local function billsOf(rows)
    for _, row in ipairs(rows or {}) do
        billOf(row)
    end
    return rows or {}
end

--@ The number of the new bill
---@param bill table { kind, agency, uid, issuer, amount, state, left, lines, note, x, y, created, seen, ref }
---@return integer|nil
function Config.DatabaseAddBill(bill)
    return whole(ask("insert", ([[
        INSERT INTO `%s` (`kind`, `agency`, `uid`, `issuer`, `amount`, `state`, `left`, `reasons`, `note`, `x`, `y`, `created`, `seen`, `ref`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NULLIF(?, ''))
    ]]):format(BILLS), {
        bill.kind, bill.agency, bill.uid, bill.issuer, bill.amount, bill.state, bill.left, json.encode(bill.lines), bill.note, bill.x, bill.y, bill.created, bill.seen,
        bill.ref or "",
    }))
end

function Config.DatabaseBill(id)
    return billOf(ask("single", ("SELECT %s, %s FROM `%s` b %s WHERE b.`id` = ?"):format(BILL, HELD, BILLS, WRITER), { id }))
end

function Config.DatabaseBillOf(ref)
    return billOf(ask("single", ("SELECT %s, %s FROM `%s` b %s WHERE b.`ref` = ?"):format(BILL, HELD, BILLS, WRITER), { ref }))
end

--@ Everything that is not over, of several players at once. What is known about who has to pay comes with it: identifier, name, days with
--@ an overdue bill and the last one that was counted, and their instalments
function Config.DatabaseOpenBills(identifiers)
    return billsOf(ask("query", ("SELECT %s, %s, o.`identifier`, o.`name` AS `owner_name`, o.`days`, o.`day`, o.`plan_left`, o.`plan_next` FROM `%s` o JOIN `%s` b ON b.`uid` = o.`uid` AND b.`state` IN (?, ?, ?) %s WHERE o.`identifier` IN (%s) ORDER BY b.`id`")
        :format(BILL, HELD, PEOPLE, BILLS, WRITER, marksFor(identifiers)), join(B.ASKED, B.OPEN, B.TURNING, identifiers)))
end

--@ What is over, the newest first. before is the number of the last one that is known already, 0 for the first page
function Config.DatabaseHistory(uid, before, most)
    return billsOf(ask("query", ("SELECT %s, 0 AS `held` FROM `%s` b %s WHERE b.`uid` = ? AND b.`state` IN (?, ?, ?) AND (? = 0 OR b.`id` < ?) ORDER BY b.`id` DESC LIMIT ?")
        :format(BILL, BILLS, WRITER), { uid, B.PAID, B.CANCELLED, B.DECLINED, before, before, most }))
end

--@ What one player wrote and what another one got since then
function Config.DatabaseRecent(issuer, uid, since)
    return billsOf(ask("query", ([[
        SELECT `id`, `uid`, `issuer`, `amount`, `state`, `created`, `reasons` FROM `%s` WHERE `issuer` = ? AND `issuer` > 0 AND `created` >= ?
        UNION SELECT `id`, `uid`, `issuer`, `amount`, `state`, `created`, `reasons` FROM `%s` WHERE `uid` = ? AND `created` >= ?
    ]]):format(BILLS, BILLS), { issuer, since, uid, since }))
end

--@ An invoice was accepted or not
---@return boolean ok
function Config.DatabaseAnswer(id, state, now)
    return (ask("update", ("UPDATE `%s` SET `state` = ?, `closed` = ? WHERE `id` = ? AND `state` = ?"):format(BILLS), { state, state == B.DECLINED and now or 0, id, B.ASKED }) or 0) > 0
end

--@ The time of the bills starts now
function Config.DatabaseSeen(ids, now)
    ask("update", ("UPDATE `%s` SET `seen` = ? WHERE `seen` = 0 AND `id` IN (%s)"):format(BILLS, marksFor(ids)), join(now, ids))
end

--@ What is left of the time of several bills
---@param list table[] { id, left }
function Config.DatabaseLeft(list)
    local cases, values, ids = {}, {}, {}
    for i, entry in ipairs(list) do
        cases[i] = "WHEN ? THEN ?"
        values[#values + 1], values[#values + 2] = entry[1], entry[2]
        ids[i] = entry[1]
    end
    ask("update", ("UPDATE `%s` SET `left` = CASE `id` %s ELSE `left` END WHERE `id` IN (%s)"):format(BILLS, table.concat(cases, " "), marksFor(ids)), join(values, ids))
end

--@ What somebody owes who is not here
function Config.DatabaseDebt(identifier)
    return whole(ask("scalar", ("SELECT COALESCE(SUM(b.`amount` - b.`paid`), 0) FROM `%s` o JOIN `%s` b ON b.`uid` = o.`uid` AND b.`state` = ? WHERE o.`identifier` = ?")
        :format(PEOPLE, BILLS), { B.OPEN, identifier })) or 0
end

--@ Payments

local PAYMENT <const> = "`id`, `kind`, `state`, `uid`, `bill`, `how`, `money`, `bank`, `account`"

local function paymentOf(row)
    if not row then
        return nil
    end
    for _, name in ipairs({ "id", "kind", "state", "uid", "bill", "how", "money", "bank" }) do
        row[name] = whole(row[name]) or 0
    end
    return row
end

local function add(payment)
    return {
        query = ("INSERT INTO `%s` (%s, `ref`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NULLIF(?, ''))"):format(PAYMENTS, PAYMENT),
        values = {
            payment.id, payment.kind, payment.state, payment.uid or 0, payment.bill or 0, payment.how or 0, payment.money or 0, payment.bank or 0, payment.account or "",
            payment.ref or "",
        },
    }
end

local function move(id, from, to)
    return { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(PAYMENTS), values = { to, id, from } }
end

--@ Money of a player is going to be taken, and which bills it is for
---@param parts table[] { bill, amount }
---@return boolean ok
function Config.DatabaseBegin(payment, parts)
    local list = { add(payment) }
    --@ A bill that is over, or owes less than that, has no number here. That is an error and nothing at all is written. One query for each
    --@ part, because a database that is not strict takes an empty number in a list of rows
    for i, part in ipairs(parts) do
        list[i + 1] = {
            query = ("INSERT INTO `%s` (`payment`, `bill`, `amount`) VALUES (?, (SELECT `id` FROM `%s` WHERE `id` = ? AND `state` = ? AND `amount` - `paid` >= ?), ?)"):format(PARTS, BILLS),
            values = { payment.id, part.bill, B.OPEN, part.amount, part.amount },
        }
    end
    return run(list)
end

--@ A payment as it is written right now, nil when it is not there
function Config.DatabasePayment(id)
    return paymentOf(ask("single", ("SELECT %s FROM `%s` WHERE `id` = ?"):format(PAYMENT, PAYMENTS), { id }))
end

--@ The payment a reference stands for
function Config.DatabasePaymentOf(ref)
    return paymentOf(ask("single", ("SELECT %s FROM `%s` WHERE `ref` = ?"):format(PAYMENT, PAYMENTS), { ref }))
end

--@ Who waits for money of a bill: { uid, ... }
function Config.DatabaseOwed(bill)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT DISTINCT `uid` FROM `%s` WHERE `state` = ? AND `bill` = ?"):format(PAYMENTS), { M.OWED, bill }) or {}) do
        out[i] = whole(row.uid)
    end
    return out
end

--@ What a payment is for: { { bill, amount }, ... }
function Config.DatabasePartsOf(id)
    local rows = ask("query", ("SELECT `bill`, `amount` FROM `%s` WHERE `payment` = ? ORDER BY `bill`"):format(PARTS), { id }) or {}
    for _, row in ipairs(rows) do
        row.bill, row.amount = whole(row.bill), whole(row.amount) or 0
    end
    return rows
end

--@ The money left the player for sure: every bill gets its part. Counts only once. Who pays their own bill has seen it, and nobody has to
--@ look at one that is paid
---@return boolean ok
function Config.DatabaseTaken(id, now)
    local mine = ("JOIN `%s` p ON p.`bill` = b.`id` AND p.`payment` = ? JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = ?"):format(PARTS, PAYMENTS)
    return run({
        move(id, M.BEGUN, M.TURNING),
        {
            query = ("UPDATE `%s` b %s SET b.`paid` = b.`paid` + p.`amount`, b.`how` = y.`how`, b.`seen` = IF(b.`seen` = 0 AND b.`uid` = y.`uid`, ?, b.`seen`)"):format(BILLS, mine),
            values = { id, M.TURNING, now },
        },
        {
            query = ("UPDATE `%s` b %s SET b.`state` = ?, b.`closed` = ?, b.`seen` = IF(b.`seen` = 0, ?, b.`seen`) WHERE b.`state` = ? AND b.`paid` >= b.`amount`"):format(BILLS, mine),
            values = { id, M.TURNING, B.PAID, now, now, B.OPEN },
        },
        move(id, M.TURNING, M.DONE),
    })
end

--@ The money never left the player, so its reference can be used again
---@return boolean ok
function Config.DatabaseCancel(id)
    return run({
        move(id, M.BEGUN, M.CANCELLED),
        { query = ("UPDATE `%s` SET `ref` = NULL WHERE `id` = ? AND `state` = ?"):format(PAYMENTS), values = { id, M.CANCELLED } },
        {
            query = ("DELETE p FROM `%s` p JOIN `%s` y ON y.`id` = p.`payment` WHERE p.`payment` = ? AND y.`state` = ?"):format(PARTS, PAYMENTS),
            values = { id, M.CANCELLED },
        },
    })
end

--@ The player has their refund for sure
---@return boolean ok
function Config.DatabaseGiven(id)
    return run({ move(id, M.OWED, M.DONE) })
end

--@ What is not finished, of several players at once: { { id, kind, identifier }, ... }
function Config.DatabaseUnfinishedOf(identifiers)
    local rows = ask("query", ("SELECT y.`id`, y.`kind`, o.`identifier` FROM `%s` o JOIN `%s` y ON y.`uid` = o.`uid` AND y.`state` IN (?, ?) WHERE o.`identifier` IN (%s) ORDER BY y.`id`")
        :format(PEOPLE, PAYMENTS, marksFor(identifiers)), join(M.BEGUN, M.OWED, identifiers)) or {}
    for _, row in ipairs(rows) do
        row.id, row.kind = whole(row.id), whole(row.kind)
    end
    return rows
end

--@ The numbers of payments that were begun and not finished, of everybody. Older than the given number
function Config.DatabaseUnfinished(before, most)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `id` FROM `%s` WHERE `state` = ? AND `id` < ? ORDER BY `id` LIMIT ?"):format(PAYMENTS), { M.BEGUN, before, most }) or {}) do
        out[i] = whole(row.id)
    end
    return out
end

--@ Money that goes on to an agency

--@ Nobody decided about the bill yet, so its money stays here
local UNSETTLED <const> = ("NOT EXISTS (SELECT 1 FROM `%s` d WHERE d.`bill` = b.`id` AND d.`state` = %d)"):format(DISPUTES, D.OPEN)

--@ What waits here: { { agency, amount }, ... }, only of bills that were seen before that second. Bills that are being cancelled wait
---@param agencies string[]
function Config.DatabaseHeld(before, agencies)
    local rows = ask("query", ([[
        SELECT b.`agency`, SUM(p.`amount`) AS `amount` FROM `%s` p
        JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = ?
        JOIN `%s` b ON b.`id` = p.`bill` AND b.`seen` > 0 AND b.`seen` <= ? AND b.`state` <> ?
        WHERE p.`released` = %d AND b.`agency` IN (%s) AND %s GROUP BY b.`agency`
    ]]):format(PARTS, PAYMENTS, BILLS, B.HELD, marksFor(agencies), UNSETTLED), join(M.DONE, before, B.TURNING, agencies)) or {}
    for _, row in ipairs(rows) do
        row.amount = whole(row.amount) or 0
    end
    return rows
end

local function release(to, agency, before)
    return {
        query = ([[
            UPDATE `%s` p JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = ?
            JOIN `%s` b ON b.`id` = p.`bill` AND b.`agency` = ? AND b.`seen` > 0 AND b.`seen` <= ? AND b.`state` <> ?
            SET p.`released` = ? WHERE p.`released` = ? AND %s
        ]]):format(PARTS, PAYMENTS, BILLS, UNSETTLED),
        values = { M.DONE, agency, before, B.TURNING, to, B.HELD },
    }
end

--@ Everything that waited long enough leaves in one payment, how much that is stands in it afterwards
---@param payout table { id, account }
---@return boolean ok
function Config.DatabasePayout(payout, agency, before)
    return run({
        add({ id = payout.id, kind = B.PAYOUT, state = M.BEGUN, account = payout.account }),
        release(payout.id, agency, before),
        {
            query = ("UPDATE `%s` SET `money` = COALESCE((SELECT SUM(`amount`) FROM `%s` WHERE `released` = ?), 0) WHERE `id` = ?"):format(PAYMENTS, PARTS),
            values = { payout.id, payout.id },
        },
        { query = ("DELETE FROM `%s` WHERE `id` = ? AND `money` = 0"):format(PAYMENTS), values = { payout.id } },
    })
end

--@ Nobody gets it
---@return boolean ok
function Config.DatabaseVanish(agency, before)
    return run({ release(B.GONE, agency, before) })
end

--@ The agency has it
---@return boolean ok
function Config.DatabaseFinish(id)
    return run({ move(id, M.BEGUN, M.DONE) })
end

--@ The agency could not get it, it waits here again
---@return boolean ok
function Config.DatabaseUnpay(id)
    return run({
        move(id, M.BEGUN, M.CANCELLED),
        {
            query = ("UPDATE `%s` p JOIN `%s` y ON y.`id` = p.`released` AND y.`state` = ? SET p.`released` = ? WHERE p.`released` = ?"):format(PARTS, PAYMENTS),
            values = { M.CANCELLED, B.HELD, id },
        },
    })
end

--@ Cancelling

--@ Where the money of a bill is: { { payment, uid = who paid, state, amount, released, payout = state of the payout or 0, account = where that went }, ... }
function Config.DatabaseParts(bill)
    local rows = ask("query", ([[
        SELECT p.`payment`, y.`uid`, y.`state`, p.`amount`, p.`released`, COALESCE(o.`state`, 0) AS `payout`, COALESCE(o.`account`, '') AS `account` FROM `%s` p
        JOIN `%s` y ON y.`id` = p.`payment` LEFT JOIN `%s` o ON p.`released` > ? AND o.`id` = p.`released` WHERE p.`bill` = ?
    ]]):format(PARTS, PAYMENTS, PAYMENTS), { B.GONE, bill }) or {}
    for _, row in ipairs(rows) do
        for _, name in ipairs({ "payment", "uid", "state", "amount", "released", "payout" }) do
            row[name] = whole(row[name]) or 0
        end
    end
    return rows
end

--@ The number of a bill that is still what the caller read, with the same money waiting here. A bill that is not has no number for the
--@ payment, and the database refuses everything that is written with it. The parts are locked first, so a payout that is written right
--@ now is over by then
local SAME <const> = ([[(SELECT b.`id` FROM `%s` b WHERE b.`id` = ? AND b.`state` = ? AND b.`amount` = ? AND b.`paid` = ?
    AND (SELECT COALESCE(SUM(p.`amount`), 0) FROM `%s` p WHERE p.`bill` = b.`id` AND p.`released` = %d) = ?)]]):format(BILLS, PARTS, B.HELD)

local function lock(bill)
    return { query = ("UPDATE `%s` SET `amount` = `amount` WHERE `bill` = ?"):format(PARTS), values = { bill.id } }
end

--@ How giving back begins and ends: everybody who paid gets a payment for what goes back. There is always one, with nothing in it when
--@ nobody gets anything, because it is what refuses. That one leaves again with the last statement
---@param refunds table[] { id, uid, sum }
---@return table[] first, table last
local function owe(refunds, bill, held)
    local list = { lock(bill) }
    for i, refund in ipairs(refunds) do
        list[i + 1] = {
            query = ("INSERT INTO `%s` (`id`, `kind`, `state`, `uid`, `bill`, `bank`) VALUES (?, ?, ?, ?, %s, ?)"):format(PAYMENTS, SAME),
            values = { refund.id, B.REFUND, M.OWED, refund.uid, bill.id, bill.state, bill.amount, bill.paid, held, refund.sum },
        }
    end
    return list, { query = ("DELETE FROM `%s` WHERE `id` = ? AND `bank` = 0"):format(PAYMENTS), values = { refunds[1].id } }
end

--@ The dispute of a bill is over with it
local function settle(bill, state, now)
    return {
        query = ("UPDATE `%s` d JOIN `%s` b ON b.`id` = d.`bill` SET d.`state` = ?, d.`judge` = b.`judge`, d.`answer` = b.`why`, d.`closed` = ? WHERE d.`bill` = ? AND d.`state` = ?")
            :format(DISPUTES, BILLS),
        values = { state, now, bill.id, D.OPEN },
    }
end

--@ The agency has some of the money already, so it is asked first. Nothing is paid on the bill any more meanwhile
---@param claw table { id, money, account }
---@param bill table { id, state, amount, paid } as the caller read it
---@param held integer what waits here for the bill
---@param why table { judge, text, to = what the bill costs afterwards, 0 when it is cancelled }
---@return boolean ok
function Config.DatabaseClaw(claw, bill, held, why)
    return run({
        lock(bill),
        {
            query = ("INSERT INTO `%s` (`id`, `kind`, `state`, `bill`, `money`, `account`) VALUES (?, ?, ?, %s, ?, ?)"):format(PAYMENTS, SAME),
            values = { claw.id, B.CLAW, M.BEGUN, bill.id, bill.state, bill.amount, bill.paid, held, claw.money, claw.account },
        },
        {
            query = ("UPDATE `%s` SET `was_judge` = `judge`, `was_why` = `why`, `back` = ?, `state` = ?, `judge` = ?, `why` = ?, `turn` = ? WHERE `id` = ?"):format(BILLS),
            values = { bill.state, B.TURNING, why.judge, why.text, why.to or 0, bill.id },
        },
    })
end

--@ The agency does not have it any more, everything stays as it was
---@return boolean ok
function Config.DatabaseUnclaw(id, bill)
    return run({
        move(id, M.BEGUN, M.CANCELLED),
        {
            query = ("UPDATE `%s` b JOIN `%s` y ON y.`id` = ? AND y.`state` = ? SET b.`state` = b.`back`, b.`judge` = b.`was_judge`, b.`why` = b.`was_why`, b.`turn` = 0 WHERE b.`id` = ? AND b.`state` = ?")
                :format(BILLS, PAYMENTS),
            values = { id, M.CANCELLED, bill, B.TURNING },
        },
    })
end

--@ The bill is over, and what was paid on it is owed to whoever paid it. Only when the bill is still what the caller read
---@param bill table { id, state, amount, paid }
---@param refunds table[] { id, uid, sum }, a single one with sum 0 when nothing goes back
---@param held integer what waits here for the bill
---@param claw integer|nil The payment that got the money back from the agency
---@param why table|nil { judge, text }, nil when it is written already
---@return boolean ok
function Config.DatabaseRefund(bill, refunds, held, claw, why, now)
    local list, last = owe(refunds, bill, held)
    list[#list + 1] = { query = ("UPDATE `%s` SET `released` = ? WHERE `bill` = ?"):format(PARTS), values = { B.BACK, bill.id } }
    list[#list + 1] = { query = ("UPDATE `%s` SET `state` = ?, `closed` = ? WHERE `id` = ?"):format(BILLS), values = { B.CANCELLED, now, bill.id } }
    if why then
        list[#list + 1] = { query = ("UPDATE `%s` SET `judge` = ?, `why` = ? WHERE `id` = ?"):format(BILLS), values = { why.judge, why.text, bill.id } }
    end
    list[#list + 1] = settle(bill, D.CANCELLED, now)
    if claw then
        list[#list + 1] = move(claw, M.BEGUN, M.DONE)
    end
    list[#list + 1] = last
    return run(list)
end

--@ The bill costs less from now on. What was paid too much is owed to whoever paid it. Only when the bill is still what the caller read
---@param bill table { id, state, amount, paid }
---@param to integer what it costs now
---@param refunds table[] { id, uid, sum }, a single one with sum 0 when nothing goes back
---@param cuts table[] { payment, amount, all } the parts the money comes from
---@param held integer what waits here for the bill
---@param claw integer|nil The payment that got money back from the agency
---@param why table|nil { judge, text }, nil when it is written already
---@return boolean ok
function Config.DatabaseLower(bill, to, refunds, cuts, held, claw, why, now)
    local paid = math.min(bill.paid, to)
    local list, last = owe(refunds, bill, held)
    for _, cut in ipairs(cuts) do
        list[#list + 1] = cut.all and { query = ("DELETE FROM `%s` WHERE `payment` = ? AND `bill` = ?"):format(PARTS), values = { cut.payment, bill.id } }
            or { query = ("UPDATE `%s` SET `amount` = `amount` - ? WHERE `payment` = ? AND `bill` = ?"):format(PARTS), values = { cut.amount, cut.payment, bill.id } }
    end
    if why then
        list[#list + 1] = { query = ("UPDATE `%s` SET `judge` = ?, `why` = ? WHERE `id` = ?"):format(BILLS), values = { why.judge, why.text, bill.id } }
    end
    list[#list + 1] = {
        query = ("UPDATE `%s` SET `state` = ?, `closed` = IF(? = 1, IF(`closed` = 0, ?, `closed`), 0), `paid` = ?, `fee` = 0, `turn` = 0, `amount` = ? WHERE `id` = ?"):format(BILLS),
        values = { paid >= to and B.PAID or B.OPEN, paid >= to and 1 or 0, now, paid, to, bill.id },
    }
    list[#list + 1] = settle(bill, D.LOWERED, now)
    if claw then
        list[#list + 1] = move(claw, M.BEGUN, M.DONE)
    end
    list[#list + 1] = last
    return run(list)
end

--@ Disputes

--@ A bill is disputed. Works once for each bill, and only while it is open or paid
---@param passed boolean staff decides from the start
---@return boolean ok
function Config.DatabaseDispute(bill, text, passed, now)
    return (ask("update", ("INSERT IGNORE INTO `%s` (`bill`, `agency`, `state`, `passed`, `text`, `created`) SELECT `id`, `agency`, ?, ?, ?, ? FROM `%s` WHERE `id` = ? AND `state` IN (?, ?)"):format(DISPUTES, BILLS),
        { D.OPEN, passed and 1 or 0, text, now, bill, B.OPEN, B.PAID }) or 0) > 0
end

local function disputeOf(row)
    if row then
        for _, name in ipairs({ "bill", "state", "judge", "asked", "closed" }) do
            row[name] = whole(row[name]) or 0
        end
        row.passed = whole(row.passed) == 1
    end
    return row
end

--@ { bill, agency, state, passed, text, judge, answer, asked, closed } or nil
function Config.DatabaseDisputeOf(bill)
    return disputeOf(ask("single", ("SELECT `bill`, `agency`, `state`, `passed`, `text`, `judge`, `answer`, `created` AS `asked`, `closed` FROM `%s` WHERE `bill` = ?"):format(DISPUTES), { bill }))
end

--@ The bill was right
---@return boolean ok
function Config.DatabaseKeep(bill, judge, text, now)
    return (ask("update", ("UPDATE `%s` SET `state` = ?, `judge` = ?, `answer` = ?, `closed` = ? WHERE `bill` = ? AND `state` = ?"):format(DISPUTES),
        { D.KEPT, judge, text, now, bill, D.OPEN }) or 0) > 0
end

--@ Nobody decided about these until now, so staff has to: the numbers of their bills
---@return integer[]
function Config.DatabasePassed(before, most)
    local ids = {}
    for i, row in ipairs(ask("query", ("SELECT `bill` FROM `%s` WHERE `state` = ? AND `passed` = 0 AND `created` <= ? ORDER BY `created` LIMIT ?"):format(DISPUTES), { D.OPEN, before, most }) or {}) do
        ids[i] = whole(row.bill)
    end
    if #ids > 0 then
        ask("update", ("UPDATE `%s` SET `passed` = 1 WHERE `bill` IN (%s)"):format(DISPUTES, marksFor(ids)), ids)
    end
    return ids
end

--@ What waits for a decision, the oldest first and what the agency can not decide any more last. The bill, with name of the player, asked, text and passed of the dispute
---@param agency string|nil nil for what staff has to decide
function Config.DatabaseDisputes(agency, most)
    local rows = billsOf(ask("query", ([[
        SELECT %s, 0 AS `held`, o.`name` AS `name`, d.`text`, d.`passed`, d.`created` AS `asked` FROM `%s` b %s JOIN `%s` o ON o.`uid` = b.`uid`
        WHERE d.`state` = ? AND %s ORDER BY d.`passed`, d.`created` LIMIT ?
    ]]):format(BILL, BILLS, WRITER, PEOPLE, agency and "d.`agency` = ?" or "d.`passed` = ?"), { D.OPEN, agency or 1, most }))
    for _, row in ipairs(rows) do
        row.asked, row.passed = whole(row.asked) or 0, whole(row.passed) == 1
    end
    return rows
end

--@ Instalments

--@ The bills are paid in instalments from now on, the ones of an earlier plan too
---@param ids integer[]
---@return boolean ok
function Config.DatabasePlan(uid, ids, left, next)
    return run({
        { query = ("UPDATE `%s` SET `plan` = 1 WHERE `uid` = ? AND `state` = ? AND `id` IN (%s)"):format(BILLS, marksFor(ids)), values = join(uid, B.OPEN, ids) },
        { query = ("UPDATE `%s` SET `plan_left` = ?, `plan_next` = ? WHERE `uid` = ?"):format(PEOPLE), values = { left, next, uid } },
    })
end

--@ One instalment less to go. Written before the money is taken, so none is ever taken twice
---@return boolean ok
function Config.DatabasePlanStep(uid, left, next)
    return run({ { query = ("UPDATE `%s` SET `plan_left` = ?, `plan_next` = ? WHERE `uid` = ?"):format(PEOPLE), values = { left, next, uid } } })
end

--@ The instalments are over and everything is due
---@return boolean ok
function Config.DatabasePlanEnd(uid)
    return run({
        { query = ("UPDATE `%s` SET `plan` = 0, `left` = 0 WHERE `uid` = ? AND `state` = ? AND `plan` = 1"):format(BILLS), values = { uid, B.OPEN } },
        { query = ("UPDATE `%s` SET `plan_left` = 0, `plan_next` = 0 WHERE `uid` = ?"):format(PEOPLE), values = { uid } },
    })
end

--@ Days

--@ Another day with an overdue bill, counted once for each day. The first one only starts to count
---@param fees table[] { bill, amount, fee } what the bill costs right now and what comes to it
---@return boolean ok
function Config.DatabaseDay(uid, today, fees)
    local list = {}
    for i, entry in ipairs(fees) do
        list[i] = {
            query = ("UPDATE `%s` b JOIN `%s` o ON o.`uid` = b.`uid` AND o.`day` > 0 AND o.`day` <> ? SET b.`fee` = b.`fee` + ?, b.`amount` = b.`amount` + ? WHERE b.`id` = ? AND b.`state` = ? AND b.`amount` = ?")
                :format(BILLS, PEOPLE),
            values = { today, entry.fee, entry.fee, entry.bill, B.OPEN, entry.amount },
        }
    end
    list[#list + 1] = {
        query = ("UPDATE `%s` SET `days` = LEAST(`days` + IF(`day` > 0, 1, 0), 60000), `day` = ? WHERE `uid` = ? AND `day` <> ?"):format(PEOPLE),
        values = { today, uid, today },
    }
    return run(list)
end

--@ Nothing of them is overdue any more
function Config.DatabaseDayOver(uid)
    ask("update", ("UPDATE `%s` SET `days` = 0, `day` = 0 WHERE `uid` = ? AND `day` > 0"):format(PEOPLE), { uid })
end

--@ The same for somebody who gets a new bill and may not be here, only when they have no other one
function Config.DatabaseFresh(uid)
    ask("update", ("UPDATE `%s` SET `days` = 0, `day` = 0, `plan_left` = 0, `plan_next` = 0 WHERE `uid` = ? AND (`day` > 0 OR `plan_left` > 0) AND NOT EXISTS (SELECT 1 FROM `%s` b WHERE b.`uid` = ? AND b.`state` IN (?, ?))")
        :format(PEOPLE, BILLS), { uid, uid, B.OPEN, B.TURNING })
end

--@ What the leaders of an agency see

--@ Who owes something for so many days, the most first: { { uid, name, days, count, owed, since }, ... }
function Config.DatabaseDebtors(agency, days, amount, from, most)
    local rows = ask("query", ([[
        SELECT o.`uid`, o.`name`, o.`days`, COUNT(*) AS `count`, SUM(b.`amount` - b.`paid`) AS `owed`, MIN(b.`created`) AS `since` FROM `%s` b JOIN `%s` o ON o.`uid` = b.`uid`
        WHERE b.`agency` = ? AND b.`state` = ? AND b.`plan` = 0 AND o.`day` > 0 AND o.`days` >= ? GROUP BY o.`uid`, o.`name`, o.`days` HAVING `owed` >= ? ORDER BY `owed` DESC, o.`uid` LIMIT ? OFFSET ?
    ]]):format(BILLS, PEOPLE), { agency, B.OPEN, days, math.max(1, amount), most, from }) or {}
    for _, row in ipairs(rows) do
        for _, name in ipairs({ "uid", "days", "count", "owed", "since" }) do
            row[name] = whole(row[name]) or 0
        end
    end
    return rows
end

--@ What came in since then in pieces of so many seconds: { [0] = 500, [3] = 200 }
---@param since integer os.time()
function Config.DatabaseIncome(agency, since, piece)
    local out = {}
    for _, row in ipairs(ask("query", ([[
        SELECT (y.`id` DIV ? - ?) DIV ? AS `piece`, SUM(p.`amount`) AS `sum` FROM `%s` y JOIN `%s` p ON p.`payment` = y.`id` AND p.`released` <> ?
        JOIN `%s` b ON b.`id` = p.`bill` AND b.`agency` = ? WHERE y.`id` >= ? AND y.`state` = ? GROUP BY `piece`
    ]]):format(PAYMENTS, PARTS, BILLS), { M.from(1), since, piece, B.BACK, agency, M.from(since), M.DONE }) or {}) do
        out[whole(row.piece) or 0] = whole(row.sum) or 0
    end
    return out
end

--@ What waits here for the agency, and what was not paid yet
---@return integer held, integer open
function Config.DatabaseWaiting(agency)
    local open = whole(ask("scalar", ("SELECT COALESCE(SUM(`amount` - `paid`), 0) FROM `%s` WHERE `agency` = ? AND `state` = ?"):format(BILLS), { agency, B.OPEN })) or 0
    local held = whole(ask("scalar", ([[
        SELECT COALESCE(SUM(p.`amount`), 0) FROM `%s` p JOIN `%s` b ON b.`id` = p.`bill` AND b.`agency` = ? JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = ? WHERE p.`released` = ?
    ]]):format(PARTS, BILLS, PAYMENTS), { agency, M.DONE, B.HELD })) or 0
    return held, open
end

--@ Who wrote bills for these agencies since then, once for each of them: { { name, agency, count, sum, cancelled, lowered }, ... }
---@param agencies string[] "" are bills without one
function Config.DatabaseWriters(agencies, since, most)
    local rows = ask("query", ([[
        SELECT o.`name`, b.`agency`, COUNT(*) AS `count`, SUM(b.`amount`) AS `sum`, SUM(b.`state` = ?) AS `cancelled`, SUM(COALESCE(d.`state`, 0) = ?) AS `lowered` FROM `%s` b
        JOIN `%s` o ON o.`uid` = b.`issuer` LEFT JOIN `%s` d ON d.`bill` = b.`id` WHERE b.`agency` IN (%s) AND b.`created` >= ?
        GROUP BY o.`uid`, o.`name`, b.`agency` ORDER BY `count` DESC, o.`uid`, b.`agency` LIMIT ?
    ]]):format(BILLS, PEOPLE, DISPUTES, marksFor(agencies)), join(B.CANCELLED, D.LOWERED, agencies, since, most)) or {}
    for _, row in ipairs(rows) do
        for _, name in ipairs({ "count", "sum", "cancelled", "lowered" }) do
            row[name] = whole(row[name]) or 0
        end
    end
    return rows
end

--@ What staff sees

--@ People by a part of their name, and these characters: { { uid, identifier, name, count, owed }, ... }, the exact ones first.
--@ count and owed are what they did not pay yet
---@param text string|nil a part of the name
---@param exact string[] identifiers
function Config.DatabaseFind(text, exact, most)
    local where, values, order = {}, {}, "0"
    if #exact > 0 then
        where[1], order = ("`identifier` IN (%s)"):format(marksFor(exact)), ("`identifier` IN (%s)"):format(marksFor(exact))
        values = join(exact)
    end
    if text then
        where[#where + 1] = "`name` COLLATE utf8mb4_general_ci LIKE ? ESCAPE '!'"
        values[#values + 1] = "%" .. text:gsub("[!%%_]", "!%0") .. "%"
    end
    if #where == 0 then
        return {}
    end
    --@ The people first, so the bills are only read of the ones that are shown
    local rows = ask("query", ([[
        SELECT o.`uid`, o.`identifier`, o.`name`, COUNT(b.`id`) AS `count`, COALESCE(SUM(b.`amount` - b.`paid`), 0) AS `owed` FROM (
            SELECT `uid`, `identifier`, `name`, %s AS `exact` FROM `%s` WHERE %s ORDER BY `exact` DESC, `name`, `uid` LIMIT ?
        ) o LEFT JOIN `%s` b ON b.`uid` = o.`uid` AND b.`state` = ? GROUP BY o.`uid`, o.`identifier`, o.`name`, o.`exact` ORDER BY o.`exact` DESC, o.`name`, o.`uid`
    ]]):format(order, PEOPLE, table.concat(where, " OR "), BILLS), join(exact, values, most, B.OPEN)) or {}
    for _, row in ipairs(rows) do
        row.uid, row.count, row.owed = whole(row.uid), whole(row.count) or 0, whole(row.owed) or 0
    end
    return rows
end

--@ The names of several people: { [uid] = name }
---@param uids integer[]
function Config.DatabaseNames(uids)
    local out = {}
    for _, row in ipairs(#uids > 0 and ask("query", ("SELECT `uid`, `name` FROM `%s` WHERE `uid` IN (%s)"):format(PEOPLE, marksFor(uids)), uids) or {}) do
        out[whole(row.uid)] = row.name
    end
    return out
end

--@ An open bill costs more from now on, only when it still costs what the caller read
---@param bill table { id, amount }
---@param why table { judge, text }
---@return boolean ok
function Config.DatabaseRaise(bill, to, why)
    return (ask("update", ("UPDATE `%s` SET `amount` = ?, `judge` = ?, `why` = ? WHERE `id` = ? AND `state` = ? AND `amount` = ?"):format(BILLS),
        { to, why.judge, why.text, bill.id, B.OPEN, bill.amount }) or 0) > 0
end

--@ Old rows

--@ Bills that are over for long, only when nothing of their money waits any more
---@return integer deleted
function Config.DatabaseCleanBills(before, most)
    local ids = {}
    for i, row in ipairs(ask("query", ([[
        SELECT b.`id` FROM `%s` b WHERE b.`closed` > 0 AND b.`closed` < ? AND b.`state` IN (?, ?, ?)
        AND NOT EXISTS (SELECT 1 FROM `%s` p WHERE p.`bill` = b.`id` AND p.`released` = ?)
        AND NOT EXISTS (SELECT 1 FROM `%s` p JOIN `%s` o ON o.`id` = p.`released` WHERE p.`bill` = b.`id` AND o.`state` = ?) AND %s LIMIT ?
    ]]):format(BILLS, PARTS, PARTS, PAYMENTS, UNSETTLED), { before, B.PAID, B.CANCELLED, B.DECLINED, B.HELD, M.BEGUN, most }) or {}) do
        ids[i] = whole(row.id)
    end
    if #ids == 0 then
        return 0
    end
    local done = run({
        { query = ("DELETE FROM `%s` WHERE `bill` IN (%s)"):format(PARTS, marksFor(ids)), values = ids },
        { query = ("DELETE FROM `%s` WHERE `bill` IN (%s)"):format(DISPUTES, marksFor(ids)), values = ids },
        { query = ("DELETE FROM `%s` WHERE `id` IN (%s)"):format(BILLS, marksFor(ids)), values = ids },
    })
    return done and #ids or 0
end

--@ Finished payments no bill has a part of any more
---@return integer deleted
function Config.DatabaseCleanPayments(before, most)
    --@ Two questions, because one with OR reads every part for every payment
    return ask("update", ([[
        DELETE FROM `%s` WHERE `id` < ? AND `state` IN (?, ?) AND NOT EXISTS (SELECT 1 FROM `%s` p WHERE p.`payment` = `%s`.`id`)
        AND NOT EXISTS (SELECT 1 FROM `%s` p WHERE p.`released` = `%s`.`id`) LIMIT ?
    ]]):format(PAYMENTS, PARTS, PAYMENTS, PARTS, PAYMENTS), { before, M.DONE, M.CANCELLED, most }) or 0
end
