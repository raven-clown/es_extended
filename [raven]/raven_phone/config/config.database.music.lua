--@ The database calls of the music: titles of songs, and playlists
local SONGS <const> = "raven_phone_songs"
local LISTS <const> = "raven_phone_playlists"
local IN <const> = "raven_phone_playlist_songs"

function Config.DatabaseCreateMusic()
    --@ Songs somebody found or used, and when. found is when the site was asked for them, seconds 0 is not known
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` CHAR(11) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
            `title` VARCHAR(120) NOT NULL,
            `artist` VARCHAR(80) NOT NULL,
            `seconds` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `used` INT UNSIGNED NOT NULL,
            `found` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`id`),
            KEY `used` (`used`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]]):format(SONGS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
            `owner` INT UNSIGNED NOT NULL,
            `name` VARCHAR(60) NOT NULL,
            PRIMARY KEY (`id`),
            KEY `owner` (`owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(LISTS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `list` INT UNSIGNED NOT NULL,
            `song` CHAR(11) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
            `place` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`list`, `song`),
            KEY `song` (`song`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(IN))
end

--@ Songs of the city, the last used first
---@param text string|nil A part of the title or the artist
function Config.DatabaseSongs(text, most)
    local query, values = ("SELECT `id`, `title`, `artist`, `seconds` FROM `%s`"):format(SONGS), {}
    if text then
        local part = "%" .. text:gsub("[\\%%_]", "\\%0") .. "%"
        query, values = query .. " WHERE `title` LIKE ? OR `artist` LIKE ?", { part, part }
    end
    values[#values + 1] = most
    return MySQL.query.await(query .. " ORDER BY `used` DESC LIMIT ?", values) or {}
end

--@ What the site said about songs, so nobody has to ask it again
function Config.DatabaseKeepSongs(songs)
    local values, now = {}, os.time()
    for i, s in ipairs(songs) do
        local at = i * 6 - 5
        values[at], values[at + 1], values[at + 2], values[at + 3], values[at + 4], values[at + 5] = s.id, s.title, s.artist, s.seconds, now - i, now
    end
    return MySQL.update.await(("INSERT INTO `%s` (`id`, `title`, `artist`, `seconds`, `used`, `found`) VALUES %s ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `artist` = VALUES(`artist`), `seconds` = VALUES(`seconds`), `found` = VALUES(`found`)")
        :format(SONGS, ("(?, ?, ?, ?, ?, ?),"):rep(#songs):sub(1, -2)), values)
end

function Config.DatabaseSong(id)
    return MySQL.single.await(("SELECT `id`, `title`, `artist`, `seconds`, `found` FROM `%s` WHERE `id` = ?"):format(SONGS), { id })
end

--@ Songs of playlists the site was not asked for since then, the oldest first: { id }
function Config.DatabaseOldSongs(found, most)
    return MySQL.query.await(("SELECT s.`id` FROM `%s` s WHERE s.`found` < ? AND EXISTS (SELECT 1 FROM `%s` i WHERE i.`song` = s.`id`) ORDER BY s.`found` LIMIT ?"):format(SONGS, IN), { found, most }) or {}
end

--@ Songs nobody asked the site for since then
function Config.DatabaseCleanSongs(found)
    MySQL.update.await(("DELETE FROM `%s` WHERE `found` < ?"):format(SONGS), { found })
    return MySQL.update.await(("DELETE i FROM `%s` i LEFT JOIN `%s` s ON s.`id` = i.`song` WHERE s.`id` IS NULL"):format(IN, SONGS))
end

--@ { id, name, songs, cover }, cover is the first song
function Config.DatabasePlaylists(uid)
    return MySQL.query.await(([[
        SELECT l.`id`, l.`name`, (SELECT COUNT(*) FROM `%s` i WHERE i.`list` = l.`id`) AS `songs`,
            (SELECT i.`song` FROM `%s` i WHERE i.`list` = l.`id` ORDER BY i.`place` LIMIT 1) AS `cover`
        FROM `%s` l WHERE l.`owner` = ? ORDER BY l.`id`
    ]]):format(IN, IN, LISTS), { uid }) or {}
end

---@return integer|nil uid
function Config.DatabasePlaylistOwner(id)
    return math.tointeger(tonumber(MySQL.scalar.await(("SELECT `owner` FROM `%s` WHERE `id` = ?"):format(LISTS), { id })))
end

function Config.DatabasePlaylistSongs(id, most)
    return MySQL.query.await(("SELECT s.`id`, s.`title`, s.`artist`, s.`seconds` FROM `%s` i JOIN `%s` s ON s.`id` = i.`song` WHERE i.`list` = ? ORDER BY i.`place` LIMIT ?"):format(IN, SONGS), { id, most }) or {}
end

function Config.DatabaseCountSongs(id)
    return tonumber(MySQL.scalar.await(("SELECT COUNT(*) FROM `%s` WHERE `list` = ?"):format(IN), { id })) or 0
end

---@return integer id
function Config.DatabaseMakePlaylist(uid, name)
    return MySQL.insert.await(("INSERT INTO `%s` (`owner`, `name`) VALUES (?, ?)"):format(LISTS), { uid, name })
end

function Config.DatabaseNamePlaylist(id, name)
    return MySQL.update.await(("UPDATE `%s` SET `name` = ? WHERE `id` = ?"):format(LISTS), { name, id })
end

function Config.DatabaseDropPlaylist(id)
    return MySQL.transaction.await({
        { query = ("DELETE FROM `%s` WHERE `list` = ?"):format(IN), values = { id } },
        { query = ("DELETE FROM `%s` WHERE `id` = ?"):format(LISTS), values = { id } },
    })
end

---@return boolean added false when it is in there already
function Config.DatabaseAddSong(id, song)
    return (MySQL.update.await(("INSERT IGNORE INTO `%s` (`list`, `song`, `place`) SELECT ?, ?, COALESCE(MAX(`place`), 0) + 1 FROM `%s` WHERE `list` = ?"):format(IN, IN), { id, song, id }) or 0) > 0
end

function Config.DatabaseTakeSong(id, song)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `list` = ? AND `song` = ?"):format(IN), { id, song })
end

function Config.DatabaseWipeMusic(uid)
    return MySQL.transaction.await({
        { query = ("DELETE i FROM `%s` i JOIN `%s` l ON l.`id` = i.`list` WHERE l.`owner` = ?"):format(IN, LISTS), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(LISTS), values = { uid } },
    }) == true
end
