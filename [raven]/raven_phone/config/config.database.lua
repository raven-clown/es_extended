--@ Every database call of raven_phone goes through this file. Change a query here to use other tables or columns
local USERS <const> = "raven_phone_users"
local CONTACTS <const> = "raven_phone_contacts"
local NOTES <const> = "raven_phone_notes"
local MEDIA <const> = "raven_phone_media"

function Config.DatabaseReady(run)
    MySQL.ready(run)
end

--@ Runs once when the resource starts. sql/raven_phone.sql has the same statements
function Config.DatabaseCreate()
    --@ uid stands for the character in every other table, four bytes instead of a long identifier
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `uid` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(64) NOT NULL,
            `number` VARCHAR(15) NOT NULL,
            `name` VARCHAR(60) NULL,
            `about` VARCHAR(200) NULL,
            `picture` CHAR(12) CHARACTER SET ascii NULL,
            `named` INT UNSIGNED NOT NULL DEFAULT 0,
            `code_size` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `code_hash` CHAR(64) CHARACTER SET ascii NULL,
            `settings` TEXT NULL,
            `seen` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`uid`),
            UNIQUE KEY `identifier` (`identifier`),
            UNIQUE KEY `number` (`number`),
            KEY `seen` (`seen`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(USERS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `number` VARCHAR(15) NOT NULL,
            `name` VARCHAR(60) NOT NULL,
            `note` VARCHAR(255) NOT NULL DEFAULT '',
            `picture` CHAR(12) CHARACTER SET ascii NULL,
            `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`owner`, `number`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CONTACTS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `title` VARCHAR(120) NOT NULL DEFAULT '',
            `body` TEXT NOT NULL,
            `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `changed` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`owner`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(NOTES))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `owner` INT UNSIGNED NOT NULL,
            `name` CHAR(12) CHARACTER SET ascii NOT NULL,
            `bytes` INT UNSIGNED NOT NULL,
            `width` SMALLINT UNSIGNED NOT NULL,
            `height` SMALLINT UNSIGNED NOT NULL,
            `created` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            UNIQUE KEY `name` (`name`),
            KEY `owner` (`owner`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MEDIA))
end

--@ Rows of { uid, identifier, number }, at most 100 identifiers at once
function Config.DatabasePeople(identifiers)
    return MySQL.query.await(("SELECT `uid`, `identifier`, `number` FROM `%s` WHERE `identifier` IN (%s)")
        :format(USERS, ("?,"):rep(#identifiers):sub(1, -2)), identifiers)
end

--@ A phone for somebody who has none
---@return integer|nil uid nil when the number is taken. Any other mistake is an error
function Config.DatabaseAddPerson(identifier, number)
    local added = MySQL.update.await(("INSERT IGNORE INTO `%s` (`identifier`, `number`) VALUES (?, ?)"):format(USERS), { identifier, number })
    if added == 0 then
        return nil
    end
    return MySQL.scalar.await(("SELECT `uid` FROM `%s` WHERE `identifier` = ? AND `number` = ?"):format(USERS), { identifier, number })
end

--@ Everything the phone needs when it is opened the first time
function Config.DatabaseOpen(uid, now)
    local row = MySQL.single.await(("SELECT `name`, `about`, `picture`, `named`, `code_size`, `settings` FROM `%s` WHERE `uid` = ?"):format(USERS), { uid })
    MySQL.update(("UPDATE `%s` SET `seen` = ? WHERE `uid` = ?"):format(USERS), { now, uid })
    return row
end

---@return string|nil identifier, string|nil number
function Config.DatabaseWho(number)
    return MySQL.scalar.await(("SELECT `identifier` FROM `%s` WHERE `number` = ?"):format(USERS), { number })
end

function Config.DatabaseNumberOf(identifier)
    return MySQL.scalar.await(("SELECT `number` FROM `%s` WHERE `identifier` = ?"):format(USERS), { identifier })
end

---@return boolean changed false when somebody has the number, or there is no such phone
function Config.DatabaseSetNumber(identifier, number)
    return MySQL.update.await(("UPDATE IGNORE `%s` SET `number` = ? WHERE `identifier` = ?"):format(USERS), { number, identifier }) > 0
end

function Config.DatabaseSettings(uid, settings)
    return MySQL.update.await(("UPDATE `%s` SET `settings` = ? WHERE `uid` = ?"):format(USERS), { settings, uid })
end

--@ What others see. named is when the name was changed
function Config.DatabaseProfile(uid, name, about, picture, named)
    return MySQL.update.await(("UPDATE `%s` SET `name` = ?, `about` = ?, `picture` = ?, `named` = ? WHERE `uid` = ?"):format(USERS),
        { name, about, picture, named, uid })
end

--@ code = nil takes the passcode away. Only its hash is kept
function Config.DatabaseSetCode(uid, code)
    if not code then
        return MySQL.update.await(("UPDATE `%s` SET `code_size` = 0, `code_hash` = NULL WHERE `uid` = ?"):format(USERS), { uid })
    end
    return MySQL.update.await(("UPDATE `%s` SET `code_size` = ?, `code_hash` = SHA2(CONCAT(`uid`, ':', `identifier`, ':', ?), 256) WHERE `uid` = ?"):format(USERS), { #code, code, uid })
end

---@return boolean right
function Config.DatabaseCheckCode(uid, code)
    return MySQL.scalar.await(("SELECT 1 FROM `%s` WHERE `uid` = ? AND `code_hash` = CONVERT(SHA2(CONCAT(`uid`, ':', `identifier`, ':', ?), 256) USING ascii)"):format(USERS), { uid, code }) ~= nil
end

--@ The contacts with what the people behind the numbers show of themselves
function Config.DatabaseContacts(uid)
    return MySQL.query.await(("SELECT c.`number`, c.`name`, c.`note`, c.`picture`, c.`flags`, u.`name` AS `shown`, u.`about`, u.`picture` AS `face` FROM `%s` c LEFT JOIN `%s` u ON u.`number` = c.`number` WHERE c.`owner` = ?")
        :format(CONTACTS, USERS), { uid })
end

---@return integer all, boolean known How many there are and whether one of the two numbers is among them
function Config.DatabaseCountContacts(uid, number, before)
    local row = MySQL.single.await(("SELECT COUNT(*) AS `all`, COALESCE(SUM(`number` IN (?, ?)), 0) AS `known` FROM `%s` WHERE `owner` = ?"):format(CONTACTS), { number, before, uid })
    return tonumber(row and row.all) or 0, (tonumber(row and row.known) or 0) > 0
end

function Config.DatabaseSaveContact(uid, c)
    return MySQL.update.await(("INSERT INTO `%s` (`owner`, `number`, `name`, `note`, `picture`, `flags`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `note` = VALUES(`note`), `picture` = VALUES(`picture`), `flags` = VALUES(`flags`)")
        :format(CONTACTS), { uid, c.number, c.name, c.note, c.picture, c.flags })
end

function Config.DatabaseDropContact(uid, number)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `number` = ?"):format(CONTACTS), { uid, number })
end

---@return table|nil person { name, about, picture }
function Config.DatabaseCard(number)
    return MySQL.single.await(("SELECT `name`, `about`, `picture` FROM `%s` WHERE `number` = ?"):format(USERS), { number })
end

function Config.DatabaseNotes(uid)
    return MySQL.query.await(("SELECT `id`, `title`, `body`, `flags`, `changed` FROM `%s` WHERE `owner` = ? ORDER BY `changed` DESC"):format(NOTES), { uid })
end

---@return integer all, boolean known How many there are and whether this one is among them
function Config.DatabaseCountNotes(uid, id)
    local row = MySQL.single.await(("SELECT COUNT(*) AS `all`, COALESCE(SUM(`id` = ?), 0) AS `known` FROM `%s` WHERE `owner` = ?"):format(NOTES), { id, uid })
    return tonumber(row and row.all) or 0, (tonumber(row and row.known) or 0) > 0
end

function Config.DatabaseSaveNote(uid, n)
    return MySQL.update.await(("INSERT INTO `%s` (`owner`, `id`, `title`, `body`, `flags`, `changed`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `body` = VALUES(`body`), `flags` = VALUES(`flags`), `changed` = VALUES(`changed`)")
        :format(NOTES), { uid, n.id, n.title, n.body, n.flags, n.changed })
end

function Config.DatabaseDropNote(uid, id)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `id` = ?"):format(NOTES), { uid, id })
end

--@ The newest first: { id, name, width, height, created }
function Config.DatabasePictures(uid)
    return MySQL.query.await(("SELECT `id`, `name`, `width`, `height`, `created` FROM `%s` WHERE `owner` = ? ORDER BY `id` DESC"):format(MEDIA), { uid })
end

---@return integer all, integer lately How many there are and how many came after since
function Config.DatabaseCountPictures(uid, since)
    local row = MySQL.single.await(("SELECT COUNT(*) AS `all`, COALESCE(SUM(`created` >= ?), 0) AS `lately` FROM `%s` WHERE `owner` = ?"):format(MEDIA), { since, uid })
    return tonumber(row and row.all) or 0, tonumber(row and row.lately) or 0
end

---@return integer id
function Config.DatabaseAddPicture(uid, p)
    return MySQL.insert.await(("INSERT INTO `%s` (`owner`, `name`, `bytes`, `width`, `height`, `created`) VALUES (?, ?, ?, ?, ?, ?)"):format(MEDIA),
        { uid, p.name, p.bytes, p.width, p.height, p.created })
end

---@param uid integer|nil nil is everybody's, for the staff
function Config.DatabaseOwnsPicture(uid, name)
    if not uid then
        return MySQL.scalar.await(("SELECT `owner` FROM `%s` WHERE `name` = ?"):format(MEDIA), { name })
    end
    return MySQL.scalar.await(("SELECT `owner` FROM `%s` WHERE `name` = ? AND `owner` = ?"):format(MEDIA), { name, uid })
end

---@param uid integer|nil nil is everybody's
---@return table|nil size { width, height }
function Config.DatabasePictureSize(uid, name)
    return MySQL.single.await(("SELECT `width`, `height` FROM `%s` WHERE `name` = ? AND (? = 0 OR `owner` = ?)"):format(MEDIA), { name, uid or 0, uid or 0 })
end

--@ Takes the picture off everything that shows it and then away
function Config.DatabaseDropPicture(owner, name)
    return MySQL.transaction.await({
        { query = ("INSERT IGNORE INTO `raven_phone_leftovers` (`name`) SELECT `name` FROM `%s` WHERE `owner` = ? AND `name` = ?"):format(MEDIA), values = { owner, name } },
        { query = ("DELETE FROM `raven_phone_album_media` WHERE `media` = (SELECT `id` FROM `%s` WHERE `owner` = ? AND `name` = ?)"):format(MEDIA), values = { owner, name } },
        { query = ("UPDATE `%s` SET `picture` = NULL WHERE `uid` = ? AND `picture` = ?"):format(USERS), values = { owner, name } },
        { query = ("UPDATE `%s` SET `picture` = NULL WHERE `owner` = ? AND `picture` = ?"):format(CONTACTS), values = { owner, name } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ? AND `name` = ?"):format(MEDIA), values = { owner, name } },
    })
end

--@ Empties the phone of one character. The number stays. The files of the pictures go after this
---@return boolean done
function Config.DatabaseWipe(uid)
    return MySQL.transaction.await({
        { query = ("INSERT IGNORE INTO `raven_phone_leftovers` (`name`) SELECT `name` FROM `%s` WHERE `owner` = ?"):format(MEDIA), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(CONTACTS), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(NOTES), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(MEDIA), values = { uid } },
        { query = ("UPDATE `%s` SET `about` = NULL, `picture` = NULL, `code_size` = 0, `code_hash` = NULL, `settings` = NULL WHERE `uid` = ?"):format(USERS), values = { uid } },
    })
end
