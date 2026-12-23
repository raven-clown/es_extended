--@ Every database call of raven_gameshop goes through this file. Change a query here to use other tables or columns
local TABLE <const> = "raven_gameshop"

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_gameshop.sql has the same statement
function Config.DatabaseCreate()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(100) NOT NULL,
            `points` INT UNSIGNED NOT NULL DEFAULT 0,
            `since` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(TABLE))
end

--@ Rows of { name, points, since } of one player. A name says what is counted: guarantee, lock, stock or limit
function Config.DatabaseLoad(identifier)
    return MySQL.query.await(("SELECT `name`, `points`, `since` FROM `%s` WHERE `identifier` = ?"):format(TABLE), { identifier })
end

--@ rows = { { identifier, name, points, since }, ... }, at most 200 at once. Waits until they are written
function Config.DatabaseSave(rows)
    local marks, values = {}, {}
    for i = 1, #rows do
        marks[i] = "(?, ?, ?, ?)"
        for c = 1, 4 do
            values[#values + 1] = rows[i][c]
        end
    end
    return MySQL.update.await(("INSERT INTO `%s` (`identifier`, `name`, `points`, `since`) VALUES %s ON DUPLICATE KEY UPDATE `points` = VALUES(`points`), `since` = VALUES(`since`)")
        :format(TABLE, table.concat(marks, ", ")), values)
end

--@ Rows that count nothing any more
function Config.DatabaseClean()
    return MySQL.update.await(("DELETE FROM `%s` WHERE `points` = 0"):format(TABLE))
end

--@ Forgets one counter of everybody. owner = only this one, name = nil is everything of the owner
function Config.DatabaseForget(name, owner)
    if not name then
        return MySQL.update.await(("DELETE FROM `%s` WHERE `identifier` = ?"):format(TABLE), { owner })
    end
    if owner then
        return MySQL.update.await(("DELETE FROM `%s` WHERE `name` = ? AND `identifier` = ?"):format(TABLE), { name, owner })
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `name` = ?"):format(TABLE), { name })
end

--@ Whether there is such a player, asked before somebody who is not here gets their first points
function Config.DatabaseKnows(identifier)
    return MySQL.scalar.await("SELECT 1 FROM `users` WHERE `identifier` = ?", { identifier }) ~= nil
end

local WAITING <const> = "raven_gameshop_waiting"

--@ What did not reach the player yet, one row for each of them
function Config.DatabaseCreateWaiting()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `things` MEDIUMTEXT NOT NULL,
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WAITING))
end

--@ The text of DatabaseSaveWaiting, or nil when nothing waits
function Config.DatabaseLoadWaiting(identifier)
    return MySQL.scalar.await(("SELECT `things` FROM `%s` WHERE `identifier` = ?"):format(WAITING), { identifier })
end

--@ things is a text, nil takes the row away. Waits until it is written
function Config.DatabaseSaveWaiting(identifier, things)
    if not things then
        return MySQL.update.await(("DELETE FROM `%s` WHERE `identifier` = ?"):format(WAITING), { identifier })
    end
    return MySQL.update.await(("INSERT INTO `%s` (`identifier`, `things`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `things` = VALUES(`things`)"):format(WAITING), { identifier, things })
end

--@ Only used without raven_garage
function Config.DatabaseAddVehicle(owner, plate, props, vtype)
    return (pcall(MySQL.insert.await, "INSERT INTO `owned_vehicles` (`owner`, `plate`, `vehicle`, `type`, `stored`) VALUES (?, ?, ?, ?, 1)", { owner, plate, props, vtype }))
end

local ORDERS <const> = "raven_gameshop_orders"
local ORDER <const> = "`id`, `identifier`, `name`, `package`, `channel`, `amount`, `received`, `points`, `bonus`, `first`, `things`, `status`, `given`, `byhand`, `ref`, `sender`, `proof`, `note`, `created`, `paid`"

--@ Every top up. byhand is 1 when the staff or a script said that the money is there, and not a slip. amount and received are in hundredths, created and paid are Unix times
--@ status: 1 waits for the money, 2 is being checked, 3 paid, 4 the staff decides, 5 refused, 6 cancelled or too late
function Config.DatabaseCreateOrders()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `package` VARCHAR(64) NULL,
            `channel` VARCHAR(64) NOT NULL,
            `amount` INT UNSIGNED NOT NULL,
            `received` INT UNSIGNED NULL,
            `points` INT UNSIGNED NOT NULL DEFAULT 0,
            `bonus` INT UNSIGNED NOT NULL DEFAULT 0,
            `first` INT UNSIGNED NOT NULL DEFAULT 0,
            `things` TEXT NULL,
            `status` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `given` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `byhand` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `ref` VARCHAR(100) NULL,
            `sender` VARCHAR(100) NULL,
            `proof` VARCHAR(500) NULL,
            `note` VARCHAR(255) NULL,
            `created` BIGINT UNSIGNED NOT NULL,
            `paid` BIGINT UNSIGNED NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `ref` (`ref`),
            KEY `owner` (`identifier`, `id`),
            KEY `state` (`status`, `given`),
            KEY `proof` (`proof`(64)),
            KEY `hand` (`byhand`, `received`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ORDERS))
end

---@return integer id
function Config.DatabaseAddOrder(order)
    return MySQL.insert.await(("INSERT INTO `%s` (`identifier`, `name`, `package`, `channel`, `amount`, `points`, `bonus`, `first`, `things`, `status`, `created`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(ORDERS),
        { order.identifier, order.name, order.package, order.channel, order.amount, order.points, order.bonus, order.first, order.things, order.status, order.created })
end

function Config.DatabaseOrder(id)
    return MySQL.single.await(("SELECT %s FROM `%s` WHERE `id` = ?"):format(ORDER, ORDERS), { id })
end

--@ The order a player has not finished, nil when there is none
function Config.DatabaseOpenOrder(identifier)
    return MySQL.single.await(("SELECT %s FROM `%s` WHERE `identifier` = ? AND `status` IN (1, 2) ORDER BY `id` DESC LIMIT 1"):format(ORDER, ORDERS), { identifier })
end

--@ The newest first. status = nil is all of them, identifier = nil everybody
function Config.DatabaseOrders(identifier, status, rows)
    local where, values = {}, {}
    if identifier then
        where[#where + 1], values[#values + 1] = "`identifier` = ?", identifier
    end
    if status then
        where[#where + 1], values[#values + 1] = "`status` = ?", status
    end
    values[#values + 1] = rows
    return MySQL.query.await(("SELECT %s FROM `%s` %s ORDER BY `id` DESC LIMIT ?"):format(ORDER, ORDERS, #where > 0 and "WHERE " .. table.concat(where, " AND ") or ""), values)
end

--@ Changes an order only while it still has the status from, so two answers at once never both count. A ref that is there already
--@ makes the query fail
---@param set table { status, ref, received, points, bonus, things, sender, proof, note, paid, byhand }, only what changes. false empties a column
---@return integer rows 0 when somebody was faster
function Config.DatabaseMoveOrder(id, from, set)
    local names, values = {}, {}
    for _, name in ipairs({ "status", "ref", "received", "points", "bonus", "things", "sender", "proof", "note", "paid", "byhand" }) do
        if set[name] == false then
            names[#names + 1] = ("`%s` = NULL"):format(name)
        elseif set[name] ~= nil then
            names[#names + 1], values[#values + 1] = ("`%s` = ?"):format(name), set[name]
        end
    end
    values[#values + 1], values[#values + 2] = id, from
    return MySQL.update.await(("UPDATE `%s` SET %s WHERE `id` = ? AND `status` = ?"):format(ORDERS, table.concat(names, ", ")), values)
end

---@return table|nil order { id, identifier, status }
function Config.DatabaseOrderOf(ref)
    return MySQL.single.await(("SELECT `id`, `identifier`, `status` FROM `%s` WHERE `ref` = ?"):format(ORDERS), { ref })
end

--@ Another order with the same proof
---@return integer|nil id
function Config.DatabaseProofOf(proof, id)
    return MySQL.scalar.await(("SELECT `id` FROM `%s` WHERE `proof` = ? AND `id` <> ? ORDER BY `id` DESC LIMIT 1"):format(ORDERS), { proof, id })
end

--@ An order over the same money the staff or a script accepted. The number they gave may be missing or wrong
---@param since integer When the money was sent, with the time the clocks may be off
---@return integer|nil id
function Config.DatabaseByHand(received, since)
    return MySQL.scalar.await(("SELECT `id` FROM `%s` WHERE `byhand` = 1 AND `received` = ? AND `status` = 3 AND `paid` >= ? LIMIT 1"):format(ORDERS), { received, since })
end

--@ Marks an order as given and adds the points of the player in one step, so a crash gives both or none. An order that was given adds nothing
---@param count integer How many points the order brings, may be 0
---@return boolean given
function Config.DatabaseGiveOrder(id, identifier, name, count, now)
    local queries = {}
    if count > 0 then
        queries[1] = {
            query = ("INSERT INTO `%s` (`identifier`, `name`, `points`, `since`) SELECT ?, ?, ?, ? FROM `%s` AS `o` WHERE `o`.`id` = ? AND `o`.`status` = 3 AND `o`.`given` = 0 ON DUPLICATE KEY UPDATE `points` = `%s`.`points` + VALUES(`points`), `since` = VALUES(`since`)"):format(TABLE, ORDERS, TABLE),
            values = { identifier, name, count, now, id },
        }
    end
    queries[#queries + 1] = { query = ("UPDATE `%s` SET `given` = 1 WHERE `id` = ? AND `status` = 3 AND `given` = 0"):format(ORDERS), values = { id } }
    return MySQL.transaction.await(queries) == true
end

--@ Paid, but the server stopped before the player got it
function Config.DatabaseOwedOrders()
    return MySQL.query.await(("SELECT %s FROM `%s` WHERE `status` = 3 AND `given` = 0 ORDER BY `id` LIMIT 500"):format(ORDER, ORDERS))
end

--@ The server stopped while an order was checked. A gift link may be used up already, so the staff looks at those
function Config.DatabaseFreeOrders()
    MySQL.update.await(("UPDATE `%s` SET `status` = 4, `note` = 'the server stopped while it was checked' WHERE `status` = 2 AND `ref` IS NOT NULL"):format(ORDERS))
    return MySQL.update.await(("UPDATE `%s` SET `status` = 1 WHERE `status` = 2"):format(ORDERS))
end

--@ Orders nobody paid
function Config.DatabaseLateOrders(before)
    return MySQL.update.await(("UPDATE `%s` SET `status` = 6 WHERE `status` = 1 AND `created` < ?"):format(ORDERS), { before })
end

local HISTORY <const> = "raven_gameshop_history"

--@ What players opened, for the window. The logs know more
function Config.DatabaseCreateHistory()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `set` VARCHAR(64) NOT NULL,
            `count` SMALLINT UNSIGNED NOT NULL,
            `paid` TEXT NOT NULL,
            `got` MEDIUMTEXT NOT NULL,
            `at` BIGINT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `owner` (`identifier`, `id`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(HISTORY))
end

--@ rows = { { identifier, set, count, paid, got, at }, ... }, at most 100 at once
function Config.DatabaseAddHistory(rows)
    local marks, values = {}, {}
    for i = 1, #rows do
        marks[i] = "(?, ?, ?, ?, ?, ?)"
        for c = 1, 6 do
            values[#values + 1] = rows[i][c]
        end
    end
    return MySQL.update.await(("INSERT INTO `%s` (`identifier`, `set`, `count`, `paid`, `got`, `at`) VALUES %s"):format(HISTORY, table.concat(marks, ", ")), values)
end

function Config.DatabaseHistory(identifier, rows)
    return MySQL.query.await(("SELECT `set`, `count`, `paid`, `got`, `at` FROM `%s` WHERE `identifier` = ? ORDER BY `id` DESC LIMIT ?"):format(HISTORY), { identifier, rows })
end

function Config.DatabaseCleanHistory(before)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `at` < ?"):format(HISTORY), { before })
end
