--@ Every database call of raven_alljob goes through this file. Change a query here to use other tables or columns
local TABLE <const> = "raven_alljob"

--@ Runs once when the resource starts. Nothing here runs when Config.Levels.enabled is false
function Config.DatabaseCreate()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` VARCHAR(64) NOT NULL,
            `track` VARCHAR(32) NOT NULL,
            `xp` INT UNSIGNED NOT NULL DEFAULT 0,
            `gathered` INT UNSIGNED NOT NULL DEFAULT 0,
            `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`identifier`, `track`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]]):format(TABLE))
end

--@ Rows of { track, xp, gathered } of one character. nil or an error means the load failed and is tried again
function Config.DatabaseLoad(identifier)
    return MySQL.query.await(("SELECT `track`, `xp`, `gathered` FROM `%s` WHERE `identifier` = ?"):format(TABLE), { identifier })
end

local function upsert(rows)
    local values, params = {}, {}
    for i = 1, #rows do
        local row = rows[i]
        values[i] = "(?, ?, ?, ?)"
        params[#params + 1] = row.identifier
        params[#params + 1] = row.track
        params[#params + 1] = row.xp
        params[#params + 1] = row.gathered
    end
    local query = ("INSERT INTO `%s` (`identifier`, `track`, `xp`, `gathered`) VALUES "):format(TABLE)
        .. table.concat(values, ", ")
        .. " ON DUPLICATE KEY UPDATE `xp` = VALUES(`xp`), `gathered` = VALUES(`gathered`)"
    return query, params
end

--@ Saves many rows of { identifier, track, xp, gathered } at once. nil or an error keeps them for the next save
function Config.DatabaseSave(rows)
    return MySQL.query.await(upsert(rows))
end

--@ The same without waiting, for the moment the resource stops. Calls done(result) later
function Config.DatabaseSaveLater(rows, done)
    local query, params = upsert(rows)
    MySQL.query(query, params, done)
end

--@ Identifier that owns a plate, or nil. Only used without raven_garage, see Config.Hooks.OwnerOf
function Config.DatabaseOwnerOf(plate)
    return MySQL.scalar.await("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1", { plate })
end
