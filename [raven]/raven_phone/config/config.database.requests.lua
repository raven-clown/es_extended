--@ The database calls of requests to a service, and of the work notifications somebody chose. The messages are with the others in
--@ config.database.talk.lua
local USERS <const> = "raven_phone_users"
local ROOMS <const> = "raven_phone_chats"
local MESSAGES <const> = "raven_phone_messages"
local REQUESTS <const> = "raven_phone_requests"
local WRITERS <const> = "raven_phone_request_writers"
local WORK <const> = "raven_phone_work"
--@ Chat.DESK
local DESK <const> = 4

--@ state is 1 waiting, 2 taken, 3 closed. The id is lower than the one of the first message of the request, chat is the room of the caller.
--@ In a room of a service the sender of an answer is 0, who wrote it is only in the second table
function Config.DatabaseCreateRequests()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `chat` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `service` VARCHAR(24) CHARACTER SET ascii NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 1,
            `taker` INT UNSIGNED NOT NULL DEFAULT 0,
            `hidden` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `x` DOUBLE NULL,
            `y` DOUBLE NULL,
            `z` DOUBLE NULL,
            `closed` INT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `state` (`state`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(REQUESTS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `chat` BIGINT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`chat`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WRITERS))
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `uid` INT UNSIGNED NOT NULL,
            `data` VARCHAR(3000) NOT NULL,
            PRIMARY KEY (`uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(WORK))
end

---@param r table { id, chat, uid, service, hidden, x, y, z }
---@return boolean saved
function Config.DatabaseAddRequest(r)
    --@ A place that would be empty is false here, a list with holes does not reach the database
    local at = r.x ~= nil
    return MySQL.update.await(([[
        INSERT INTO `%s` (`id`, `chat`, `uid`, `service`, `hidden`, `x`, `y`, `z`) VALUES (?, ?, ?, ?, ?, IF(?, ?, NULL), IF(?, ?, NULL), IF(?, ?, NULL))
    ]]):format(REQUESTS), { r.id, r.chat, r.uid, r.service, r.hidden and 1 or 0, at, r.x or 0, at, r.y or 0, at, r.z or 0 }) > 0
end

---@param r table { id, state, taker, hidden, x, y, z, closed }
function Config.DatabaseSaveRequest(r)
    local at = r.x ~= nil
    return MySQL.update.await(([[
        UPDATE `%s` SET `state` = ?, `taker` = ?, `hidden` = ?, `closed` = ?, `x` = IF(?, ?, NULL), `y` = IF(?, ?, NULL), `z` = IF(?, ?, NULL) WHERE `id` = ?
    ]]):format(REQUESTS), { r.state, r.taker or 0, r.hidden and 1 or 0, r.closed or 0, at, r.x or 0, at, r.y or 0, at, r.z or 0, r.id })
end

--@ Everything that is not closed, with the last thing somebody wrote
---@return table[] rows
function Config.DatabaseRequests()
    return MySQL.query.await(([[
        SELECT r.`id`, r.`chat`, r.`uid`, r.`service`, r.`state`, r.`taker`, r.`hidden`, r.`x`, r.`y`, r.`z`, u.`number`, u.`name`, u.`picture`, t.`name` AS `takerName`,
            c.`last_id`, m.`id` AS `message`, m.`kind`, m.`body`, m.`sender`
        FROM `%s` r
        JOIN `%s` u ON u.`uid` = r.`uid`
        JOIN `%s` c ON c.`id` = r.`chat`
        LEFT JOIN `%s` t ON t.`uid` = r.`taker`
        LEFT JOIN `%s` m ON m.`chat` = r.`chat` AND m.`id` = (SELECT MAX(x.`id`) FROM `%s` x WHERE x.`chat` = r.`chat` AND x.`id` > r.`id` AND x.`kind` <> 5)
        WHERE r.`state` < 3
    ]]):format(REQUESTS, USERS, ROOMS, USERS, MESSAGES, MESSAGES)) or {}
end

--@ The messages of a request with who wrote them for the service, the newest first
---@return table[] { id, sender, kind, body, writer, name }
function Config.DatabaseRequestTalk(chat, from, before, most)
    return MySQL.query.await(([[
        SELECT m.`id`, m.`sender`, m.`kind`, m.`body`, w.`uid` AS `writer`, u.`name`, u.`picture`
        FROM `%s` m
        LEFT JOIN `%s` w ON w.`chat` = m.`chat` AND w.`id` = m.`id`
        LEFT JOIN `%s` u ON u.`uid` = w.`uid`
        WHERE m.`chat` = ? AND m.`id` > ? AND m.`id` < ? ORDER BY m.`id` DESC LIMIT ?
    ]]):format(MESSAGES, WRITERS, USERS), { chat, from, before, most }) or {}
end

--@ Who wrote for the service in a part of a room, for Config.Requests.names
---@return table[] { id, name }
function Config.DatabaseRequestNames(chat, from, to)
    return MySQL.query.await(("SELECT w.`id`, u.`name` FROM `%s` w JOIN `%s` u ON u.`uid` = w.`uid` WHERE w.`chat` = ? AND w.`id` BETWEEN ? AND ? AND u.`name` IS NOT NULL")
        :format(WRITERS, USERS), { chat, from, to }) or {}
end

function Config.DatabaseRequestWriter(chat, id, uid)
    return MySQL.update.await(("INSERT IGNORE INTO `%s` (`chat`, `id`, `uid`) VALUES (?, ?, ?)"):format(WRITERS), { chat, id, uid })
end

--@ Deletes at most so many old rows of a kind
---@param what "requests" | "writers" | "messages"
---@return integer deleted
function Config.DatabaseCleanRequests(what, before, most)
    if what == "messages" then
        --@ Every room here has at least one to delete, so fewer than most means that nothing is left
        local rooms = MySQL.query.await(("SELECT c.`id` FROM `%s` c WHERE c.`kind` = %d AND EXISTS (SELECT 1 FROM `%s` m WHERE m.`chat` = c.`id` AND m.`id` < ?) LIMIT ?"):format(ROOMS, DESK, MESSAGES), { before, most }) or {}
        local ids = {}
        for i, room in ipairs(rooms) do
            ids[i] = math.tointeger(room.id)
        end
        return #ids > 0 and MySQL.update.await(("DELETE FROM `%s` WHERE `chat` IN (%s) AND `id` < ? LIMIT ?"):format(MESSAGES, table.concat(ids, ",")), { before, most }) or 0
    end
    return MySQL.update.await(("DELETE FROM `%s` WHERE `id` < ? LIMIT ?"):format(what == "requests" and REQUESTS or WRITERS), { before, most })
end

---@return string|nil data nil for somebody who never chose anything
function Config.DatabaseWork(uid)
    return MySQL.scalar.await(("SELECT `data` FROM `%s` WHERE `uid` = ?"):format(WORK), { uid })
end

function Config.DatabaseSaveWork(uid, data)
    return MySQL.update.await(("INSERT INTO `%s` (`uid`, `data`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `data` = VALUES(`data`)"):format(WORK), { uid, data })
end
