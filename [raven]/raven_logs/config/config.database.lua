--@ Every database call of raven_logs goes through this file
--@ The search, item graph and vehicle queries are built from their filters in server/lib and run by DatabaseQuery

local SCHEMA <const> = {
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs` (
            `id` BIGINT UNSIGNED NOT NULL,
            `category` VARCHAR(32) NOT NULL,
            `event` VARCHAR(64) NOT NULL,
            `title` VARCHAR(256) NOT NULL DEFAULT '',
            `message` TEXT NULL,
            `actor_license` VARCHAR(64) NULL,
            `actor_identifier` VARCHAR(64) NULL,
            `target_license` VARCHAR(64) NULL,
            `target_identifier` VARCHAR(64) NULL,
            `actor` TEXT NULL,
            `target` TEXT NULL,
            `data` MEDIUMTEXT NULL,
            `shot` VARCHAR(40) NULL,
            `clip` VARCHAR(40) NULL,
            `sent` TINYINT NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `category` (`category`),
            KEY `event` (`event`),
            KEY `actor_license` (`actor_license`),
            KEY `actor_identifier` (`actor_identifier`),
            KEY `target_license` (`target_license`),
            KEY `target_identifier` (`target_identifier`),
            KEY `sent` (`sent`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_people` (
            `license` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NULL,
            `char_name` VARCHAR(64) NULL,
            `identifier` VARCHAR(64) NULL,
            `steam` VARCHAR(64) NULL,
            `discord` VARCHAR(64) NULL,
            `fivem` VARCHAR(64) NULL,
            `ip` VARCHAR(64) NULL,
            `first_seen` INT NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`license`),
            KEY `name` (`name`),
            KEY `char_name` (`char_name`),
            KEY `identifier` (`identifier`),
            KEY `steam` (`steam`),
            KEY `discord` (`discord`),
            KEY `fivem` (`fivem`),
            KEY `last_seen` (`last_seen`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_items` (
            `id` BIGINT UNSIGNED NOT NULL,
            `identifier` VARCHAR(64) NULL,
            `license` VARCHAR(64) NULL,
            `char_name` VARCHAR(64) NULL,
            `kind` VARCHAR(16) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `delta` DOUBLE NOT NULL,
            `after` DOUBLE NOT NULL,
            `resource` VARCHAR(64) NOT NULL,
            `event` VARCHAR(64) NULL,
            `by_src` INT NOT NULL DEFAULT 0,
            `location` VARCHAR(128) NULL,
            `reason` VARCHAR(128) NULL,
            `place` VARCHAR(64) NULL,
            `move` VARCHAR(32) NULL,
            `peer` VARCHAR(64) NULL,
            `peer_char` VARCHAR(64) NULL,
            PRIMARY KEY (`id`),
            KEY `player` (`identifier`, `name`, `id`),
            KEY `license` (`license`),
            KEY `peer` (`peer`),
            KEY `item` (`name`, `id`),
            KEY `place` (`place`, `name`, `id`),
            KEY `place_time` (`place`, `id`),
            KEY `move` (`move`),
            KEY `resource` (`resource`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_chars` (
            `identifier` VARCHAR(64) NOT NULL,
            `license` VARCHAR(64) NOT NULL,
            `char_name` VARCHAR(64) NULL,
            `first_seen` INT NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`identifier`),
            KEY `license` (`license`),
            KEY `char_name` (`char_name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_vehicles` (
            `id` BIGINT UNSIGNED NOT NULL,
            `vid` BIGINT UNSIGNED NOT NULL,
            `plate` VARCHAR(12) NOT NULL,
            `model` INT UNSIGNED NOT NULL DEFAULT 0,
            `model_name` VARCHAR(32) NULL,
            `car_name` VARCHAR(50) NULL,
            `action` VARCHAR(16) NOT NULL,
            `owner` VARCHAR(64) NULL,
            `other` VARCHAR(64) NULL,
            `prev` VARCHAR(64) NULL,
            `by_src` INT NOT NULL DEFAULT 0,
            `resource` VARCHAR(64) NOT NULL,
            `event` VARCHAR(64) NULL,
            `reason` VARCHAR(128) NULL,
            `price` BIGINT NOT NULL DEFAULT 0,
            `detail` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            KEY `vid` (`vid`, `id`),
            KEY `plate` (`plate`, `id`),
            KEY `owner` (`owner`, `id`),
            KEY `other` (`other`, `id`),
            KEY `model` (`model`, `id`),
            KEY `model_name` (`model_name`, `id`),
            KEY `car_name` (`car_name`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_vehicle_moves` (
            `id` BIGINT UNSIGNED NOT NULL,
            `vid` BIGINT UNSIGNED NOT NULL,
            `plate` VARCHAR(12) NOT NULL,
            `model` INT UNSIGNED NOT NULL DEFAULT 0,
            `model_name` VARCHAR(32) NULL,
            `car_name` VARCHAR(50) NULL,
            `action` VARCHAR(16) NOT NULL,
            `owner` VARCHAR(64) NULL,
            `other` VARCHAR(64) NULL,
            `prev` VARCHAR(64) NULL,
            `by_src` INT NOT NULL DEFAULT 0,
            `resource` VARCHAR(64) NOT NULL,
            `event` VARCHAR(64) NULL,
            `reason` VARCHAR(128) NULL,
            `price` BIGINT NOT NULL DEFAULT 0,
            `detail` VARCHAR(128) NULL,
            PRIMARY KEY (`id`),
            KEY `vid` (`vid`, `id`),
            KEY `owner` (`owner`, `id`),
            KEY `other` (`other`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_links` (
            `ref` VARCHAR(64) NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            PRIMARY KEY (`ref`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    --@ What the Economy view reads: raven_logs_items added up per hour (span 0) and per day (span 1), and per day for every character
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_totals` (
            `span` TINYINT NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `slot` INT UNSIGNED NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `resource` VARCHAR(64) NOT NULL,
            `flow` TINYINT NOT NULL,
            `got` DOUBLE NOT NULL,
            `gave` DOUBLE NOT NULL,
            `n` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`span`, `kind`, `slot`, `name`, `resource`, `flow`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_totals_people` (
            `day` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `resource` VARCHAR(64) NOT NULL,
            `flow` TINYINT NOT NULL,
            `got` DOUBLE NOT NULL,
            `gave` DOUBLE NOT NULL,
            `n` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`day`, `kind`, `identifier`, `name`, `resource`, `flow`),
            KEY `person` (`identifier`, `day`),
            KEY `thing` (`kind`, `name`, `day`),
            KEY `script` (`kind`, `resource`, `day`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    --@ The same without the scripts, for the lists of players. Only an account has its name here
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_totals_players` (
            `day` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `identifier` VARCHAR(64) NOT NULL,
            `flow` TINYINT NOT NULL,
            `got` DOUBLE NOT NULL,
            `gave` DOUBLE NOT NULL,
            `n` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`day`, `kind`, `name`, `identifier`, `flow`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    --@ What players, vaults and trunks had together at that time
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_totals_held` (
            `kind` VARCHAR(16) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `span` TINYINT NOT NULL,
            `slot` INT UNSIGNED NOT NULL,
            `amount` DOUBLE NOT NULL,
            `holders` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`kind`, `name`, `span`, `slot`),
            KEY `time` (`span`, `slot`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    --@ The first record that is not added up yet
    [[
        CREATE TABLE IF NOT EXISTS `raven_logs_totals_state` (
            `key` TINYINT NOT NULL,
            `upto` BIGINT UNSIGNED NOT NULL,
            PRIMARY KEY (`key`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
}

--@ Indexes newer than the table they belong to, added to a table that was there before: { table, name, columns }
local INDEXES <const> = {
    { "raven_logs_vehicle_moves", "owner", "`owner`, `id`" },
    { "raven_logs_vehicle_moves", "other", "`other`, `id`" },
    { "raven_logs_items", "place_time", "`place`, `id`" },
    { "raven_logs_people", "last_seen", "`last_seen`" },
}

local UPSERT <const> = [[
    INSERT INTO `raven_logs_people` (`license`, `name`, `char_name`, `identifier`, `steam`, `discord`, `fivem`, `ip`, `first_seen`, `last_seen`)
    VALUES (?, NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), NULLIF(?, ''), ?, ?)
    ON DUPLICATE KEY UPDATE
        `name` = COALESCE(VALUES(`name`), `name`),
        `char_name` = COALESCE(VALUES(`char_name`), `char_name`),
        `identifier` = COALESCE(VALUES(`identifier`), `identifier`),
        `steam` = COALESCE(VALUES(`steam`), `steam`),
        `discord` = COALESCE(VALUES(`discord`), `discord`),
        `fivem` = COALESCE(VALUES(`fivem`), `fivem`),
        `ip` = COALESCE(VALUES(`ip`), `ip`),
        `last_seen` = VALUES(`last_seen`)
]]

local CHAR <const> = [[
    INSERT INTO `raven_logs_chars` (`identifier`, `license`, `char_name`, `first_seen`, `last_seen`)
    VALUES (?, ?, NULLIF(?, ''), ?, ?)
    ON DUPLICATE KEY UPDATE
        `license` = VALUES(`license`),
        `char_name` = COALESCE(VALUES(`char_name`), `char_name`),
        `last_seen` = VALUES(`last_seen`)
]]

local FIND <const> = [[
    SELECT `license`, `identifier` FROM `raven_logs_people`
    WHERE `license` = ? OR `identifier` = ? OR `steam` = ? OR `discord` = ? OR `fivem` = ? OR `name` = ? OR `char_name` = ?
    LIMIT 50
]]

local FIND_CHARS <const> = [[
    SELECT `identifier` FROM `raven_logs_chars` WHERE `char_name` = ? OR `identifier` = ? LIMIT 50
]]

function Config.DatabasePlayerSeen(values)
    MySQL.insert(UPSERT, values)
end

function Config.DatabaseCharSeen(values)
    MySQL.insert(CHAR, values)
end

function Config.DatabaseFindPlayers(values)
    return MySQL.query.await(FIND, values)
end

function Config.DatabaseFindChars(value)
    return MySQL.query.await(FIND_CHARS, { value, value })
end

function Config.DatabaseReady(fn)
    MySQL.ready(fn)
end

function Config.DatabaseCreate()
    for i = 1, #SCHEMA do
        local ok, err = pcall(MySQL.query.await, SCHEMA[i])
        if not ok then
            Console.error("sql", "could not create a table: %s", tostring(err))
        end
    end
    for i = 1, #INDEXES do
        local tbl, name, columns = INDEXES[i][1], INDEXES[i][2], INDEXES[i][3]
        local ok, err = pcall(function()
            local there = MySQL.scalar.await("SELECT 1 FROM `information_schema`.`STATISTICS` WHERE `TABLE_SCHEMA` = DATABASE() AND `TABLE_NAME` = ? AND `INDEX_NAME` = ? LIMIT 1", { tbl, name })
            if not there then
                MySQL.query.await(("ALTER TABLE `%s` ADD INDEX `%s` (%s)"):format(tbl, name, columns))
            end
        end)
        if not ok then
            Console.error("sql", "could not add the index %s of %s: %s", name, tbl, tostring(err))
        end
    end
end

function Config.DatabaseQuery(sql, params)
    return MySQL.query.await(sql, params)
end

function Config.DatabaseUpdate(sql, params)
    return MySQL.update.await(sql, params)
end

--@ Sends without waiting for the answer, used while the resource is stopping
function Config.DatabaseSend(sql, params)
    MySQL.query(sql, params)
end

--@ Highest id in any raven_logs table, so new ids always come after it
function Config.DatabaseMaxId()
    return MySQL.scalar.await("SELECT GREATEST(COALESCE((SELECT MAX(`id`) FROM `raven_logs`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_items`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_vehicles`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_vehicle_moves`), 0))")
end

function Config.DatabaseMaxItemId()
    return MySQL.scalar.await("SELECT GREATEST(COALESCE((SELECT MAX(`id`) FROM `raven_logs`), 0), COALESCE((SELECT MAX(`id`) FROM `raven_logs_items`), 0))")
end

function Config.DatabaseLogsById(ids)
    return MySQL.query.await("SELECT `id`, `category`, `event`, `title` FROM `raven_logs` WHERE `id` IN (?)", { ids })
end

function Config.DatabaseSetSent(status, ids, nowait)
    local sql, params = "UPDATE `raven_logs` SET `sent` = ? WHERE `id` IN (?)", { status, ids }
    if nowait then
        return MySQL.update(sql, params)
    end
    return MySQL.update.await(sql, params)
end

function Config.DatabaseSetClip(name, id, nowait)
    local sql, params = "UPDATE `raven_logs` SET `clip` = ? WHERE `id` = ?", { name, id }
    if nowait then
        return MySQL.update(sql, params)
    end
    return MySQL.update.await(sql, params)
end

--@ where is built from the category names and ids of the purge
function Config.DatabaseExpiredLogs(where, params)
    return MySQL.query.await("SELECT `id`, `shot`, `clip`, `sent` FROM `raven_logs` WHERE " .. where .. " ORDER BY `id` LIMIT 2000", params)
end

function Config.DatabaseDeleteLogs(ids)
    pcall(MySQL.update.await, "DELETE FROM `raven_logs_links` WHERE `id` IN (?)", { ids })
    return MySQL.update.await("DELETE FROM `raven_logs` WHERE `id` IN (?)", { ids })
end

function Config.DatabaseItemsById(ids)
    return MySQL.query.await("SELECT `id`, `identifier`, `name`, `delta` FROM `raven_logs_items` WHERE `id` IN (?)", { ids })
end

function Config.DatabaseItemHolders(identifiers, licenses, names)
    return MySQL.query.await("SELECT DISTINCT `identifier` FROM `raven_logs_items` WHERE (`identifier` IN (?) OR `license` IN (?)) AND `name` IN (?) LIMIT 10", { identifiers, licenses, names })
end

function Config.DatabaseDeleteItems(beforeId)
    return MySQL.update.await("DELETE FROM `raven_logs_items` WHERE `id` < ? ORDER BY `id` LIMIT 5000", { beforeId })
end

function Config.DatabaseDeleteVehicles(beforeId)
    return MySQL.update.await("DELETE FROM `raven_logs_vehicles` WHERE `id` < ? LIMIT 5000", { beforeId })
end

--@ Where money, items and weapons lie, for how much of each there is. Every column is JSON, name to amount
--@ name     what the page calls it. The one called players has a character in every row, key is the identifier
--@ key      the column every row has its own value in
--@ items, accounts, weapons    leave one out when the table has none
--@ money    a column with plain money instead, counted as the account named in as
--@ ref      { kind, column } of the link when the key is not what the history calls it
--@ where    only these rows
Config.EconomyPlaces = {
    { name = "players", table = "users", key = "identifier", items = "inventory", accounts = "accounts", weapons = "loadout" },
    { name = "vaults", table = "raven_vault", key = "id", items = "items", accounts = "accounts", weapons = "weapons" },
    { name = "trunks", table = "raven_trunk", key = "plate", items = "items", accounts = "accounts", weapons = "weapons" },
    --@ Everything but the main accounts, those are the bank money of the players above
    { name = "accounts", table = "raven_banking_accounts", key = "id", money = "balance", as = "bank", ref = { "account", "number" }, where = "`kind` <> 'main'" },
}

--@ The next rows after the key given, nil when the table is not there
function Config.DatabaseEconomyHeld(place, after, limit)
    local function column(name)
        return place[name] and ("`%s`"):format(place[name]) or "NULL"
    end
    local sql = ("SELECT `%s` AS `key`, %s AS `items`, %s AS `accounts`, %s AS `weapons`, %s AS `money`, %s AS `ref` FROM `%s` WHERE `%s` > ?%s ORDER BY `%s` LIMIT ?")
        :format(place.key, column("items"), column("accounts"), column("weapons"), column("money"), place.ref and ("`%s`"):format(place.ref[2]) or "NULL", place.table, place.key,
            place.where and " AND " .. place.where or "", place.key)
    local ok, rows = pcall(MySQL.query.await, sql, { after, limit })
    if not ok then
        if tostring(rows):find("doesn't exist", 1, true) then
            return nil
        end
        error(rows, 0)
    end
    return rows
end

--@ The first record that is not in the totals yet. Makes the mark the first time
function Config.DatabaseEconomyMark()
    MySQL.query.await("INSERT IGNORE INTO `raven_logs_totals_state` (`key`, `upto`) VALUES (1, 0)")
    return MySQL.scalar.await("SELECT `upto` FROM `raven_logs_totals_state` WHERE `key` = 1")
end

function Config.DatabaseEconomyNext(id)
    return MySQL.scalar.await("SELECT MIN(`id`) FROM `raven_logs_items` WHERE `id` >= ?", { id })
end

--@ Runs every query or none of them: { { query, values }, ... }
function Config.DatabaseTransaction(queries)
    return MySQL.transaction.await(queries)
end

--@ span 0 are hours, span 1 are days
function Config.DatabaseDeleteTotals(kind, span, before)
    return MySQL.update.await("DELETE FROM `raven_logs_totals` WHERE `span` = ? AND `kind` = ? AND `slot` < ? LIMIT 5000", { span, kind, before })
end

function Config.DatabaseDeleteTotalsPeople(before)
    return MySQL.update.await("DELETE FROM `raven_logs_totals_people` WHERE `day` < ? LIMIT 5000", { before })
end

function Config.DatabaseDeleteTotalsPlayers(before)
    return MySQL.update.await("DELETE FROM `raven_logs_totals_players` WHERE `day` < ? LIMIT 5000", { before })
end

function Config.DatabaseDeleteTotalsHeld(span, before)
    return MySQL.update.await("DELETE FROM `raven_logs_totals_held` WHERE `span` = ? AND `slot` < ? LIMIT 5000", { span, before })
end

function Config.DatabaseCharNames(identifiers)
    return MySQL.query.await("SELECT `identifier`, `char_name` FROM `raven_logs_chars` WHERE `identifier` IN (?)", { identifiers })
end
