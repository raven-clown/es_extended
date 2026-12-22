--@ Every database call of raven_expire goes through this file. Change a query here to use other tables or columns

function Config.DatabaseReady(fn)
    MySQL.ready(fn)
end

function Config.DatabaseCreate()
    pcall(MySQL.query.await, [[
        CREATE TABLE IF NOT EXISTS `raven_expire` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(60) NOT NULL,
            `kind` VARCHAR(8) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `count` INT NOT NULL DEFAULT 1,
            `expires_at` INT NOT NULL,
            `created_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`),
            KEY `expires_at` (`expires_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
end

--@ Rows of { id, kind, name, count, expires_at }. kind is "item" or "weapon", expires_at is a unix time
function Config.DatabaseLoad(identifier)
    return MySQL.query.await("SELECT `id`, `kind`, `name`, `count`, `expires_at` FROM `raven_expire` WHERE `identifier` = ?", { identifier }) or {}
end

--@ Returns the id of the new row
function Config.DatabaseAdd(identifier, kind, name, count, expires, created)
    return MySQL.insert.await(
        "INSERT INTO `raven_expire` (`identifier`, `kind`, `name`, `count`, `expires_at`, `created_at`) VALUES (?, ?, ?, ?, ?, ?)",
        { identifier, kind, name, count, expires, created })
end

function Config.DatabaseUpdate(id, count, expires)
    return MySQL.update.await("UPDATE `raven_expire` SET `count` = ?, `expires_at` = ? WHERE `id` = ?", { count, expires, id })
end

function Config.DatabaseDelete(ids)
    return MySQL.update.await(("DELETE FROM `raven_expire` WHERE `id` IN (%s)"):format(string.rep("?", #ids, ",")), ids)
end

--@ Lets an item or weapon of an offline character run out, it is taken when they join
function Config.DatabaseExpireNow(identifier, kind, name)
    return MySQL.update.await("UPDATE `raven_expire` SET `expires_at` = 0 WHERE `identifier` = ? AND `kind` = ? AND `name` = ?", { identifier, kind, name })
end
