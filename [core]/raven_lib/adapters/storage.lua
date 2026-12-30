local ESX = exports.raven_core:getSharedObject()

RavenStorageAdapter = {}

RavenStorageAdapter.fields = {
    "source", "identifier", "job", "isAdmin", "getName", "getInventoryItem", "removeInventoryItem", "addInventoryItem",
    "canCarryItem", "getAccount", "removeAccountMoney", "addAccountMoney", "getWeapon", "removeWeapon",
    "hasWeapon", "addWeapon", "setWeaponTint", "addWeaponComponent", "flushInventory",
}

local accountLabels = {}
for _, acc in ipairs(ESX.GetConfig("Accounts") or {}) do
    accountLabels[acc.name] = acc.label
end

local function syncItems()
    local ok, items = pcall(ESX.GetItems)
    if ok and type(items) == "table" and next(items) ~= nil then
        ESX.Items = items
    end
end

AddEventHandler("esx:ready", syncItems)
AddEventHandler("esx:itemsRefreshed", syncItems)
if next(ESX.Items or {}) == nil then
    syncItems()
end

RavenStorageAdapter.core = {
    item = function(name)
        return ESX.Items[name]
    end,
    weaponLabel = function(name)
        return ESX.GetWeaponLabel(name)
    end,
    accountLabel = function(name)
        return accountLabels[name]
    end,
    allowed = function(kind, name, action, personal)
        return exports.raven_core:itemAllowed(kind, name, action, personal)
    end,
    locked = function(playerId)
        return exports.raven_inventory:isLocked(playerId)
    end,
    log = function(name, title, message, actor, extra)
        return ESX.DiscordLog(name, title, "default", message, actor, extra)
    end,
}

RavenStorageAdapter.ledger = {
    holder = function(entry)
        return exports.raven_core:ledgerHolder(entry)
    end,
    context = function(ctx)
        return exports.raven_core:ledgerContext(ctx)
    end,
}

local function marks(n, mark)
    local out = {}
    for i = 1, n do
        out[i] = mark
    end
    return out
end

local function likeKey(name)
    return '%"' .. name:gsub("[\\%%_]", "\\%0") .. '"%'
end

RavenStorageAdapter.db = {
    ready = function(cb)
        MySQL.ready(cb)
    end,
    prepare = function(tbl, key, keySize)
        pcall(MySQL.query.await, ("CREATE TABLE IF NOT EXISTS `%s` (`%s` VARCHAR(%d) NOT NULL, `items` LONGTEXT NULL, `accounts` LONGTEXT NULL, `weapons` LONGTEXT NULL, PRIMARY KEY (`%s`)) ENGINE=InnoDB")
            :format(tbl, key, keySize, key))
        pcall(MySQL.query.await, ("ALTER TABLE `%s` ADD COLUMN IF NOT EXISTS `weapons` LONGTEXT NULL"):format(tbl))
    end,
    fetch = function(tbl, key, id)
        return MySQL.single.await(("SELECT `items`, `accounts`, `weapons` FROM `%s` WHERE `%s` = ? LIMIT 1"):format(tbl, key), { id })
    end,
    fetchMany = function(tbl, key, ids)
        return MySQL.query.await(("SELECT `%s` AS `id`, `items`, `accounts`, `weapons` FROM `%s` WHERE `%s` IN (%s)")
            :format(key, tbl, key, table.concat(marks(#ids, "?"), ",")), ids)
    end,
    save = function(tbl, key, rows)
        local params = {}
        for i = 1, #rows do
            local r = rows[i]
            params[#params + 1] = r[1]
            params[#params + 1] = r[2]
            params[#params + 1] = r[3]
            params[#params + 1] = r[4]
        end
        return MySQL.update.await(("INSERT INTO `%s` (`%s`, `items`, `accounts`, `weapons`) VALUES %s ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)")
            :format(tbl, key, table.concat(marks(#rows, "(?, ?, ?, ?)"), ", ")), params)
    end,
    delete = function(tbl, key, ids)
        return MySQL.update.await(("DELETE FROM `%s` WHERE `%s` IN (%s)"):format(tbl, key, table.concat(marks(#ids, "?"), ", ")), ids)
    end,
    --@ pieces = true also finds what the core makes of an item with a number of uses, their names go on after two underscores
    find = function(tbl, key, column, name, after, limit, pieces)
        if pieces then
            return MySQL.query.await(("SELECT `%s` AS `id` FROM `%s` WHERE `%s` > ? AND (`%s` LIKE ? OR `%s` LIKE ?) ORDER BY `%s` LIMIT %d")
                :format(key, tbl, key, column, column, key, limit), { after, likeKey(name), (likeKey(name .. "__"):gsub('"%%$', "%%")) })
        end
        return MySQL.query.await(("SELECT `%s` AS `id` FROM `%s` WHERE `%s` > ? AND `%s` LIKE ? ORDER BY `%s` LIMIT %d")
            :format(key, tbl, key, column, key, limit), { after, likeKey(name) })
    end,
    rename = function(tbl, key, oldId, newId)
        return MySQL.update.await(("UPDATE `%s` SET `%s` = ? WHERE `%s` = ?"):format(tbl, key, key), { newId, oldId })
    end,
}

RavenStorageAdapter.player = {
    id = function(p)
        return p.source
    end,
    count = function(p, name)
        local item = p.getInventoryItem(name)
        return item and item.count
    end,
    canCarry = function(p, name, amount)
        return p.canCarryItem(name, amount)
    end,
    removeItem = function(p, name, amount)
        return p.removeInventoryItem(name, amount)
    end,
    addItem = function(p, name, amount)
        return p.addInventoryItem(name, amount)
    end,
    flush = function(p)
        if p.flushInventory then
            p.flushInventory()
        end
    end,
    money = function(p, name)
        local acc = p.getAccount(name)
        return acc and acc.money
    end,
    removeMoney = function(p, name, amount, reason)
        return p.removeAccountMoney(name, amount, reason)
    end,
    addMoney = function(p, name, amount, reason)
        return p.addAccountMoney(name, amount, reason)
    end,
    weapon = function(p, name)
        local _, w = p.getWeapon(name)
        if w then
            return { ammo = w.ammo, tint = w.tintIndex, components = w.components }
        end
    end,
    hasWeapon = function(p, name)
        return p.hasWeapon(name)
    end,
    removeWeapon = function(p, name)
        return p.removeWeapon(name)
    end,
    giveWeapon = function(p, name, w)
        p.addWeapon(name, w.ammo or 0)
        if w.tint and w.tint > 0 then
            p.setWeaponTint(name, w.tint)
        end
        for i = 1, #(w.components or {}) do
            p.addWeaponComponent(name, w.components[i])
        end
    end,
}
