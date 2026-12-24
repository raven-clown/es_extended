--@ The database calls of the world chat
local USERS <const> = "raven_phone_users"
local BLOCKS <const> = "raven_phone_blocks"
local POSTS <const> = "raven_phone_posts"
local MARKS <const> = "raven_phone_post_marks"
local HIDDEN <const> = "raven_phone_post_hidden"
local COUNTS <const> = { "likes", "reposts" }

local function marks(count)
    return ("?,"):rep(count):sub(1, -2)
end

function Config.DatabaseCreateFeed()
    --@ root is the post an answer is below, parent what it answers. shown puts posts in order, answers have 0. shower is who
    --@ brought it up last. pictures is "name width height" with a comma between them
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `author` INT UNSIGNED NOT NULL,
            `root` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `parent` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `shown` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `shower` INT UNSIGNED NOT NULL DEFAULT 0,
            `body` TEXT NOT NULL,
            `pictures` VARCHAR(255) CHARACTER SET ascii NOT NULL DEFAULT '',
            `likes` INT UNSIGNED NOT NULL DEFAULT 0,
            `reposts` INT UNSIGNED NOT NULL DEFAULT 0,
            `replies` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `shown` (`shown`),
            KEY `root` (`root`, `id`),
            KEY `author` (`author`, `root`, `id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(POSTS))
    --@ kind: 1 likes it, 2 reposted it
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `post` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`post`, `kind`, `uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MARKS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`owner`, `uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(HIDDEN))
end

local ROWS <const> = ([[
    SELECT p.`id`, p.`author`, p.`root`, p.`parent`, p.`shown`, p.`shower`, p.`body`, p.`pictures`, p.`likes`, p.`reposts`, p.`replies`,
        u.`name`, u.`picture`, s.`name` AS `shower_name`, a.`name` AS `parent_name`
    FROM `%s` p
    LEFT JOIN `%s` u ON u.`uid` = p.`author`
    LEFT JOIN `%s` s ON p.`shower` > 0 AND s.`uid` = p.`shower`
    LEFT JOIN `%s` q ON p.`parent` <> p.`root` AND q.`id` = p.`parent`
    LEFT JOIN `%s` a ON a.`uid` = q.`author`
]]):format(POSTS, USERS, USERS, POSTS, USERS)

--@ The posts of everybody, the last one that came up first
function Config.DatabaseFeed(before, most)
    return MySQL.query.await(ROWS .. " WHERE p.`shown` > 0 AND p.`shown` < ? ORDER BY p.`shown` DESC LIMIT ?", { before, most })
end

function Config.DatabasePostsOf(uid, before, most)
    return MySQL.query.await(ROWS .. " WHERE p.`author` = ? AND p.`root` = 0 AND p.`id` < ? ORDER BY p.`id` DESC LIMIT ?", { uid, before, most })
end

--@ The answers below a post, the oldest first
function Config.DatabaseAnswers(root, after, most)
    return MySQL.query.await(ROWS .. " WHERE p.`root` = ? AND p.`id` > ? ORDER BY p.`id` LIMIT ?", { root, after, most })
end

function Config.DatabasePost(id)
    return MySQL.single.await(ROWS .. " WHERE p.`id` = ?", { id })
end

---@param p table { id, author, root, parent, body, pictures }
---@return boolean saved
function Config.DatabaseSavePost(p)
    local queries = {
        { query = ("INSERT INTO `%s` (`id`, `author`, `root`, `parent`, `shown`, `body`, `pictures`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(POSTS),
            values = { p.id, p.author, p.root, p.parent, p.root == 0 and p.id or 0, p.body, p.pictures } },
    }
    if p.root ~= 0 then
        queries[2] = { query = ("UPDATE `%s` SET `replies` = `replies` + 1 WHERE `id` = ?"):format(POSTS), values = { p.root } }
    end
    return MySQL.transaction.await(queries) == true
end

--@ With everything below it
function Config.DatabaseDropPost(id, root)
    local queries = {
        { query = ("DELETE FROM `%s` WHERE `id` = ?"):format(POSTS), values = { id } },
        { query = ("DELETE FROM `%s` WHERE `post` = ?"):format(MARKS), values = { id } },
    }
    if root == 0 then
        queries[3] = { query = ("DELETE FROM `%s` WHERE `root` = ?"):format(POSTS), values = { id } }
    else
        queries[3] = { query = ("UPDATE `%s` SET `replies` = `replies` - 1 WHERE `id` = ? AND `replies` > 0"):format(POSTS), values = { root } }
    end
    return MySQL.transaction.await(queries) == true
end

--@ What one character did with these posts: { { post, kind }, ... }
function Config.DatabasePostMarks(uid, ids)
    local values = { uid }
    for i = 1, #ids do
        values[i + 1] = ids[i]
    end
    return MySQL.query.await(("SELECT `post`, `kind` FROM `%s` WHERE `uid` = ? AND `post` IN (%s)"):format(MARKS, marks(#ids)), values) or {}
end

---@param kind integer 1 like, 2 repost
---@return boolean changed false when it was like this before
function Config.DatabaseMarkPost(uid, id, kind, on)
    local query = on and "INSERT IGNORE INTO `%s` (`post`, `kind`, `uid`) VALUES (?, ?, ?)" or "DELETE FROM `%s` WHERE `post` = ? AND `kind` = ? AND `uid` = ?"
    if (MySQL.update.await(query:format(MARKS), { id, kind, uid }) or 0) == 0 then
        return false
    end
    local count = COUNTS[kind]
    MySQL.update.await(("UPDATE `%s` SET `%s` = `%s` %s WHERE `id` = ?%s"):format(POSTS, count, count, on and "+ 1" or "- 1", on and "" or (" AND `%s` > 0"):format(count)), { id })
    return true
end

--@ Brings a post to the top, when it did not come up since before
---@return boolean changed
function Config.DatabaseShowPost(id, shown, uid, before)
    return (MySQL.update.await(("UPDATE `%s` SET `shown` = ?, `shower` = ? WHERE `id` = ? AND `shown` > 0 AND `shown` < ?"):format(POSTS), { shown, uid, id, before }) or 0) > 0
end

--@ { name, about, picture, posts }
function Config.DatabaseAuthor(uid)
    return MySQL.single.await(("SELECT `name`, `about`, `picture`, (SELECT COUNT(*) FROM `%s` WHERE `author` = ? AND `root` = 0) AS `posts` FROM `%s` WHERE `uid` = ?"):format(POSTS, USERS), { uid, uid })
end

function Config.DatabaseHide(owner, uid, on)
    if on then
        return MySQL.update.await(("INSERT IGNORE INTO `%s` (`owner`, `uid`) VALUES (?, ?)"):format(HIDDEN), { owner, uid })
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `uid` = ?"):format(HIDDEN), { owner, uid })
end

--@ Whose posts somebody does not see: who they hid here, and who they blocked: { uid, blocked }
function Config.DatabaseHidden(owner)
    return MySQL.query.await(("SELECT `uid`, 0 AS `blocked` FROM `%s` WHERE `owner` = ? UNION ALL SELECT `uid`, 1 FROM `%s` WHERE `owner` = ?"):format(HIDDEN, BLOCKS), { owner, owner }) or {}
end

--@ For the list of them: { uid, name, picture }
function Config.DatabaseHiddenCards(owner)
    return MySQL.query.await(("SELECT u.`uid`, u.`name`, u.`picture` FROM `%s` h JOIN `%s` u ON u.`uid` = h.`uid` WHERE h.`owner` = ?"):format(HIDDEN, USERS), { owner }) or {}
end

--@ Everything one character wrote, with the answers below it
function Config.DatabaseWipePosts(uid)
    return MySQL.transaction.await({
        { query = ("UPDATE `%s` p JOIN (SELECT `root`, COUNT(*) AS `gone` FROM `%s` WHERE `author` = ? AND `root` > 0 GROUP BY `root`) x ON x.`root` = p.`id` SET p.`replies` = IF(p.`replies` > x.`gone`, p.`replies` - x.`gone`, 0)"):format(POSTS, POSTS), values = { uid } },
        { query = ("DELETE a FROM `%s` a JOIN `%s` p ON p.`id` = a.`root` WHERE p.`author` = ?"):format(POSTS, POSTS), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `author` = ?"):format(POSTS), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(HIDDEN), values = { uid } },
    }) == true
end

---@param before integer Every post that came up last before this goes, with its answers
---@return integer deleted
function Config.DatabaseCleanPosts(before, most)
    local ids = {}
    for i, row in ipairs(MySQL.query.await(("SELECT `id` FROM `%s` WHERE `shown` > 0 AND `shown` < ? ORDER BY `shown` LIMIT ?"):format(POSTS), { before, most }) or {}) do
        ids[i] = row.id
    end
    if #ids > 0 then
        MySQL.update.await(("DELETE FROM `%s` WHERE `root` IN (%s)"):format(POSTS, marks(#ids)), ids)
        MySQL.update.await(("DELETE FROM `%s` WHERE `id` IN (%s)"):format(POSTS, marks(#ids)), ids)
    end
    return #ids
end

--@ Likes and reposts of posts that are gone
function Config.DatabaseCleanMarks(before)
    return MySQL.update.await(("DELETE m FROM `%s` m LEFT JOIN `%s` p ON p.`id` = m.`post` WHERE m.`post` < ? AND p.`id` IS NULL"):format(MARKS, POSTS), { before })
end
