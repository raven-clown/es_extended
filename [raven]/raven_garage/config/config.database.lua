--@ Every database call of raven_garage goes through this file. Change a query here to use other tables or columns

local TABLE = tostring(Config.VehicleTable or "owned_vehicles")
if not TABLE:match("^[%w_]+$") then
    error("Config.VehicleTable must be a table name, got " .. TABLE)
end
local VEHICLES <const> = "`" .. TABLE .. "`"

local SELECT <const> = "SELECT `owner`, `plate`, `vehicle`, `type`, `stored`, `parking`, `pound`, `name`, `expires_at`, `renter`, `rent_until`, `rent_garage`, `locks`, `vid`, `group_id`, `group_by`, `holder`, `holder_name`, `holder_at`, `holder_last` FROM " .. VEHICLES

local COLUMNS <const> = {
    stored = "stored", parking = "parking", pound = "pound", name = "name", props = "vehicle", owner = "owner",
    expires = "expires_at", renter = "renter", rentUntil = "rent_until", rentGarage = "rent_garage", locks = "locks",
    holder = "holder", holderName = "holder_name", holderAt = "holder_at", holderLast = "holder_last",
}

function Config.DatabaseReady(fn)
    MySQL.ready(fn)
end

function Config.DatabaseCreate()
    pcall(MySQL.query.await, ([[
        CREATE TABLE IF NOT EXISTS %s (
            `owner` VARCHAR(60) NULL DEFAULT NULL,
            `plate` VARCHAR(12) NOT NULL,
            `vehicle` LONGTEXT NULL DEFAULT NULL,
            `type` VARCHAR(20) NOT NULL DEFAULT 'car',
            `stored` TINYINT NOT NULL DEFAULT 0,
            `parking` VARCHAR(60) NULL DEFAULT NULL,
            `pound` VARCHAR(60) NULL DEFAULT NULL,
            PRIMARY KEY (`plate`),
            KEY `owner` (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]]):format(VEHICLES))
    pcall(MySQL.query.await, ("ALTER TABLE %s ADD COLUMN IF NOT EXISTS `name` VARCHAR(50) NULL DEFAULT NULL"):format(VEHICLES))
    pcall(MySQL.query.await, ([[
        ALTER TABLE %s
            ADD COLUMN IF NOT EXISTS `expires_at` INT NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `renter` VARCHAR(60) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `rent_until` INT NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `rent_garage` VARCHAR(60) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `locks` TINYINT NOT NULL DEFAULT 0,
            ADD INDEX IF NOT EXISTS `renter` (`renter`)
    ]]):format(VEHICLES))
    pcall(MySQL.query.await, [[
        CREATE TABLE IF NOT EXISTS `raven_garage_rentals` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `plate` VARCHAR(12) NOT NULL,
            `model` BIGINT NULL DEFAULT NULL,
            `owner` VARCHAR(60) NOT NULL,
            `owner_name` VARCHAR(100) NULL DEFAULT NULL,
            `renter` VARCHAR(60) NOT NULL,
            `renter_name` VARCHAR(100) NULL DEFAULT NULL,
            `hours` INT NOT NULL DEFAULT 0,
            `price` INT NOT NULL DEFAULT 0,
            `fee` INT NOT NULL DEFAULT 0,
            `started_at` INT NOT NULL,
            `ends_at` INT NOT NULL,
            `ended_at` INT NULL DEFAULT NULL,
            `end_reason` VARCHAR(60) NULL DEFAULT NULL,
            PRIMARY KEY (`id`),
            KEY `plate` (`plate`),
            KEY `owner` (`owner`),
            KEY `renter` (`renter`),
            KEY `ended_at` (`ended_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    pcall(MySQL.query.await, ("ALTER TABLE %s ADD INDEX IF NOT EXISTS `expires_at` (`expires_at`)"):format(VEHICLES))
    pcall(MySQL.query.await, ("ALTER TABLE %s ADD INDEX IF NOT EXISTS `rent_until` (`rent_until`)"):format(VEHICLES))
    pcall(MySQL.query.await, "ALTER TABLE `raven_garage_rentals` ADD INDEX IF NOT EXISTS `ended_at` (`ended_at`)")
    pcall(MySQL.query.await, ("ALTER TABLE %s ADD COLUMN IF NOT EXISTS `vid` BIGINT UNSIGNED NULL DEFAULT NULL, ADD UNIQUE INDEX IF NOT EXISTS `vid` (`vid`)"):format(VEHICLES))
    --@ Vehicles of a group: which one, the name of who put it in, and who took it out last
    pcall(MySQL.query.await, ([[
        ALTER TABLE %s
            ADD COLUMN IF NOT EXISTS `group_id` VARCHAR(60) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `group_by` VARCHAR(100) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `holder` VARCHAR(60) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `holder_name` VARCHAR(100) NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `holder_at` INT NULL DEFAULT NULL,
            ADD COLUMN IF NOT EXISTS `holder_last` VARCHAR(100) NULL DEFAULT NULL,
            ADD INDEX IF NOT EXISTS `group_id` (`group_id`)
    ]]):format(VEHICLES))
end

---@return table[] plate, owner, group_id, holder and renter of every vehicle in a group
function Config.DatabaseGroupVehicles()
    return MySQL.query.await(("SELECT `plate`, `owner`, `group_id`, `holder`, `renter` FROM %s WHERE `group_id` IS NOT NULL"):format(VEHICLES)) or {}
end

---@return table[] rows
function Config.DatabaseVehiclesOfGroup(group)
    return MySQL.query.await(SELECT .. " WHERE `group_id` = ?", { group }) or {}
end

--@ Puts a vehicle into a group or takes it out (group is nil then). Nothing changes when the owner or group is another one by now
---@return boolean done
function Config.DatabaseSetGroup(dbPlate, expectedOwner, expectedGroup, owner, group, by)
    local ok, changed = pcall(MySQL.update.await,
        ("UPDATE %s SET `owner` = ?, `group_id` = NULLIF(?, ''), `group_by` = NULLIF(?, ''), `holder` = NULL, `holder_name` = NULL, `holder_at` = NULL, `holder_last` = NULL WHERE `plate` = ? AND `owner` = ? AND COALESCE(`group_id`, '') = ?")
            :format(VEHICLES),
        { owner, group or "", by or "", dbPlate, expectedOwner, expectedGroup or "" })
    return ok and (tonumber(changed) or 0) > 0
end

---@return boolean ok, any highest vehicle id handed out so far
function Config.DatabaseMaxVid()
    return pcall(MySQL.scalar.await, ("SELECT MAX(`vid`) FROM %s"):format(VEHICLES))
end

---@return table[] the plate, expires_at and rent_until of every vehicle with an end date
function Config.DatabaseTimedVehicles()
    return MySQL.query.await(("SELECT `plate`, `expires_at`, `rent_until` FROM %s WHERE `expires_at` IS NOT NULL OR `rent_until` IS NOT NULL"):format(VEHICLES)) or {}
end

---@return table[] rows of vehicles an identifier owns or rents
function Config.DatabaseVehiclesFor(identifier)
    return MySQL.query.await(SELECT .. " WHERE `owner` = ? OR `renter` = ?", { identifier, identifier }) or {}
end

---@return table[] rows of vehicles an identifier owns
function Config.DatabaseVehiclesOwnedBy(owner)
    return MySQL.query.await(SELECT .. " WHERE `owner` = ?", { owner }) or {}
end

function Config.DatabaseVehicle(plate)
    return MySQL.single.await(SELECT .. " WHERE `plate` = ? LIMIT 1", { plate })
end

function Config.DatabaseVehicleOwner(plate)
    return MySQL.scalar.await(("SELECT `owner` FROM %s WHERE `plate` = ? LIMIT 1"):format(VEHICLES), { plate })
end

function Config.DatabasePlateTaken(plate)
    return MySQL.scalar.await(("SELECT 1 FROM %s WHERE `plate` = ? LIMIT 1"):format(VEHICLES), { plate }) ~= nil
end

---@param dbPlate string
---@param changes table[] { key, value } pairs, a nil value writes NULL. key is a row field: stored, parking, pound, name, props, owner, expires, renter, rentUntil, rentGarage, locks, holder, holderName, holderAt, holderLast
---@return boolean ok, any error
function Config.DatabaseSaveVehicle(dbPlate, changes)
    local sets, params = {}, {}
    for _, change in ipairs(changes) do
        local column = COLUMNS[change[1]]
        if column then
            if change[2] == nil then
                sets[#sets + 1] = ("`%s` = NULL"):format(column)
            else
                sets[#sets + 1] = ("`%s` = ?"):format(column)
                params[#params + 1] = change[2]
            end
        end
    end
    if #sets == 0 then
        return true
    end
    params[#params + 1] = dbPlate
    return pcall(MySQL.update.await, ("UPDATE %s SET %s WHERE `plate` = ?"):format(VEHICLES, table.concat(sets, ", ")), params)
end

---@param garage string|nil the garage it starts in, nil leaves it out
---@param expires integer|nil
---@return boolean ok
function Config.DatabaseAddVehicle(owner, plate, props, vtype, garage, expires, vid)
    local params = { owner, plate, props, vtype, garage and 1 or 0 }
    if garage then
        params[#params + 1] = garage
    end
    if expires then
        params[#params + 1] = expires
    end
    params[#params + 1] = vid
    return (pcall(MySQL.insert.await,
        ("INSERT INTO %s (`owner`, `plate`, `vehicle`, `type`, `stored`, `parking`, `expires_at`, `vid`) VALUES (?, ?, ?, ?, ?, %s, %s, ?)")
            :format(VEHICLES, garage and "?" or "NULL", expires and "?" or "NULL"),
        params))
end

function Config.DatabaseDeleteVehicle(dbPlate)
    MySQL.update.await(("DELETE FROM %s WHERE `plate` = ?"):format(VEHICLES), { dbPlate })
end

--@ A vehicle that was lent to a group changes hands only while groups are off, and is not back in it when they are on again
---@return boolean ok, integer|nil rows changed, nothing changes when the owner is not the expected one
function Config.DatabaseSetOwner(dbPlate, newOwner, expectedOwner)
    return pcall(MySQL.update.await,
        ("UPDATE %s SET `owner` = ?, `group_id` = NULL, `group_by` = NULL, `holder` = NULL, `holder_name` = NULL, `holder_at` = NULL, `holder_last` = NULL WHERE `plate` = ? AND `owner` = ?")
            :format(VEHICLES),
        { newOwner, dbPlate, expectedOwner })
end

---@return integer how many vehicles moved
function Config.DatabaseMoveVehicles(oldOwner, newOwner)
    return MySQL.update.await(("UPDATE %s SET `owner` = ? WHERE `owner` = ?"):format(VEHICLES), { newOwner, oldOwner }) or 0
end

---@return boolean ok, integer|nil rows changed
function Config.DatabaseRenamePlate(oldPlate, newPlate, props)
    return pcall(MySQL.update.await, ("UPDATE %s SET `plate` = ?, `vehicle` = ? WHERE `plate` = ?"):format(VEHICLES), { newPlate, props, oldPlate })
end

---@return boolean ok, integer|nil rows changed, only a vehicle without an id gets one
function Config.DatabaseSetVid(dbPlate, vid)
    return pcall(MySQL.update.await, ("UPDATE %s SET `vid` = ? WHERE `plate` = ? AND `vid` IS NULL"):format(VEHICLES), { vid, dbPlate })
end

---@return boolean ok, any id
function Config.DatabaseVid(dbPlate)
    return pcall(MySQL.scalar.await, ("SELECT `vid` FROM %s WHERE `plate` = ? LIMIT 1"):format(VEHICLES), { dbPlate })
end

function Config.DatabaseCloseRental(plate, endedAt, reason)
    pcall(MySQL.update.await, "UPDATE `raven_garage_rentals` SET `ended_at` = ?, `end_reason` = ? WHERE `plate` = ? AND `ended_at` IS NULL", { endedAt, reason, plate })
end

function Config.DatabaseOpenRental(r)
    pcall(MySQL.insert.await,
        "INSERT INTO `raven_garage_rentals` (`plate`, `model`, `owner`, `owner_name`, `renter`, `renter_name`, `hours`, `price`, `fee`, `started_at`, `ends_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        { r.plate, r.model, r.owner, r.ownerName, r.renter, r.renterName, r.hours, r.price, r.fee, r.startedAt, r.endsAt })
end

---@return boolean ok, integer|nil rows removed
function Config.DatabasePurgeRentals(before)
    return pcall(MySQL.update.await, "DELETE FROM `raven_garage_rentals` WHERE `ended_at` IS NOT NULL AND `ended_at` < ?", { before })
end

---@param renter string|nil only rentals this identifier rented, nil lists every rental of the plate
---@return table[]
function Config.DatabaseRentals(plate, renter, limit)
    local params, where = { plate }, "`plate` = ?"
    if renter then
        where = where .. " AND `renter` = ?"
        params[#params + 1] = renter
    end
    params[#params + 1] = limit
    local ok, rows = pcall(MySQL.query.await,
        ("SELECT `owner_name`, `renter_name`, `hours`, `price`, `fee`, `started_at`, `ends_at`, `ended_at`, `end_reason` FROM `raven_garage_rentals` WHERE %s ORDER BY `id` DESC LIMIT ?"):format(where),
        params)
    return ok and rows or {}
end

--@ The name of a character who is not online, or nil
function Config.DatabaseCharacterName(identifier)
    local ok, r = pcall(MySQL.single.await, "SELECT `firstname`, `lastname` FROM `users` WHERE `identifier` = ? LIMIT 1", { identifier })
    if ok and r and (r.firstname or r.lastname) then
        return (("%s %s"):format(r.firstname or "", r.lastname or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end
    return nil
end

--@ Adds money to a character who is not online. Returns true when it was paid
function Config.DatabaseAddMoney(identifier, account, amount)
    local ok, changed = pcall(MySQL.update.await,
        "UPDATE `users` SET `accounts` = JSON_SET(`accounts`, CONCAT('$.', ?), COALESCE(JSON_EXTRACT(`accounts`, CONCAT('$.', ?)), 0) + ?) WHERE `identifier` = ?",
        { account, account, amount, identifier })
    return ok and (tonumber(changed) or 0) > 0, changed
end
