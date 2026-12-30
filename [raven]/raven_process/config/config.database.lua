--@ Every database call of raven_process goes through this file. Only furnaces are kept there
local FURNACES <const> = "raven_process_furnaces"

--@ Where the framework keeps its characters, the marks of raven_process are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_process"

local F <const> = ProcessFurnace

--@ ms an answer is waited for. Without a connection there would never be one
local PATIENCE <const> = 15000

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

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_process.sql has the same statement
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `place` VARCHAR(40) NOT NULL,
            `slot` TINYINT UNSIGNED NOT NULL,
            `recipe` VARCHAR(130) NOT NULL,
            `rounds` INT UNSIGNED NOT NULL,
            `taken` INT UNSIGNED NOT NULL DEFAULT 0,
            `uses` TEXT NOT NULL,
            `duration` INT UNSIGNED NOT NULL,
            `extra` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `seed` INT UNSIGNED NOT NULL,
            `since` BIGINT UNSIGNED NOT NULL,
            `turn` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `upto` INT UNSIGNED NOT NULL DEFAULT 0,
            `ends` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `furnace` (`identifier`, `place`, `slot`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(FURNACES))
end

--@ Asked when no place has furnaces, the table is only made for those that do
---@return boolean
function Config.DatabaseThere()
    return (tonumber(ask("scalar", "SELECT COUNT(*) FROM `information_schema`.`tables` WHERE `table_schema` = DATABASE() AND `table_name` = ?", { FURNACES })) or 0) > 0
end

--@ The highest number there is, so new ones never meet an old one
---@return integer
function Config.DatabaseLast()
    return math.tointeger(tonumber(ask("scalar", ("SELECT GREATEST(COALESCE(MAX(`id`), 0), COALESCE(MAX(`turn`), 0)) FROM `%s`"):format(FURNACES)))) or 0
end

--@ How many furnaces are filled in every place: { { place, count }, ... }
---@return table[]
function Config.DatabasePlaces()
    return ask("query", ("SELECT `place`, COUNT(*) AS `count` FROM `%s` GROUP BY `place`"):format(FURNACES)) or {}
end

--@ All furnaces of a player. uses comes back as a table, nil when nobody can read it
---@param identifier string
---@return table[]
function Config.DatabaseFurnaces(identifier)
    local rows = ask("query", ("SELECT * FROM `%s` WHERE `identifier` = ? ORDER BY `place`, `slot`"):format(FURNACES), { identifier }) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "state", "slot", "rounds", "taken", "duration", "extra", "seed", "since", "turn", "upto", "ends" }) do
            row[field] = math.tointeger(tonumber(row[field])) or 0
        end
        local ok, uses = pcall(json.decode, row.uses)
        row.uses = ok and type(uses) == "table" and uses or nil
    end
    return rows
end

--@ Written down before anything leaves the bag. An error means nobody knows whether it is there
---@param row table
---@return boolean written
function Config.DatabaseFill(row)
    return ask("update", ([[
        INSERT INTO `%s` (`id`, `state`, `identifier`, `place`, `slot`, `recipe`, `rounds`, `uses`, `duration`, `extra`, `seed`, `since`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(FURNACES), { row.id, F.BEGUN, row.identifier, row.place, row.slot, row.recipe, row.rounds, json.encode(row.uses), row.duration, row.extra, row.seed, row.since }) == 1
end

---@return boolean changed
function Config.DatabaseBurn(id)
    return ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(FURNACES), { F.BURNS, id, F.BEGUN }) == 1
end

--@ Takes a row away that never got anything
function Config.DatabaseDrop(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ? AND `state` = ?"):format(FURNACES), { id, F.BEGUN })
end

--@ Only one of two at the same moment gets a yes: the row has to be the way it was read
---@param row table as it was read
---@param turn integer the number of this take
---@param upto integer the last round that is taken out
---@param ends boolean the furnace is empty afterwards
---@return boolean mine
function Config.DatabaseOwe(row, turn, upto, ends)
    return ask("update", ("UPDATE `%s` SET `state` = ?, `turn` = ?, `upto` = ?, `ends` = ? WHERE `id` = ? AND `state` = ? AND `taken` = ?"):format(FURNACES),
        { F.OWED, turn, upto, ends and 1 or 0, row.id, F.BURNS, row.taken }) == 1
end

--@ Nothing was handed out, the furnace is as before
function Config.DatabaseBack(id, turn)
    ask("update", ("UPDATE `%s` SET `state` = ?, `turn` = 0, `upto` = 0, `ends` = 0 WHERE `id` = ? AND `state` = ? AND `turn` = ?"):format(FURNACES), { F.BURNS, id, F.OWED, turn })
end

--@ The player has what was taken out
---@param ends boolean the furnace is empty now
function Config.DatabaseClose(id, turn, ends)
    if ends then
        return ask("update", ("DELETE FROM `%s` WHERE `id` = ? AND `state` = ? AND `turn` = ?"):format(FURNACES), { id, F.OWED, turn })
    end
    ask("update", ("UPDATE `%s` SET `state` = ?, `taken` = `upto`, `turn` = 0, `upto` = 0 WHERE `id` = ? AND `state` = ? AND `turn` = ?"):format(FURNACES),
        { F.BURNS, id, F.OWED, turn })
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
