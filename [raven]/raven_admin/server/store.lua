AdminStore = {}
local Store = AdminStore

local SCHEMA <const> = {
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_staff` (
            `license` VARCHAR(64) NOT NULL,
            `role` VARCHAR(32) NOT NULL,
            `name` VARCHAR(64) NULL,
            `added_by` VARCHAR(64) NULL,
            `added_at` INT NOT NULL,
            PRIMARY KEY (`license`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_players` (
            `license` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NULL,
            `license2` VARCHAR(64) NULL,
            `steam` VARCHAR(64) NULL,
            `discord` VARCHAR(64) NULL,
            `fivem` VARCHAR(64) NULL,
            `xbl` VARCHAR(64) NULL,
            `live` VARCHAR(64) NULL,
            `ip` VARCHAR(64) NULL,
            `playtime` INT NOT NULL DEFAULT 0,
            `first_seen` INT NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`license`),
            KEY `name` (`name`),
            KEY `license2` (`license2`),
            KEY `steam` (`steam`),
            KEY `discord` (`discord`),
            KEY `fivem` (`fivem`),
            KEY `xbl` (`xbl`),
            KEY `live` (`live`),
            KEY `ip` (`ip`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_chars` (
            `identifier` VARCHAR(64) NOT NULL,
            `license` VARCHAR(64) NOT NULL,
            `char_name` VARCHAR(64) NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`identifier`),
            KEY `license` (`license`),
            KEY `char_name` (`char_name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_tokens` (
            `license` VARCHAR(64) NOT NULL,
            `token` VARCHAR(100) NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`license`, `token`),
            KEY `token` (`token`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_bans` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `license` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NULL,
            `reason` VARCHAR(256) NOT NULL,
            `by_license` VARCHAR(64) NULL,
            `by_name` VARCHAR(64) NULL,
            `by_rank` INT NULL,
            `created_at` INT NOT NULL,
            `expires_at` INT NULL,
            `revoked_at` INT NULL,
            `revoked_by` VARCHAR(64) NULL,
            `revoke_reason` VARCHAR(256) NULL,
            PRIMARY KEY (`id`),
            KEY `license` (`license`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_ban_ids` (
            `value` VARCHAR(100) NOT NULL,
            `ban_id` INT UNSIGNED NOT NULL,
            `kind` VARCHAR(16) NOT NULL,
            PRIMARY KEY (`value`, `ban_id`),
            KEY `ban_id` (`ban_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_notes` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `license` VARCHAR(64) NOT NULL,
            `kind` VARCHAR(8) NOT NULL,
            `text` VARCHAR(512) NOT NULL,
            `by_license` VARCHAR(64) NULL,
            `by_name` VARCHAR(64) NULL,
            `created_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `license` (`license`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_avatars` (
            `license` VARCHAR(64) NOT NULL,
            `steam` VARCHAR(255) NULL,
            `discord` VARCHAR(255) NULL,
            `fetched_at` INT NOT NULL,
            PRIMARY KEY (`license`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_names` (
            `license` VARCHAR(64) NOT NULL,
            `kind` VARCHAR(8) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `first_seen` INT NOT NULL,
            `last_seen` INT NOT NULL,
            PRIMARY KEY (`license`, `kind`, `name`),
            KEY `name` (`name`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_reports` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `license` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NULL,
            `text` VARCHAR(512) NOT NULL,
            `created_at` INT NOT NULL,
            `claimed_by` VARCHAR(64) NULL,
            `claimed_name` VARCHAR(64) NULL,
            `closed_at` INT NULL,
            `closed_name` VARCHAR(64) NULL,
            `answer` VARCHAR(256) NULL,
            PRIMARY KEY (`id`),
            KEY `license` (`license`),
            KEY `closed_at` (`closed_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
    [[
        CREATE TABLE IF NOT EXISTS `raven_admin_duty` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `license` VARCHAR(64) NOT NULL,
            `name` VARCHAR(64) NULL,
            `started_at` INT NOT NULL,
            `ended_at` INT NULL,
            `seen_at` INT NULL,
            PRIMARY KEY (`id`),
            KEY `license` (`license`),
            KEY `started_at` (`started_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]],
}

local COLUMNS <const> = {
    { "raven_admin_bans", "by_rank", "INT NULL AFTER `by_name`" },
}

local INDEXES <const> = {
    { "raven_admin_players", "ip" },
}

Store.ready = false

function Store.init()
    local failed = 0
    for _, sql in ipairs(SCHEMA) do
        local ok, err = pcall(Config.DatabaseQuery, sql)
        if not ok then
            failed = failed + 1
            print(("^1[raven_admin] could not create a table: %s^7"):format(tostring(err)))
        end
    end
    for _, c in ipairs(COLUMNS) do
        local ok, rows = pcall(Config.DatabaseQuery, ("SHOW COLUMNS FROM `%s` LIKE '%s'"):format(c[1], c[2]))
        if ok and rows and #rows == 0 then
            local added, err = pcall(Config.DatabaseQuery, ("ALTER TABLE `%s` ADD COLUMN `%s` %s"):format(c[1], c[2], c[3]))
            if not added then
                failed = failed + 1
                print(("^1[raven_admin] could not add %s.%s: %s^7"):format(c[1], c[2], tostring(err)))
            end
        end
    end
    for _, k in ipairs(INDEXES) do
        local ok, rows = pcall(Config.DatabaseQuery, ("SHOW INDEX FROM `%s` WHERE `Key_name` = '%s'"):format(k[1], k[2]))
        if ok and rows and #rows == 0 then
            local added, err = pcall(Config.DatabaseQuery, ("ALTER TABLE `%s` ADD KEY `%s` (`%s`)"):format(k[1], k[2], k[2]))
            if not added then
                failed = failed + 1
                print(("^1[raven_admin] could not index %s.%s: %s^7"):format(k[1], k[2], tostring(err)))
            end
        end
    end
    Store.ready = true
    return failed == 0
end

function Store.query(sql, params)
    local ok, rows = pcall(Config.DatabaseQuery, sql, params)
    if not ok then
        print(("^1[raven_admin] query failed: %s^7"):format(tostring(rows)))
        return nil
    end
    return rows
end

function Store.single(sql, params)
    local rows = Store.query(sql, params)
    return rows and rows[1] or nil
end

function Store.insert(sql, params)
    local ok, id = pcall(Config.DatabaseInsert, sql, params)
    if not ok then
        print(("^1[raven_admin] insert failed: %s^7"):format(tostring(id)))
        return nil
    end
    return id
end

function Store.update(sql, params)
    local ok, n = pcall(Config.DatabaseUpdate, sql, params)
    if not ok then
        print(("^1[raven_admin] update failed: %s^7"):format(tostring(n)))
        return nil
    end
    return n
end

--@ Runs a function of config.database.lua. Prints and returns nil when the query failed
function Store.run(fn, ...)
    local ok, result = pcall(fn, ...)
    if not ok then
        print(("^1[raven_admin] query failed: %s^7"):format(tostring(result)))
        return nil
    end
    return result
end

--@ True when this character was seen on this license
function Store.owns(license, identifier)
    if type(identifier) ~= "string" or #identifier > 80 then
        return false
    end
    return Store.single("SELECT 1 AS `ok` FROM `raven_admin_chars` WHERE `license` = ? AND `identifier` = ? LIMIT 1", { license, identifier }) ~= nil
end
