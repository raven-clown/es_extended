--@ The database calls of messages and calls. Everything else is in config.database.lua
local USERS <const> = "raven_phone_users"
local ROOMS <const> = "raven_phone_chats"
local MEMBERS <const> = "raven_phone_members"
local MESSAGES <const> = "raven_phone_messages"
local REACTIONS <const> = "raven_phone_reactions"
local CALLS <const> = "raven_phone_calls"
local BLOCKS <const> = "raven_phone_blocks"
local AT_ONCE <const> = 200

local TABLES <const> = {
    --@ pair is "3:17" for two people and "~Taxi:17" for a script, so there is one room for them however often they start
    ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `pair` VARCHAR(60) NULL,
            `name` VARCHAR(60) NULL,
            `picture` CHAR(12) CHARACTER SET ascii NULL,
            `theme` VARCHAR(20) CHARACTER SET ascii NULL,
            `pins` VARCHAR(255) CHARACTER SET ascii NULL,
            `last_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            UNIQUE KEY `pair` (`pair`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(ROOMS),
    ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `chat` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `role` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `flags` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `unread` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            `read_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `clear_id` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `nick` VARCHAR(40) NULL,
            `quiet` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`uid`, `chat`),
            KEY `chat` (`chat`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MEMBERS),
    ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `chat` BIGINT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `sender` INT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `body` VARCHAR(560) NOT NULL DEFAULT '',
            `ref` BIGINT UNSIGNED NULL,
            PRIMARY KEY (`chat`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(MESSAGES),
    ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `chat` BIGINT UNSIGNED NOT NULL,
            `message` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            PRIMARY KEY (`chat`, `message`, `uid`),
            KEY `message` (`message`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(REACTIONS),
    --@ state: 1 called, 2 was called, 3 missed, 4 missed and seen. 11 to 14 is the same for a call that was taken out of the list
    ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `number` VARCHAR(15) NOT NULL DEFAULT '',
            `state` TINYINT UNSIGNED NOT NULL,
            `seconds` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`owner`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(CALLS),
    ([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `owner` INT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`owner`, `uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(BLOCKS),
}

function Config.DatabaseCreateTalk()
    for i = 1, #TABLES do
        MySQL.query.await(TABLES[i])
    end
end

local function marks(count, one)
    return (one .. ","):rep(count):sub(1, -2)
end

--@ What is behind numbers, or behind the uid of characters: { uid, number, name, picture }
---@param by "number" | "uid"
function Config.DatabaseCards(by, values)
    if #values == 0 then
        return {}
    end
    return MySQL.query.await(("SELECT `uid`, `number`, `name`, `picture` FROM `%s` WHERE `%s` IN (%s)"):format(USERS, by == "uid" and "uid" or "number", marks(#values, "?")), values)
end

---@return integer|nil uid
function Config.DatabaseUid(identifier)
    return MySQL.scalar.await(("SELECT `uid` FROM `%s` WHERE `identifier` = ?"):format(USERS), { identifier })
end

function Config.DatabaseSeen(uid, now)
    MySQL.update(("UPDATE `%s` SET `seen` = ? WHERE `uid` = ?"):format(USERS), { now, uid })
end

--@ What waited for characters who just came: { uid, unread, missed }
function Config.DatabaseWaiting(uids)
    local list = marks(#uids, "?")
    local values = {}
    for i = 1, #uids do
        values[i], values[#uids + i] = uids[i], uids[i]
    end
    return MySQL.query.await(([[
        SELECT `uid`, SUM(`unread`) AS `unread`, SUM(`missed`) AS `missed` FROM (
            SELECT `uid`, SUM(`unread`) AS `unread`, 0 AS `missed` FROM `%s` WHERE `uid` IN (%s) AND (`flags` & 1 = 0 OR `quiet` BETWEEN 1 AND UNIX_TIMESTAMP()) GROUP BY `uid`
            UNION ALL
            SELECT `owner` AS `uid`, 0 AS `unread`, COUNT(*) AS `missed` FROM `%s` WHERE `owner` IN (%s) AND `state` = 3 GROUP BY `owner`
        ) `both` GROUP BY `uid`
    ]]):format(MEMBERS, list, CALLS, list), values)
end

--@ The rooms of one character, the newest message first
function Config.DatabaseRooms(uid, most)
    return MySQL.query.await(([[
        SELECT m.`chat`, m.`role`, m.`clear_id`, m.`flags`, m.`quiet`, m.`unread`, c.`kind`, c.`name`, c.`picture`, c.`last_id`,
            x.`sender`, x.`kind` AS `what`, x.`body`, o.`uid` AS `other`, o.`nick`, u.`number`, u.`name` AS `shown`, u.`picture` AS `face`
        FROM `%s` m
        JOIN `%s` c ON c.`id` = m.`chat`
        LEFT JOIN `%s` x ON x.`chat` = c.`id` AND x.`id` = c.`last_id` AND x.`id` > m.`clear_id`
        LEFT JOIN `%s` o ON c.`kind` = 1 AND o.`chat` = m.`chat` AND o.`uid` <> m.`uid`
        LEFT JOIN `%s` u ON u.`uid` = o.`uid`
        WHERE m.`uid` = ? ORDER BY c.`last_id` DESC LIMIT ?
    ]]):format(MEMBERS, ROOMS, MESSAGES, MEMBERS, USERS), { uid, most })
end

---@return table|nil room { kind, pair, name, picture, theme, pins, last_id }, table|nil members
function Config.DatabaseRoom(id)
    local room = MySQL.single.await(("SELECT `kind`, `pair`, `name`, `picture`, `theme`, `pins`, `last_id` FROM `%s` WHERE `id` = ?"):format(ROOMS), { id })
    if not room then
        return nil
    end
    return room, MySQL.query.await(([[
        SELECT m.`uid`, m.`role`, m.`flags`, m.`quiet`, m.`unread`, m.`read_id`, m.`clear_id`, m.`nick`, u.`number`, u.`name`, u.`picture`, u.`seen`
        FROM `%s` m JOIN `%s` u ON u.`uid` = m.`uid` WHERE m.`chat` = ?
    ]]):format(MEMBERS, USERS), { id })
end

---@return integer|nil id
function Config.DatabaseFindRoom(pair)
    return MySQL.scalar.await(("SELECT `id` FROM `%s` WHERE `pair` = ?"):format(ROOMS), { pair })
end

---@param list string[]
---@return table<string, boolean> known Which of these pairs have a room
function Config.DatabaseKnownPairs(list)
    local out = {}
    if #list > 0 then
        for _, row in ipairs(MySQL.query.await(("SELECT `pair` FROM `%s` WHERE `pair` IN (%s)"):format(ROOMS, marks(#list, "?")), list) or {}) do
            out[row.pair] = true
        end
    end
    return out
end

--@ Two people who write each other at the same moment end up in the same room
---@param room table { id, kind, pair, name, picture }
---@param members table { { uid, role }, ... }
---@return integer|nil id
function Config.DatabaseMakeRoom(room, members)
    local queries = {
        { query = ("INSERT IGNORE INTO `%s` (`id`, `kind`, `pair`, `name`, `picture`) VALUES (?, ?, ?, ?, ?)"):format(ROOMS), values = { room.id, room.kind, room.pair, room.name, room.picture } },
    }
    for i = 1, #members do
        queries[#queries + 1] = room.pair
            and { query = ("INSERT IGNORE INTO `%s` (`chat`, `uid`, `role`) SELECT `id`, ?, ? FROM `%s` WHERE `pair` = ?"):format(MEMBERS, ROOMS), values = { members[i].uid, members[i].role, room.pair } }
            or { query = ("INSERT IGNORE INTO `%s` (`chat`, `uid`, `role`) VALUES (?, ?, ?)"):format(MEMBERS), values = { room.id, members[i].uid, members[i].role } }
    end
    if not MySQL.transaction.await(queries) then
        return nil
    end
    return room.pair and Config.DatabaseFindRoom(room.pair) or room.id
end

--@ since is what the new ones do not see any more
function Config.DatabaseAddMembers(chat, uids, since)
    local values = {}
    for i = 1, #uids do
        local at = i * 4
        values[at - 3], values[at - 2], values[at - 1], values[at] = chat, uids[i], since, since
    end
    return MySQL.update.await(("INSERT IGNORE INTO `%s` (`chat`, `uid`, `read_id`, `clear_id`) VALUES %s"):format(MEMBERS, marks(#uids, "(?, ?, ?, ?)")), values)
end

function Config.DatabaseDropMember(chat, uid)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `uid` = ? AND `chat` = ?"):format(MEMBERS), { uid, chat })
end

function Config.DatabaseRole(chat, uid, role)
    return MySQL.update.await(("UPDATE `%s` SET `role` = ? WHERE `uid` = ? AND `chat` = ?"):format(MEMBERS), { role, uid, chat })
end

function Config.DatabaseRoomLook(chat, name, picture)
    return MySQL.update.await(("UPDATE `%s` SET `name` = ?, `picture` = ? WHERE `id` = ?"):format(ROOMS), { name, picture, chat })
end

--@ An empty text takes the nickname away
function Config.DatabaseNick(chat, uid, nick)
    return MySQL.update.await(("UPDATE `%s` SET `nick` = NULLIF(?, '') WHERE `uid` = ? AND `chat` = ?"):format(MEMBERS), { nick, uid, chat })
end

--@ pins is the numbers of messages with a comma in between
function Config.DatabasePins(chat, pins)
    return MySQL.update.await(("UPDATE `%s` SET `pins` = NULLIF(?, '') WHERE `id` = ?"):format(ROOMS), { pins, chat })
end

--@ An empty text is the colour every chat starts with
function Config.DatabaseTheme(chat, theme)
    return MySQL.update.await(("UPDATE `%s` SET `theme` = NULLIF(?, '') WHERE `id` = ?"):format(ROOMS), { theme, chat })
end

function Config.DatabaseDropRoom(chat)
    return MySQL.transaction.await({
        { query = ("DELETE FROM `%s` WHERE `chat` = ?"):format(REACTIONS), values = { chat } },
        { query = ("DELETE FROM `%s` WHERE `chat` = ?"):format(MESSAGES), values = { chat } },
        { query = ("DELETE FROM `%s` WHERE `chat` = ?"):format(MEMBERS), values = { chat } },
        { query = ("DELETE FROM `%s` WHERE `id` = ?"):format(ROOMS), values = { chat } },
    })
end

--@ Messages between two numbers without them, the newest first
function Config.DatabaseMessages(chat, uid, from, to, most)
    return MySQL.query.await(([[
        SELECT m.`id`, m.`sender`, m.`kind`, m.`body`, m.`ref` FROM `%s` m
        WHERE m.`chat` = ? AND m.`id` > ? AND m.`id` < ?
            AND NOT EXISTS (SELECT 1 FROM `%s` r WHERE r.`chat` = m.`chat` AND r.`message` = m.`id` AND r.`uid` = ? AND r.`kind` = 255)
        ORDER BY m.`id` DESC LIMIT ?
    ]]):format(MESSAGES, REACTIONS), { chat, from, to, uid, most })
end

--@ Single ones, for the messages others answered to
function Config.DatabaseMessagesOf(chat, ids, since)
    local values = { chat, since }
    for i = 1, #ids do
        values[i + 2] = ids[i]
    end
    return MySQL.query.await(("SELECT `id`, `sender`, `kind`, `body` FROM `%s` WHERE `chat` = ? AND `id` > ? AND `id` IN (%s)"):format(MESSAGES, marks(#ids, "?")), values)
end

function Config.DatabaseFind(chat, since, text, most)
    local like = "%" .. text:gsub("[\\%%_]", "\\%0") .. "%"
    return MySQL.query.await(("SELECT `id`, `sender`, `kind`, `body` FROM `%s` WHERE `chat` = ? AND `id` > ? AND `kind` = 1 AND `body` COLLATE utf8mb4_unicode_ci LIKE ? ORDER BY `id` DESC LIMIT ?")
        :format(MESSAGES), { chat, since, like, most })
end

function Config.DatabaseReactions(chat, from, to)
    return MySQL.query.await(("SELECT `message`, `uid`, `kind` FROM `%s` WHERE `chat` = ? AND `message` BETWEEN ? AND ? AND `kind` <> 255"):format(REACTIONS), { chat, from, to })
end

--@ kind = nil takes it away
function Config.DatabaseReact(chat, message, uid, kind)
    if not kind then
        return MySQL.update.await(("DELETE FROM `%s` WHERE `chat` = ? AND `message` = ? AND `uid` = ? AND `kind` <> 255"):format(REACTIONS), { chat, message, uid })
    end
    return MySQL.update.await(("INSERT INTO `%s` (`chat`, `message`, `uid`, `kind`) SELECT `chat`, `id`, ?, ? FROM `%s` WHERE `chat` = ? AND `id` = ? ON DUPLICATE KEY UPDATE `kind` = VALUES(`kind`)")
        :format(REACTIONS, MESSAGES), { uid, kind, chat, message })
end

---@return boolean gone false when it is not theirs or was gone before
function Config.DatabaseUnsend(chat, id, sender)
    return MySQL.update.await(("UPDATE `%s` SET `kind` = 0, `body` = '', `ref` = NULL WHERE `chat` = ? AND `id` = ? AND `sender` = ? AND `kind` BETWEEN 1 AND 4"):format(MESSAGES), { chat, id, sender }) > 0
end

--@ Everything that waited since the last time, together or not at all
---@param batch table { messages, rooms, members, calls }
---@return boolean written
function Config.DatabaseWrite(batch)
    local queries = {}
    local function add(head, one, tail, rows, spread)
        for from = 1, #rows, AT_ONCE do
            local values, n, count = {}, 0, math.min(AT_ONCE, #rows - from + 1)
            for i = from, from + count - 1 do
                local row = spread(rows[i])
                for k = 1, row.n do
                    values[n + k] = row[k]
                end
                n = n + row.n
            end
            queries[#queries + 1] = { query = head .. marks(count, one) .. tail, values = values }
        end
    end
    --@ A place that would be empty is 0 here, a list with holes does not reach the database
    add(("INSERT IGNORE INTO `%s` (`chat`, `id`, `sender`, `kind`, `body`, `ref`) VALUES "):format(MESSAGES), "(?, ?, ?, ?, ?, NULLIF(?, 0))", "", batch.messages, function(m)
        return table.pack(m.chat, m.id, m.sender, m.kind, m.body, m.ref or 0)
    end)
    add(("INSERT INTO `%s` (`id`, `kind`, `last_id`) VALUES "):format(ROOMS), "(?, ?, ?)", " ON DUPLICATE KEY UPDATE `last_id` = VALUES(`last_id`)", batch.rooms, function(r)
        return table.pack(r.id, r.kind, r.last)
    end)
    add(("INSERT INTO `%s` (`chat`, `uid`, `flags`, `quiet`, `unread`, `read_id`, `clear_id`) VALUES "):format(MEMBERS), "(?, ?, ?, ?, ?, ?, ?)",
        " ON DUPLICATE KEY UPDATE `flags` = VALUES(`flags`), `quiet` = VALUES(`quiet`), `unread` = VALUES(`unread`), `read_id` = VALUES(`read_id`), `clear_id` = VALUES(`clear_id`)", batch.members, function(m)
        return table.pack(m.chat, m.uid, m.flags, m.quiet or 0, m.unread, m.read, m.clear)
    end)
    add(("INSERT IGNORE INTO `%s` (`owner`, `id`, `number`, `state`, `seconds`) VALUES "):format(CALLS), "(?, ?, ?, ?, ?)", "", batch.calls, function(c)
        return table.pack(c.owner, c.id, c.number, c.state, c.seconds)
    end)
    return #queries == 0 or MySQL.transaction.await(queries) == true
end

function Config.DatabaseBlock(owner, uid, on)
    if on then
        return MySQL.update.await(("INSERT IGNORE INTO `%s` (`owner`, `uid`) VALUES (?, ?)"):format(BLOCKS), { owner, uid })
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `uid` = ?"):format(BLOCKS), { owner, uid })
end

---@return boolean first, boolean second Whether a blocked b, and b blocked a
function Config.DatabaseBlocks(a, b)
    local first, second = false, false
    for _, row in ipairs(MySQL.query.await(("SELECT `owner` FROM `%s` WHERE (`owner` = ? AND `uid` = ?) OR (`owner` = ? AND `uid` = ?)"):format(BLOCKS), { a, b, b, a }) or {}) do
        first, second = first or row.owner == a, second or row.owner == b
    end
    return first, second
end

--@ Which of these characters blocked somebody: { [uid] = true }
function Config.DatabaseWhoBlocked(uid, owners)
    local out = {}
    if #owners > 0 then
        local values = { uid }
        for i = 1, #owners do
            values[i + 1] = owners[i]
        end
        for _, row in ipairs(MySQL.query.await(("SELECT `owner` FROM `%s` WHERE `uid` = ? AND `owner` IN (%s)"):format(BLOCKS, marks(#owners, "?")), values) or {}) do
            out[row.owner] = true
        end
    end
    return out
end

--@ Who one character blocked: { uid, number, name, picture }
function Config.DatabaseBlocked(owner)
    return MySQL.query.await(("SELECT u.`uid`, u.`number`, u.`name`, u.`picture` FROM `%s` b JOIN `%s` u ON u.`uid` = b.`uid` WHERE b.`owner` = ? LIMIT 200"):format(BLOCKS, USERS), { owner })
end

--@ The newest first, with what the other one shows of themselves
function Config.DatabaseCalls(uid, most)
    return MySQL.query.await(("SELECT c.`id`, c.`number`, c.`state`, c.`seconds`, u.`name`, u.`picture` FROM `%s` c LEFT JOIN `%s` u ON c.`number` <> '' AND u.`number` = c.`number` WHERE c.`owner` = ? AND c.`state` < 5 ORDER BY c.`id` DESC LIMIT ?")
        :format(CALLS, USERS), { uid, most })
end

--@ id = nil is all of them
function Config.DatabaseDropCall(uid, id)
    if not id then
        return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ?"):format(CALLS), { uid })
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `owner` = ? AND `id` = ?"):format(CALLS), { uid, id })
end

function Config.DatabaseSeeCalls(uid)
    return MySQL.update.await(("UPDATE `%s` SET `state` = 4 WHERE `owner` = ? AND `state` = 3"):format(CALLS), { uid })
end

--@ Empties the messages and calls of one character on their side. The others keep theirs
---@param keep boolean|nil the calls stay for the staff
function Config.DatabaseWipeTalk(uid, keep)
    return MySQL.transaction.await({
        { query = ("UPDATE `%s` m JOIN `%s` c ON c.`id` = m.`chat` SET m.`clear_id` = c.`last_id`, m.`read_id` = c.`last_id`, m.`unread` = 0 WHERE m.`uid` = ?"):format(MEMBERS, ROOMS), values = { uid } },
        { query = (keep and "UPDATE `%s` SET `state` = `state` + 10 WHERE `owner` = ? AND `state` < 5" or "DELETE FROM `%s` WHERE `owner` = ?"):format(CALLS), values = { uid } },
        { query = ("DELETE FROM `%s` WHERE `owner` = ?"):format(BLOCKS), values = { uid } },
    })
end

--@ Deletes at most so many rows that are older than id, so nobody waits for a long one
---@param what "messages" | "reactions" | "calls"
---@return integer deleted
function Config.DatabaseClean(what, id, most)
    local name = what == "messages" and MESSAGES or what == "calls" and CALLS or REACTIONS
    return MySQL.update.await(("DELETE FROM `%s` WHERE `%s` < ? LIMIT ?"):format(name, what == "reactions" and "message" or "id"), { id, most })
end
