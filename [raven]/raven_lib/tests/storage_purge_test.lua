local ledger = {}
local writes = {}
local scans = {}
local DB = {
    ["B"] = '{"bread":2,"water":1}',
    ["C"] = '{"water":4}',
}
local WEAPONS = {
    ["B"] = '{"WEAPON_PISTOL":[{"ammo":5},{"ammo":1}]}',
}

json = {
    encode = function() return "{}" end,
    decode = function(s)
        if s == DB.B then return { bread = 2, water = 1 } end
        if s == DB.C then return { water = 4 } end
        if s == WEAPONS.B then return { WEAPON_PISTOL = { { ammo = 5 }, { ammo = 1 } } } end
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
MySQL = {
    ready = function(cb) cb() end,
    query = {
        await = function(sql, params)
            if sql:find("LIKE", 1, true) then
                scans[#scans + 1] = params
                if params[1] ~= "" then
                    return {}
                end
                if sql:find("`weapons` LIKE", 1, true) then
                    return { { id = "B" } }
                end
                return { { id = "A" }, { id = "B" }, { id = "C" } }
            end
            local out = {}
            for _, id in ipairs(params) do
                if DB[id] or WEAPONS[id] then
                    out[#out + 1] = { id = id, items = DB[id], accounts = nil, weapons = WEAPONS[id] }
                end
            end
            return out
        end,
    },
    single = { await = function() return nil end },
    update = { await = function(sql) writes[#writes + 1] = sql return 1 end },
}
ESX = { Items = {}, GetConfig = function() return {} end, DiscordLog = function() end }
exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function(_, info) ledger[#ledger + 1] = info end,
        ledgerContext = function() end,
    },
}

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local function fresh()
    ledger, writes, scans = {}, {}, {}
    local store = RavenStorage.new({ table = "raven_vault", key = "id" })
    store.cache.A = { items = { bread = 3 }, accounts = {}, weapons = {}, touched = 1 }
    store.dirty.A = true
    return store
end

test("a_dry_run_counts_cached_and_saved_storages_without_touching_them", function()
    local store = fresh()
    eq(store:purge("items", "bread", true), { stores = 2, total = 5 })
    eq(store.cache.A.items.bread, 3)
    eq(store.cache.B.items.bread, 2)
    eq(#ledger, 0)
    eq(#writes, 0)
    eq(scans[1][2], '%"bread"%')
end)

test("a_purge_takes_the_item_out_everywhere_and_tells_who_watches", function()
    local store = fresh()
    local told = {}
    eq(store:purge("items", "bread", false, function(id) told[#told + 1] = id end), { stores = 2, total = 5 })
    eq(store.cache.A.items.bread, nil)
    eq(store.cache.B.items.bread, nil)
    eq(store.cache.B.items.water, 1)
    table.sort(told)
    eq(told, { "A", "B" })
    eq(#ledger, 2)
    for _, r in ipairs(ledger) do
        eq(r.after, 0)
        eq(r.origin, "raven_admin")
    end
    eq(#writes > 0, true)
end)

test("weapons_are_matched_by_upper_case_name_in_the_weapons_column", function()
    local store = fresh()
    eq(store:purge("weapon", "weapon_pistol", false), { stores = 1, total = 2 })
    eq(store.cache.B.weapons.WEAPON_PISTOL, nil)
    eq(scans[1][2], '%"WEAPON\\_PISTOL"%')
end)

test("underscores_in_a_name_do_not_act_as_wildcards", function()
    local store = fresh()
    store:purge("items", "gold_bar", true)
    eq(scans[1][2], '%"gold\\_bar"%')
end)

test("unsafe_names_and_other_kinds_are_refused", function()
    local store = fresh()
    eq(store:purge("items", 'bread"%', true), nil)
    eq(store:purge("accounts", "money", true), nil)
    eq(store:purge("items", "", true), nil)
    eq(#scans, 0)
end)
