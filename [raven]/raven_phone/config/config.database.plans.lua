--@ The database calls of appointments. Everything else is in config.database.lua and config.database.talk.lua
local PLANS <const> = "raven_phone_plans"
local MEMBERS <const> = "raven_phone_members"
local FIELDS <const> = "p.`id`, p.`owner`, p.`chat`, p.`title`, p.`note`, p.`at`, p.`remind`, p.`again`, p.`zone`"

function Config.DatabaseCreatePlans()
    --@ chat is 0 for the ones of one player alone. due is when the next reminder goes out
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `owner` INT UNSIGNED NOT NULL,
            `chat` BIGINT UNSIGNED NOT NULL DEFAULT 0,
            `title` VARCHAR(120) NOT NULL,
            `note` TEXT NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            `remind` SMALLINT NOT NULL DEFAULT -1,
            `again` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `zone` SMALLINT NOT NULL DEFAULT 0,
            `due` INT UNSIGNED NULL,
            PRIMARY KEY (`id`),
            KEY `chat` (`chat`, `owner`),
            KEY `due` (`due`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PLANS))
end

--@ Everything one character sees: their own and the ones of their chats
function Config.DatabasePlans(uid, since, most)
    return MySQL.query.await(([[
        SELECT %s FROM `%s` p WHERE p.`chat` = 0 AND p.`owner` = ? AND (p.`again` > 0 OR p.`at` >= ?)
        UNION ALL
        SELECT %s FROM `%s` m JOIN `%s` p ON p.`chat` = m.`chat` WHERE m.`uid` = ? AND (p.`again` > 0 OR p.`at` >= ?)
        ORDER BY `at` DESC LIMIT ?
    ]]):format(FIELDS, PLANS, FIELDS, MEMBERS, PLANS), { uid, since, uid, since, most })
end

function Config.DatabasePlan(id)
    return MySQL.single.await(("SELECT %s FROM `%s` p WHERE p.`id` = ?"):format(FIELDS, PLANS), { id })
end

---@param uid integer|nil nil counts the ones of the chat
function Config.DatabaseCountPlans(chat, uid)
    return tonumber(MySQL.scalar.await(("SELECT COUNT(*) FROM `%s` WHERE `chat` = ? AND (? = 0 OR `owner` = ?)"):format(PLANS), { chat, uid or 0, uid or 0 })) or 0
end

function Config.DatabaseSavePlan(p)
    return MySQL.update.await(("INSERT INTO `%s` (`id`, `owner`, `chat`, `title`, `note`, `at`, `remind`, `again`, `zone`, `due`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NULLIF(?, 0)) ON DUPLICATE KEY UPDATE `title` = VALUES(`title`), `note` = VALUES(`note`), `at` = VALUES(`at`), `remind` = VALUES(`remind`), `again` = VALUES(`again`), `zone` = VALUES(`zone`), `due` = VALUES(`due`)")
        :format(PLANS), { p.id, p.owner, p.chat, p.title, p.note, p.at, p.remind, p.again, p.zone, p.due or 0 })
end

function Config.DatabaseDropPlan(id)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `id` = ?"):format(PLANS), { id })
end

--@ The own ones of a character who empties the phone
function Config.DatabaseWipePlans(uid)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `chat` = 0 AND `owner` = ?"):format(PLANS), { uid })
end

--@ A chat nobody is in any more
function Config.DatabaseDropPlans(chat)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `chat` = ?"):format(PLANS), { chat })
end

function Config.DatabaseDuePlans(now, most)
    return MySQL.query.await(("SELECT %s, p.`due` FROM `%s` p WHERE p.`due` <= ? ORDER BY p.`due` LIMIT ?"):format(FIELDS, PLANS), { now, most })
end

--@ due = nil: no reminder any more. Changes nothing when somebody moved the appointment meanwhile
function Config.DatabasePlanDue(id, before, due)
    return MySQL.update.await(("UPDATE `%s` SET `due` = NULLIF(?, 0) WHERE `id` = ? AND `due` = ?"):format(PLANS), { due or 0, id, before })
end

function Config.DatabaseCleanPlans(before, most)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `again` = 0 AND `at` < ? LIMIT ?"):format(PLANS), { before, most })
end
