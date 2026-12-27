--@ The database calls of what scripts for the staff read, and of messages players took back
local USERS <const> = "raven_phone_users"
local ROOMS <const> = "raven_phone_chats"
local MEMBERS <const> = "raven_phone_members"
local MESSAGES <const> = "raven_phone_messages"
local CALLS <const> = "raven_phone_calls"
local UNSENT <const> = "raven_phone_unsent"

--@ Added to the state of a call somebody took out of their list
Config.CallGone = 10

function Config.DatabaseCreateStaff()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `chat` BIGINT UNSIGNED NOT NULL,
            `id` BIGINT UNSIGNED NOT NULL,
            `kind` TINYINT UNSIGNED NOT NULL,
            `body` VARCHAR(560) NOT NULL DEFAULT '',
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`chat`, `id`),
            KEY `id` (`id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(UNSENT))
end

local function marks(count)
    return ("?,"):rep(count):sub(1, -2)
end

--@ Keeps what a message says before its writer takes it back. The same messages as in Config.DatabaseUnsend
function Config.DatabaseKeepUnsent(chat, id, sender, now)
    return MySQL.update.await(("INSERT IGNORE INTO `%s` (`chat`, `id`, `kind`, `body`, `at`) SELECT `chat`, `id`, `kind`, `body`, ? FROM `%s` WHERE `chat` = ? AND `id` = ? AND `sender` = ? AND `kind` BETWEEN 1 AND 4")
        :format(UNSENT, MESSAGES), { now, chat, id, sender })
end

---@return integer deleted
function Config.DatabaseCleanUnsent(id, most)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `id` < ? LIMIT ?"):format(UNSENT), { id, most })
end

--@ Takes calls out of a list and keeps the rows until they are too old. id = nil is all of them
function Config.DatabaseHideCalls(uid, id)
    local sql, values = ("UPDATE `%s` SET `state` = `state` + ? WHERE `owner` = ? AND `state` < ?"):format(CALLS), { Config.CallGone, uid, Config.CallGone }
    if id then
        sql, values[4] = sql .. " AND `id` = ?", id
    end
    return MySQL.update.await(sql, values)
end

--@ Whose phone it is, by uid or by number: { uid, number, name, identifier }
---@param by "number" | "uid"
function Config.DatabaseStaffCards(by, values)
    if #values == 0 then
        return {}
    end
    return MySQL.query.await(("SELECT `uid`, `number`, `name`, `identifier` FROM `%s` WHERE `%s` IN (%s)"):format(USERS, by == "uid" and "uid" or "number", marks(#values)), values) or {}
end

--@ The rooms of one character with how much was written there, the last used first
---@param kind integer|nil only rooms of this kind, 1 is a chat of two
function Config.DatabaseStaffRooms(uid, most, kind)
    return MySQL.query.await(([[
        SELECT m.`chat`, c.`kind`, c.`name`, c.`last_id`, u.`number`, u.`name` AS `shown`, u.`identifier`,
            (SELECT COUNT(*) FROM `%s` x WHERE x.`chat` = m.`chat` AND x.`kind` <> 5) AS `messages`,
            (SELECT COUNT(*) FROM `%s` p WHERE p.`chat` = m.`chat`) AS `people`
        FROM `%s` m
        JOIN `%s` c ON c.`id` = m.`chat`
        LEFT JOIN `%s` o ON c.`kind` = 1 AND o.`chat` = m.`chat` AND o.`uid` <> m.`uid`
        LEFT JOIN `%s` u ON u.`uid` = o.`uid`
        WHERE m.`uid` = ? AND (? = 0 OR c.`kind` = ?) ORDER BY c.`last_id` DESC LIMIT ?
    ]]):format(MESSAGES, MEMBERS, MEMBERS, ROOMS, MEMBERS, USERS), { uid, kind or 0, kind or 0, most }) or {}
end

--@ Messages of a room before one of them, the newest first. unsent is when it was taken back
function Config.DatabaseStaffMessages(chat, before, most)
    return MySQL.query.await(([[
        SELECT m.`id`, m.`sender`, m.`ref`, m.`kind`, m.`body`, s.`kind` AS `was`, s.`body` AS `said`, s.`at` AS `unsent`
        FROM `%s` m LEFT JOIN `%s` s ON m.`kind` = 0 AND s.`chat` = m.`chat` AND s.`id` = m.`id`
        WHERE m.`chat` = ? AND m.`id` < ? ORDER BY m.`id` DESC LIMIT ?
    ]]):format(MESSAGES, UNSENT), { chat, before, most }) or {}
end

--@ The calls of one character before one of them, the newest first, also those they took out of their list
function Config.DatabaseStaffCalls(uid, before, most)
    return MySQL.query.await(("SELECT `id`, `number`, `state`, `seconds` FROM `%s` WHERE `owner` = ? AND `id` < ? ORDER BY `id` DESC LIMIT ?"):format(CALLS), { uid, before, most }) or {}
end

--@ How often and how long they were on the phone with each number: { number, calls, seconds, last }
function Config.DatabaseStaffTalked(uid)
    return MySQL.query.await(("SELECT `number`, COUNT(*) AS `calls`, SUM(`seconds`) AS `seconds`, MAX(`id`) AS `last` FROM `%s` WHERE `owner` = ? GROUP BY `number` ORDER BY `last` DESC LIMIT 200"):format(CALLS), { uid }) or {}
end

--@ Who made these calls, for the ones without a number: { id, owner }
function Config.DatabaseStaffCallers(ids)
    if #ids == 0 then
        return {}
    end
    local values = { table.unpack(ids) }
    values[#values + 1] = 1
    values[#values + 1] = Config.CallGone + 1
    return MySQL.query.await(("SELECT `id`, `owner` FROM `%s` WHERE `id` IN (%s) AND `state` IN (?, ?)"):format(CALLS, marks(#ids)), values) or {}
end
