local sql = {}
local holders, contexts = {}, {}

json = {
    encode = function(t)
        local keys = {}
        for k in pairs(t) do keys[#keys + 1] = k end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do parts[#parts + 1] = ('"%s":%s'):format(k, type(t[k]) == "table" and "[]" or tostring(t[k])) end
        return "{" .. table.concat(parts, ",") .. "}"
    end,
    decode = function(s)
        if s == '{"bread":2}' then return { bread = 2 } end
        if s == '{"money":7}' then return { money = 7 } end
        return {}
    end,
}
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_admin" end
function CreateThread() end
function AddEventHandler() end
function Wait() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }

local function log(kind, query, params)
    sql[#sql + 1] = { kind = kind, sql = query, params = params }
end

MySQL = {
    ready = function(cb) cb() end,
    query = {
        await = function(query, params)
            log("query", query, params)
            if query:find("IN (", 1, true) then
                return { { id = params[1], items = '{"bread":2}', accounts = '{"money":7}', weapons = nil } }
            end
            return {}
        end,
    },
    single = {
        await = function(query, params)
            log("single", query, params)
            return { items = '{"bread":2}', accounts = '{"money":7}', weapons = nil }
        end,
    },
    update = { await = function(query, params) log("update", query, params) return 1 end },
}
ESX = { Items = { bread = { name = "bread", label = "Bread", weight = 1 } }, GetConfig = function() return {} end, DiscordLog = function() end }
exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function(_, entry) holders[#holders + 1] = entry end,
        ledgerContext = function(_, ctx) contexts[#contexts + 1] = ctx end,
        itemAllowed = function() return true end,
    },
    raven_inventory = { isLocked = function() return false end },
}

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local function reset()
    sql, holders, contexts = {}, {}, {}
end

local function find(pattern)
    for _, s in ipairs(sql) do
        if s.sql:find(pattern, 1, true) then
            return s
        end
    end
end

test("the_default_adapter_creates_the_same_table_as_before", function()
    reset()
    RavenStorage.new({ table = "raven_trunk", key = "plate", keySize = 12 })
    eq(sql[1].sql, "CREATE TABLE IF NOT EXISTS `raven_trunk` (`plate` VARCHAR(12) NOT NULL, `items` LONGTEXT NULL, `accounts` LONGTEXT NULL, `weapons` LONGTEXT NULL, PRIMARY KEY (`plate`)) ENGINE=InnoDB")
    eq(sql[2].sql, "ALTER TABLE `raven_trunk` ADD COLUMN IF NOT EXISTS `weapons` LONGTEXT NULL")
    eq(#sql, 2)
end)

test("the_default_key_size_is_100", function()
    reset()
    RavenStorage.new({ table = "raven_vault", key = "id" })
    eq(sql[1].sql:find("`id` VARCHAR(100) NOT NULL", 1, true) ~= nil, true)
end)

test("the_default_adapter_reads_one_storage_with_the_same_query", function()
    reset()
    local store = RavenStorage.new({ table = "raven_vault", key = "id" })
    reset()
    local data = store:load("V1")
    eq(sql[1].kind, "single")
    eq(sql[1].sql, "SELECT `items`, `accounts`, `weapons` FROM `raven_vault` WHERE `id` = ? LIMIT 1")
    eq(sql[1].params, { "V1" })
    eq(data.items, { bread = 2 })
    eq(data.accounts, { money = 7 })
    eq(data.weapons, {})
end)

test("the_default_adapter_reads_many_storages_with_the_same_query", function()
    reset()
    local store = RavenStorage.new({ table = "raven_trunk", key = "plate" })
    reset()
    local out = store:loadMany({ "AAA 111", "BBB 222" })
    eq(sql[1].sql, "SELECT `plate` AS `id`, `items`, `accounts`, `weapons` FROM `raven_trunk` WHERE `plate` IN (?,?)")
    eq(sql[1].params, { "AAA 111", "BBB 222" })
    eq(out["AAA 111"].items, { bread = 2 })
    eq(out["BBB 222"].items, {})
end)

test("the_default_adapter_saves_in_one_batched_upsert", function()
    reset()
    local store = RavenStorage.new({ table = "raven_vault", key = "id" })
    store.cache.A = { items = { bread = 1 }, accounts = {}, weapons = {}, touched = 1 }
    store.cache.B = { items = {}, accounts = { money = 5 }, weapons = {}, touched = 1 }
    store.dirty = { A = true, B = true }
    reset()
    eq(store:flush(), 2)
    eq(#sql, 1)
    eq(sql[1].sql, "INSERT INTO `raven_vault` (`id`, `items`, `accounts`, `weapons`) VALUES (?, ?, ?, ?), (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `items` = VALUES(`items`), `accounts` = VALUES(`accounts`), `weapons` = VALUES(`weapons`)")
    eq(#sql[1].params, 8)
    local byId = { [sql[1].params[1]] = sql[1].params[2], [sql[1].params[5]] = sql[1].params[6] }
    eq(byId.A, '{"bread":1}')
    eq(byId.B, "{}")
end)

test("the_default_adapter_deletes_empty_storages_when_asked", function()
    reset()
    local store = RavenStorage.new({ table = "raven_trunk", key = "plate", dropEmpty = true })
    store.cache.E = { items = {}, accounts = {}, weapons = {}, touched = 1 }
    store.dirty = { E = true }
    reset()
    store:flush()
    eq(sql[1].sql, "DELETE FROM `raven_trunk` WHERE `plate` IN (?)")
    eq(sql[1].params, { "E" })
end)

test("the_default_adapter_scans_and_renames_with_the_same_queries", function()
    reset()
    local store = RavenStorage.new({ table = "raven_trunk", key = "plate" })
    reset()
    store:purge("items", "gold_bar", true)
    eq(sql[1].sql, "SELECT `plate` AS `id` FROM `raven_trunk` WHERE `plate` > ? AND `items` LIKE ? ORDER BY `plate` LIMIT 500")
    eq(sql[1].params, { "", '%"gold\\_bar"%' })
    reset()
    store:rename("OLD 1", "NEW 1")
    eq(find("UPDATE").sql, "UPDATE `raven_trunk` SET `plate` = ? WHERE `plate` = ?")
    eq(find("UPDATE").params, { "NEW 1", "OLD 1" })
end)

test("the_default_ledger_goes_to_the_core", function()
    reset()
    local store = RavenStorage.new({ table = "raven_vault", key = "id" })
    store.cache.L = { items = {}, accounts = {}, weapons = {}, touched = 1 }
    store:add("L", "items", "bread", 3)
    eq(holders[1], { holder = "raven_vault:L", origin = "raven_admin", kind = "items", name = "bread", delta = 3, after = 3 })
end)

local function fakeDb(calls)
    return {
        ready = function(cb) calls[#calls + 1] = "ready" cb() end,
        prepare = function(tbl, key, size) calls[#calls + 1] = ("prepare %s %s %d"):format(tbl, key, size) end,
        fetch = function(tbl, key, id) calls[#calls + 1] = ("fetch %s %s %s"):format(tbl, key, id) return { items = '{"bread":2}' } end,
        fetchMany = function(tbl, key, ids) calls[#calls + 1] = ("fetchMany %s %d"):format(tbl, #ids) return {} end,
        save = function(tbl, key, rows) calls[#calls + 1] = ("save %s %d"):format(tbl, #rows) return 1 end,
        delete = function(tbl, key, ids) calls[#calls + 1] = ("delete %s %d"):format(tbl, #ids) return 1 end,
        find = function() calls[#calls + 1] = "find" return {} end,
        rename = function(tbl, key, old, new) calls[#calls + 1] = ("rename %s %s"):format(old, new) return 1 end,
    }
end

test("an_injected_db_replaces_every_query_and_mysql_is_never_called", function()
    reset()
    local calls = {}
    local store = RavenStorage.new({ table = "my_stash", key = "id", adapter = { db = fakeDb(calls) } })
    store:load("S1")
    store.dirty.S1 = true
    store:flush()
    store:loadMany({ "S2" })
    store:purge("items", "bread", true)
    store:rename("S1", "S3")
    eq(calls, { "ready", "prepare my_stash id 100", "fetch my_stash id S1", "save my_stash 1", "fetchMany my_stash 1", "find", "rename S1 S3" })
    eq(#sql, 0)
end)

local function slowStore(calls)
    local db = fakeDb({})
    db.save = function(_, _, rows) calls[#calls + 1] = "save " .. #rows coroutine.yield() return #rows end
    db.delete = function(_, _, ids) calls[#calls + 1] = "delete " .. #ids coroutine.yield() return #ids end
    db.rename = function(_, _, old, new) calls[#calls + 1] = "rename " .. old .. " " .. new coroutine.yield() return 1 end
    local store = RavenStorage.new({ table = "my_stash", key = "id", dropEmpty = true, adapter = { db = db } })
    for i = 1, 250 do
        store.cache["F" .. i] = { items = { bread = 1 }, accounts = {}, weapons = {}, touched = 1 }
        store.dirty["F" .. i] = true
    end
    store.cache.EMPTY = { items = {}, accounts = {}, weapons = {}, touched = 1 }
    store.dirty.EMPTY = true
    return store
end

local function sentIn(calls)
    local rows, drops = 0, 0
    for _, line in ipairs(calls) do
        rows = rows + (tonumber(line:match("^save (%d+)")) or 0)
        drops = drops + (tonumber(line:match("^delete (%d+)")) or 0)
    end
    return { rows, drops }
end

test("a_resource_that_stops_sends_everything_before_the_first_answer", function()
    local calls, before = {}, Citizen
    Citizen = { Await = before.Await, CreateThreadNow = function(fn) coroutine.wrap(fn)() end }
    local store = slowStore(calls)
    coroutine.wrap(function() store:flush() end)()
    local early = sentIn(calls)
    coroutine.wrap(function() store:flush(true) end)()
    Citizen = before
    eq(early[1] + early[2] < 251, true)
    eq(sentIn(calls), { 250, 1 })
end)

test("nobody_reads_the_old_name_while_a_storage_is_renamed", function()
    local calls = {}
    local store = slowStore(calls)
    store.dirty = {}
    local renaming = coroutine.create(function() store:rename("F1", "N1") end)
    assert(coroutine.resume(renaming))
    eq(calls[#calls], "rename F1 N1")
    eq({ store.pending.F1 ~= nil, store.pending.N1 ~= nil, store.cache.F1 }, { true, true, nil })
    assert(coroutine.resume(renaming))
    eq({ store.pending.F1, store.pending.N1, store.cache.F1 }, {})
end)

test("an_injected_db_gets_rows_in_batches_of_100", function()
    local calls = {}
    local store = RavenStorage.new({ table = "my_stash", key = "id", adapter = { db = fakeDb(calls) } })
    for i = 1, 250 do
        store.cache["S" .. i] = { items = { bread = 1 }, accounts = {}, weapons = {}, touched = 1 }
        store.dirty["S" .. i] = true
    end
    calls = {}
    store.adapter.db.save = function(_, _, rows) calls[#calls + 1] = #rows return 1 end
    eq(store:flush(), 250)
    eq(calls, { 100, 100, 50 })
end)

test("a_failed_save_keeps_the_rows_dirty", function()
    local store = RavenStorage.new({ table = "my_stash", key = "id", adapter = { db = { save = function() error("down") end } } })
    store.cache.F = { items = { bread = 1 }, accounts = {}, weapons = {}, touched = 1 }
    store.dirty.F = true
    store:flush()
    eq(store.dirty.F, true)
end)

test("a_partial_db_keeps_the_defaults_for_the_rest", function()
    reset()
    local fetched = {}
    local store = RavenStorage.new({ table = "my_stash", key = "id", adapter = { db = { fetch = function(_, _, id) fetched[#fetched + 1] = id return nil end } } })
    eq(sql[1].sql:find("CREATE TABLE IF NOT EXISTS `my_stash`", 1, true) ~= nil, true)
    reset()
    store:load("P1")
    eq(fetched, { "P1" })
    eq(#sql, 0)
    store.dirty.P1 = true
    store:flush()
    eq(sql[1].sql:find("INSERT INTO `my_stash`", 1, true) ~= nil, true)
end)

test("an_injected_db_does_not_change_other_stores", function()
    reset()
    RavenStorage.new({ table = "my_stash", key = "id", adapter = { db = { fetch = function() return nil end } } })
    local plain = RavenStorage.new({ table = "raven_vault", key = "id" })
    reset()
    plain:load("X1")
    eq(sql[1].kind, "single")
end)

test("an_injected_ledger_gets_every_entry_and_the_place", function()
    reset()
    local entries, places = {}, {}
    local store = RavenStorage.new({
        table = "my_stash",
        key = "id",
        adapter = { ledger = { holder = function(e) entries[#entries + 1] = e end, context = function(c) places[#places + 1] = c.place or "none" end } },
    })
    store.cache.G = { items = { bread = 4 }, accounts = {}, weapons = {}, touched = 1 }
    local xp = {
        source = 2,
        getInventoryItem = function() return { count = 0 } end,
        canCarryItem = function() return true end,
        addInventoryItem = function() return true end,
    }
    eq(store:move(xp, "G", "take", "items", "bread", 1, RavenStorage.rules({})), true)
    store:remove("G", "items", "bread", 1)
    eq(places, { "my_stash:G", "none" })
    eq(#entries, 1)
    eq(entries[1].holder, "my_stash:G")
    eq(entries[1].after, 2)
    eq(#holders, 0)
    eq(#contexts, 0)
end)

test("a_failing_ledger_never_breaks_a_change", function()
    local store = RavenStorage.new({ table = "my_stash", key = "id", adapter = { ledger = { holder = function() error("ledger down") end } } })
    store.cache.H = { items = {}, accounts = {}, weapons = {}, touched = 1 }
    eq(store:add("H", "items", "bread", 1), true)
    eq(store.cache.H.items.bread, 1)
end)

test("an_adapter_part_that_is_not_a_function_is_refused_at_new", function()
    local ok, err = pcall(RavenStorage.new, { table = "my_stash", key = "id", adapter = { db = { fetch = "nope" } } })
    eq(ok, false)
    eq(tostring(err):find("db.fetch", 1, true) ~= nil, true)
end)

test("move_fields_come_from_the_adapter", function()
    eq(RavenStorage.MOVE_FIELDS, RavenStorageAdapter.fields)
    local has = {}
    for _, f in ipairs(RavenStorage.MOVE_FIELDS) do has[f] = true end
    eq(has.source and has.flushInventory and has.addWeaponComponent, true)
end)
