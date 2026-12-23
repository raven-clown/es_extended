--@ Every database call of raven_itemset goes through this file. Change a query here to use other tables or columns
local TABLE <const> = "raven_itemset"

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_itemset.sql has the same statement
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

local WAITING <const> = "raven_itemset_waiting"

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
