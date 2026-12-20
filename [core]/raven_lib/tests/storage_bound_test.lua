json = { encode = function() return "{}" end, decode = function() return {} end }
local clock = 0
function GetGameTimer() clock = clock + 1 return clock end
function GetCurrentResourceName() return "test" end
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

local bound = {
    item = { card_vip = "personal", food_event = "none" },
    weapon = { WEAPON_BOTTLE_LV1 = "none" },
}

ESX = {
    Items = { bread = { weight = 1, limit = -1 }, card_vip = { weight = 0, limit = -1 }, food_event = { weight = 1, limit = -1 } },
    GetConfig = function() return {} end,
    DiscordLog = function() end,
}

exports = {
    raven_core = {
        getSharedObject = function() return ESX end,
        itemAllowed = function(_, kind, name, action, personal)
            local s = bound[kind][kind == "weapon" and string.upper(name) or name]
            if not s then return true end
            if action == "store" then return s == "any" or (s == "personal" and personal == true) end
            return false
        end,
    },
}

local function player()
    local p = { inv = { bread = 5, card_vip = 1, food_event = 3 }, weapons = { WEAPON_BOTTLE_LV1 = { ammo = 0, tintIndex = 0, components = {} } } }
    function p.getInventoryItem(n) return { name = n, count = p.inv[n] or 0 } end
    function p.removeInventoryItem(n, c) p.inv[n] = (p.inv[n] or 0) - c end
    function p.addInventoryItem(n, c) p.inv[n] = (p.inv[n] or 0) + c return true end
    function p.canCarryItem() return true end
    function p.getWeapon(n) local w = p.weapons[n] if w then return 1, w end end
    function p.hasWeapon(n) return p.weapons[n] ~= nil end
    function p.removeWeapon(n) p.weapons[n] = nil end
    function p.addWeapon(n, a) p.weapons[n] = { ammo = a, tintIndex = 0, components = {} } end
    return p
end

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")
local store = RavenStorage.new({ table = "t_store", key = "id" })

local function rules(extra)
    local r = RavenStorage.rules({})
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

test("put_bound_item_refused", function()
    local xp = player()
    local ok, why = store:move(xp, "s1", "put", "items", "food_event", 1, rules({ personal = true }))
    eq(ok, false)
    eq(why, "bound")
    eq(xp.inv.food_event, 3)
end)

test("put_personal_item_into_personal_ok", function()
    local xp = player()
    local ok = store:move(xp, "s2", "put", "items", "card_vip", 1, rules({ personal = true }))
    eq(ok, true)
    eq(xp.inv.card_vip, 0)
end)

test("put_personal_item_into_shared_refused", function()
    local xp = player()
    local ok, why = store:move(xp, "s3", "put", "items", "card_vip", 1, rules())
    eq({ ok, why }, { false, "bound" })
end)

test("put_bound_weapon_refused", function()
    local xp = player()
    local ok, why = store:move(xp, "s4", "put", "weapon", "weapon_bottle_lv1", 1, rules({ personal = true }))
    eq({ ok, why }, { false, "bound" })
    eq(xp.weapons.WEAPON_BOTTLE_LV1 ~= nil, true)
end)

test("admin_rules_bypass", function()
    local xp = player()
    local ok = store:move(xp, "s5", "put", "items", "food_event", 2, rules({ admin = true }))
    eq(ok, true)
end)

test("take_bound_allowed", function()
    local xp = player()
    store:move(xp, "s6", "put", "items", "card_vip", 1, rules({ personal = true }))
    local ok = store:move(xp, "s6", "take", "items", "card_vip", 1, rules())
    eq(ok, true)
    eq(xp.inv.card_vip, 1)
end)

test("normal_item_unaffected", function()
    local xp = player()
    eq(store:move(xp, "s7", "put", "items", "bread", 2, rules()), true)
end)
