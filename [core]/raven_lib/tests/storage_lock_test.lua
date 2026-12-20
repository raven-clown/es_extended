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

local locked, state, contexts = {}, "started", 0
local inventory = {
    isLocked = function(_, playerId)
        return locked[playerId] == true, "hands busy"
    end,
}
local broken = setmetatable({}, { __index = function() error("No such export isLocked in resource raven_inventory") end })

exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function() end,
        ledgerContext = function() contexts = contexts + 1 end,
        itemAllowed = function() return true end,
    },
    raven_inventory = inventory,
}
function GetResourceState(name)
    return name == "raven_inventory" and state or "missing"
end

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local store = RavenStorage.new({ table = "vault", key = "id" })
local rules = RavenStorage.rules({})

local function player(id, count)
    local p = { source = id, bag = count, calls = 0 }
    p.getInventoryItem = function() return { count = p.bag } end
    p.canCarryItem = function() return true end
    p.removeInventoryItem = function(_, n) p.calls = p.calls + 1 p.bag = p.bag - n end
    p.addInventoryItem = function(_, n) p.calls = p.calls + 1 p.bag = p.bag + n return true end
    return p
end

local function fresh()
    store.cache.V = { items = { bread = 3 }, accounts = {}, weapons = {}, touched = 1 }
    store.dirty = {}
    contexts = 0
end

test("move_fields_carry_the_player_id", function()
    local found = false
    for _, f in ipairs(RavenStorage.MOVE_FIELDS) do
        found = found or f == "source"
    end
    eq(found, true)
end)

test("a_locked_player_cannot_put_or_take_and_nothing_changes", function()
    fresh()
    locked[7] = true
    local p = player(7, 5)
    local ok, why = store:move(p, "V", "put", "items", "bread", 1, rules)
    eq(ok, false)
    eq(why, "hands busy")
    ok, why = store:move(p, "V", "take", "items", "bread", 1, rules)
    eq(ok, false)
    eq(why, "hands busy")
    eq(store.cache.V.items.bread, 3)
    eq(p.bag, 5)
    eq(p.calls, 0)
    eq(store.dirty, {})
    eq(contexts, 2)
    locked[7] = nil
end)

test("an_unlocked_player_moves_as_before", function()
    fresh()
    local p = player(8, 5)
    eq(store:move(p, "V", "take", "items", "bread", 2, rules), true)
    eq(store.cache.V.items.bread, 1)
    eq(p.bag, 7)
end)

test("an_export_error_while_the_inventory_runs_does_not_lock", function()
    fresh()
    exports.raven_inventory = broken
    state = "started"
    local p = player(9, 5)
    eq(store:move(p, "V", "take", "items", "bread", 1, rules), true)
    eq(store.cache.V.items.bread, 2)
    eq(RavenStorage.locked(9), false)
    exports.raven_inventory = inventory
end)

test("an_export_error_with_the_inventory_stopped_does_not_lock", function()
    fresh()
    exports.raven_inventory = broken
    state = "stopped"
    local p = player(9, 5)
    eq(store:move(p, "V", "take", "items", "bread", 1, rules), true)
    eq(store.cache.V.items.bread, 2)
    exports.raven_inventory = inventory
    state = "started"
end)

test("a_player_without_an_id_is_not_checked", function()
    eq(RavenStorage.locked(nil), false)
end)
