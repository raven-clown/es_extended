local sent = {}

json = { encode = function() return "{}" end, decode = function() return {} end }
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_vault" end
function CreateThread() end
function AddEventHandler() end
function Wait() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
function TriggerClientEvent(name, target, id, payload, title)
    sent[#sent + 1] = { name = name, target = target, id = id, payload = payload, title = title }
end
MySQL = {
    ready = function() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
}
ESX = { Items = { bread = { weight = 1 }, water = { weight = 1 } }, GetConfig = function() return {} end, DiscordLog = function() end }
exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function() end,
        ledgerContext = function() end,
        itemAllowed = function() return true end,
    },
}

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local function fresh()
    sent = {}
    local store = RavenStorage.new({ table = "raven_vault", key = "id", event = "raven_vault:update" })
    store.cache.V = { items = { bread = 3, water = 2 }, accounts = { money = 10 }, weapons = { WEAPON_PISTOL = { { ammo = 23 } } }, touched = 1 }
    return store
end

local player = {
    getInventoryItem = function() return { count = 100 } end,
    canCarryItem = function() return true end,
    addInventoryItem = function() return true end,
    removeInventoryItem = function() end,
}

test("compact_sends_counts_without_labels", function()
    local store = fresh()
    eq(store:compact("V"), { i = { bread = 3, water = 2 }, a = { money = 10 }, w = { WEAPON_PISTOL = { 23 } } })
end)

test("compact_sends_the_ammo_of_every_stored_weapon_in_order", function()
    local store = fresh()
    store.cache.V.weapons.WEAPON_PISTOL[2] = { ammo = 40 }
    eq(store:compact("V").w, { WEAPON_PISTOL = { 23, 40 } })
end)

test("a_move_broadcasts_only_the_changed_item", function()
    local store = fresh()
    store:watch("V", 7)
    eq(store:move(player, "V", "take", "items", "bread", 3, RavenStorage.rules({})), true)
    store:broadcast("V", "TITLE")
    eq(#sent, 1)
    eq(sent[1].target, 7)
    eq(sent[1].payload, { d = true, i = { bread = 0 } })
    eq(sent[1].title, "TITLE")
    eq(store.changes.V, nil)
end)

test("add_and_remove_are_tracked_for_viewers", function()
    local store = fresh()
    store:watch("V", 7)
    store:add("V", "accounts", "money", 5)
    store:remove("V", "weapon", "weapon_pistol", 1)
    store:broadcast("V")
    eq(sent[1].payload, { d = true, a = { money = 15 }, w = { WEAPON_PISTOL = {} } })
end)

test("a_wipe_or_an_untracked_broadcast_sends_the_full_store", function()
    local store = fresh()
    store:watch("V", 7)
    store:wipe("V")
    store:broadcast("V")
    eq(sent[1].payload, { i = {}, a = {}, w = {} })
    store:add("V", "items", "bread", 1)
    store.changes.V = nil
    store:broadcast("V")
    eq(sent[2].payload, { i = { bread = 1 }, a = {}, w = {} })
end)

test("a_rename_makes_open_viewers_get_the_full_store_next", function()
    local store = fresh()
    store:watch("V", 7)
    store:rename("V", "W")
    eq(store.changes.V, true)
    store:add("V", "items", "bread", 1)
    store:broadcast("V")
    eq(sent[1].payload, { i = { bread = 1 }, a = {}, w = {} })
end)

test("a_move_that_errors_halfway_sends_the_full_store_next", function()
    local store = fresh()
    store:watch("V", 7)
    local broken = setmetatable({ addInventoryItem = function() error("boom") end }, { __index = player })
    eq(pcall(store.move, store, broken, "V", "take", "items", "bread", 1, RavenStorage.rules({})), false)
    eq(store.changes.V, true)
    store:broadcast("V")
    eq(sent[1].payload, { i = { bread = 2, water = 2 }, a = { money = 10 }, w = { WEAPON_PISTOL = { 23 } } })
end)

test("changes_are_not_kept_without_viewers", function()
    local store = fresh()
    store:add("V", "items", "bread", 1)
    eq(store.changes.V, nil)
    store:watch("V", 7)
    store:add("V", "items", "bread", 1)
    store:unwatch("V", 7)
    eq(store.changes.V, nil)
end)
