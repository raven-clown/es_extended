--@ Every database call of raven_ambulance goes through this file. Change a query here to use other tables or columns
local DOWNS <const>, CASES <const> = "raven_ambulance_downs", "raven_ambulance_cases"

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
            PRIMARY KEY (`id`),
            KEY `step` (`step`),
            KEY `ended` (`ended`),
            KEY `bill` (`bill`),
            KEY `patient` (`patient`, `ended`),
            KEY `medic` (`medic`, `ended`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CASES))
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

---@param case table { id, how, patient, patientName, medic, medicName, since, called, ended, cause, mode, place, x, y, z, fee, step, counts }
local function insertCase(case)
    return ([[
        INSERT INTO `%s` (`id`, `how`, `patient`, `patient_name`, `medic`, `medic_name`, `since`, `called`, `ended`, `cause`, `mode`, `place`, `x`, `y`, `z`, `fee`, `step`, `counts`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `id` = `id`
    ]]):format(CASES), {
        case.id, case.how, case.patient, case.patientName, case.medic or "", case.medicName or "", case.since, case.called or 0, case.ended, case.cause or 0, case.mode or "", case.place or "",
        case.x, case.y, case.z, case.fee or 0, case.step or 0, case.counts and 1 or 0,
    }
end

--@ Somebody is up again: their case is written and they are not down any more, both or neither
---@param case table|nil nil when it is not kept
function Config.DatabaseUp(identifier, id, case)
    local queries = { { ("DELETE FROM `%s` WHERE `identifier` = ? AND `id` = ?"):format(DOWNS), { identifier, id } } }
    if case then
        local query, values = insertCase(case)
        queries[2] = { query, values }
    end
    if ask("transaction", queries) ~= true then
        error("the case could not be written", 0)
    end
end

--@ A treatment of somebody who was not down
function Config.DatabaseCase(case)
    local query, values = insertCase(case)
    ask("query", query, values)
end

--@ The way of a fee, see server/fees.lua
---@param from integer
---@return boolean changed false when somebody else did it already
function Config.DatabaseFee(id, from, to, paid, bill)
    return ask("update", ("UPDATE `%s` SET `step` = ?, `paid` = ?, `bill` = ? WHERE `id` = ? AND `step` = ?"):format(CASES), { to, paid, bill, id, from }) == 1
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

--@ raven_billing says what a bill costs now and what was paid of it
function Config.DatabaseBill(bill, fee, paid)
    ask("update", ("UPDATE `%s` SET `fee` = ?, `paid` = ? WHERE `bill` = ? AND `bill` > 0"):format(CASES), { fee, paid, bill })
end

---@param before integer os.time
---@return integer deleted
function Config.DatabaseClean(before)
    ask("update", ("DELETE FROM `%s` WHERE `here` = 0 AND `seen` < ? LIMIT 5000"):format(DOWNS), { before })
    return int(ask("update", ("DELETE FROM `%s` WHERE `ended` < ? AND `step` = 0 LIMIT 5000"):format(CASES), { before }))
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
