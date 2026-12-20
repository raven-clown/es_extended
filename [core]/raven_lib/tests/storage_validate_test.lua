json = { encode = function() return "{}" end, decode = function() return {} end }
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_vault" end
function CreateThread() end
function AddEventHandler() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
}
ESX = { Items = { bread = { name = "bread", label = "Bread", weight = 1 } }, GetConfig = function() return {} end, DiscordLog = function() end }
exports = { raven_core = { getSharedObject = function() return ESX end, ledgerHolder = function() end, ledgerContext = function() end, itemAllowed = function() return true end } }

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")

local default = RavenStorageAdapter

local CORE = { "item", "weaponLabel", "accountLabel", "allowed", "locked", "log" }
local PLAYER = { "id", "count", "canCarry", "removeItem", "addItem", "flush", "money", "removeMoney", "addMoney", "weapon", "hasWeapon", "removeWeapon", "giveWeapon" }

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

local function loadEngine(adapter)
    RavenStorageAdapter, RavenStorage = adapter, nil
    local ok, err = pcall(load_module, "raven_lib/storage.lua")
    local built = RavenStorage
    RavenStorageAdapter = default
    return ok, tostring(err), built
end

local function refused(adapter, what)
    local ok, err, built = loadEngine(adapter)
    eq(ok, false, what)
    eq(err:find(what, 1, true) ~= nil, true, err)
    eq(built, nil, what)
end

test("the_default_adapter_loads", function()
    local ok, err, built = loadEngine(default)
    eq(ok, true, err)
    eq(type(built.new), "function")
end)

test("a_replacement_without_the_item_rule_or_the_lock_is_refused_at_load", function()
    for _, name in ipairs({ "allowed", "locked" }) do
        local adapter = copy(default)
        adapter.core = copy(default.core)
        adapter.core[name] = nil
        refused(adapter, "core." .. name)
    end
end)

test("every_core_and_player_function_is_required", function()
    for part, names in pairs({ core = CORE, player = PLAYER }) do
        for _, name in ipairs(names) do
            local adapter = copy(default)
            adapter[part] = copy(default[part])
            adapter[part][name] = "not a function"
            refused(adapter, part .. "." .. name)
        end
    end
end)

test("a_replacement_without_a_whole_part_or_the_fields_is_refused", function()
    for _, part in ipairs({ "core", "player", "fields" }) do
        local adapter = copy(default)
        adapter[part] = nil
        refused(adapter, part)
    end
end)

test("db_and_ledger_may_come_per_store_instead", function()
    local adapter = copy(default)
    adapter.db, adapter.ledger = nil, nil
    local ok, err, built = loadEngine(adapter)
    eq(ok, true, err)
    local store = built.new({ table = "s", key = "id", adapter = { db = copy(default.db), ledger = copy(default.ledger) } })
    eq(type(store), "table")
    eq(pcall(built.new, { table = "s", key = "id" }), false)
end)

test("a_failing_prepare_does_not_stop_the_store", function()
    local _, _, built = loadEngine(default)
    local store = built.new({ table = "s", key = "id", adapter = { db = { prepare = function() error("no rights") end } } })
    eq(store:add("A", "items", "bread", 1), true)
end)

test("a_failing_rename_is_passed_to_the_caller", function()
    local _, _, built = loadEngine(default)
    local store = built.new({ table = "s", key = "id", adapter = { db = { rename = function() error("rename down") end } } })
    local ok, err = pcall(store.rename, store, "A", "B")
    eq(ok, false)
    eq(tostring(err):find("rename down", 1, true) ~= nil, true)
end)
