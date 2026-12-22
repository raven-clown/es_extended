--@ Every database call of raven_economy goes through this file. Change a query here to use other tables or columns
local TABLE <const> = "raven_economy_usage"

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. Creates the table and drops usage of periods that ended more than two weeks ago
function Config.DatabaseCreate()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `scope` VARCHAR(96) NOT NULL,
            `owner` VARCHAR(64) NOT NULL,
            `period` VARCHAR(16) NOT NULL,
            `used` INT UNSIGNED NOT NULL DEFAULT 0,
            `updated` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`scope`, `owner`),
            KEY `owner` (`owner`),
            KEY `updated` (`updated`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]]):format(TABLE))
    MySQL.query.await(("DELETE FROM `%s` WHERE period <> 'n' AND updated < NOW() - INTERVAL 14 DAY"):format(TABLE))
end

--@ Rows of { scope, period, used } of one player's identifier. The owner "*" is the stock everyone shares
function Config.DatabaseUsage(owner)
    return MySQL.query.await(("SELECT scope, period, used FROM `%s` WHERE owner = ?"):format(TABLE), { owner })
end

local NEWER <const> = "(LEFT(period, 1) <> LEFT(VALUES(period), 1) OR CAST(CONCAT('0', SUBSTRING(VALUES(period), 2)) AS UNSIGNED) > CAST(CONCAT('0', SUBSTRING(period, 2)) AS UNSIGNED))"
local SAVE <const> = ("INSERT INTO `%s` (scope, owner, period, used) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE used = IF(period = VALUES(period), GREATEST(used, VALUES(used)), IF(" .. NEWER .. ", VALUES(used), used)), period = IF(" .. NEWER .. ", VALUES(period), period)"):format(TABLE)

--@ A late write never lowers the count of a period or brings back an older one
function Config.DatabaseSaveUsage(scope, owner, period, used)
    MySQL.prepare.await(SAVE, { scope, owner, period, used })
end

--@ Clears one offer for one owner, or for everyone when owner is nil
function Config.DatabaseResetUsage(scope, owner)
    if owner then
        MySQL.prepare(("DELETE FROM `%s` WHERE scope = ? AND owner = ?"):format(TABLE), { scope, owner })
    else
        MySQL.prepare(("DELETE FROM `%s` WHERE scope = ?"):format(TABLE), { scope })
    end
end
