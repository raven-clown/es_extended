--@ Every database call of raven_garden goes through this file. Change a query here to use other tables or columns.
--@ sql/raven_garden.sql has the same tables
local PLANTS <const>, RAIN <const>, STATE <const> = "raven_garden_plants", "raven_garden_rain", "raven_garden_state"

--@ Where the framework keeps its characters, the marks of raven_garden are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_garden"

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

--@ Runs each time the resource starts
function Config.DatabaseCreate()
    --@ x, y and z are centimetres. at, born, water and grown belong to the clock of the garden, see raven_garden_state. op is a step that
    --@ is not over yet: 1 planted, 2 harvested, 3 fertilised, mover did it and arg is the fertiliser. gone is when staff removed it
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(32) NOT NULL,
            `owner` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL DEFAULT '',
            `x` INT NOT NULL,
            `y` INT NOT NULL,
            `z` INT NOT NULL,
            `heading` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `born` INT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `grown` INT UNSIGNED NOT NULL DEFAULT 0,
            `water` INT UNSIGNED NOT NULL DEFAULT 0,
            `food` VARCHAR(40) NOT NULL DEFAULT '',
            `op` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `mover` VARCHAR(64) NOT NULL DEFAULT '',
            `arg` VARCHAR(40) NOT NULL DEFAULT '',
            `gone` INT UNSIGNED NOT NULL DEFAULT 0,
            `gone_by` VARCHAR(64) NOT NULL DEFAULT '',
            PRIMARY KEY (`id`),
            KEY `owner` (`owner`),
            KEY `gone` (`gone`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PLANTS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `began` INT UNSIGNED NOT NULL,
            `ended` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`began`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(RAIN))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` TINYINT UNSIGNED NOT NULL,
            `skipped` BIGINT NOT NULL DEFAULT 0,
            `beat` BIGINT NOT NULL DEFAULT 0,
            `ids` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(STATE))
    ask("query", ("INSERT IGNORE INTO `%s` (`id`) VALUES (1)"):format(STATE))
end

--@ skipped are the seconds that did not count for the garden, beat the last second the server was alive, ids the highest number that may
--@ have been given to a plant
---@return table { skipped, beat, ids }
function Config.DatabaseState()
    local row = (ask("query", ("SELECT * FROM `%s` WHERE `id` = 1"):format(STATE)) or {})[1]
    if not row then
        error("the row of " .. STATE .. " is missing", 0)
    end
    return { skipped = whole(row.skipped), beat = whole(row.beat), ids = whole(row.ids) }
end

function Config.DatabaseClock(skipped, beat)
    ask("update", ("UPDATE `%s` SET `skipped` = ?, `beat` = ? WHERE `id` = 1"):format(STATE), { skipped, beat })
end

--@ Numbers up to this one are taken, so a plant never gets the number of an earlier one
function Config.DatabaseIds(ids)
    ask("update", ("UPDATE `%s` SET `ids` = GREATEST(`ids`, ?) WHERE `id` = 1"):format(STATE), { ids })
end

---@return table[] { from, till } in order
function Config.DatabaseRains()
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `began`, `ended` FROM `%s` ORDER BY `began`"):format(RAIN)) or {}) do
        out[#out + 1] = { from = whole(row.began), till = whole(row.ended) }
    end
    return out
end

function Config.DatabaseRain(from, till)
    ask("update", ("INSERT INTO `%s` (`began`, `ended`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `ended` = VALUES(`ended`)"):format(RAIN), { from, till })
end

--@ Rain no plant needs any more
function Config.DatabaseRainClean(before)
    ask("update", ("DELETE FROM `%s` WHERE `ended` < ?"):format(RAIN), { before })
end

local NUMBERS <const> = { "id", "x", "y", "z", "heading", "born", "at", "grown", "water", "op", "gone" }

local function plants(where, values)
    local rows = ask("query", ("SELECT * FROM `%s` WHERE %s"):format(PLANTS, where), values) or {}
    for _, row in ipairs(rows) do
        for _, name in ipairs(NUMBERS) do
            row[name] = whole(row[name])
        end
        row.x, row.y, row.z = row.x / 100, row.y / 100, row.z / 100
    end
    return rows
end

--@ The next plants that stand somewhere, in the order of their numbers
---@return table[]
function Config.DatabasePlants(after, most)
    return plants("`gone` = 0 AND `id` > ? ORDER BY `id` LIMIT ?", { after, most })
end

--@ Plants staff removed, the last one first
---@return table[]
function Config.DatabaseGone(most)
    return plants("`gone` > 0 ORDER BY `gone` DESC, `id` DESC LIMIT ?", { most })
end

--@ Writes a plant down before the seed leaves the player. An error means nobody knows whether it is there
---@param plant table
---@param op integer
---@return boolean written
function Config.DatabaseInsert(plant, op, mover)
    return ask("update", ([[
        INSERT INTO `%s` (`id`, `kind`, `owner`, `name`, `x`, `y`, `z`, `heading`, `born`, `at`, `grown`, `water`, `food`, `op`, `mover`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(PLANTS), {
        plant.id, plant.kind, plant.owner, plant.name, plant.x, plant.y, plant.z, plant.heading, plant.born, plant.at, plant.grown, plant.water, plant.food, op, mover,
    }) == 1
end

--@ Begins a step with a plant that stands there and has none open
---@return boolean begun
function Config.DatabaseBegin(id, op, mover, arg, at, grown, water)
    return ask("update", ([[
        UPDATE `%s` SET `op` = ?, `mover` = ?, `arg` = ?, `at` = ?, `grown` = ?, `water` = ? WHERE `id` = ? AND `op` = 0 AND `gone` = 0
    ]]):format(PLANTS), { op, mover, arg, at, grown, water, id }) == 1
end

--@ The step is over. food is the fertiliser the plant has from now on, nil leaves it
function Config.DatabaseClose(id, food)
    if food then
        ask("update", ("UPDATE `%s` SET `op` = 0, `mover` = '', `arg` = '', `food` = ? WHERE `id` = ?"):format(PLANTS), { food, id })
    else
        ask("update", ("UPDATE `%s` SET `op` = 0, `mover` = '', `arg` = '' WHERE `id` = ?"):format(PLANTS), { id })
    end
end

--@ A fertiliser without a step, together with how far the plant was when it got it
function Config.DatabaseFeed(id, food, at, grown, water)
    ask("update", ("UPDATE `%s` SET `food` = ?, `at` = ?, `grown` = ?, `water` = ? WHERE `id` = ?"):format(PLANTS), { food, at, grown, water, id })
end

function Config.DatabaseDelete(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ?"):format(PLANTS), { id })
end

local function growth(rows)
    local parts, values = {}, {}
    for i, row in ipairs(rows) do
        parts[i] = i == 1 and "SELECT ? AS `id`, ? AS `at`, ? AS `grown`, ? AS `water`" or "SELECT ?, ?, ?, ?"
        for _, value in ipairs({ row.id, row.at, row.grown, row.water }) do
            values[#values + 1] = value
        end
    end
    return ([[
        UPDATE `%s` AS `p` JOIN (%s) AS `n` ON `p`.`id` = `n`.`id` SET `p`.`at` = `n`.`at`, `p`.`grown` = `n`.`grown`, `p`.`water` = `n`.`water`
    ]]):format(PLANTS, table.concat(parts, " UNION ALL ")), values
end

--@ Water and growth of many plants in one command
---@param rows table[] { id, at, grown, water }
function Config.DatabaseSave(rows)
    local query, values = growth(rows)
    ask("update", query, values)
end

--@ The same without waiting, for the moment the resource stops
function Config.DatabaseSaveNow(rows)
    local query, values = growth(rows)
    MySQL.update(query, values)
end

function Config.DatabaseStopNow(skipped, beat, rain)
    if rain then
        MySQL.update(("INSERT INTO `%s` (`began`, `ended`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `ended` = VALUES(`ended`)"):format(RAIN), { rain.from, rain.till })
    end
    MySQL.update(("UPDATE `%s` SET `skipped` = ?, `beat` = ? WHERE `id` = 1"):format(STATE), { skipped, beat })
end

local function some(ids)
    local parts = {}
    for i = 1, #ids do
        parts[i] = "?"
    end
    return table.concat(parts, ", ")
end

--@ Staff took them away. at, grown and water stand still from now on
---@param rows table[] { id, at, grown, water }
function Config.DatabaseRemove(rows, when, by)
    Config.DatabaseSave(rows)
    local ids = {}
    for i, row in ipairs(rows) do
        ids[i] = row.id
    end
    local values = { when, by }
    table.move(ids, 1, #ids, 3, values)
    ask("update", ("UPDATE `%s` SET `gone` = ?, `gone_by` = ? WHERE `id` IN (%s)"):format(PLANTS, some(ids)), values)
end

--@ Puts one back, its time goes on from at
---@return boolean restored
function Config.DatabaseRestore(id, at)
    return ask("update", ("UPDATE `%s` SET `gone` = 0, `gone_by` = '', `at` = ? WHERE `id` = ? AND `gone` > 0"):format(PLANTS), { at, id }) == 1
end

---@param before integer Removed before this second
---@return integer deleted
function Config.DatabaseClean(before)
    return whole(ask("update", ("DELETE FROM `%s` WHERE `gone` > 0 AND `gone` < ? LIMIT 1000"):format(PLANTS), { before }))
end

--@ What the saved rows of players say
---@param identifiers string[]
---@return table<string, integer[]> marks An identifier without a row is missing
function Config.DatabaseMarks(identifiers)
    local out = {}
    local query = ("SELECT `%s` AS `who`, COALESCE(`%s`, '') AS `data` FROM `%s` WHERE `%s` IN (%s)"):format(USERS.identifier, USERS.metadata, USERS.table, USERS.identifier, some(identifiers))
    for _, row in ipairs(ask("query", query, identifiers) or {}) do
        local ok, data = pcall(json.decode, row.data == "" and "{}" or row.data)
        if not ok then
            error(("the metadata of %s can not be read"):format(row.who), 0)
        end
        out[row.who] = RavenMarks.read(type(data) == "table" and data[MARKS] or nil)
    end
    return out
end
