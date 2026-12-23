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

--@ What is known about a vault besides its contents: who owns it, its name and level, who may open it and who moved what.
--@ A vault has a row here once it was created, named, upgraded or shared. owner is an identifier, or "@" and the name in
--@ Config.Vaults for a shared vault

function Config.DatabaseOwnedCreate()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `raven_vault_owned` (
            `id` VARCHAR(100) NOT NULL,
            `type` VARCHAR(60) NOT NULL,
            `owner` VARCHAR(80) NOT NULL,
            `owner_name` VARCHAR(80) NULL,
            `name` VARCHAR(100) NULL,
            `level` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `made` TINYINT(1) NOT NULL DEFAULT 0,
            `created` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `owner` (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `raven_vault_members` (
            `vault` VARCHAR(100) NOT NULL,
            `identifier` VARCHAR(80) NOT NULL,
            `name` VARCHAR(80) NULL,
            `rights` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`vault`, `identifier`),
            KEY `identifier` (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `raven_vault_history` (
            `n` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            `vault` VARCHAR(100) NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `identifier` VARCHAR(80) NOT NULL,
            `name` VARCHAR(80) NULL,
            `act` TINYINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `item` VARCHAR(64) NOT NULL,
            `amount` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`n`),
            KEY `vault` (`vault`, `n`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
end

local OWNED <const> = "SELECT `id`, `type`, `owner`, `owner_name`, `name`, `level`, `made` FROM `raven_vault_owned` "

--@ Every shared vault something is kept about, read once at start
function Config.DatabaseOwnedShared()
    return MySQL.query.await(OWNED .. "WHERE `owner` LIKE '@%'")
end

--@ The vaults of a character and the ones they are a member of
function Config.DatabaseOwnedOf(identifier)
    return MySQL.query.await(OWNED .. "WHERE `owner` = ? UNION " .. OWNED
        .. "WHERE `id` IN (SELECT `vault` FROM `raven_vault_members` WHERE `identifier` = ?)", { identifier, identifier })
end

function Config.DatabaseOwnedOne(id)
    return MySQL.query.await(OWNED .. "WHERE `id` = ?", { id })
end

---@return { vault: string, identifier: string, name: string|nil, rights: integer }[]
function Config.DatabaseMembers(ids)
    return MySQL.query.await("SELECT `vault`, `identifier`, `name`, `rights` FROM `raven_vault_members` WHERE `vault` IN (?) ORDER BY `vault`, `identifier`", { ids })
end

local function values(rows, columns)
    local marks, params = {}, {}
    local mark = "(" .. ("?, "):rep(columns - 1) .. "?)"
    for i = 1, #rows do
        marks[i] = mark
        for column = 1, columns do
            params[(i - 1) * columns + column] = rows[i][column]
        end
    end
    return table.concat(marks, ", "), params
end

--@ rows is a list of { id, type, owner, owner name, name, level, made, created }, at most 100 at a time. A name is "" for none
function Config.DatabaseOwnedSave(rows)
    local marks, params = values(rows, 8)
    return MySQL.update.await("INSERT INTO `raven_vault_owned` (`id`, `type`, `owner`, `owner_name`, `name`, `level`, `made`, `created`) VALUES " .. marks
        .. " ON DUPLICATE KEY UPDATE `owner` = VALUES(`owner`), `owner_name` = VALUES(`owner_name`), `name` = VALUES(`name`), `level` = VALUES(`level`)", params)
end

--@ rows is a list of { vault, identifier, name, rights }
function Config.DatabaseMembersSave(rows)
    local marks, params = values(rows, 4)
    return MySQL.update.await("INSERT INTO `raven_vault_members` (`vault`, `identifier`, `name`, `rights`) VALUES " .. marks
        .. " ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `rights` = VALUES(`rights`)", params)
end

function Config.DatabaseMembersDelete(vault, identifiers)
    return MySQL.update.await("DELETE FROM `raven_vault_members` WHERE `vault` = ? AND `identifier` IN (?)", { vault, identifiers })
end

--@ The vault itself first: without it nobody finds its members
function Config.DatabaseOwnedDelete(id)
    MySQL.update.await("DELETE FROM `raven_vault_owned` WHERE `id` = ?", { id })
    return MySQL.update.await("DELETE FROM `raven_vault_members` WHERE `vault` = ?", { id })
end

--@ Deletes at most limit lines of a vault that is gone, returns how many
function Config.DatabaseHistoryForget(vault, limit)
    return MySQL.update.await(("DELETE FROM `raven_vault_history` WHERE `vault` = ? LIMIT %d"):format(limit), { vault })
end

--@ After moveVault gave a vault another id. owner is the new owner, or nil when that stays
function Config.DatabaseOwnedRename(old, new, owner)
    MySQL.update.await("UPDATE `raven_vault_members` SET `vault` = ? WHERE `vault` = ?", { new, old })
    MySQL.update.await("UPDATE `raven_vault_history` SET `vault` = ? WHERE `vault` = ?", { new, old })
    if not owner then
        return MySQL.update.await("UPDATE `raven_vault_owned` SET `id` = ? WHERE `id` = ?", { new, old })
    end
    return MySQL.update.await("UPDATE `raven_vault_owned` SET `id` = ?, `owner` = ? WHERE `id` = ?", { new, owner, old })
end

--@ rows is a list of { vault, time, identifier, name, act, kind, item, amount }, at most 100 at a time.
--@ act is 1 put or 2 take, kind is 1 items, 2 accounts or 3 weapon
function Config.DatabaseHistoryAdd(rows)
    local marks, params = values(rows, 8)
    return MySQL.update.await("INSERT INTO `raven_vault_history` (`vault`, `at`, `identifier`, `name`, `act`, `kind`, `item`, `amount`) VALUES " .. marks, params)
end

--@ The newest lines first. before is the n of the last line that is shown already, 0 at the start.
--@ identifier and act narrow it down, nil is everyone and both ways
function Config.DatabaseHistoryRead(vault, before, limit, identifier, act)
    local where, params = "`vault` = ?", { vault }
    if before > 0 then
        where, params[#params + 1] = where .. " AND `n` < ?", before
    end
    if identifier then
        where, params[#params + 1] = where .. " AND `identifier` = ?", identifier
    end
    if act then
        where, params[#params + 1] = where .. " AND `act` = ?", act
    end
    return MySQL.query.await(("SELECT `n`, `at`, `identifier`, `name`, `act`, `kind`, `item`, `amount` FROM `raven_vault_history` WHERE %s ORDER BY `n` DESC LIMIT %d"):format(where, limit), params)
end

--@ Who is in the newest 3000 lines of a vault, the one who moved something last first
function Config.DatabaseHistoryPeople(vault, limit)
    return MySQL.query.await(("SELECT `identifier`, MAX(`name`) AS `name` FROM (SELECT `n`, `identifier`, `name` FROM `raven_vault_history` WHERE `vault` = ? ORDER BY `n` DESC LIMIT 3000) AS `newest` GROUP BY `identifier` ORDER BY MAX(`n`) DESC LIMIT %d"):format(limit), { vault })
end

--@ Deletes at most limit lines from before a time, returns how many
function Config.DatabaseHistoryClean(before, limit)
    return MySQL.update.await(("DELETE FROM `raven_vault_history` WHERE `at` < ? LIMIT %d"):format(limit), { before })
end
