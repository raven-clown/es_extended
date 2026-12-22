assert(RavenStorageRules, "load @raven_lib/shared/domain/storage.lua before @raven_lib/storage.lua")
assert(RavenStorageAdapter, "load @raven_lib/adapters/storage.lua (or define RavenStorageAdapter) before @raven_lib/storage.lua")

local Rules = RavenStorageRules
local Adapter = RavenStorageAdapter

local ADAPTER_NEEDS <const> = {
    core = { "item", "weaponLabel", "accountLabel", "allowed", "locked", "log" },
    player = { "id", "count", "canCarry", "removeItem", "addItem", "flush", "money", "removeMoney", "addMoney", "weapon", "hasWeapon", "removeWeapon", "giveWeapon" },
}

assert(type(Adapter.fields) == "table", "storage adapter fields must list the player fields a move needs")
for label, names in pairs(ADAPTER_NEEDS) do
    for i = 1, #names do
        assert(type(Adapter[label]) == "table" and type(Adapter[label][names[i]]) == "function",
            ("storage adapter %s.%s must be a function"):format(label, names[i]))
    end
end

RavenStorage = {}

local function failed(text, ...)
    if Console then
        return Console.error("storage", text, ...)
    end
    print(("^1[%s] %s^7"):format(GetCurrentResourceName(), text:format(...)))
end

RavenStorage.MOVE_FIELDS = Adapter.fields

local BATCH <const> = 100
local PURGE_PAGE <const> = 500
local DB_NEEDS <const> = { "ready", "prepare", "fetch", "fetchMany", "save", "delete", "find", "rename" }
local LEDGER_NEEDS <const> = { "holder", "context" }

RavenStorage.toAmount = Rules.toAmount
RavenStorage.validName = Rules.validName
RavenStorage.rule = Rules.rule
RavenStorage.rules = Rules.rules
RavenStorage.allowed = Rules.allowed
RavenStorage.block = Rules.block

function RavenStorage.item(name)
    return Adapter.core.item(name)
end

local function weightOf(name)
    local item = Adapter.core.item(name)
    return item and item.weight or 0
end

local function itemLabel(name)
    local item = Adapter.core.item(name)
    return item and item.label
end

local function decode(raw)
    if type(raw) ~= "string" or raw == "" then
        return {}
    end
    local ok, value = pcall(json.decode, raw)
    return ok and type(value) == "table" and value or {}
end

local function fromRow(row)
    return Rules.fromRows(decode(row and row.items), decode(row and row.accounts), decode(row and row.weapons))
end

local buckets = {}

function RavenStorage.limited(playerId, key, burst, refill)
    local id = playerId .. ":" .. key
    local bucket, limited = Rules.spend(buckets[id], GetGameTimer(), burst, refill)
    buckets[id] = bucket
    return limited
end

AddEventHandler("playerDropped", function()
    local prefix = source .. ":"
    for id in pairs(buckets) do
        if id:sub(1, #prefix) == prefix then
            buckets[id] = nil
        end
    end
end)

function RavenStorage.storable(kind, name, personal)
    local ok, allowed = pcall(Adapter.core.allowed, kind == "weapon" and "weapon" or "item", name, "store", personal == true)
    return not ok or allowed ~= false
end

function RavenStorage.log(name, title, message)
    pcall(Adapter.core.log, name, title, message)
end

function RavenStorage.locked(playerId)
    if not playerId then
        return false
    end
    local ok, locked, notice = pcall(Adapter.core.locked, playerId)
    if ok and locked == true then
        return true, notice
    end
    return false
end

local function part(given, default, needs, label)
    local out = {}
    for i = 1, #needs do
        local name = needs[i]
        local fn = given and given[name]
        if fn == nil then
            fn = default and default[name]
        end
        if type(fn) ~= "function" then
            error(("storage adapter %s.%s must be a function"):format(label, name), 3)
        end
        out[name] = fn
    end
    return out
end

local Store = {}
Store.__index = Store

---@param opts table { table, key, keySize?, event?, idle?, dropEmpty?, flushInterval?, adapter? = { db?, ledger? } }
function RavenStorage.new(opts)
    assert(type(opts.table) == "string" and opts.table:match("^[%w_]+$"), "storage table name must be alphanumeric")
    assert(type(opts.key) == "string" and opts.key:match("^[%w_]+$"), "storage key column must be alphanumeric")

    local given = opts.adapter or {}
    local adapter = {
        db = part(given.db, Adapter.db, DB_NEEDS, "db"),
        ledger = part(given.ledger, Adapter.ledger, LEDGER_NEEDS, "ledger"),
    }

    local self = setmetatable({
        tbl = opts.table,
        key = opts.key,
        event = opts.event,
        idle = opts.idle or 600000,
        dropEmpty = opts.dropEmpty == true,
        adapter = adapter,
        cache = {},
        dirty = {},
        viewers = {},
        pending = {},
        changes = {},
    }, Store)

    local interval = opts.flushInterval or 5000
    local keySize = opts.keySize or 100

    adapter.db.ready(function()
        local ok, err = pcall(self.adapter.db.prepare, self.tbl, self.key, keySize)
        if not ok then
            failed("could not prepare the table %s: %s", tostring(self.tbl), tostring(err))
        end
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

    local ok, row = pcall(self.adapter.db.fetch, self.tbl, self.key, id)

    if not ok then
        self.pending[id] = nil
        p:resolve(nil)
        failed("could not load %s: %s", id, tostring(row))
        return nil
    end

    data = self.cache[id]
    if not data then
        data = fromRow(row)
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

    for first = 1, #missing, BATCH do
        local batch = { table.unpack(missing, first, math.min(first + BATCH - 1, #missing)) }
        local ok, rows = pcall(self.adapter.db.fetchMany, self.tbl, self.key, batch)
        if not ok then
            failed("could not load %d storages: %s", #batch, tostring(rows))
            break
        end
        local found = {}
        for _, row in ipairs(rows or {}) do
            found[row.id] = row
        end
        local now = GetGameTimer()
        for _, id in ipairs(batch) do
            if not self.cache[id] then
                local data = fromRow(found[id])
                data.touched = now
                self.cache[id] = data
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

function Store:flush()
    if next(self.dirty) == nil then
        return 0
    end

    local rows, drops = {}, {}
    for id in pairs(self.dirty) do
        local data = self.cache[id]
        if data then
            if self.dropEmpty and Rules.isEmpty(data) then
                drops[#drops + 1] = id
            else
                rows[#rows + 1] = { id, json.encode(data.items), json.encode(data.accounts), json.encode(data.weapons) }
            end
        end
    end
    self.dirty = {}

    local db = self.adapter.db
    local startTime = GetGameTimer()

    for i = 1, #rows, BATCH do
        local last = math.min(i + BATCH - 1, #rows)
        local ok, err = pcall(db.save, self.tbl, self.key, { table.unpack(rows, i, last) })
        if not ok then
            failed("%d of them could not be saved, they are tried again: %s", last - i + 1, tostring(err))
            for j = i, last do
                self.dirty[rows[j][1]] = true
            end
        end
    end

    for i = 1, #drops, BATCH do
        local last = math.min(i + BATCH - 1, #drops)
        local ok, err = pcall(db.delete, self.tbl, self.key, { table.unpack(drops, i, last) })
        if not ok then
            failed("%d empty ones could not be removed, they are tried again: %s", last - i + 1, tostring(err))
            for j = i, last do
                self.dirty[drops[j]] = true
            end
        end
    end

    if Console and #rows + #drops > 0 then
        Console.info("storage", "%d saved in %s", #rows + #drops, Console.time(GetGameTimer() - startTime, "saveall"))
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
    return Rules.used(data, mode, weightOf)
end

function Store:slotsUsed(data)
    return Rules.slotsUsed(data)
end

function Store:snapshot(id)
    local data = self:load(id)
    if not data then
        return { accounts = {}, inventory = {}, loadout = {} }
    end
    return Rules.snapshot(data, itemLabel, Adapter.core.weaponLabel, Adapter.core.accountLabel)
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

function Store:changed(id, kind, name)
    if not self.viewers[id] then
        return
    end
    local c = self.changes[id]
    if c == true then
        return
    end
    local bucket = kind and Rules.BUCKET[kind]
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

function Store:compact(id)
    local data = self:load(id)
    if not data then
        return { i = {}, a = {}, w = {} }
    end
    return Rules.compact(data)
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
    local payload = data and Rules.delta(data, change) or self:compact(id)
    for playerId in pairs(set) do
        TriggerClientEvent(self.event, playerId, id, payload, ...)
    end
end

function Store:ledger(id, kind, name, delta, after)
    pcall(self.adapter.ledger.holder, {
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
            list[#list + 1] = Rules.storedWeapon(extra)
        end
        data.weapons[name] = list
    else
        return false
    end
    self:markDirty(id)
    self:changed(id, kind, name)
    self:ledger(id, kind, name, amount, Rules.held(data, kind, name))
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
    self:ledger(id, kind, name, -amount, Rules.held(data, kind, name))
    return true
end

function Store:fits(id, name, amount, rules)
    local data = self:load(id)
    return data ~= nil and Rules.fits(data, rules, name, amount, weightOf)
end

local function moveItem(player, data, act, name, amount, rules)
    local P = Adapter.player
    if not Adapter.core.item(name) then
        return false
    end
    if act == "put" then
        local owned = P.count(player, name)
        if not owned or owned < amount then
            return false
        end
        if not Rules.fits(data, rules, name, amount, weightOf) then
            return false, "storage_full"
        end
        P.removeItem(player, name, amount)
        data.items[name] = (data.items[name] or 0) + amount
    else
        local have = data.items[name] or 0
        if have < amount then
            return false
        end
        if not P.canCarry(player, name, amount) then
            return false, "player_full"
        end
        data.items[name] = have > amount and have - amount or nil
        if not P.addItem(player, name, amount) then
            data.items[name] = have
            return false, "player_full"
        end
    end
    P.flush(player)
    return true, nil, amount
end

local function moveMoney(player, data, act, name, amount, reason)
    local P = Adapter.player
    if act == "put" then
        local money = P.money(player, name)
        if not money or money < amount then
            return false
        end
        if P.removeMoney(player, name, amount, reason) == false then
            return false
        end
        data.accounts[name] = (data.accounts[name] or 0) + amount
    else
        local have = data.accounts[name] or 0
        if have < amount or P.money(player, name) == nil then
            return false
        end
        data.accounts[name] = have > amount and have - amount or nil
        if P.addMoney(player, name, amount, reason) == false then
            data.accounts[name] = have
            return false
        end
    end
    return true, nil, amount
end

local function moveWeapon(player, data, act, name, pick, rules)
    local P = Adapter.player
    if act == "put" then
        local weapon = P.weapon(player, name)
        if not weapon then
            return false
        end
        local list = data.weapons[name] or {}
        if rules.slots and rules.slots > 0 and #list == 0 and Rules.slotsUsed(data) >= rules.slots then
            return false, "storage_full"
        end
        if rules.mode ~= "weight" and rules.capacity and rules.capacity > 0 and Rules.used(data, rules.mode, weightOf) + 1 > rules.capacity then
            return false, "storage_full"
        end
        local stored = Rules.storedWeapon(weapon)
        list[#list + 1] = stored
        data.weapons[name] = list
        P.removeWeapon(player, name)
        return true, nil, stored.ammo
    end
    local list = data.weapons[name]
    if not list or #list == 0 then
        return false
    end
    local at = Rules.pickWeapon(list, pick)
    if not at then
        return false
    end
    if P.hasWeapon(player, name) then
        return false, "has_weapon"
    end
    local w = table.remove(list, at)
    if #list == 0 then
        data.weapons[name] = nil
    end
    P.giveWeapon(player, name, w)
    return true, nil, w.ammo or 0
end

local function move(self, player, id, act, kind, name, amount, rules, reason)
    local locked, notice = RavenStorage.locked(Adapter.player.id(player))
    if locked then
        return false, notice
    end
    local pick
    name, amount, pick = Rules.parseMove(act, kind, name, amount)
    if not name then
        return false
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
    pcall(self.adapter.ledger.context, { place = ("%s:%s"):format(self.tbl, id), reason = act })

    local ok, why, moved
    if kind == "items" then
        ok, why, moved = moveItem(player, data, act, name, amount, rules)
    elseif kind == "accounts" then
        ok, why, moved = moveMoney(player, data, act, name, amount, reason or "Storage")
    else
        ok, why, moved = moveWeapon(player, data, act, name, pick, rules)
    end
    if not ok then
        return false, why
    end

    data.touched = GetGameTimer()
    self:markDirty(id)
    self:changed(id, kind, name)
    return true, nil, moved
end

function Store:move(player, id, ...)
    local ok, done, why, amount = pcall(move, self, player, id, ...)
    pcall(self.adapter.ledger.context, {})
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
    return Rules.capacityText(self:used(data, rules.mode), rules)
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

function Store:purge(kind, name, dry, touched)
    name = Rules.purgeName(kind, name)
    if not name then
        return nil
    end
    if not dry then
        self:flush()
    end

    local ids, seen = {}, {}
    for id, data in pairs(self.cache) do
        if Rules.held(data, kind, name) > 0 then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end

    local column = kind == "weapon" and "weapons" or "items"
    local last = ""
    while true do
        local ok, rows = pcall(self.adapter.db.find, self.tbl, self.key, column, name, last, PURGE_PAGE)
        if not ok then
            failed("looking for things to remove failed: %s", tostring(rows))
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
            local n = data and Rules.held(data, kind, name) or 0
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
    local changed = self.adapter.db.rename(self.tbl, self.key, oldId, newId)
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
