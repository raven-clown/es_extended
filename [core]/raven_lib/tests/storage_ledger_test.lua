local rows = {}
local stored = { items = '{"diamond":5,"bread":2}', accounts = '{"black_money":900}', weapons = '{"WEAPON_PISTOL":[{"ammo":12},{"ammo":4}]}' }
local renamed = 1

json = {
    encode = function() return "{}" end,
    decode = function(s)
        if s == stored.items then return { diamond = 5, bread = 2 } end
        if s == stored.accounts then return { black_money = 900 } end
        if s == stored.weapons then return { WEAPON_PISTOL = { { ammo = 12 }, { ammo = 4 } } } end
        return {}
    end,
}
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_trunk" end
function GetInvokingResource() return "raven_garage" end
function CreateThread() end
function AddEventHandler() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function(_, params) return params[1] == "OLD 111" and stored or nil end },
    update = { await = function() return renamed end },
}
ESX = { Items = {}, GetConfig = function() return {} end, DiscordLog = function() end }
exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function(_, info) rows[#rows + 1] = info end,
        ledgerContext = function(_, info) contexts[#contexts + 1] = info end,
    },
}
contexts = {}

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")

local function byKey()
    local out = {}
    for _, r in ipairs(rows) do
        out[r.holder .. "|" .. r.kind .. "|" .. r.name] = r
    end
    return out
end

test("rename_hands_everything_from_old_plate_to_new_plate", function()
    rows = {}
    local store = RavenStorage.new({ table = "trunk", key = "plate" })
    eq(store:rename("OLD 111", "NEW 222"), 1)
    eq(#rows, 8)
    local r = byKey()
    eq(r["trunk:OLD 111|items|diamond"].delta, -5)
    eq(r["trunk:NEW 222|items|diamond"].delta, 5)
    eq(r["trunk:NEW 222|items|diamond"].after, 5)
    eq(r["trunk:OLD 111|accounts|black_money"].delta, -900)
    eq(r["trunk:NEW 222|accounts|black_money"].delta, 900)
    eq(r["trunk:OLD 111|weapon|WEAPON_PISTOL"].delta, -2)
    eq(r["trunk:NEW 222|weapon|WEAPON_PISTOL"].delta, 2)
    eq(r["trunk:NEW 222|items|bread"].origin, "raven_garage")
    for i = 1, #rows, 2 do
        eq(rows[i].holder, "trunk:OLD 111")
        eq(rows[i + 1].holder, "trunk:NEW 222")
        eq(rows[i].name, rows[i + 1].name)
    end
end)

test("rename_that_changed_nothing_writes_no_rows", function()
    rows = {}
    renamed = 0
    local store = RavenStorage.new({ table = "trunk", key = "plate" })
    eq(store:rename("OLD 111", "NEW 222"), 0)
    eq(#rows, 0)
    renamed = 1
end)

test("refused_move_leaves_no_place_behind", function()
    contexts = {}
    ESX.Items.bread = { label = "Bread" }
    RavenStorage.allowed = function() return true end
    RavenStorage.storable = function() return true end
    local store = RavenStorage.new({ table = "trunk", key = "plate" })
    local xp = { canCarryItem = function() return false end, getInventoryItem = function() return { count = 9 } end }
    local ok, why = store:move(xp, "OLD 111", "take", "items", "bread", 1, {})
    eq(ok, false)
    eq(why, "player_full")
    eq(contexts[1].place, "trunk:OLD 111")
    eq(contexts[#contexts].place, nil)
    eq(#contexts, 2)
end)

test("rename_of_empty_storage_writes_no_rows", function()
    rows = {}
    local store = RavenStorage.new({ table = "trunk", key = "plate" })
    store:rename("EMPTY 1", "EMPTY 2")
    eq(#rows, 0)
end)
