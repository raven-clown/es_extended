json = { encode = function() return "{}" end, decode = function() return {} end }
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_vault" end
function CreateThread() end
function AddEventHandler() end
function GetResourceState() return "missing" end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
}
ESX = { Items = { bread = { name = "bread", label = "Bread", weight = 1, limit = 5 } }, GetConfig = function() return {} end, DiscordLog = function() end }

exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function() end,
        ledgerContext = function() end,
        itemAllowed = function() return true end,
    },
    raven_inventory = { isLocked = function() return false end },
}

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local store = RavenStorage.new({ table = "vault", key = "id" })
local rules = RavenStorage.rules({})
local seen

local function player(bag, refuse)
    local p = { source = 3, bag = bag }
    p.getInventoryItem = function() return { count = p.bag } end
    p.canCarryItem = function() return true end
    p.removeInventoryItem = function(_, n) p.bag = p.bag - n seen[#seen + 1] = "remove" return true end
    p.addInventoryItem = function(_, n)
        seen[#seen + 1] = "add"
        if refuse then
            return false, "limit"
        end
        p.bag = p.bag + n
        return true
    end
    p.flushInventory = function() seen[#seen + 1] = "flush" end
    return p
end

local function fresh()
    store.cache.V = { items = { bread = 3 }, accounts = {}, weapons = {}, touched = 1 }
    store.dirty = {}
    seen = {}
    store.changed = function() seen[#seen + 1] = "changed" end
end

test("move_fields_carry_flush", function()
    local found = false
    for _, f in ipairs(RavenStorage.MOVE_FIELDS) do
        found = found or f == "flushInventory"
    end
    eq(found, true)
end)

test("a_take_the_core_refuses_stays_in_storage", function()
    fresh()
    local p = player(4, true)
    local ok, why = store:move(p, "V", "take", "items", "bread", 2, rules)
    eq(ok, false)
    eq(why, "player_full")
    eq(store.cache.V.items.bread, 3)
    eq(p.bag, 4)
    eq(store.dirty, {})
    eq(seen, { "add" })
end)

test("a_take_flushes_the_player_before_the_storage_update", function()
    fresh()
    local p = player(0)
    eq(store:move(p, "V", "take", "items", "bread", 3, rules), true)
    eq(store.cache.V.items.bread, nil)
    eq(p.bag, 3)
    eq(seen, { "add", "flush", "changed" })
end)

test("a_put_flushes_the_player_before_the_storage_update", function()
    fresh()
    local p = player(2)
    eq(store:move(p, "V", "put", "items", "bread", 1, rules), true)
    eq(store.cache.V.items.bread, 4)
    eq(seen, { "remove", "flush", "changed" })
end)
