--@ The database calls of the stories
local USERS <const> = "raven_phone_users"
local STORIES <const> = "raven_phone_stories"
local SEEN <const> = "raven_phone_story_seen"
local SONGS <const> = "raven_phone_songs"

local function marks(count)
    return ("?,"):rep(count):sub(1, -2)
end

function Config.DatabaseCreateStories()
    --@ open is 1 when everybody may see it. picture is "name width height", paper the colour without one, place how far down the words are
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `author` INT UNSIGNED NOT NULL,
            `audience` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `open` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `picture` VARCHAR(60) CHARACTER SET ascii NOT NULL DEFAULT '',
            `body` TEXT NOT NULL,
            `paper` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `place` TINYINT UNSIGNED NOT NULL DEFAULT 50,
            `song` CHAR(11) CHARACTER SET ascii COLLATE ascii_bin NOT NULL DEFAULT '',
            `start` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `clip` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `author` (`author`, `id`),
            KEY `open` (`open`, `id`, `author`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(STORIES))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `story` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `heart` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`story`, `uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(SEEN))
end

--@ Who has a story everybody may see, the newest first: { author }
function Config.DatabaseStoryCity(after, most)
    return MySQL.query.await(("SELECT `author`, MAX(`id`) AS `newest` FROM `%s` WHERE `open` = 1 AND `id` > ? GROUP BY `author` ORDER BY `newest` DESC LIMIT ?"):format(STORIES), { after, most }) or {}
end

--@ One row for each of these people with a story this player may see: { author, name, picture, newest, fresh, close }
---@param from integer[] Whose stories are asked for
---@param near integer[] Who the player follows, and the player
---@param inner integer[] Who has the player as a close friend, and the player
function Config.DatabaseStoryBar(uid, after, from, near, inner)
    local values = { uid }
    for _, list in ipairs({ from, { after }, near, inner }) do
        for i = 1, #list do
            values[#values + 1] = list[i]
        end
    end
    return MySQL.query.await(([[
        SELECT s.`author`, u.`name`, u.`picture`, MAX(s.`id`) AS `newest`, SUM(v.`uid` IS NULL) AS `fresh`, MAX(s.`audience` = 2) AS `close`
        FROM `%s` s
        JOIN `%s` u ON u.`uid` = s.`author`
        LEFT JOIN `%s` v ON v.`story` = s.`id` AND v.`uid` = ?
        WHERE s.`author` IN (%s) AND s.`id` > ? AND (s.`open` = 1 OR (s.`audience` < 2 AND s.`author` IN (%s)) OR s.`author` IN (%s))
        GROUP BY s.`author`, u.`name`, u.`picture`
        ORDER BY `newest` DESC
    ]]):format(STORIES, USERS, SEEN, marks(#from), marks(#near), marks(#inner)), values) or {}
end

--@ The stories of one person, the oldest first, with what this player did: { ..., title, artist, seen, heart }
function Config.DatabaseStories(author, after, uid)
    return MySQL.query.await(([[
        SELECT s.*, m.`title`, m.`artist`, v.`uid` IS NOT NULL AS `seen`, COALESCE(v.`heart`, 0) AS `heart`
        FROM `%s` s
        LEFT JOIN `%s` m ON s.`song` <> '' AND m.`id` = s.`song`
        LEFT JOIN `%s` v ON v.`story` = s.`id` AND v.`uid` = ?
        WHERE s.`author` = ? AND s.`id` > ? ORDER BY s.`id`
    ]]):format(STORIES, SONGS, SEEN), { uid, author, after }) or {}
end

function Config.DatabaseStory(id)
    return MySQL.single.await(("SELECT s.*, u.`name` FROM `%s` s LEFT JOIN `%s` u ON u.`uid` = s.`author` WHERE s.`id` = ?"):format(STORIES, USERS), { id })
end

function Config.DatabaseCountStories(author, after)
    return tonumber(MySQL.scalar.await(("SELECT COUNT(*) FROM `%s` WHERE `author` = ? AND `id` > ?"):format(STORIES), { author, after })) or 0
end

---@param s table { id, author, audience, open, picture, body, paper, place, song = { id, title, artist }|nil, start, clip }
---@return boolean saved
function Config.DatabaseSaveStory(s)
    local queries = {
        { query = ("INSERT INTO `%s` (`id`, `author`, `audience`, `open`, `picture`, `body`, `paper`, `place`, `song`, `start`, `clip`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(STORIES),
            values = { s.id, s.author, s.audience, s.open and 1 or 0, s.picture, s.body, s.paper, s.place, s.song and s.song.id or "", s.start, s.clip } },
    }
    if s.song then
        queries[2] = { query = ("UPDATE `%s` SET `used` = ? WHERE `id` = ?"):format(SONGS), values = { os.time(), s.song.id } }
    end
    return MySQL.transaction.await(queries) == true
end

---@return boolean dropped false when it was gone already
function Config.DatabaseDropStory(id)
    if (MySQL.update.await(("DELETE FROM `%s` WHERE `id` = ?"):format(STORIES), { id }) or 0) == 0 then
        return false
    end
    MySQL.update.await(("DELETE FROM `%s` WHERE `story` = ?"):format(SEEN), { id })
    return true
end

function Config.DatabaseSeeStory(id, uid)
    return MySQL.update.await(("INSERT IGNORE INTO `%s` (`story`, `uid`) VALUES (?, ?)"):format(SEEN), { id, uid })
end

---@return boolean changed
function Config.DatabaseHeartStory(id, uid, on)
    return (MySQL.update.await(("INSERT INTO `%s` (`story`, `uid`, `heart`) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE `heart` = VALUES(`heart`)"):format(SEEN), { id, uid, on and 1 or 0 }) or 0) > 0
end

--@ How many saw each of these: { story, seen, hearts }
function Config.DatabaseCountSeen(ids)
    return MySQL.query.await(("SELECT `story`, COUNT(*) AS `seen`, SUM(`heart`) AS `hearts` FROM `%s` WHERE `story` IN (%s) GROUP BY `story`"):format(SEEN, marks(#ids)), ids) or {}
end

--@ Who saw it: { uid, name, picture, heart }
function Config.DatabaseSeenBy(id, after, most)
    return MySQL.query.await(("SELECT u.`uid`, u.`name`, u.`picture`, v.`heart` FROM `%s` v JOIN `%s` u ON u.`uid` = v.`uid` WHERE v.`story` = ? AND v.`uid` > ? ORDER BY v.`uid` LIMIT ?"):format(SEEN, USERS), { id, after, most }) or {}
end

--@ After an account became private, or is not any more
---@return table query For DatabaseSetPrivate
function Config.DatabaseOpenStories(uid, open)
    return { query = ("UPDATE `%s` SET `open` = ? WHERE `author` = ? AND `audience` = 0"):format(STORIES), values = { open and 1 or 0, uid } }
end

function Config.DatabaseWipeStories(uid)
    return MySQL.transaction.await({
        { query = ("DELETE v FROM `%s` v JOIN `%s` s ON s.`id` = v.`story` WHERE s.`author` = ?"):format(SEEN, STORIES), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `author` = ?"):format(STORIES), values = { uid } },
    }) == true
end

---@param before integer
---@return integer deleted
function Config.DatabaseCleanStories(before, most)
    local gone = tonumber(MySQL.update.await(("DELETE FROM `%s` WHERE `id` < ? LIMIT ?"):format(STORIES), { before, most })) or 0
    if gone < most then
        MySQL.update.await(("DELETE FROM `%s` WHERE `story` < ?"):format(SEEN), { before })
    end
    return gone
end
