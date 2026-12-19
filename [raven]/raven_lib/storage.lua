local ESX = exports.raven_core:getSharedObject()

RavenStorage = {}

local MAX_AMOUNT <const> = 2147483647
local MAX_NAME <const> = 64
local BATCH <const> = 100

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

function RavenStorage.item(name)
    return ESX.Items[name]
end

local function decode(raw)
    if type(raw) ~= "string" or raw == "" then
        return {}
    end
    local ok, value = pcall(json.decode, raw)
    return ok and type(value) == "table" and value or {}
end

local function copyList(list)
    local out = {}
    for i = 1, #(list or {}) do
        out[i] = list[i]
    end
    return out
end

local function components(raw)
    local out = {}
    if type(raw) ~= "table" then
        return out
    end
    for k, v in pairs(raw) do
        if type(k) == "number" and type(v) == "string" then
            out[#out + 1] = v
        elseif type(k) == "string" and v == true then
            out[#out + 1] = k
        end
    end
    return out
end

local function weaponEntry(w)
    return { ammo = tonumber(w.ammo) or 0, tint = tonumber(w.tint or w.tintIndex) or 0, components = components(w.components) }
end

local function normalizeWeapons(raw)
    local out = {}
    for name, value in pairs(raw) do
        if type(name) == "string" and type(value) == "table" then
            name = string.upper(name)
            if value[1] ~= nil then
                local list = {}
                for i = 1, #value do
                    if type(value[i]) == "table" then
                        list[#list + 1] = weaponEntry(value[i])
                    end
                end
                if #list > 0 then
                    out[name] = list
                end
            elseif next(value) ~= nil then
                out[name] = { weaponEntry(value) }
            end
        end
    end
    return out
end

local function normalizeCounts(raw)
    local out = {}
    for name, count in pairs(raw) do
        count = tonumber(count)
        if type(name) == "string" and count and count >= 1 then
            out[name] = math.floor(count)
        end
    end
    return out
end

function RavenStorage.toAmount(v)
    v = tonumber(v)
    if not v or v ~= v or v < 1 or v > MAX_AMOUNT or v ~= math.floor(v) then
        return nil
    end
    return v
end

function RavenStorage.validName(name)
    return type(name) == "string" and name ~= "" and #name <= MAX_NAME
end

local buckets = {}

function RavenStorage.limited(playerId, key, burst, refill)
    local now = GetGameTimer()
    local id = playerId .. ":" .. key
    local b = buckets[id]

    if not b then
        buckets[id] = { tokens = burst - 1, at = now }
        return false
    end

    b.tokens = math.min(burst, b.tokens + (now - b.at) / refill)
    b.at = now

    if b.tokens < 1 then
        return true
    end

    b.tokens = b.tokens - 1
    return false
end

AddEventHandler("playerDropped", function()
    local prefix = source .. ":"
    for id in pairs(buckets) do
        if id:sub(1, #prefix) == prefix then
            buckets[id] = nil
        end
    end
end)

function RavenStorage.rule(rule)
    local set, list = {}, rule and rule.list or {}
    for i = 1, #list do
        set[string.lower(list[i])] = true
    end
    return { type = rule and rule.type or "blacklist", set = set, list = list }
end

function RavenStorage.rules(cfg)
    cfg = cfg or {}
    return {
        items = RavenStorage.rule(cfg.items),
        weapons = RavenStorage.rule(cfg.weapons),
        accounts = RavenStorage.rule(cfg.accounts or { type = "whitelist", list = { "money", "black_money" } }),
    }
end

function RavenStorage.allowed(rules, kind, name)
    local rule = rules[kind == "weapon" and "weapons" or kind]
    if not rule then
        return false
    end
    local listed = rule.set[string.lower(name)] == true
    if rule.type == "whitelist" then
        return listed
    end
    return not listed
end

function RavenStorage.block(rules)
    return {
        items = { type = rules.items.type, list = rules.items.list },
        weapons = { type = rules.weapons.type, list = rules.weapons.list },
        accounts = { type = rules.accounts.type, list = rules.accounts.list },
    }
end

function RavenStorage.storable(kind, name, personal)
    local ok, allowed = pcall(exports.raven_core.itemAllowed, exports.raven_core, kind == "weapon" and "weapon" or "item", name, "store", personal == true)
    return not ok or allowed ~= false
end

function RavenStorage.log(name, title, message)
    pcall(ESX.DiscordLog, name, title, "default", message)
end

local Store = {}
Store.__index = Store

function RavenStorage.new(opts)
    assert(type(opts.table) == "string" and opts.table:match("^[%w_]+$"), "storage table name must be alphanumeric")
    assert(type(opts.key) == "string" and opts.key:match("^[%w_]+$"), "storage key column must be alphanumeric")

    local self = setmetatable({
        tbl = opts.table,
        key = opts.key,
        event = opts.event,
        idle = opts.idle or 600000,
        dropEmpty = opts.dropEmpty == true,
        cache = {},
        dirty = {},
        viewers = {},
        pending = {},
        changes = {},
    }, Store)

    local interval = opts.flushInterval or 5000

    MySQL.ready(function()
        pcall(MySQL.query.await, ("CREATE TABLE IF NOT EXISTS `%s` (`%s` VARCHAR(%d) NOT NULL, `items` LONGTEXT NULL, `accounts` LONGTEXT NULL, `weapons` LONGTEXT NULL, PRIMARY KEY (`%s`)) ENGINE=InnoDB")
            :format(self.tbl, self.key, opts.keySize or 100, self.key))
        pcall(MySQL.query.await, ("ALTER TABLE `%s` ADD COLUMN IF NOT EXISTS `weapons` LONGTEXT NULL"):format(self.tbl))
    end)

    CreateThread(function()
        while true do
            Wait(interval)
            self:flush()
            self:evict()
        end
    end)

    AddEventHandler("onResourceStop", function(name)
        if name == GetCurrentResourceName() then
            self:flush()
        end
    end)

    AddEventHandler("txAdmin:events:scheduledRestart", function(ev)
        if ev and ev.secondsRemaining and ev.secondsRemaining <= 60 then
            self:flush()
        end
    end)

    AddEventHandler("txAdmin:events:serverShuttingDown", function()
        self:flush()
    end)

    return self
end

function Store:load(id)
    local data = self.cache[id]
    if data then
        data.touched = GetGameTimer()
        return data
    end

    local waiting = self.pending[id]
    if waiting then
        return Citizen.Await(waiting)
    end

    local p = promise.new()
    self.pending[id] = p

    local ok, row = pcall(MySQL.single.await, ("SELECT `items`, `accounts`, `weapons` FROM `%s` WHERE `%s` = ? LIMIT 1"):format(self.tbl, self.key), { id })

    if not ok then
        self.pending[id] = nil
        p:resolve(nil)
        print(("^1[%s] could not load %s: %s^7"):format(GetCurrentResourceName(), id, tostring(row)))
        return nil
    end

    data = self.cache[id]
    if not data then
        data = {
            items = normalizeCounts(decode(row and row.items)),
            accounts = normalizeCounts(decode(row and row.accounts)),
            weapons = normalizeWeapons(decode(row and row.weapons)),
        }
        self.cache[id] = data
    end

    data.touched = GetGameTimer()
    self.pending[id] = nil
    p:resolve(data)

    return data
end

function Store:loadMany(ids)
    local missing = {}
    for i = 1, #ids do
        local id = ids[i]
        if not self.cache[id] and not self.pending[id] then
            missing[#missing + 1] = id
        end
    end

    for first = 1, #missing, 100 do
        local batch = { table.unpack(missing, first, math.min(first + 99, #missing)) }
        local marks = ("?,"):rep(#batch):sub(1, -2)
        local ok, rows = pcall(MySQL.query.await, ("SELECT `%s` AS `id`, `items`, `accounts`, `weapons` FROM `%s` WHERE `%s` IN (%s)"):format(self.key, self.tbl, self.key, marks), batch)
        if not ok then
            print(("^1[%s] could not load %d storages: %s^7"):format(GetCurrentResourceName(), #batch, tostring(rows)))
            break
        end
        local found = {}
        for _, row in ipairs(rows or {}) do
            found[row.id] = row
        end
        local now = GetGameTimer()
        for _, id in ipairs(batch) do
            if not self.cache[id] then
                local row = found[id]
                self.cache[id] = {
                    items = normalizeCounts(decode(row and row.items)),
                    accounts = normalizeCounts(decode(row and row.accounts)),
                    weapons = normalizeWeapons(decode(row and row.weapons)),
                    touched = now,
                }
            end
        end
    end

    local out = {}
    for i = 1, #ids do
        out[ids[i]] = self.cache[ids[i]]
    end
    return out
end

function Store:peek(id)
    return self.cache[id]
end

function Store:markDirty(id)
    self.dirty[id] = true
end

local function isEmpty(data)
    return next(data.items) == nil and next(data.accounts) == nil and next(data.weapons) == nil
end

function Store:flush()
    if next(self.dirty) == nil then
        return 0
    end

    local rows, drops = {}, {}
    for id in pairs(self.dirty) do
        local data = self.cache[id]
        if data then
            if self.dropEmpty and isEmpty(data) then
                drops[#drops + 1] = id
            else
                rows[#rows + 1] = { id, json.encode(data.items), json.encode(data.accounts), json.encode(data.weapons) }
            end
        end
    end
    self.dirty = {}

    local upsert = ("INSERT INTO `%s` (`%s`, `items`, `accounts`, `weapons`) VALUES %%s ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)"):format(self.tbl, self.key)

    for i = 1, #rows, BATCH do
        local values, params = {}, {}
        for j = i, math.min(i + BATCH - 1, #rows) do
            values[#values + 1] = "(?, ?, ?, ?)"
            local r = rows[j]
            params[#params + 1] = r[1]
            params[#params + 1] = r[2]
            params[#params + 1] = r[3]
            params[#params + 1] = r[4]
        end

        local ok = pcall(MySQL.update.await, upsert:format(table.concat(values, ", ")), params)
        if not ok then
            for j = i, math.min(i + BATCH - 1, #rows) do
                self.dirty[rows[j][1]] = true
            end
        end
    end

    for i = 1, #drops, BATCH do
        local marks, params = {}, {}
        for j = i, math.min(i + BATCH - 1, #drops) do
            marks[#marks + 1] = "?"
            params[#params + 1] = drops[j]
        end
        local ok = pcall(MySQL.update.await, ("DELETE FROM `%s` WHERE `%s` IN (%s)"):format(self.tbl, self.key, table.concat(marks, ", ")), params)
        if not ok then
            for j = i, math.min(i + BATCH - 1, #drops) do
                self.dirty[drops[j]] = true
            end
        end
    end

    return #rows + #drops
end

function Store:evict()
    local now = GetGameTimer()
    for id, data in pairs(self.cache) do
        if not self.dirty[id] and not self.viewers[id] and now - data.touched > self.idle then
            self.cache[id] = nil
        end
    end
end

function Store:used(data, mode)
    local total = 0
    if mode == "weight" then
        for name, count in pairs(data.items) do
            local item = ESX.Items[name]
            total = total + (item and item.weight or 0) * count
        end
    else
        for _, count in pairs(data.items) do
            total = total + count
        end
        for _, list in pairs(data.weapons) do
            total = total + #list
        end
    end
    return total
end

function Store:slotsUsed(data)
    local n = 0
    for _ in pairs(data.items) do
        n = n + 1
    end
    for _ in pairs(data.weapons) do
        n = n + 1
    end
    return n
end

function Store:snapshot(id)
    local data = self:load(id)
    local accounts, inventory, loadout = {}, {}, {}
    if not data then
        return { accounts = accounts, inventory = inventory, loadout = loadout }
    end

    for name, money in pairs(data.accounts) do
        accounts[#accounts + 1] = { name = name, label = accountLabels[name] or name, money = money }
    end

    for name, count in pairs(data.items) do
        local item = ESX.Items[name]
        inventory[#inventory + 1] = { name = name, label = item and item.label or name, count = count }
    end

    for name, list in pairs(data.weapons) do
        loadout[#loadout + 1] = { name = name, label = ESX.GetWeaponLabel(name) or name, ammo = #list }
    end

    return { accounts = accounts, inventory = inventory, loadout = loadout }
end

function Store:watch(id, playerId)
    local set = self.viewers[id]
    if not set then
        set = {}
        self.viewers[id] = set
    end
    set[playerId] = true
end

function Store:unwatch(id, playerId)
    local set = self.viewers[id]
    if set then
        set[playerId] = nil
        if next(set) == nil then
            self.viewers[id] = nil
            self.changes[id] = nil
        end
    end
end

local BUCKET <const> = { items = "items", accounts = "accounts", weapon = "weapons" }

function Store:changed(id, kind, name)
    if not self.viewers[id] then
        return
    end
    local c = self.changes[id]
    if c == true then
        return
    end
    local bucket = kind and BUCKET[kind]
    if not bucket or name == nil then
        self.changes[id] = true
        return
    end
    if not c then
        c = { items = {}, accounts = {}, weapons = {} }
        self.changes[id] = c
    end
    c[bucket][name] = true
end

local function ammoList(list)
    local out = {}
    for i = 1, #(list or {}) do
        out[i] = list[i].ammo or 0
    end
    return out
end

local function weaponCounts(weapons)
    local out = {}
    for name, list in pairs(weapons) do
        out[name] = ammoList(list)
    end
    return out
end

function Store:compact(id)
    local data = self:load(id)
    if not data then
        return { i = {}, a = {}, w = {} }
    end
    return { i = data.items, a = data.accounts, w = weaponCounts(data.weapons) }
end

local function delta(data, change)
    local out = { d = true }
    if next(change.items) then
        local i = {}
        for name in pairs(change.items) do
            i[name] = data.items[name] or 0
        end
        out.i = i
    end
    if next(change.accounts) then
        local a = {}
        for name in pairs(change.accounts) do
            a[name] = data.accounts[name] or 0
        end
        out.a = a
    end
    if next(change.weapons) then
        local w = {}
        for name in pairs(change.weapons) do
            w[name] = ammoList(data.weapons[name])
        end
        out.w = w
    end
    return out
end

function Store:viewerCount(id)
    local n = 0
    for _ in pairs(self.viewers[id] or {}) do
        n = n + 1
    end
    return n
end

function Store:broadcast(id, ...)
    local change = self.changes[id]
    self.changes[id] = nil
    local set = self.viewers[id]
    if not set or not self.event then
        return
    end
    local data = type(change) == "table" and self.cache[id]
    local payload = data and delta(data, change) or self:compact(id)
    for playerId in pairs(set) do
        TriggerClientEvent(self.event, playerId, id, payload, ...)
    end
end

local function fits(self, data, rules, name, amount)
    if rules.capacity and rules.capacity > 0 then
        local cost = amount
        if rules.mode == "weight" then
            local item = ESX.Items[name]
            cost = (item and item.weight or 0) * amount
        end
        if self:used(data, rules.mode) + cost > rules.capacity then
            return false
        end
    end
    if rules.slots and rules.slots > 0 and data.items[name] == nil and self:slotsUsed(data) >= rules.slots then
        return false
    end
    return true
end

local function held(data, kind, name)
    if kind == "weapon" then
        return #(data.weapons[name] or {})
    end
    return data[kind][name] or 0
end

function Store:ledger(id, kind, name, delta, after)
    pcall(exports.raven_core.ledgerHolder, exports.raven_core, {
        holder = ("%s:%s"):format(self.tbl, id),
        origin = GetInvokingResource() or GetCurrentResourceName(),
        kind = kind,
        name = name,
        delta = delta,
        after = after,
    })
end

function Store:add(id, kind, name, amount, extra)
    local data = self:load(id)
    if not data then
        return false
    end
    if kind == "items" then
        data.items[name] = (data.items[name] or 0) + amount
    elseif kind == "accounts" then
        data.accounts[name] = (data.accounts[name] or 0) + amount
    elseif kind == "weapon" then
        name = string.upper(name)
        local list = data.weapons[name] or {}
        for _ = 1, amount do
            list[#list + 1] = { ammo = extra and extra.ammo or 0, tint = extra and extra.tint or 0, components = copyList(extra and extra.components) }
        end
        data.weapons[name] = list
    else
        return false
    end
    self:markDirty(id)
    self:changed(id, kind, name)
    self:ledger(id, kind, name, amount, held(data, kind, name))
    return true
end

function Store:remove(id, kind, name, amount)
    local data = self:load(id)
    if not data then
        return false
    end
    if kind == "items" or kind == "accounts" then
        local bag = data[kind]
        local have = bag[name] or 0
        if have < amount then
            return false
        end
        bag[name] = have > amount and have - amount or nil
    elseif kind == "weapon" then
        name = string.upper(name)
        local list = data.weapons[name]
        if not list or #list < amount then
            return false
        end
        for _ = 1, amount do
            list[#list] = nil
        end
        if #list == 0 then
            data.weapons[name] = nil
        end
    else
        return false
    end
    self:markDirty(id)
    self:changed(id, kind, name)
    self:ledger(id, kind, name, -amount, held(data, kind, name))
    return true
end

function Store:fits(id, name, amount, rules)
    local data = self:load(id)
    return data ~= nil and fits(self, data, rules, name, amount)
end

local function askLocked(playerId)
    return exports.raven_inventory:isLocked(playerId)
end

function RavenStorage.locked(playerId)
    if not playerId then
        return false
    end
    local ok, locked, notice = pcall(askLocked, playerId)
    if ok and locked == true then
        return true, notice
    end
    return false
end

RavenStorage.MOVE_FIELDS = {
    "source", "identifier", "job", "isAdmin", "getName", "getInventoryItem", "removeInventoryItem", "addInventoryItem",
    "canCarryItem", "getAccount", "removeAccountMoney", "addAccountMoney", "getWeapon", "removeWeapon",
    "hasWeapon", "addWeapon", "setWeaponTint", "addWeaponComponent", "flushInventory",
}

local function move(self, xPlayer, id, act, kind, name, amount, rules, reason)
    local locked, notice = RavenStorage.locked(xPlayer.source)
    if locked then
        return false, notice
    end
    if act ~= "put" and act ~= "take" then
        return false
    end
    if kind ~= "items" and kind ~= "accounts" and kind ~= "weapon" then
        return false
    end
    if not RavenStorage.validName(name) then
        return false
    end
    local pick
    if kind == "weapon" then
        name = string.upper(name)
        if type(amount) == "table" then
            pick = { slot = RavenStorage.toAmount(amount.slot), ammo = tonumber(amount.ammo) }
        end
        amount = 1
    else
        amount = RavenStorage.toAmount(amount)
        if not amount then
            return false
        end
    end
    if not RavenStorage.allowed(rules, kind, name) then
        return false, "not_allowed"
    end
    if (act == "put" and rules.canPut == false) or (act == "take" and rules.canTake == false) then
        return false, "not_allowed"
    end
    if act == "put" and kind ~= "accounts" and not rules.admin and not RavenStorage.storable(kind, name, rules.personal) then
        return false, "bound"
    end

    local data = self:load(id)
    if not data then
        return false
    end
    reason = reason or "Storage"
    pcall(exports.raven_core.ledgerContext, exports.raven_core, { place = ("%s:%s"):format(self.tbl, id), reason = act })

    if kind == "items" then
        if not ESX.Items[name] then
            return false
        end
        if act == "put" then
            local owned = xPlayer.getInventoryItem(name)
            if not owned or owned.count < amount then
                return false
            end
            if not fits(self, data, rules, name, amount) then
                return false, "storage_full"
            end
            xPlayer.removeInventoryItem(name, amount)
            data.items[name] = (data.items[name] or 0) + amount
        else
            local have = data.items[name] or 0
            if have < amount then
                return false
            end
            if not xPlayer.canCarryItem(name, amount) then
                return false, "player_full"
            end
            data.items[name] = have > amount and have - amount or nil
            if not xPlayer.addInventoryItem(name, amount) then
                data.items[name] = have
                return false, "player_full"
            end
        end
        if xPlayer.flushInventory then
            xPlayer.flushInventory()
        end
    elseif kind == "accounts" then
        if act == "put" then
            local acc = xPlayer.getAccount(name)
            if not acc or acc.money < amount then
                return false
            end
            if xPlayer.removeAccountMoney(name, amount, reason) == false then
                return false
            end
            data.accounts[name] = (data.accounts[name] or 0) + amount
        else
            local have = data.accounts[name] or 0
            if have < amount or not xPlayer.getAccount(name) then
                return false
            end
            data.accounts[name] = have > amount and have - amount or nil
            if xPlayer.addAccountMoney(name, amount, reason) == false then
                data.accounts[name] = have
                return false
            end
        end
    else
        if act == "put" then
            local _, weapon = xPlayer.getWeapon(name)
            if not weapon then
                return false
            end
            local list = data.weapons[name] or {}
            if rules.slots and rules.slots > 0 and #list == 0 and self:slotsUsed(data) >= rules.slots then
                return false, "storage_full"
            end
            if rules.mode ~= "weight" and rules.capacity and rules.capacity > 0 and self:used(data, rules.mode) + 1 > rules.capacity then
                return false, "storage_full"
            end
            list[#list + 1] = { ammo = weapon.ammo or 0, tint = weapon.tintIndex or 0, components = copyList(weapon.components) }
            data.weapons[name] = list
            xPlayer.removeWeapon(name)
            amount = weapon.ammo or 0
        else
            local list = data.weapons[name]
            if not list or #list == 0 then
                return false
            end
            local at = #list
            if pick then
                at = nil
                local s = pick.slot and list[pick.slot]
                if s and (pick.ammo == nil or (s.ammo or 0) == pick.ammo) then
                    at = pick.slot
                elseif pick.ammo then
                    for i = 1, #list do
                        if (list[i].ammo or 0) == pick.ammo then
                            at = i
                            break
                        end
                    end
                end
                if not at then
                    return false
                end
            end
            if xPlayer.hasWeapon(name) then
                return false, "has_weapon"
            end
            local w = table.remove(list, at)
            if #list == 0 then
                data.weapons[name] = nil
            end
            xPlayer.addWeapon(name, w.ammo or 0)
            if w.tint and w.tint > 0 then
                xPlayer.setWeaponTint(name, w.tint)
            end
            for i = 1, #(w.components or {}) do
                xPlayer.addWeaponComponent(name, w.components[i])
            end
            amount = w.ammo or 0
        end
    end

    data.touched = GetGameTimer()
    self:markDirty(id)
    self:changed(id, kind, name)
    return true, nil, amount
end

function Store:move(xPlayer, id, ...)
    local ok, done, why, amount = pcall(move, self, xPlayer, id, ...)
    pcall(exports.raven_core.ledgerContext, exports.raven_core, {})
    if not ok then
        self:changed(id)
        error(done, 0)
    end
    return done, why, amount
end

function Store:capacityText(id, rules)
    if not rules.capacity or rules.capacity <= 0 then
        return nil
    end
    local data = self:load(id)
    if not data then
        return nil
    end
    local used = self:used(data, rules.mode)
    if rules.mode == "weight" then
        return ("%.1f / %.1f"):format(used, rules.capacity)
    end
    return ("%d / %d"):format(math.floor(used), math.floor(rules.capacity))
end

function Store:wipe(id)
    local data = self:load(id)
    if not data then
        return false
    end
    for name, count in pairs(data.items) do
        self:ledger(id, "items", name, -count, 0)
    end
    for name, money in pairs(data.accounts) do
        self:ledger(id, "accounts", name, -money, 0)
    end
    for name, list in pairs(data.weapons) do
        self:ledger(id, "weapon", name, -#list, 0)
    end
    data.items, data.accounts, data.weapons = {}, {}, {}
    self:markDirty(id)
    self:changed(id)
end

local PURGE_PAGE <const> = 500

local function likeKey(name)
    return '%"' .. name:gsub("[\\%%_]", "\\%0") .. '"%'
end

function Store:purge(kind, name, dry, touched)
    if (kind ~= "items" and kind ~= "weapon") or type(name) ~= "string" or #name > MAX_NAME or not name:match("^[%w_%-%.]+$") then
        return nil
    end
    if kind == "weapon" then
        name = string.upper(name)
    end
    if not dry then
        self:flush()
    end

    local ids, seen = {}, {}
    for id, data in pairs(self.cache) do
        if held(data, kind, name) > 0 then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end

    local sql = ("SELECT `%s` AS `id` FROM `%s` WHERE `%s` > ? AND `%s` LIKE ? ORDER BY `%s` LIMIT %d")
        :format(self.key, self.tbl, self.key, kind == "weapon" and "weapons" or "items", self.key, PURGE_PAGE)
    local last, pattern = "", likeKey(name)
    while true do
        local ok, rows = pcall(MySQL.query.await, sql, { last, pattern })
        if not ok then
            print(("^1[%s] purge scan failed: %s^7"):format(GetCurrentResourceName(), tostring(rows)))
            return nil
        end
        rows = rows or {}
        for _, row in ipairs(rows) do
            last = row.id
            if not seen[row.id] then
                seen[row.id] = true
                ids[#ids + 1] = row.id
            end
        end
        if #rows < PURGE_PAGE then
            break
        end
        Wait(0)
    end

    local stores, total = 0, 0
    for first = 1, #ids, BATCH do
        local batch = { table.unpack(ids, first, math.min(first + BATCH - 1, #ids)) }
        local loaded = self:loadMany(batch)
        for _, id in ipairs(batch) do
            local data = loaded[id]
            local n = data and held(data, kind, name) or 0
            if n > 0 then
                stores, total = stores + 1, total + n
                if not dry then
                    if kind == "weapon" then
                        data.weapons[name] = nil
                    else
                        data.items[name] = nil
                    end
                    data.touched = GetGameTimer()
                    self:markDirty(id)
                    self:changed(id, kind, name)
                    self:ledger(id, kind, name, -n, 0)
                    if touched then
                        touched(id)
                    end
                end
            end
        end
        Wait(0)
    end

    if not dry and stores > 0 then
        self:flush()
    end
    return { stores = stores, total = total }
end

function Store:rename(oldId, newId)
    self:flush()
    local data = self:load(oldId)
    self.cache[oldId] = nil
    self.cache[newId] = nil
    self.changes[oldId] = nil
    self.changes[newId] = nil
    self:changed(oldId)
    self:changed(newId)
    local changed = MySQL.update.await(("UPDATE `%s` SET `%s` = ? WHERE `%s` = ?"):format(self.tbl, self.key, self.key), { newId, oldId })
    if data and changed and changed > 0 then
        for kind, list in pairs({ items = data.items, accounts = data.accounts, weapon = data.weapons }) do
            for name, value in pairs(list) do
                local count = kind == "weapon" and #value or value
                if count > 0 then
                    self:ledger(oldId, kind, name, -count, 0)
                    self:ledger(newId, kind, name, count, count)
                end
            end
        end
    end
    return changed
end
