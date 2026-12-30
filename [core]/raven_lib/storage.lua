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

--@ A rule for an item holds for all its pieces when it has a number of uses
function RavenStorage.allowed(rules, kind, name)
    local item = kind == "items" and Adapter.core.item(name)
    return Rules.allowed(rules, kind, name, item and item.base or nil)
end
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

---@param actor number|string|nil who did it, a server id or an identifier
---@param extra { target: number|string|nil, refs: string[]|nil, data: table|nil, discord: boolean|nil }|nil
function RavenStorage.log(name, title, message, actor, extra)
    pcall(Adapter.core.log, name, title, message, actor, extra)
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
        dropping = {},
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
            self:flush(true)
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

--@ What is taken here is sent at once, the rest stays marked: a resource that stops can still send that
local function takeBatch(self, ids, first, empties)
    local out = {}
    local i = first
    while ids[i] and #out < BATCH do
        local id = ids[i]
        local data = self.dirty[id] and self.cache[id]
        local empty = data and (self.dropEmpty or self.dropping[id]) and Rules.isEmpty(data) or false
        if not data then
            self.dirty[id] = nil
        elseif empty == empties then
            self.dirty[id] = nil
            if empties then
                out[#out + 1] = id
            else
                self.dropping[id] = nil
                out[#out + 1] = { id, json.encode(data.items), json.encode(data.accounts), json.encode(data.weapons) }
            end
        end
        i = i + 1
    end
    return out, i
end

--@ stopping sends everything at once: after the first answer nothing of this resource runs anymore
---@return integer sent
function Store:flush(stopping)
    if not stopping then
        while self.flushing do
            Wait(0)
        end
    end
    if next(self.dirty) == nil then
        return 0
    end
    self.flushing = true

    local db = self.adapter.db
    local startTime = GetGameTimer()
    local run = stopping and Citizen.CreateThreadNow or function(send)
        send()
    end
    local count, again, ids = 0, {}, {}
    for id in pairs(self.dirty) do
        ids[#ids + 1] = id
    end

    local fine, problem = pcall(function()
        local first = 1
        while ids[first] do
            local rows
            rows, first = takeBatch(self, ids, first, false)
            count = count + #rows
            if #rows > 0 then
                run(function()
                    local ok, err = pcall(db.save, self.tbl, self.key, rows)
                    if not ok then
                        failed("%d of them could not be saved, they are tried again: %s", #rows, tostring(err))
                        for _, row in ipairs(rows) do
                            again[#again + 1] = row[1]
                        end
                    end
                end)
            end
        end
        first = 1
        while ids[first] do
            local drops
            drops, first = takeBatch(self, ids, first, true)
            count = count + #drops
            if #drops > 0 then
                run(function()
                    local ok, err = pcall(db.delete, self.tbl, self.key, drops)
                    if not ok then
                        failed("%d empty ones could not be removed, they are tried again: %s", #drops, tostring(err))
                    end
                    for _, id in ipairs(drops) do
                        if ok then
                            self.dropping[id] = nil
                        else
                            again[#again + 1] = id
                        end
                    end
                end)
            end
        end
    end)

    for _, id in ipairs(again) do
        self.dirty[id] = true
    end
    self.flushing = false
    if not fine then
        error(problem, 0)
    end

    if Console and count > 0 then
        Console.info("storage", "%d saved in %s", count, Console.time(GetGameTimer() - startTime, "saveall"))
    end

    return count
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

function Store:fitsWeapon(id, name, rules)
    local data = self:load(id)
    return data ~= nil and Rules.weaponRefusal(data, rules, string.upper(name), weightOf) == nil
end

--@ Resources that have a text for every reason set rules.exact, the others get the two they know
local function because(rules, why)
    if why == "storage_slots" and not rules.exact then
        return "storage_full"
    end
    if why == "player_limit" and not rules.exact then
        return "player_full"
    end
    return why
end

local function carryRefusal(player, name, amount)
    local item = Adapter.core.item(name)
    local limit = item and tonumber(item.limit)
    if limit and limit >= 0 and (Adapter.player.count(player, item.base or name) or 0) + amount > limit then
        return "player_limit"
    end
    return "player_full"
end

--@ The most of an item the player can still carry, up to want
local function carryMost(player, name, want)
    local P = Adapter.player
    if want < 1 or P.canCarry(player, name, want) then
        return want
    end
    local low, high = 0, want
    while high - low > 1 do
        local middle = (low + high) // 2
        if P.canCarry(player, name, middle) then
            low = middle
        else
            high = middle
        end
    end
    return low
end

local function moveItem(player, data, act, name, amount, rules)
    local P = Adapter.player
    local item = Adapter.core.item(name)
    if not item then
        return false
    end
    if act == "put" then
        --@ The main name of an item with uses does not say which piece it is, a bag only holds the pieces
        if item.main then
            return false
        end
        local owned = P.count(player, name)
        if not owned or owned < amount then
            return false
        end
        if not Rules.fits(data, rules, name, amount, weightOf) then
            return false, because(rules, select(2, Rules.room(data, rules, name, amount, weightOf)) or "storage_full")
        end
        if P.removeItem(player, name, amount) == false then
            return false
        end
        data.items[name] = (data.items[name] or 0) + amount
    else
        local have = data.items[name] or 0
        if have < amount then
            return false
        end
        if not P.canCarry(player, name, amount) then
            return false, because(rules, carryRefusal(player, name, amount))
        end
        data.items[name] = have > amount and have - amount or nil
        if not P.addItem(player, name, amount) then
            data.items[name] = have
            return false, "player_full"
        end
    end
    if not rules.later then
        P.flush(player)
    end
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
        local why = Rules.weaponRefusal(data, rules, name, weightOf)
        if why then
            return false, because(rules, why)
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

local function moveRefusal(act, kind, name, rules)
    if not RavenStorage.allowed(rules, kind, name) then
        return "not_allowed"
    end
    if (act == "put" and rules.canPut == false) or (act == "take" and rules.canTake == false) then
        return "not_allowed"
    end
    if act == "put" and kind ~= "accounts" and not rules.admin and not RavenStorage.storable(kind, name, rules.personal) then
        return "bound"
    end
    return nil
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
    local refusal = moveRefusal(act, kind, name, rules)
    if refusal then
        return false, refusal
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

--@ Moves as much of it as fits. why is also given when only a part of it moved
---@return boolean ok, string|nil why, integer|nil moved
function Store:moveMost(player, id, act, kind, name, amount, rules, reason)
    if kind ~= "items" or not Rules.parseMove(act, kind, name, amount) or moveRefusal(act, kind, name, rules) then
        return self:move(player, id, act, kind, name, amount, rules, reason)
    end
    local data = self:load(id)
    if not data then
        return false
    end
    amount = Rules.toAmount(amount)
    local held = act == "put" and Adapter.player.count(player, name) or act == "take" and data.items[name] or 0
    local want = math.min(amount, held)
    if want < 1 then
        return false
    end
    local most, why
    if act == "put" then
        most, why = Rules.room(data, rules, name, want, weightOf)
    else
        most = carryMost(player, name, want)
        why = most < want and carryRefusal(player, name, want) or nil
    end
    if most < 1 then
        return false, because(rules, why)
    end
    local ok, refusal, moved = self:move(player, id, act, kind, name, most, rules, reason)
    return ok, refusal or because(rules, why), moved
end

--@ Sends the bag after moves with rules.later = true
function RavenStorage.settle(player)
    Adapter.player.flush(player)
end

--@ From one storage straight into another. part = true moves what fits
---@return boolean ok, string|nil why, integer|nil moved
function Store:pass(player, from, to, kind, name, amount, rulesFrom, rulesTo, part)
    local locked, notice = RavenStorage.locked(Adapter.player.id(player))
    if locked then
        return false, notice
    end
    local pick
    name, amount, pick = Rules.parseMove("take", kind, name, amount)
    if not name or from == to then
        return false
    end
    local refusal = moveRefusal("take", kind, name, rulesFrom) or moveRefusal("put", kind, name, rulesTo)
    if refusal then
        return false, refusal
    end
    local source, target = self:load(from), self:load(to)
    if not source or not target then
        return false
    end

    local why
    if kind == "weapon" then
        local list = source.weapons[name]
        local at = list and #list > 0 and Rules.pickWeapon(list, pick)
        if not at then
            return false
        end
        why = Rules.weaponRefusal(target, rulesTo, name, weightOf)
        if why then
            return false, because(rulesTo, why)
        end
        local weapon = table.remove(list, at)
        if #list == 0 then
            source.weapons[name] = nil
        end
        local into = target.weapons[name] or {}
        into[#into + 1] = weapon
        target.weapons[name] = into
    else
        local have = source[kind][name] or 0
        if part then
            amount = math.min(amount, have)
        end
        if have < amount or amount < 1 or kind == "items" and not Adapter.core.item(name) then
            return false
        end
        if kind == "items" then
            local most
            most, why = Rules.room(target, rulesTo, name, amount, weightOf)
            if most < amount and (not part or most < 1) then
                return false, because(rulesTo, why)
            end
            amount = most
        end
        source[kind][name] = have > amount and have - amount or nil
        target[kind][name] = (target[kind][name] or 0) + amount
    end

    local now = GetGameTimer()
    for id, data in pairs({ [from] = source, [to] = target }) do
        data.touched = now
        self:markDirty(id)
        self:changed(id, kind, name)
        self:ledger(id, kind, name, id == from and -amount or amount, Rules.held(data, kind, name))
    end
    return true, because(rulesTo, why), amount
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

    --@ An item with a number of uses goes with all its pieces, whatever is left in them
    local item = kind == "items" and Adapter.core.item(name)
    local pieces = item and item.main or false
    local function held(data)
        local out, total = {}, 0
        for other in pairs(pieces and data.items or { [name] = true }) do
            local piece = other ~= name and Adapter.core.item(other)
            local n = (other == name or piece and piece.base == name) and Rules.held(data, kind, other) or 0
            if n > 0 then
                out[#out + 1] = { name = other, count = n }
                total = total + n
            end
        end
        return total, out
    end

    local ids, seen = {}, {}
    for id, data in pairs(self.cache) do
        if held(data) > 0 then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end

    local column = kind == "weapon" and "weapons" or "items"
    local last = ""
    while true do
        local ok, rows = pcall(self.adapter.db.find, self.tbl, self.key, column, name, last, PURGE_PAGE, pieces)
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
            local n, found = 0, nil
            if data then
                n, found = held(data)
            end
            if n > 0 then
                stores, total = stores + 1, total + n
                if not dry then
                    data.touched = GetGameTimer()
                    self:markDirty(id)
                    for _, one in ipairs(found) do
                        data[Rules.BUCKET[kind]][one.name] = nil
                        self:changed(id, kind, one.name)
                        self:ledger(id, kind, one.name, -one.count, 0)
                    end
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

--@ nil when it could not be read
function Store:isEmpty(id)
    local data = self:load(id)
    if not data then
        return nil
    end
    return Rules.isEmpty(data)
end

--@ Deletes an empty storage. Nobody can be looking at it, and nothing is lost when the row stays behind
---@return boolean gone
function Store:drop(id)
    local data = self:load(id)
    if not data or not Rules.isEmpty(data) then
        return false
    end
    self.cache[id], self.dirty[id], self.changes[id], self.viewers[id] = nil, nil, nil, nil
    local ok, err = pcall(self.adapter.db.delete, self.tbl, self.key, { id })
    if not ok then
        failed("the empty %s could not be removed, it is tried again: %s", id, tostring(err))
        self.cache[id] = self.cache[id] or data
        self.dropping[id], self.dirty[id] = true, true
    end
    return true
end

function Store:rename(oldId, newId)
    self:flush()
    if self.pending[newId] then
        self:load(newId)
    end
    local data = self:load(oldId)
    --@ Changed again while the lines above waited
    for _ = 1, 5 do
        if not self.dirty[oldId] then
            break
        end
        self:flush()
    end
    if self.dirty[oldId] then
        error(("%s could not be saved, it keeps its name"):format(oldId), 0)
    end
    --@ Whoever asks for one of the two meanwhile gets nothing, a copy read now would be saved under the old name later
    local moving = promise.new()
    self.pending[oldId], self.pending[newId] = moving, moving
    self.dirty[newId] = nil
    self.cache[oldId] = nil
    self.cache[newId] = nil
    self.changes[oldId] = nil
    self.changes[newId] = nil
    self:changed(oldId)
    self:changed(newId)
    local ok, changed = pcall(self.adapter.db.rename, self.tbl, self.key, oldId, newId)
    self.pending[oldId], self.pending[newId] = nil, nil
    moving:resolve(nil)
    if not ok then
        error(changed, 0)
    end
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
