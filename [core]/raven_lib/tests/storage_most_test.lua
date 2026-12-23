function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_vault" end
function CreateThread() end
function AddEventHandler() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
json = { encode = function() return "{}" end, decode = function() return {} end }

local deleted = {}
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function(sql, params)
        if sql:find("DELETE", 1, true) then deleted[#deleted + 1] = params[1] end
        return 1
    end },
}
local ITEMS = { bread = { weight = 0.1, limit = -1 }, ore = { weight = 3, limit = -1 }, pass = { weight = 0, limit = 5 } }
ESX = { Items = ITEMS, GetConfig = function() return {} end, GetItems = function() return ITEMS end, DiscordLog = function() end }

local ledger, locked = {}, false
exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function(_, entry) ledger[#ledger + 1] = { entry.holder, entry.name, entry.delta, entry.after } end,
        ledgerContext = function() end,
        itemAllowed = function() return true end,
    },
    raven_inventory = { isLocked = function() return locked end },
}

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local store = RavenStorage.new({ table = "vault", key = "id" })

local function rules(more)
    local out = RavenStorage.rules({ accounts = { type = "blacklist", list = {} } })
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    return out
end

local function fill(id, items, weapons)
    store.cache[id] = { items = items or {}, accounts = {}, weapons = weapons or {}, touched = 1 }
end

local function reset()
    ledger, deleted, locked = {}, {}, false
    store.cache, store.dirty = {}, {}
end

local function bag(items, max)
    local p = { source = 1, items = items, flushes = 0 }
    p.getInventoryItem = function(name) return { count = items[name] or 0 } end
    p.canCarryItem = function(name, n)
        local limit = ITEMS[name].limit
        return ITEMS[name].weight * n <= max and (limit < 0 or (items[name] or 0) + n <= limit)
    end
    p.addInventoryItem = function(name, n) items[name] = (items[name] or 0) + n return true end
    p.removeInventoryItem = function(name, n) items[name] = items[name] - n return true end
    p.flushInventory = function() p.flushes = p.flushes + 1 end
    return p
end

test("putting_the_most_stops_at_the_capacity_and_says_so", function()
    reset()
    fill("A", { ore = 2 })
    local p = bag({ ore = 9 }, 100)
    eq({ store:moveMost(p, "A", "put", "items", "ore", 9, rules({ capacity = 6 })) }, { true, "storage_full", 4 })
    eq({ p.items.ore, store:peek("A").items.ore }, { 5, 6 })
    eq({ store:moveMost(p, "A", "put", "items", "ore", 1, rules({ capacity = 6 })) }, { false, "storage_full" })
end)

test("weights_with_decimals_fill_a_storage_to_the_edge", function()
    reset()
    fill("A")
    local p = bag({ bread = 50 }, 100)
    eq({ store:moveMost(p, "A", "put", "items", "bread", 50, rules({ capacity = 0.3, mode = "weight" })) }, { true, "storage_full", 3 })
end)

test("without_a_slot_nothing_new_goes_in", function()
    reset()
    fill("A", { ore = 1 })
    local p = bag({ bread = 5, ore = 5 }, 100)
    eq({ store:moveMost(p, "A", "put", "items", "bread", 5, rules({ slots = 1, exact = true })) }, { false, "storage_slots" })
    eq({ store:moveMost(p, "A", "put", "items", "bread", 5, rules({ slots = 1 })) }, { false, "storage_full" })
    eq({ store:moveMost(p, "A", "put", "items", "ore", 5, rules({ slots = 1 })) }, { true, nil, 5 })
end)

test("taking_the_most_follows_the_weight_and_the_limit_of_the_bag", function()
    reset()
    fill("A", { ore = 50, pass = 9 })
    local p = bag({ pass = 2 }, 20)
    eq({ store:moveMost(p, "A", "take", "items", "ore", 50, rules({ exact = true })) }, { true, "player_full", 6 })
    eq({ store:moveMost(p, "A", "take", "items", "pass", 9, rules({ exact = true })) }, { true, "player_limit", 3 })
    eq({ store:move(p, "A", "take", "items", "pass", 1, rules({ exact = true })) }, { false, "player_limit" })
    eq({ store:move(p, "A", "take", "items", "pass", 1, rules()) }, { false, "player_full" })
    eq(store:peek("A").items, { ore = 44, pass = 6 })
end)

test("many_moves_send_the_bag_once", function()
    reset()
    fill("A", { ore = 2, bread = 2 })
    local p = bag({}, 100)
    store:moveMost(p, "A", "take", "items", "ore", 2, rules({ later = true }))
    store:moveMost(p, "A", "take", "items", "bread", 2, rules({ later = true }))
    eq(p.flushes, 0)
    RavenStorage.settle(p)
    eq(p.flushes, 1)
end)

test("a_thing_passes_from_one_storage_into_another", function()
    reset()
    fill("A", { ore = 5 }, { WEAPON_BAT = { { ammo = 1 }, { ammo = 2 } } })
    fill("B", { ore = 1 })
    local p = bag({}, 0)
    eq({ store:pass(p, "A", "B", "items", "ore", 5, rules(), rules({ capacity = 3 })) }, { false, "storage_full" })
    eq({ store:pass(p, "A", "B", "items", "ore", 5, rules(), rules({ capacity = 3 }), true) }, { true, "storage_full", 2 })
    eq({ store:peek("A").items.ore, store:peek("B").items.ore }, { 3, 3 })
    eq(#ledger, 2)
    eq((store:pass(p, "A", "B", "weapon", "WEAPON_BAT", nil, rules(), rules())), true)
    eq({ #store:peek("A").weapons.WEAPON_BAT, #store:peek("B").weapons.WEAPON_BAT }, { 1, 1 })
    eq({ store.dirty.A, store.dirty.B }, { true, true })
end)

test("passing_follows_the_rules_of_both_sides_and_the_lock", function()
    reset()
    fill("A", { ore = 5 })
    fill("B")
    local p = bag({}, 0)
    eq({ store:pass(p, "A", "B", "items", "ore", 1, rules({ canTake = false }), rules()) }, { false, "not_allowed" })
    eq({ store:pass(p, "A", "B", "items", "ore", 1, rules(), rules({ canPut = false })) }, { false, "not_allowed" })
    eq({ store:pass(p, "A", "B", "items", "ore", 6, rules(), rules()) }, { false })
    eq({ store:pass(p, "A", "A", "items", "ore", 1, rules(), rules()) }, { false })
    eq({ store:pass(p, "A", "B", "items", "ore", -1, rules(), rules()) }, { false })
    locked = true
    eq((store:pass(p, "A", "B", "items", "ore", 1, rules(), rules())), false)
    eq({ store:peek("A").items.ore, store:peek("B").items.ore }, { 5 })
end)

test("only_an_empty_storage_is_dropped", function()
    reset()
    fill("A", { ore = 1 })
    fill("B")
    eq({ store:isEmpty("A"), store:isEmpty("B") }, { false, true })
    eq({ store:drop("A"), store:drop("B"), store:peek("B") }, { false, true })
    eq(deleted, { "B" })
end)

test("a_storage_that_could_not_be_dropped_is_tried_again", function()
    reset()
    fill("B")
    local update = MySQL.update.await
    MySQL.update.await = function() error("the database is away") end
    eq({ store:drop("B"), store.dirty.B }, { true, true })
    store:flush()
    eq(store.dirty.B, true)
    MySQL.update.await = update
    store:flush()
    eq({ #deleted, store.dirty.B, store.dropping.B }, { 1 })
end)
