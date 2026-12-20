json = { encode = function() return "{}" end, decode = function() return {} end }
function GetGameTimer() return 0 end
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

ESX = {
    Items = { bread = { weight = 1, limit = -1 } },
    GetWeaponLabel = function(n) return n end,
    GetConfig = function() return {} end,
    DiscordLog = function() end,
}
exports = { raven_core = { getSharedObject = function() return ESX end, itemAllowed = function() return true end } }

local function player()
    local p = { inv = { bread = 5 }, weapons = { WEAPON_BAT = { ammo = 0, tintIndex = 0, components = {} }, WEAPON_DAGGER = { ammo = 0, tintIndex = 0, components = {} } } }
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
local store = RavenStorage.new({ table = "t_cap", key = "id" })

local function rules(extra)
    local r = RavenStorage.rules({})
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

test("a_stored_weapon_counts_toward_count_capacity", function()
    local xp = player()
    eq(store:move(xp, "c1", "put", "weapon", "WEAPON_BAT", 1, rules({ capacity = 500, mode = "count" })), true)
    eq(store:capacityText("c1", rules({ capacity = 500, mode = "count" })), "1 / 500")
end)

test("a_weapon_is_refused_when_count_capacity_is_full", function()
    local xp = player()
    local r = rules({ capacity = 1, mode = "count" })
    eq(store:move(xp, "c2", "put", "weapon", "WEAPON_BAT", 1, r), true)
    local ok, why = store:move(xp, "c2", "put", "weapon", "WEAPON_DAGGER", 1, r)
    eq({ ok, why }, { false, "storage_full" })
    eq(xp.weapons.WEAPON_DAGGER ~= nil, true)
end)

local function twoPistols(id)
    store.cache[id] = { items = {}, accounts = {}, weapons = { WEAPON_PISTOL = { { ammo = 23, tint = 0, components = {} }, { ammo = 40, tint = 0, components = {} } } }, touched = 0 }
    local xp = player()
    xp.weapons = {}
    return xp
end

test("taking_a_picked_weapon_gives_that_one", function()
    local xp = twoPistols("p1")
    local ok, _, ammo = store:move(xp, "p1", "take", "weapon", "WEAPON_PISTOL", { slot = 1, ammo = 23 }, rules())
    eq({ ok, ammo, xp.weapons.WEAPON_PISTOL.ammo }, { true, 23, 23 })
    eq(store:compact("p1").w, { WEAPON_PISTOL = { 40 } })
end)

test("a_pick_whose_slot_moved_finds_the_weapon_by_its_ammo", function()
    local xp = twoPistols("p2")
    local ok, _, ammo = store:move(xp, "p2", "take", "weapon", "WEAPON_PISTOL", { slot = 1, ammo = 40 }, rules())
    eq({ ok, ammo }, { true, 40 })
    eq(store:compact("p2").w, { WEAPON_PISTOL = { 23 } })
end)

test("a_pick_that_matches_nothing_takes_nothing", function()
    local xp = twoPistols("p3")
    eq(store:move(xp, "p3", "take", "weapon", "WEAPON_PISTOL", { slot = 2, ammo = 99 }, rules()), false)
    eq(store:compact("p3").w, { WEAPON_PISTOL = { 23, 40 } })
end)

test("a_take_without_a_pick_still_gives_the_last_stored", function()
    local xp = twoPistols("p4")
    local ok, _, ammo = store:move(xp, "p4", "take", "weapon", "WEAPON_PISTOL", 1, rules())
    eq({ ok, ammo }, { true, 40 })
end)

test("weapons_weigh_nothing_in_weight_mode", function()
    local xp = player()
    local r = rules({ capacity = 10, mode = "weight" })
    eq(store:move(xp, "c3", "put", "weapon", "WEAPON_BAT", 1, r), true)
    eq(store:capacityText("c3", r), "0.0 / 10.0")
end)
