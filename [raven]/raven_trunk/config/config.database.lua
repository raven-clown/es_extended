--@ Every database call of raven_trunk goes through this file. Change a query here to use other tables or columns
--@ items, accounts and weapons are JSON text

function Config.DatabaseReady(fn)
    MySQL.ready(fn)
end

function Config.DatabaseCreate()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `raven_trunk` (
            `plate` VARCHAR(12) NOT NULL,
            `items` LONGTEXT NULL,
            `accounts` LONGTEXT NULL,
            `weapons` LONGTEXT NULL,
            PRIMARY KEY (`plate`)
        ) ENGINE=InnoDB
    ]])
    MySQL.query.await("ALTER TABLE `raven_trunk` ADD COLUMN IF NOT EXISTS `weapons` LONGTEXT NULL")
end

---@return { items: string|nil, accounts: string|nil, weapons: string|nil }|nil
function Config.DatabaseLoad(plate)
    return MySQL.single.await("SELECT `items`, `accounts`, `weapons` FROM `raven_trunk` WHERE `plate` = ? LIMIT 1", { plate })
end

---@return { id: string, items: string|nil, accounts: string|nil, weapons: string|nil }[]
function Config.DatabaseLoadMany(plates)
    return MySQL.query.await("SELECT `plate` AS `id`, `items`, `accounts`, `weapons` FROM `raven_trunk` WHERE `plate` IN (?)", { plates })
end

--@ rows is a list of { plate, items, accounts, weapons }, at most 100 at a time
function Config.DatabaseSave(rows)
    local marks, params = {}, {}
    for i = 1, #rows do
        marks[i] = "(?, ?, ?, ?)"
        for column = 1, 4 do
            params[(i - 1) * 4 + column] = rows[i][column]
        end
    end
    return MySQL.update.await("INSERT INTO `raven_trunk` (`plate`, `items`, `accounts`, `weapons`) VALUES " .. table.concat(marks, ", ")
        .. " ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)", params)
end

function Config.DatabaseDelete(plates)
    return MySQL.update.await("DELETE FROM `raven_trunk` WHERE `plate` IN (?)", { plates })
end

--@ Ids after `after` whose column ("items" or "weapons") mentions a name, in order. Used by the purge export
---@return { id: string }[]
function Config.DatabaseFind(column, name, after, limit)
    local like = '%"' .. name:gsub("[\\%%_]", "\\%0") .. '"%'
    return MySQL.query.await(("SELECT `plate` AS `id` FROM `raven_trunk` WHERE `plate` > ? AND `%s` LIKE ? ORDER BY `plate` LIMIT %d"):format(column, limit), { after, like })
end

function Config.DatabaseRename(old, new)
    return MySQL.update.await("UPDATE `raven_trunk` SET `plate` = ? WHERE `plate` = ?", { new, old })
end

--@ The identifier that owns a plate, or nil. Used when raven_garage is not running
function Config.DatabaseVehicleOwner(plate)
    return MySQL.scalar.await("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
end
