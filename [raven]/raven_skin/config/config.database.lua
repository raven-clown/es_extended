--@ Every database call of raven_skin goes through this file. Change a query here to use other tables or columns
local OUTFITS <const>, LOCKS <const> = "raven_skin_outfits", "raven_skin_locks"

--@ Where the framework keeps its characters. What somebody paid for and the slots they bought are in their metadata, next to the money
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local NOTE <const> = "raven_skin"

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
    return math.tointeger(tonumber(value))
end

local function read(text, what)
    local ok, data = pcall(json.decode, text)
    if not ok or type(data) ~= "table" then
        Console.error("database", "%s can not be read", what)
        return nil
    end
    return data
end

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_skin.sql has the same statements
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(60) NOT NULL,
            `sex` TINYINT UNSIGNED NOT NULL,
            `data` TEXT NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(OUTFITS))
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `sex` TINYINT UNSIGNED NOT NULL,
            `part` VARCHAR(20) NOT NULL,
            `piece` SMALLINT UNSIGNED NOT NULL,
            `colour` SMALLINT NOT NULL,
            `who` TEXT NOT NULL,
            `made_by` VARCHAR(100) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `piece` (`sex`, `part`, `piece`, `colour`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LOCKS))
end

--@ What the saved row of a player says about raven_skin, nil without a row
---@return table|nil note
function Config.DatabaseNote(identifier)
    local text = ask("scalar", ("SELECT COALESCE(`%s`, '') FROM `%s` WHERE `%s` = ?"):format(USERS.metadata, USERS.table, USERS.identifier), { identifier })
    if text == nil then
        return nil
    end
    local ok, data = pcall(json.decode, text == "" and "{}" or text)
    if not ok then
        error(("the metadata of %s can not be read"):format(identifier))
    end
    local note = type(data) == "table" and data[NOTE]
    return type(note) == "table" and note or {}
end

---@return table[] outfits { { id, name, sex, clothes }, ... }
function Config.DatabaseOutfits(identifier)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `id`, `name`, `sex`, `data` FROM `%s` WHERE `identifier` = ? ORDER BY `id`"):format(OUTFITS), { identifier }) or {}) do
        local clothes = read(row.data, ("outfit %s of %s"):format(row.id, identifier))
        if clothes then
            out[#out + 1] = { id = whole(row.id), name = row.name, sex = whole(row.sex) or 0, clothes = clothes }
        end
    end
    return out
end

---@return integer id
function Config.DatabaseOutfitAdd(identifier, outfit)
    local id = whole(ask("insert", ("INSERT INTO `%s` (`identifier`, `name`, `sex`, `data`, `at`) VALUES (?, ?, ?, ?, ?)"):format(OUTFITS), {
        identifier, outfit.name, outfit.sex, json.encode(outfit.clothes), os.time(),
    }))
    return id or error("the outfit got no number", 0)
end

function Config.DatabaseOutfitName(identifier, id, name)
    ask("update", ("UPDATE `%s` SET `name` = ? WHERE `id` = ? AND `identifier` = ?"):format(OUTFITS), { name, id, identifier })
end

function Config.DatabaseOutfitDrop(identifier, id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ? AND `identifier` = ?"):format(OUTFITS), { id, identifier })
end

---@return table[] locks { { id, sex, part, piece, colour, who, by, at }, ... }, who as SkinWho.pack writes it
function Config.DatabaseLocks()
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT * FROM `%s` ORDER BY `id`"):format(LOCKS)) or {}) do
        out[#out + 1] = {
            id = whole(row.id), sex = whole(row.sex), part = row.part, piece = whole(row.piece), colour = whole(row.colour), who = read(row.who, "lock " .. tostring(row.id)), by = row.made_by, at = whole(row.at),
        }
    end
    return out
end

--@ A piece that is locked already gets the new rule and keeps its number
---@return integer id
function Config.DatabaseLockPut(lock)
    ask("insert", ([[
        INSERT INTO `%s` (`sex`, `part`, `piece`, `colour`, `who`, `made_by`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `who` = VALUES(`who`), `made_by` = VALUES(`made_by`), `at` = VALUES(`at`)
    ]]):format(LOCKS), { lock.sex, lock.part, lock.piece, lock.colour, json.encode(lock.who), lock.by, lock.at })
    return whole(ask("scalar", ("SELECT `id` FROM `%s` WHERE `sex` = ? AND `part` = ? AND `piece` = ? AND `colour` = ?"):format(LOCKS), { lock.sex, lock.part, lock.piece, lock.colour }))
        or error("the lock got no number", 0)
end

function Config.DatabaseLockDrop(id)
    ask("update", ("DELETE FROM `%s` WHERE `id` = ?"):format(LOCKS), { id })
end
