--@ Every database call of raven_market goes through this file. Change a query here to use other tables or columns
local ORDERS <const> = "raven_market_orders"

--@ Where the framework keeps its characters, the marks of raven_market are in their metadata
local USERS <const> = { table = "users", identifier = "identifier", metadata = "metadata" }
local MARKS <const> = "raven_market"

local M <const> = RavenMarks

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

function Config.DatabaseReady(start)
    MySQL.ready(start)
end

--@ Runs once when the resource starts. sql/raven_market.sql has the same statement
function Config.DatabaseCreate()
    ask("query", ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `gang` INT UNSIGNED NOT NULL,
            `shop` VARCHAR(40) NOT NULL,
            `price` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `name` VARCHAR(60) NOT NULL,
            `count` BIGINT UNSIGNED NOT NULL,
            `ammo` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `plate` VARCHAR(12) NOT NULL DEFAULT '',
            `forgang` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `state` (`state`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ORDERS))
end

--@ The highest number there is, so new ones never meet an old one
---@return integer
function Config.DatabaseLast()
    return math.tointeger(tonumber(ask("scalar", ("SELECT COALESCE(MAX(`id`), 0) FROM `%s`"):format(ORDERS)))) or 0
end

--@ Writes a purchase down before any ticket is taken. An error means nobody knows whether it is there
---@param order table { id, identifier, gang, shop, price, kind, name, count, ammo, plate, forgang }
---@return boolean written
function Config.DatabaseBegin(order)
    return ask("update", ([[
        INSERT INTO `%s` (`id`, `state`, `identifier`, `gang`, `shop`, `price`, `kind`, `name`, `count`, `ammo`, `plate`, `forgang`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ]]):format(ORDERS), {
        order.id, M.BEGUN, order.identifier, order.gang, order.shop, order.price, order.kind, order.name, order.count, order.ammo or 0, order.plate or "", order.forgang and 1 or 0,
    }) == 1
end

---@param state integer Marks.DONE or Marks.CANCELLED
---@return boolean changed false when it was over already
function Config.DatabaseFinish(id, state)
    return ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` IN (?, ?)"):format(ORDERS), { state, id, M.BEGUN, MarketOrder.REFUSED }) == 1
end

--@ The buyer can not have it. Only the tickets still have to go back
function Config.DatabaseRefused(id)
    ask("update", ("UPDATE `%s` SET `state` = ? WHERE `id` = ? AND `state` = ?"):format(ORDERS), { MarketOrder.REFUSED, id, M.BEGUN })
end

--@ Purchases that are not over yet
---@return table[] With refused = true where only the tickets still have to go back
function Config.DatabaseOpen()
    local rows = ask("query", ("SELECT * FROM `%s` WHERE `state` IN (?, ?) ORDER BY `id`"):format(ORDERS), { M.BEGUN, MarketOrder.REFUSED }) or {}
    for _, row in ipairs(rows) do
        for _, field in ipairs({ "id", "gang", "price", "kind", "count", "ammo" }) do
            row[field] = math.tointeger(tonumber(row[field]))
        end
        row.forgang = tonumber(row.forgang) == 1 or row.forgang == true
        row.plate = row.plate ~= "" and row.plate or nil
        row.refused = tonumber(row.state) == MarketOrder.REFUSED
    end
    return rows
end

---@param before integer Numbers below this one
function Config.DatabaseClean(before)
    ask("update", ("DELETE FROM `%s` WHERE `state` NOT IN (?, ?) AND `id` < ? LIMIT 5000"):format(ORDERS), { M.BEGUN, MarketOrder.REFUSED, before })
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
    return M.read(type(data) == "table" and data[MARKS] or nil)
end
