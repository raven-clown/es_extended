--@ Every database call of raven_crafting goes through this file. Change a query here to use other tables or columns
local TABLE <const> = "raven_crafting"

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_crafting.sql has the same statement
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

--@ Rows of { name, points, since } of one player. A name is a guarantee, or "limit:" and what is limited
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

--@ The vaults of nc_vault in one group. owner limits them to one player, nil finds the vault of a job
function Config.DatabaseVaults(group, owner)
    if owner then
        return MySQL.query.await("SELECT `_id` AS `id`, `name` FROM `nc_vault` WHERE `group` = ? AND `owner` = ?", { group, owner })
    end
    return MySQL.query.await("SELECT `_id` AS `id`, `name` FROM `nc_vault` WHERE `group` = ? LIMIT 1", { group })
end
