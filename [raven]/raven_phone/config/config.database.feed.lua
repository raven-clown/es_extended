--@ The database calls of the world chat
local USERS <const> = "raven_phone_users"
local BLOCKS <const> = "raven_phone_blocks"
local POSTS <const> = "raven_phone_posts"
local MARKS <const> = "raven_phone_post_marks"
local HIDDEN <const> = "raven_phone_post_hidden"
local FOLLOWS <const> = "raven_phone_post_follows"
local PRIVATE <const> = "raven_phone_post_private"
local REQUESTS <const> = "raven_phone_post_requests"
local CLOSE <const> = "raven_phone_post_close"
local COUNTS <const> = { "likes", "reposts" }

local function marks(count)
    return ("?,"):rep(count):sub(1, -2)
end

function Config.DatabaseCreateFeed()
    --@ root is the post an answer is below, parent what it answers. shown puts posts in order, answers have 0. shower is who
    --@ brought it up last. audience: 0 all, 1 followers, 2 close friends. open is 1 when everybody may see it, a private account
    --@ has none of these. pictures is "name width height" with a comma between them
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `author` INT UNSIGNED NOT NULL,
            `root` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `parent` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `shown` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `shower` INT UNSIGNED NOT NULL DEFAULT 0,
            `audience` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `open` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `body` TEXT NOT NULL,
            `pictures` VARCHAR(255) CHARACTER SET ascii NOT NULL DEFAULT '',
            `likes` INT UNSIGNED NOT NULL DEFAULT 0,
            `reposts` INT UNSIGNED NOT NULL DEFAULT 0,
            `replies` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `shown` (`shown`),
            KEY `open` (`open`, `shown`),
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
    --@ owner follows uid
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`owner`, `uid`),
            KEY `uid` (`uid`, `owner`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(FOLLOWS))
    --@ Accounts only followers see
    MySQL.query.await(("CREATE TABLE IF NOT EXISTS `%s` (`uid` INT UNSIGNED NOT NULL, PRIMARY KEY (`uid`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin"):format(PRIVATE))
    --@ owner wants to follow uid, and uid is a close friend of owner
    for _, name in ipairs({ REQUESTS, CLOSE }) do
        MySQL.query.await(([[
            CREATE TABLE IF NOT EXISTS `%s` (
                `owner` INT UNSIGNED NOT NULL,
                `uid` INT UNSIGNED NOT NULL,
                PRIMARY KEY (`owner`, `uid`),
                KEY `uid` (`uid`, `owner`)
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
        ]]):format(name))
    end
end

local ROWS <const> = ([[
    SELECT p.`id`, p.`author`, p.`root`, p.`parent`, p.`shown`, p.`shower`, p.`audience`, p.`open`, p.`body`, p.`pictures`, p.`likes`, p.`reposts`, p.`replies`,
        u.`name`, u.`picture`, s.`name` AS `shower_name`, a.`name` AS `parent_name`
    FROM `%s` p
    LEFT JOIN `%s` u ON u.`uid` = p.`author`
    LEFT JOIN `%s` s ON p.`shower` > 0 AND s.`uid` = p.`shower`
    LEFT JOIN `%s` q ON p.`parent` <> p.`root` AND q.`id` = p.`parent`
    LEFT JOIN `%s` a ON a.`uid` = q.`author`
]]):format(POSTS, USERS, USERS, POSTS, USERS)

--@ The posts of everybody, the last one that came up first
function Config.DatabaseFeed(before, most)
    return MySQL.query.await(ROWS .. " WHERE p.`open` = 1 AND p.`shown` > 0 AND p.`shown` < ? ORDER BY p.`shown` DESC LIMIT ?", { before, most })
end

--@ The posts of the people somebody follows
---@param uids integer[] Them, and the reader
---@param inner integer[] Who of them has the reader as a close friend, and the reader
function Config.DatabaseFeedOf(uids, inner, before, most)
    local values = {}
    for _, list in ipairs({ uids, inner, { before, most } }) do
        for i = 1, #list do
            values[#values + 1] = list[i]
        end
    end
    return MySQL.query.await(ROWS .. (" WHERE p.`author` IN (%s) AND (p.`audience` < 2 OR p.`author` IN (%s)) AND p.`shown` > 0 AND p.`shown` < ? ORDER BY p.`shown` DESC LIMIT ?")
        :format(marks(#uids), marks(#inner)), values)
end

--@ What somebody of this level sees, 0 is only what is open
local function upTo(level)
    return level == 0 and "p.`open` = 1" or level == 1 and "p.`audience` < 2" or "1 = 1"
end

---@param level integer PhonePost.FAR to PhonePost.OWN
function Config.DatabasePostsOf(uid, level, before, most)
    return MySQL.query.await(ROWS .. (" WHERE p.`author` = ? AND p.`root` = 0 AND p.`id` < ? AND %s ORDER BY p.`id` DESC LIMIT ?"):format(upTo(level)), { uid, before, most })
end

--@ The answers below a post, the oldest first
function Config.DatabaseAnswers(root, after, most)
    return MySQL.query.await(ROWS .. " WHERE p.`root` = ? AND p.`id` > ? ORDER BY p.`id` LIMIT ?", { root, after, most })
end

function Config.DatabasePost(id)
    return MySQL.single.await(ROWS .. " WHERE p.`id` = ?", { id })
end

---@param p table { id, author, root, parent, audience, open, body, pictures }
---@return boolean saved
function Config.DatabaseSavePost(p)
    local queries = {
        { query = ("INSERT INTO `%s` (`id`, `author`, `root`, `parent`, `shown`, `audience`, `open`, `body`, `pictures`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"):format(POSTS),
            values = { p.id, p.author, p.root, p.parent, p.root == 0 and p.id or 0, p.audience, p.open and 1 or 0, p.body, p.pictures } },
    }
    if p.root ~= 0 then
        queries[2] = { query = ("UPDATE `%s` SET `replies` = `replies` + 1 WHERE `id` = ?"):format(POSTS), values = { p.root } }
    end
    return MySQL.transaction.await(queries) == true
end

--@ With everything below it. The row goes first and alone, so two at the same moment count an answer once
---@return boolean dropped false when it was gone already
function Config.DatabaseDropPost(id, root)
    if (MySQL.update.await(("DELETE FROM `%s` WHERE `id` = ?"):format(POSTS), { id }) or 0) == 0 then
        return false
    end
    local queries = {
        { query = ("DELETE FROM `%s` WHERE `post` = ?"):format(MARKS), values = { id } },
    }
    if root == 0 then
        queries[2] = { query = ("DELETE FROM `%s` WHERE `root` = ?"):format(POSTS), values = { id } }
    else
        queries[2] = { query = ("UPDATE `%s` SET `replies` = `replies` - 1 WHERE `id` = ? AND `replies` > 0"):format(POSTS), values = { root } }
    end
    MySQL.transaction.await(queries)
    return true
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

--@ { name, about, picture, posts, likes, followers, following }. likes are those of all posts and answers
---@param audience integer Posts for more people than this are counted
function Config.DatabaseAuthor(uid, audience)
    return MySQL.single.await(([[
        SELECT u.`name`, u.`about`, u.`picture`,
            (SELECT COUNT(*) FROM `%s` WHERE `author` = u.`uid` AND `root` = 0 AND `audience` <= ?) AS `posts`,
            (SELECT COALESCE(SUM(`likes`), 0) FROM `%s` WHERE `author` = u.`uid`) AS `likes`,
            (SELECT COUNT(*) FROM `%s` WHERE `uid` = u.`uid`) AS `followers`,
            (SELECT COUNT(*) FROM `%s` WHERE `owner` = u.`uid`) AS `following`
        FROM `%s` u WHERE u.`uid` = ?
    ]]):format(POSTS, POSTS, FOLLOWS, FOLLOWS, USERS), { audience, uid })
end

--@ Who does not follow any more is no close friend either
---@return boolean changed
function Config.DatabaseFollow(owner, uid, on)
    if not on then
        MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `uid` = ?"):format(CLOSE), { uid, owner })
    end
    local query = on and "INSERT IGNORE INTO `%s` (`owner`, `uid`) VALUES (?, ?)" or "DELETE FROM `%s` WHERE `owner` = ? AND `uid` = ?"
    return (MySQL.update.await(query:format(FOLLOWS), { owner, uid }) or 0) > 0
end

--@ Neither follows the other any more
function Config.DatabaseUnfollow(a, b)
    local queries = {}
    for i, name in ipairs({ FOLLOWS, REQUESTS, CLOSE }) do
        queries[i] = { query = ("DELETE FROM `%s` WHERE (`owner` = ? AND `uid` = ?) OR (`owner` = ? AND `uid` = ?)"):format(name), values = { a, b, b, a } }
    end
    return MySQL.transaction.await(queries)
end

--@ Who somebody follows: { uid }
function Config.DatabaseFollows(owner)
    return MySQL.query.await(("SELECT `uid` FROM `%s` WHERE `owner` = ?"):format(FOLLOWS), { owner }) or {}
end

function Config.DatabaseIsFollowed(owner, uid)
    return MySQL.scalar.await(("SELECT 1 FROM `%s` WHERE `owner` = ? AND `uid` = ?"):format(FOLLOWS), { owner, uid }) ~= nil
end

--@ The people who follow somebody, or who they follow: { uid, name, picture }
---@param followers boolean
function Config.DatabaseFollowCards(uid, followers, after, most)
    local mine, other = "owner", "uid"
    if followers then
        mine, other = other, mine
    end
    return MySQL.query.await(("SELECT u.`uid`, u.`name`, u.`picture` FROM `%s` f JOIN `%s` u ON u.`uid` = f.`%s` WHERE f.`%s` = ? AND f.`%s` > ? ORDER BY f.`%s` LIMIT ?")
        :format(FOLLOWS, USERS, other, mine, other, other), { uid, after, most }) or {}
end

function Config.DatabaseIsPrivate(uid)
    return MySQL.scalar.await(("SELECT 1 FROM `%s` WHERE `uid` = ?"):format(PRIVATE), { uid }) ~= nil
end

--@ Only the posts for all of them change
---@param more table|nil A query of the stories that has to happen together with it
function Config.DatabaseSetPrivate(uid, on, more)
    return MySQL.transaction.await({
        { query = (on and "INSERT IGNORE INTO `%s` (`uid`) VALUES (?)" or "DELETE FROM `%s` WHERE `uid` = ?"):format(PRIVATE), values = { uid } },
        { query = ("UPDATE `%s` SET `open` = ? WHERE `author` = ? AND `audience` = 0 AND `root` = 0"):format(POSTS), values = { on and 0 or 1, uid } },
        more,
    }) == true
end

--@ owner wants to follow uid
---@return boolean changed
function Config.DatabaseAskFollow(owner, uid, on)
    local query = on and "INSERT IGNORE INTO `%s` (`owner`, `uid`) VALUES (?, ?)" or "DELETE FROM `%s` WHERE `owner` = ? AND `uid` = ?"
    return (MySQL.update.await(query:format(REQUESTS), { owner, uid }) or 0) > 0
end

function Config.DatabaseIsAsked(owner, uid)
    return MySQL.scalar.await(("SELECT 1 FROM `%s` WHERE `owner` = ? AND `uid` = ?"):format(REQUESTS), { owner, uid }) ~= nil
end

--@ How many wait for this player, and how many this player waits for: { came, sent }
function Config.DatabaseCountAsks(uid)
    return MySQL.single.await(("SELECT (SELECT COUNT(*) FROM `%s` WHERE `uid` = ?) AS `came`, (SELECT COUNT(*) FROM `%s` WHERE `owner` = ?) AS `sent`"):format(REQUESTS, REQUESTS), { uid, uid })
end

--@ Who wants to follow this player: { uid, name, picture }
function Config.DatabaseAsks(uid, after, most)
    return MySQL.query.await(("SELECT u.`uid`, u.`name`, u.`picture` FROM `%s` r JOIN `%s` u ON u.`uid` = r.`owner` WHERE r.`uid` = ? AND r.`owner` > ? ORDER BY r.`owner` LIMIT ?")
        :format(REQUESTS, USERS), { uid, after, most }) or {}
end

--@ Everybody who waited follows now
---@return integer[] uids
function Config.DatabaseTakeAsks(uid)
    local uids = {}
    for i, row in ipairs(MySQL.query.await(("SELECT `owner` FROM `%s` WHERE `uid` = ?"):format(REQUESTS), { uid }) or {}) do
        uids[i] = math.tointeger(tonumber(row.owner))
    end
    if #uids > 0 then
        MySQL.transaction.await({
            { query = ("INSERT IGNORE INTO `%s` (`owner`, `uid`) SELECT `owner`, `uid` FROM `%s` WHERE `uid` = ?"):format(FOLLOWS, REQUESTS), values = { uid } },
            { query = ("DELETE FROM `%s` WHERE `uid` = ?"):format(REQUESTS), values = { uid } },
        })
    end
    return uids
end

--@ uid is a close friend of owner
function Config.DatabaseSetClose(owner, uid, on)
    local query = on and "INSERT IGNORE INTO `%s` (`owner`, `uid`) VALUES (?, ?)" or "DELETE FROM `%s` WHERE `owner` = ? AND `uid` = ?"
    return MySQL.update.await(query:format(CLOSE), { owner, uid })
end

--@ The close friends of somebody: { uid, name, picture }
function Config.DatabaseClose(owner)
    return MySQL.query.await(("SELECT u.`uid`, u.`name`, u.`picture` FROM `%s` c JOIN `%s` u ON u.`uid` = c.`uid` WHERE c.`owner` = ?"):format(CLOSE, USERS), { owner }) or {}
end

--@ Who has somebody as a close friend: { owner }
function Config.DatabaseCloseTo(uid)
    return MySQL.query.await(("SELECT `owner` FROM `%s` WHERE `uid` = ?"):format(CLOSE), { uid }) or {}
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
        { query = ("DELETE FROM `%s` WHERE `owner` = ? OR `uid` = ?"):format(FOLLOWS), values = { uid, uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ? OR `uid` = ?"):format(REQUESTS), values = { uid, uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ? OR `uid` = ?"):format(CLOSE), values = { uid, uid } },
        { query = ("DELETE FROM `%s` WHERE `uid` = ?"):format(PRIVATE), values = { uid } },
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
