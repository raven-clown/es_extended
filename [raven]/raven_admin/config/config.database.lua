--@ Every query on tables that belong to the framework or to another resource (users, owned_vehicles), and the database
--@ driver itself. raven_admin's own tables (raven_admin_*) are created and read in the server folder through the driver
--@ below, so another driver is changed in this file only. A query that fails must raise an error, the caller handles it

--@ The driver -----------------------------------------------------------------------------------------------------------

--@ Rows of a SELECT, or the result of any other statement
function Config.DatabaseQuery(sql, params)
    return MySQL.query.await(sql, params)
end

--@ Id of the new row
function Config.DatabaseInsert(sql, params)
    return MySQL.insert.await(sql, params)
end

--@ Number of changed rows
function Config.DatabaseUpdate(sql, params)
    return MySQL.update.await(sql, params)
end

--@ The same without waiting for the answer, used while the resource stops
function Config.DatabaseUpdateLater(sql, params)
    MySQL.update(sql, params)
end

local function marks(list)
    local out = {}
    for i = 1, #list do
        out[i] = "?"
    end
    return table.concat(out, ", ")
end

--@ Characters ---------------------------------------------------------------------------------------------------------
--@ accounts, inventory and loadout are the JSON texts the framework saves

--@ { accounts, inventory, loadout, job, job_grade, group } or nil
function Config.DatabaseCharacter(identifier)
    return Config.DatabaseQuery("SELECT `accounts`, `inventory`, `loadout`, `job`, `job_grade`, `group` FROM `users` WHERE `identifier` = ? LIMIT 1", { identifier })[1]
end

--@ { identifier, firstname, lastname } or nil
function Config.DatabaseCharacterName(identifier)
    return Config.DatabaseQuery("SELECT `identifier`, `firstname`, `lastname` FROM `users` WHERE `identifier` = ? LIMIT 1", { identifier })[1]
end

--@ Saves an edited character. before is the row the edit started from: when it changed since, nothing is written and 0
--@ comes back
function Config.DatabaseSaveCharacter(identifier, accounts, inventory, loadout, before)
    return Config.DatabaseUpdate(
        "UPDATE `users` SET `accounts` = ?, `inventory` = ?, `loadout` = ? WHERE `identifier` = ? AND `accounts` <=> ? AND `inventory` <=> ? AND `loadout` <=> ?",
        { accounts, inventory, loadout, identifier, before.accounts, before.inventory, before.loadout })
end

function Config.DatabaseSetJob(identifier, job, grade)
    return Config.DatabaseUpdate("UPDATE `users` SET `job` = ?, `job_grade` = ? WHERE `identifier` = ?", { job, grade, identifier })
end

--@ position is the JSON text of the saved spot, nil for the default spawn
function Config.DatabaseSetPosition(identifier, position)
    if position then
        return Config.DatabaseUpdate("UPDATE `users` SET `position` = ? WHERE `identifier` = ?", { position, identifier })
    end
    return Config.DatabaseUpdate("UPDATE `users` SET `position` = NULL WHERE `identifier` = ?", { identifier })
end

--@ Sets the characters of one player that are still in this group back to "user", after a role was taken away
function Config.DatabaseClearGroup(license, group)
    --@ Two steps: users and raven_admin_chars can have different collations, and those cannot be compared in one query
    local params = { group }
    for i, row in ipairs(Config.DatabaseQuery("SELECT `identifier` FROM `raven_admin_chars` WHERE `license` = ?", { license })) do
        params[i + 1] = row.identifier
    end
    if #params == 1 then
        return 0
    end
    local list = marks(params):sub(4)
    return Config.DatabaseUpdate(("UPDATE `users` SET `group` = 'user' WHERE `group` = ? AND `identifier` IN (%s)"):format(list), params)
end

--@ One page of the characters whose items ("item") or weapons ("weapon") name this item, ordered by identifier and after
--@ the last one of the page before. { { identifier, data } }, data is the JSON text
function Config.DatabaseHolders(kind, name, last, size)
    local column = kind == "weapon" and "loadout" or "inventory"
    return Config.DatabaseQuery(
        ("SELECT `identifier`, `%s` AS `data` FROM `users` WHERE `identifier` > ? AND `%s` LIKE ? ORDER BY `identifier` LIMIT %d"):format(column, column, size),
        { last, '%"' .. name:gsub("[\\%%_]", "\\%0") .. '"%' })
end

--@ Vehicles -----------------------------------------------------------------------------------------------------------

--@ The vehicles in a profile: { plate, type, stored, parking, pound, expires_at, model }
function Config.DatabaseVehicles(identifier)
    local expires = Config.Garage.running() and "`expires_at`," or ""
    return Config.DatabaseQuery(
        ("SELECT `plate`, `type`, `stored`, `parking`, `pound`, %s JSON_VALUE(`vehicle`, '$.model') AS `model` FROM `owned_vehicles` WHERE `owner` = ? LIMIT 200"):format(expires),
        { identifier })
end

--@ Those of these plates that belong to the character: { plate, type, parking }
function Config.DatabaseVehiclesOf(identifier, plates)
    local params = { identifier }
    for i = 1, #plates do
        params[i + 1] = plates[i]
    end
    return Config.DatabaseQuery(("SELECT `plate`, `type`, `parking` FROM `owned_vehicles` WHERE `owner` = ? AND `plate` IN (%s)"):format(marks(plates)), params)
end

--@ Vehicles of the character that are neither in a garage nor impounded: { plate, type, parking }
function Config.DatabaseVehiclesOut(identifier)
    return Config.DatabaseQuery("SELECT `plate`, `type`, `parking` FROM `owned_vehicles` WHERE `owner` = ? AND `stored` = 0 AND `pound` IS NULL LIMIT 200", { identifier })
end

--@ Every vehicle on the server that is out and not rented, for after a restart: { plate, type, parking }
function Config.DatabaseVehiclesLost()
    return Config.DatabaseQuery("SELECT `plate`, `type`, `parking` FROM `owned_vehicles` WHERE `stored` = 0 AND `pound` IS NULL AND `renter` IS NULL LIMIT 20000")
end

--@ Those of these plates that belong to anyone: { plate, type, parking }
function Config.DatabaseVehiclesByPlate(plates)
    return Config.DatabaseQuery(("SELECT `plate`, `type`, `parking` FROM `owned_vehicles` WHERE `plate` IN (%s)"):format(marks(plates)), plates)
end

--@ Search by plate: { license }
function Config.DatabasePlateOwners(plate)
    local owners = {}
    for i, row in ipairs(Config.DatabaseQuery("SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? AND `owner` IS NOT NULL LIMIT 5", { plate })) do
        owners[i] = row.owner
    end
    if #owners == 0 then
        return {}
    end
    return Config.DatabaseQuery(("SELECT `license` FROM `raven_admin_chars` WHERE `identifier` IN (%s) LIMIT 5"):format(marks(owners)), owners)
end
