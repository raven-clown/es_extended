--@ The database calls of the shops players set up. Only where they are and which account gets the money
local SHOPS <const> = "raven_phone_shops"

--@ price 0: whoever pays types the amount
function Config.DatabaseCreateShops()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `uid` INT UNSIGNED NOT NULL,
            `account` VARCHAR(20) NOT NULL,
            `name` VARCHAR(160) NOT NULL,
            `price` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `x` DOUBLE NOT NULL,
            `y` DOUBLE NOT NULL,
            `z` DOUBLE NOT NULL,
            `till` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `uid` (`uid`),
            KEY `till` (`till`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SHOPS))
end

---@return table[] rows { id, uid, account, name, price, x, y, z, till }
function Config.DatabaseShops(now)
    return MySQL.query.await(("SELECT `id`, `uid`, `account`, `name`, `price`, `x`, `y`, `z`, `till` FROM `%s` WHERE `till` > ?"):format(SHOPS), { now }) or {}
end

---@return integer|nil id
function Config.DatabaseAddShop(s)
    return MySQL.insert.await(("INSERT INTO `%s` (`uid`, `account`, `name`, `price`, `x`, `y`, `z`, `till`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)"):format(SHOPS),
        { s.uid, s.account, s.name, s.price or 0, s.x, s.y, s.z, s.till })
end

function Config.DatabaseSaveShop(s)
    return MySQL.update.await(("UPDATE `%s` SET `account` = ?, `name` = ?, `price` = ?, `x` = ?, `y` = ?, `z` = ? WHERE `id` = ?"):format(SHOPS),
        { s.account, s.name, s.price or 0, s.x, s.y, s.z, s.id })
end

function Config.DatabaseDropShop(id)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `id` = ?"):format(SHOPS), { id })
end

function Config.DatabaseWipeShops(uid)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `uid` = ?"):format(SHOPS), { uid })
end

function Config.DatabaseCleanShops(now, most)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `till` <= ? LIMIT ?"):format(SHOPS), { now, most })
end
