--@ The database calls of money that is asked for in a chat. No money is kept here, only who still has to pay
local BILLS <const> = "raven_phone_bills"
local PEOPLE <const> = "raven_phone_bill_people"

local function marks(count)
    return ("?,"):rep(count):sub(1, -2)
end

function Config.DatabaseCreateBills()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `id` BIGINT UNSIGNED NOT NULL,
            `chat` BIGINT UNSIGNED NOT NULL,
            `owner` INT UNSIGNED NOT NULL,
            `account` VARCHAR(20) NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `note` VARCHAR(240) NOT NULL DEFAULT '',
            `closed` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`),
            KEY `chat` (`chat`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(BILLS))
    --@ state: 0 waits, 1 paid, 2 said no. account is the one a payment was tried from as long as nobody knows how it went, tries counts those that are over for good
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `bill` BIGINT UNSIGNED NOT NULL,
            `uid` INT UNSIGNED NOT NULL,
            `state` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            `account` VARCHAR(20) DEFAULT NULL,
            `tries` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`bill`, `uid`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PEOPLE))
end

---@param b table { id, chat, owner, account, amount, note, people = { uid, ... } }
---@return boolean saved
function Config.DatabaseSaveBill(b)
    local values = {}
    for _, uid in ipairs(b.people) do
        values[#values + 1] = b.id
        values[#values + 1] = uid
    end
    return MySQL.transaction.await({
        { query = ("INSERT INTO `%s` (`id`, `chat`, `owner`, `account`, `amount`, `note`) VALUES (?, ?, ?, ?, ?, ?)"):format(BILLS), values = { b.id, b.chat, b.owner, b.account, b.amount, b.note } },
        { query = ("INSERT INTO `%s` (`bill`, `uid`) VALUES %s"):format(PEOPLE, ("(?, ?),"):rep(#b.people):sub(1, -2)), values = values },
    }) == true
end

---@return table bills, table people { { bill, uid, state, account, tries }, ... }
function Config.DatabaseBills(ids)
    local bills = MySQL.query.await(("SELECT `id`, `chat`, `owner`, `account`, `amount`, `note`, `closed` FROM `%s` WHERE `id` IN (%s)"):format(BILLS, marks(#ids)), ids) or {}
    local people = MySQL.query.await(("SELECT `bill`, `uid`, `state`, `account`, `tries` FROM `%s` WHERE `bill` IN (%s)"):format(PEOPLE, marks(#ids)), ids) or {}
    return bills, people
end

function Config.DatabaseBillState(id, uid, state)
    return MySQL.update.await(("UPDATE `%s` SET `state` = ? WHERE `bill` = ? AND `uid` = ? AND `state` <> 1"):format(PEOPLE), { state, id, uid })
end

---@param account string|nil
function Config.DatabaseBillFrom(id, uid, account, tries)
    return MySQL.update.await(("UPDATE `%s` SET `account` = NULLIF(?, ''), `tries` = ? WHERE `bill` = ? AND `uid` = ?"):format(PEOPLE), { account or "", tries, id, uid })
end

function Config.DatabaseCloseBill(id)
    return MySQL.update.await(("UPDATE `%s` SET `closed` = 1 WHERE `id` = ?"):format(BILLS), { id })
end

--@ A chat nobody is in any more
function Config.DatabaseDropBills(chat)
    MySQL.update.await(("DELETE p FROM `%s` p JOIN `%s` b ON b.`id` = p.`bill` WHERE b.`chat` = ?"):format(PEOPLE, BILLS), { chat })
    return MySQL.update.await(("DELETE FROM `%s` WHERE `chat` = ?"):format(BILLS), { chat })
end

---@param before integer Everything with a smaller id goes
function Config.DatabaseCleanBills(before, most)
    MySQL.update.await(("DELETE FROM `%s` WHERE `bill` < ? LIMIT ?"):format(PEOPLE), { before, most * 10 })
    return MySQL.update.await(("DELETE FROM `%s` WHERE `id` < ? LIMIT ?"):format(BILLS), { before, most })
end
