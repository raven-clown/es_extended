--@ Every database call of raven_billing goes through this file. Change a query here to use other tables or columns.
--@ Steps that belong together are one transaction: either all of it is written or nothing
local PEOPLE <const> = "raven_billing_people"
local BILLS <const> = "raven_billing_bills"
local PAYMENTS <const> = "raven_billing_payments"
local PARTS <const> = "raven_billing_parts"

--@ Where the framework keeps its characters, the marks of raven_billing are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_billing"

local M <const> = RavenMarks
local B <const> = BillBill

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
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `uid` (`uid`, `state`),
            KEY `target` (`uid`, `created`),
            KEY `issuer` (`issuer`, `created`),
            KEY `agency` (`agency`, `state`, `id`),
            KEY `closed` (`closed`)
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
            PRIMARY KEY (`id`),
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
    b.`closed`, b.`how`, b.`judge`, b.`why`, w.`name` AS `issuer_name`
]]
--@ Money that is on its way counts as held, so nobody pays it a second time
local HELD <const> = ([[
    COALESCE((SELECT SUM(p.`amount`) FROM `%s` p JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = %d WHERE p.`bill` = b.`id`), 0) AS `held`
]]):format(PARTS, PAYMENTS, M.BEGUN)
local WRITER <const> = ("LEFT JOIN `%s` w ON w.`uid` = b.`issuer`"):format(PEOPLE)

local function billOf(row)
    if not row then
        return nil
    end
    for _, name in ipairs({ "id", "kind", "uid", "issuer", "amount", "paid", "state", "back", "left", "x", "y", "created", "seen", "closed", "how", "judge", "held" }) do
        row[name] = whole(row[name]) or 0
    end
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

--@ Everything that is not over, of several players at once. identifier and name of who has to pay come with it
function Config.DatabaseOpenBills(identifiers)
    return billsOf(ask("query", ("SELECT %s, %s, o.`identifier`, o.`name` AS `owner_name` FROM `%s` o JOIN `%s` b ON b.`uid` = o.`uid` AND b.`state` IN (?, ?, ?) %s WHERE o.`identifier` IN (%s) ORDER BY b.`id`")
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
        query = ("INSERT INTO `%s` (%s) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(PAYMENTS, PAYMENT),
        values = { payment.id, payment.kind, payment.state, payment.uid or 0, payment.bill or 0, payment.how or 0, payment.money or 0, payment.bank or 0, payment.account or "" },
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

--@ What a payment is for: { { bill, amount }, ... }
function Config.DatabasePartsOf(id)
    local rows = ask("query", ("SELECT `bill`, `amount` FROM `%s` WHERE `payment` = ? ORDER BY `bill`"):format(PARTS), { id }) or {}
    for _, row in ipairs(rows) do
        row.bill, row.amount = whole(row.bill), whole(row.amount) or 0
    end
    return rows
end

--@ The money left the player for sure: every bill gets its part. Counts only once. Who pays a bill has seen it
---@return boolean ok
function Config.DatabaseTaken(id, now)
    local mine = ("JOIN `%s` p ON p.`bill` = b.`id` AND p.`payment` = ? JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = ?"):format(PARTS, PAYMENTS)
    return run({
        move(id, M.BEGUN, M.TURNING),
        {
            query = ("UPDATE `%s` b %s SET b.`paid` = b.`paid` + p.`amount`, b.`how` = y.`how`, b.`seen` = IF(b.`seen` = 0, ?, b.`seen`)"):format(BILLS, mine),
            values = { id, M.TURNING, now },
        },
        {
            query = ("UPDATE `%s` b %s SET b.`state` = ?, b.`closed` = ? WHERE b.`state` = ? AND b.`paid` >= b.`amount`"):format(BILLS, mine),
            values = { id, M.TURNING, B.PAID, now, B.OPEN },
        },
        move(id, M.TURNING, M.DONE),
    })
end

--@ The money never left the player
---@return boolean ok
function Config.DatabaseCancel(id)
    return run({
        move(id, M.BEGUN, M.CANCELLED),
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

--@ What waits here: { { agency, amount }, ... }, only of bills that were seen before that second. Bills that are being cancelled wait
---@param agencies string[]
function Config.DatabaseHeld(before, agencies)
    local rows = ask("query", ([[
        SELECT b.`agency`, SUM(p.`amount`) AS `amount` FROM `%s` p
        JOIN `%s` y ON y.`id` = p.`payment` AND y.`state` = ?
        JOIN `%s` b ON b.`id` = p.`bill` AND b.`seen` > 0 AND b.`seen` <= ? AND b.`state` <> ?
        WHERE p.`released` = %d AND b.`agency` IN (%s) GROUP BY b.`agency`
    ]]):format(PARTS, PAYMENTS, BILLS, B.HELD, marksFor(agencies)), join(M.DONE, before, B.TURNING, agencies)) or {}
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
            SET p.`released` = ? WHERE p.`released` = ?
        ]]):format(PARTS, PAYMENTS, BILLS),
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

--@ Where the money of a bill is: { { payment, state, amount, released, payout = state of the payout or 0, account = where that went }, ... }
function Config.DatabaseParts(bill)
    local rows = ask("query", ([[
        SELECT p.`payment`, y.`state`, p.`amount`, p.`released`, COALESCE(o.`state`, 0) AS `payout`, COALESCE(o.`account`, '') AS `account` FROM `%s` p
        JOIN `%s` y ON y.`id` = p.`payment` LEFT JOIN `%s` o ON p.`released` > ? AND o.`id` = p.`released` WHERE p.`bill` = ?
    ]]):format(PARTS, PAYMENTS, PAYMENTS), { B.GONE, bill }) or {}
    for _, row in ipairs(rows) do
        for _, name in ipairs({ "payment", "state", "amount", "released", "payout" }) do
            row[name] = whole(row[name]) or 0
        end
    end
    return rows
end

--@ The agency has some of the money already, so it is asked first. Nothing is paid on the bill any more meanwhile.
--@ When the bill is not in this state any more it has no number for the payment, and the database refuses all of it
---@param claw table { id, bill, money, account }
---@param why table { judge, text }
---@return boolean ok
function Config.DatabaseClaw(claw, state, why)
    return run({
        {
            query = ("UPDATE `%s` SET `back` = `state`, `judge` = ?, `why` = ? WHERE `id` = ? AND `state` = ?"):format(BILLS),
            values = { why.judge, why.text, claw.bill, state },
        },
        {
            query = ("INSERT INTO `%s` (`id`, `kind`, `state`, `bill`, `money`, `account`) VALUES (?, ?, ?, (SELECT `id` FROM `%s` WHERE `id` = ? AND `state` = ?), ?, ?)"):format(PAYMENTS, BILLS),
            values = { claw.id, B.CLAW, M.BEGUN, claw.bill, state, claw.money, claw.account },
        },
        { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(BILLS), values = { B.TURNING, claw.bill, state } },
    })
end

--@ The agency does not have it any more, everything stays as it was
---@return boolean ok
function Config.DatabaseUnclaw(id, bill)
    return run({
        move(id, M.BEGUN, M.CANCELLED),
        {
            query = ("UPDATE `%s` b JOIN `%s` y ON y.`id` = ? AND y.`state` = ? SET b.`state` = b.`back`, b.`judge` = 0, b.`why` = '' WHERE b.`id` = ? AND b.`state` = ?"):format(BILLS, PAYMENTS),
            values = { id, M.CANCELLED, bill, B.TURNING },
        },
    })
end

--@ The bill is over, and what was paid on it is owed to the player
---@param state integer What the bill has to be right now
---@param refund table { id }
---@param claw integer|nil The payment that got the money back from the agency
---@param why table|nil { judge, text }, nil when it is written already
---@return boolean ok
function Config.DatabaseRefund(bill, state, refund, claw, why, now)
    local list = {}
    if why then
        list[1] = { query = ("UPDATE `%s` SET `judge` = ?, `why` = ? WHERE `id` = ? AND `state` = ?"):format(BILLS), values = { why.judge, why.text, bill, state } }
    end
    if state ~= B.TURNING then
        list[#list + 1] = { query = ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(BILLS), values = { B.TURNING, bill, state } }
    end
    list[#list + 1] = {
        query = ("INSERT INTO `%s` (`id`, `kind`, `state`, `uid`, `bill`, `bank`) SELECT ?, ?, ?, b.`uid`, b.`id`, b.`paid` FROM `%s` b WHERE b.`id` = ? AND b.`state` = ? AND b.`paid` > 0")
            :format(PAYMENTS, BILLS),
        values = { refund.id, B.REFUND, M.OWED, bill, B.TURNING },
    }
    list[#list + 1] = {
        query = ("UPDATE `%s` p JOIN `%s` b ON b.`id` = p.`bill` AND b.`state` = ? SET p.`released` = ? WHERE p.`bill` = ?"):format(PARTS, BILLS),
        values = { B.TURNING, B.BACK, bill },
    }
    if claw then
        list[#list + 1] = move(claw, M.BEGUN, M.DONE)
    end
    list[#list + 1] = { query = ("UPDATE `%s` SET `state` = ?, `closed` = ? WHERE `id` = ? AND `state` = ?"):format(BILLS), values = { B.CANCELLED, now, bill, B.TURNING } }
    return run(list)
end

--@ Old rows

--@ Bills that are over for long, only when nothing of their money waits any more
---@return integer deleted
function Config.DatabaseCleanBills(before, most)
    local ids = {}
    for i, row in ipairs(ask("query", ([[
        SELECT b.`id` FROM `%s` b WHERE b.`closed` > 0 AND b.`closed` < ? AND b.`state` IN (?, ?, ?)
        AND NOT EXISTS (SELECT 1 FROM `%s` p WHERE p.`bill` = b.`id` AND p.`released` = ?)
        AND NOT EXISTS (SELECT 1 FROM `%s` p JOIN `%s` o ON o.`id` = p.`released` WHERE p.`bill` = b.`id` AND o.`state` = ?) LIMIT ?
    ]]):format(BILLS, PARTS, PARTS, PAYMENTS), { before, B.PAID, B.CANCELLED, B.DECLINED, B.HELD, M.BEGUN, most }) or {}) do
        ids[i] = whole(row.id)
    end
    if #ids == 0 then
        return 0
    end
    local done = run({
        { query = ("DELETE FROM `%s` WHERE `bill` IN (%s)"):format(PARTS, marksFor(ids)), values = ids },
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
