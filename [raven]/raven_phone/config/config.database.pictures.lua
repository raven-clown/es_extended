--@ The database calls of albums, favourites and deleted pictures. The pictures themselves are in config.database.lua
local MEDIA <const> = "raven_phone_media"
local ALBUMS <const> = "raven_phone_albums"
local INSIDE <const> = "raven_phone_album_media"
local TRASH <const> = "raven_phone_trash"

--@ In raven_phone_album_media album 0 is the favourites. In raven_phone_trash hidden is the name of the file now, so nobody who
--@ knows the old one sees the picture any more. A picture keeps its id, which keeps its place in the albums
function Config.DatabaseCreateAlbums()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `owner` INT UNSIGNED NOT NULL,
            `name` VARCHAR(160) NOT NULL,
            PRIMARY KEY (`id`),
            KEY `owner` (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ALBUMS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `album` INT UNSIGNED NOT NULL,
            `media` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`owner`, `album`, `media`),
            KEY `media` (`media`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(INSIDE))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL,
            `owner` INT UNSIGNED NOT NULL,
            `name` CHAR(12) CHARACTER SET ascii NOT NULL,
            `hidden` CHAR(12) CHARACTER SET ascii NOT NULL,
            `bytes` INT UNSIGNED NOT NULL,
            `width` SMALLINT UNSIGNED NOT NULL,
            `height` SMALLINT UNSIGNED NOT NULL,
            `created` INT UNSIGNED NOT NULL,
            `gone` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `owner` (`owner`, `gone`),
            KEY `name` (`name`),
            KEY `gone` (`gone`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(TRASH))
end

---@return table[] rows { id, name }
function Config.DatabaseAlbums(owner)
    return MySQL.query.await(("SELECT `id`, `name` FROM `%s` WHERE `owner` = ? ORDER BY `id`"):format(ALBUMS), { owner }) or {}
end

--@ What is in the albums: rows { album, media }
function Config.DatabaseAlbumMedia(owner)
    return MySQL.query.await(("SELECT i.`album`, i.`media` FROM `%s` i JOIN `%s` m ON m.`id` = i.`media` AND m.`owner` = i.`owner` WHERE i.`owner` = ?")
        :format(INSIDE, MEDIA), { owner }) or {}
end

---@return integer id
function Config.DatabaseAddAlbum(owner, name)
    return MySQL.insert.await(("INSERT INTO `%s` (`owner`, `name`) VALUES (?, ?)"):format(ALBUMS), { owner, name })
end

---@return integer changed
function Config.DatabaseNameAlbum(owner, id, name)
    return MySQL.update.await(("UPDATE `%s` SET `name` = ? WHERE `owner` = ? AND `id` = ?"):format(ALBUMS), { name, owner, id })
end

--@ The pictures stay
function Config.DatabaseDropAlbum(owner, id)
    return MySQL.transaction.await({
        { query = ("DELETE FROM `%s` WHERE `owner` = ? AND `album` = ?"):format(INSIDE), values = { owner, id } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ? AND `id` = ?"):format(ALBUMS), values = { owner, id } },
    })
end

--@ Puts own pictures into an album or takes them out
---@param media integer[]
function Config.DatabaseFillAlbum(owner, album, media, inside)
    local marks = ("?,"):rep(#media):sub(1, -2)
    if inside then
        return MySQL.update.await(("INSERT IGNORE INTO `%s` (`owner`, `album`, `media`) SELECT `owner`, ?, `id` FROM `%s` WHERE `owner` = ? AND `id` IN (%s)")
            :format(INSIDE, MEDIA, marks), { album, owner, table.unpack(media) })
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `album` = ? AND `media` IN (%s)"):format(INSIDE, marks), { owner, album, table.unpack(media) })
end

---@return table|nil row { id, name, bytes, width, height, created }
function Config.DatabasePicture(owner, name)
    return MySQL.single.await(("SELECT `id`, `name`, `bytes`, `width`, `height`, `created` FROM `%s` WHERE `owner` = ? AND `name` = ?"):format(MEDIA), { owner, name })
end

---@return integer bytes Everything of one character, also what was deleted and can come back
function Config.DatabasePictureBytes(owner)
    return tonumber(MySQL.scalar.await(("SELECT (SELECT COALESCE(SUM(`bytes`), 0) FROM `%s` WHERE `owner` = ?) + (SELECT COALESCE(SUM(`bytes`), 0) FROM `%s` WHERE `owner` = ?)")
        :format(MEDIA, TRASH), { owner, owner })) or 0
end

---@return table[] rows { id, name, hidden, width, height, created, gone } What was deleted last comes first
function Config.DatabaseTrash(owner)
    return MySQL.query.await(("SELECT `id`, `name`, `hidden`, `width`, `height`, `created`, `gone` FROM `%s` WHERE `owner` = ? ORDER BY `gone` DESC, `id` DESC"):format(TRASH), { owner }) or {}
end

--@ All of it or nothing. The two profiles that can show it lose it as well
---@return boolean done
function Config.DatabaseTrashPicture(owner, name, hidden, now)
    return MySQL.transaction.await({
        { query = "UPDATE `raven_phone_users` SET `picture` = NULL WHERE `uid` = ? AND `picture` = ?", values = { owner, name } },
        { query = "UPDATE `raven_phone_contacts` SET `picture` = NULL WHERE `owner` = ? AND `picture` = ?", values = { owner, name } },
        { query = ("INSERT INTO `%s` (`id`, `owner`, `name`, `hidden`, `bytes`, `width`, `height`, `created`, `gone`) SELECT `id`, `owner`, `name`, ?, `bytes`, `width`, `height`, `created`, ? FROM `%s` WHERE `owner` = ? AND `name` = ?")
            :format(TRASH, MEDIA), values = { hidden, now, owner, name } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ? AND `name` = ?"):format(MEDIA), values = { owner, name } },
    })
end

---@return boolean done
function Config.DatabaseUntrashPicture(owner, id)
    return MySQL.transaction.await({
        { query = ("INSERT INTO `%s` (`id`, `owner`, `name`, `bytes`, `width`, `height`, `created`) SELECT `id`, `owner`, `name`, `bytes`, `width`, `height`, `created` FROM `%s` WHERE `owner` = ? AND `id` = ?")
            :format(MEDIA, TRASH), values = { owner, id } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ? AND `id` = ?"):format(TRASH), values = { owner, id } },
    })
end

--@ A deleted picture by the name it had, for the staff
---@return table|nil row { id, owner, hidden }
function Config.DatabaseTrashOf(name)
    return MySQL.single.await(("SELECT `id`, `owner`, `hidden` FROM `%s` WHERE `name` = ?"):format(TRASH), { name })
end

---@return table[] rows { id, hidden } Deleted before that time, the oldest first
function Config.DatabaseOldTrash(before, most)
    return MySQL.query.await(("SELECT `id`, `hidden` FROM `%s` WHERE `gone` < ? ORDER BY `gone` LIMIT ?"):format(TRASH), { before, most }) or {}
end

---@param ids integer[]
function Config.DatabaseDropTrash(ids)
    local marks = ("?,"):rep(#ids):sub(1, -2)
    return MySQL.transaction.await({
        { query = ("DELETE FROM `%s` WHERE `media` IN (%s)"):format(INSIDE, marks), values = ids },
        { query = ("DELETE FROM `%s` WHERE `id` IN (%s)"):format(TRASH, marks), values = ids },
    })
end

---@return table[] rows { hidden } The files that go now
function Config.DatabaseWipeAlbums(owner)
    local rows = Config.DatabaseTrash(owner)
    MySQL.transaction.await({
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(INSIDE), values = { owner } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(ALBUMS), values = { owner } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(TRASH), values = { owner } },
    })
    return rows
end
