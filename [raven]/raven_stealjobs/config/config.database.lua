--@ Every database call of raven_stealjobs goes through this file. Change a query here to use another table or other columns
local TABLE <const> = "raven_stealjobs"

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_stealjobs.sql has the same statement
function Config.DatabaseCreate()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `name` VARCHAR(160) NOT NULL,
            `ends` BIGINT UNSIGNED NOT NULL,
            PRIMARY KEY (`name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(TABLE))
end

--@ Every cooldown that is not over: { name, ends }. ends is a unix time
function Config.DatabaseLoad(now)
    MySQL.update.await(("DELETE FROM `%s` WHERE `ends` <= ?"):format(TABLE), { now })
    return MySQL.query.await(("SELECT `name`, `ends` FROM `%s`"):format(TABLE))
end

--@ rows = { { name, ends }, ... }, at most 200 at once. Waits until they are written
function Config.DatabaseSave(rows)
    local marks, values = {}, {}
    for i = 1, #rows do
        marks[i] = "(?, ?)"
        values[#values + 1] = rows[i][1]
        values[#values + 1] = rows[i][2]
    end
    return MySQL.update.await(("INSERT INTO `%s` (`name`, `ends`) VALUES %s ON DUPLICATE KEY UPDATE `ends` = VALUES(`ends`)")
        :format(TABLE, table.concat(marks, ", ")), values)
end

--@ names = { name, ... }, at most 200 at once
function Config.DatabaseForget(names)
    local marks = {}
    for i = 1, #names do
        marks[i] = "?"
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `name` IN (%s)"):format(TABLE, table.concat(marks, ", ")), names)
end
