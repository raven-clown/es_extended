--@ Every database call of raven_rewards goes through this file. Change a query here to use other tables or columns
local PEOPLE <const>, DAYS <const>, CLAIMS <const> = "raven_rewards_people", "raven_rewards_days", "raven_rewards_claims"

--@ Where the framework keeps its characters, the marks of raven_rewards are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_rewards"

local Claim <const>, Book <const> = RewardClaim, RewardBook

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

local function whole(value)
    return math.tointeger(tonumber(value)) or 0
end

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_rewards.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` VARCHAR(80) NOT NULL,
            `start` INT NOT NULL DEFAULT 0,
            `last` INT NOT NULL DEFAULT -1,
            `count` INT UNSIGNED NOT NULL DEFAULT 0,
            `premium` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PEOPLE))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` VARCHAR(80) NOT NULL,
            `day` INT NOT NULL,
            `seconds` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`owner`, `day`),
            KEY `day` (`day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(DAYS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `owner` VARCHAR(80) NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `period` INT NOT NULL,
            `slot` INT UNSIGNED NOT NULL,
            `track` TINYINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(80) NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `step` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `things` TEXT NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `once` (`owner`, `kind`, `period`, `slot`, `track`),
            KEY `period` (`kind`, `period`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CLAIMS))
end

--@ The highest number there is, so new ones never meet an old one
---@return integer
function Config.DatabaseLast()
    return whole(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(CLAIMS)))
end

---@return table|nil { start, last, count, premium }
function Config.DatabasePerson(owner)
    local row = (ask("query", ("SELECT `start`, `last`, `count`, `premium` FROM `%s` WHERE `owner` = ?"):format(PEOPLE), { owner }) or {})[1]
    return row and { start = whole(row.start), last = whole(row.last), count = whole(row.count), premium = whole(row.premium) } or nil
end

---@param from integer The first day that is asked for
---@return table<integer, integer> seconds by day
function Config.DatabaseDays(owner, from)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `day`, `seconds` FROM `%s` WHERE `owner` = ? AND `day` >= ?"):format(DAYS), { owner, from }) or {}) do
        out[whole(row.day)] = whole(row.seconds)
    end
    return out
end

--@ Everything somebody took since a day, and whatever is still on its way
---@param from integer
---@return table[] { { id, kind, period, slot, track, identifier, state, step, things }, ... }
function Config.DatabaseClaims(owner, from)
    local rows = ask("query", ("SELECT * FROM `%s` WHERE `owner` = ? AND (`period` >= ? OR `state` = ?) ORDER BY `id`"):format(CLAIMS), { owner, from, Claim.BEGUN }) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "kind", "period", "slot", "track", "state", "step" }) do
            row[field] = whole(row[field])
        end
        local ok, things = pcall(json.decode, row.things)
        row.things = ok and Claim.things(things) or nil
    end
    return rows
end

--@ Writes the time of many people at once. A day never gets less than it has
---@param rows table[] { { owner, day, seconds }, ... }
function Config.DatabaseSaveDays(rows)
    local marks, values = {}, {}
    for i, row in ipairs(rows) do
        marks[i] = "(?, ?, ?)"
        for n = 1, 3 do
            values[#values + 1] = row[n]
        end
    end
    ask("query", ("INSERT INTO `%s` (`owner`, `day`, `seconds`) VALUES %s ON DUPLICATE KEY UPDATE `seconds` = GREATEST(`seconds`, VALUES(`seconds`))"):format(DAYS, table.concat(marks, ", ")), values)
end

---@param rows table[] { { owner, start, last, count }, ... }
function Config.DatabaseSavePeople(rows)
    local marks, values = {}, {}
    for i, row in ipairs(rows) do
        marks[i] = "(?, ?, ?, ?)"
        for n = 1, 4 do
            values[#values + 1] = row[n]
        end
    end
    ask("query", ("INSERT INTO `%s` (`owner`, `start`, `last`, `count`) VALUES %s ON DUPLICATE KEY UPDATE `start` = VALUES(`start`), `last` = VALUES(`last`), `count` = VALUES(`count`)"):format(PEOPLE, table.concat(marks, ", ")), values)
end

---@param till integer Seconds since 1970, 0 takes it away
function Config.DatabasePremium(owner, till)
    ask("query", ("INSERT INTO `%s` (`owner`, `premium`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `premium` = VALUES(`premium`)"):format(PEOPLE), { owner, till })
end

--@ Writes a reward down before anything is handed out. The key of the table lets each one in once, whoever asks and how often. An error
--@ means nobody knows whether it is there
---@param row table { id, owner, kind, period, slot, track, identifier, things }
---@return boolean written false when there was one already
function Config.DatabaseBegin(row)
    return ask("update", ([[
        INSERT IGNORE INTO `%s` (`id`, `owner`, `kind`, `period`, `slot`, `track`, `identifier`, `state`, `step`, `things`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0, ?)
    ]]):format(CLAIMS), { row.id, row.owner, row.kind, row.period, row.slot, row.track, row.identifier, Claim.BEGUN, json.encode(row.things) }) == 1
end

--@ How far it is, see shared/domain/claim.lua
function Config.DatabaseStep(id, step)
    ask("update", ("UPDATE `%s` SET `step` = ? WHERE `id` = ? AND `state` = ?"):format(CLAIMS), { step, id, Claim.BEGUN })
end

--@ A vehicle in it got another plate
function Config.DatabaseThings(id, things)
    ask("update", ("UPDATE `%s` SET `things` = ? WHERE `id` = ? AND `state` = ?"):format(CLAIMS), { json.encode(things), id, Claim.BEGUN })
end

function Config.DatabaseDone(id)
    ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ?"):format(CLAIMS), { Claim.DONE, id })
end

--@ Nothing of it was handed out, so it can be taken again
function Config.DatabaseCancel(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ? AND `state` = ? AND `step` = 0"):format(CLAIMS), { id, Claim.BEGUN })
end

--@ Old rows. What was taken for days in a row stays as long as these days go on
---@param before integer Days below this one
function Config.DatabaseClean(before)
    ask("update", ("DELETE FROM `%s` WHERE `day` < ? LIMIT 20000"):format(DAYS), { before })
    ask("update", ("DELETE FROM `%s` WHERE `kind` IN (?, ?) AND `period` < ? AND `state` = ? LIMIT 20000"):format(CLAIMS), { Book.TODAY, Book.CALENDAR, before, Claim.DONE })
    ask("update", ([[
        DELETE `c` FROM `%s` `c` JOIN `%s` `p` ON `p`.`owner` = `c`.`owner`
        WHERE `c`.`kind` = ? AND `c`.`period` < ? AND `c`.`period` < `p`.`start` AND `c`.`state` = ?
    ]]):format(CLAIMS, PEOPLE), { Book.STREAK, before, Claim.DONE })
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
