--@ Every database call of raven_vault goes through this file. Change a query here to use other tables or columns
--@ items, accounts and weapons are JSON text

function Config.DatabaseReady(fn)
    MySQL.ready(fn)
end

function Config.DatabaseCreate()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `raven_vault` (
            `id` VARCHAR(100) NOT NULL,
            `items` LONGTEXT NULL,
            `accounts` LONGTEXT NULL,
            `weapons` LONGTEXT NULL,
            PRIMARY KEY (`id`)
        ) ENGINE=InnoDB
    ]])
    MySQL.query.await("ALTER TABLE `raven_vault` ADD COLUMN IF NOT EXISTS `weapons` LONGTEXT NULL")
end

---@return { items: string|nil, accounts: string|nil, weapons: string|nil }|nil
function Config.DatabaseLoad(id)
    return MySQL.single.await("SELECT `items`, `accounts`, `weapons` FROM `raven_vault` WHERE `id` = ? LIMIT 1", { id })
end

---@return { id: string, items: string|nil, accounts: string|nil, weapons: string|nil }[]
function Config.DatabaseLoadMany(ids)
    return MySQL.query.await("SELECT `id` AS `id`, `items`, `accounts`, `weapons` FROM `raven_vault` WHERE `id` IN (?)", { ids })
end

--@ rows is a list of { id, items, accounts, weapons }, at most 100 at a time
function Config.DatabaseSave(rows)
    local marks, params = {}, {}
    for i = 1, #rows do
        marks[i] = "(?, ?, ?, ?)"
        for column = 1, 4 do
            params[(i - 1) * 4 + column] = rows[i][column]
        end
    end
    return MySQL.update.await("INSERT INTO `raven_vault` (`id`, `items`, `accounts`, `weapons`) VALUES " .. table.concat(marks, ", ")
        .. " ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)", params)
end

function Config.DatabaseDelete(ids)
    return MySQL.update.await("DELETE FROM `raven_vault` WHERE `id` IN (?)", { ids })
end

--@ Ids after `after` whose column ("items" or "weapons") mentions a name, in order. Used by the purge export
---@return { id: string }[]
function Config.DatabaseFind(column, name, after, limit)
    local like = '%"' .. name:gsub("[\\%%_]", "\\%0") .. '"%'
    return MySQL.query.await(("SELECT `id` AS `id` FROM `raven_vault` WHERE `id` > ? AND `%s` LIKE ? ORDER BY `id` LIMIT %d"):format(column, limit), { after, like })
end

function Config.DatabaseRename(old, new)
    return MySQL.update.await("UPDATE `raven_vault` SET `id` = ? WHERE `id` = ?", { new, old })
end
