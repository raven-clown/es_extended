--@ The database calls of bills in chats. The bills are kept by raven_billing, here is only who paid one for somebody else
local PAID <const> = "raven_phone_bill_payers"

function Config.DatabaseCreateBilling()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `uid` INT UNSIGNED NOT NULL,
            `ref` VARCHAR(32) NOT NULL,
            `bill` INT UNSIGNED NOT NULL,
            `amount` BIGINT UNSIGNED NOT NULL,
            `at` INT UNSIGNED NOT NULL,
            PRIMARY KEY (`uid`, `ref`),
            KEY `bill` (`bill`),
            KEY `at` (`at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin
    ]]):format(PAID))
end

--@ The same payment twice is one row
function Config.DatabaseAddPayer(uid, ref, bill, amount, at)
    return MySQL.update.await(("INSERT IGNORE INTO `%s` (`uid`, `ref`, `bill`, `amount`, `at`) VALUES (?, ?, ?, ?, ?)"):format(PAID), { uid, ref, bill, amount, at })
end

---@param bills integer[]
---@return table[] { { bill, uid, amount }, ... } each player once for each bill
function Config.DatabasePayers(bills)
    return MySQL.query.await(("SELECT `bill`, `uid`, CAST(SUM(`amount`) AS UNSIGNED) AS `amount` FROM `%s` WHERE `bill` IN (%s) GROUP BY `bill`, `uid` ORDER BY MIN(`at`)")
        :format(PAID, ("?,"):rep(#bills):sub(1, -2)), bills) or {}
end

---@param before integer os.time()
function Config.DatabaseCleanPayers(before, most)
    return MySQL.update.await(("DELETE FROM `%s` WHERE `at` < ? LIMIT ?"):format(PAID), { before, most })
end
