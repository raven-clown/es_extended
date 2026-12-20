local saved = {}
local function deep(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = deep(x) end
    return out
end

json = {
    encode = function(t)
        saved[#saved + 1] = deep(t)
        return "row" .. #saved
    end,
    decode = function(s) return deep(saved[tonumber(s:sub(4))]) end,
}
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_vault" end
function CreateThread() end
function AddEventHandler() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }

local rows = {}
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function(_, params) return rows[params[1]] end },
    update = {
        await = function(sql, params)
            if sql:find("INSERT", 1, true) then
                for i = 1, #params, 4 do
                    rows[params[i]] = { items = params[i + 1], accounts = params[i + 2], weapons = params[i + 3] }
                end
            end
            return 1
        end,
    },
}
ESX = { Items = {}, GetConfig = function() return {} end, DiscordLog = function() end }

local contexts, holders = {}, {}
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

local store = RavenStorage.new({ table = "vault", key = "id" })
local rules = RavenStorage.rules({})

local function fresh(accounts, weapons)
    contexts, holders = {}, {}
    store.cache.V = { items = {}, accounts = accounts or {}, weapons = weapons or {}, touched = 1 }
    store.dirty = {}
end

local function wallet(money, refuse)
    local p = { source = 4, money = money, calls = {} }
    p.getAccount = function(name)
        if money[name] then return { name = name, money = money[name] } end
    end
    p.removeAccountMoney = function(name, amount, reason)
        p.calls[#p.calls + 1] = { "remove", name, amount, reason }
        if refuse then return false end
        money[name] = money[name] - amount
    end
    p.addAccountMoney = function(name, amount, reason)
        p.calls[#p.calls + 1] = { "add", name, amount, reason }
        if refuse then return false end
        money[name] = money[name] + amount
    end
    return p
end

local function armed(weapons)
    local p = { source = 5, weapons = weapons or {}, calls = {} }
    p.getWeapon = function(name)
        local w = p.weapons[name]
        if w then return 1, w end
    end
    p.hasWeapon = function(name) return p.weapons[name] ~= nil end
    p.removeWeapon = function(name)
        p.calls[#p.calls + 1] = { "removeWeapon", name }
        p.weapons[name] = nil
    end
    p.addWeapon = function(name, ammo)
        p.calls[#p.calls + 1] = { "addWeapon", name, ammo }
        p.weapons[name] = { ammo = ammo, tintIndex = 0, components = {} }
    end
    p.setWeaponTint = function(name, tint) p.calls[#p.calls + 1] = { "tint", name, tint } end
    p.addWeaponComponent = function(name, component) p.calls[#p.calls + 1] = { "component", name, component } end
    return p
end

test("putting_money_takes_it_from_the_player_with_the_reason", function()
    fresh()
    local p = wallet({ money = 500 })
    local ok, why, moved = store:move(p, "V", "put", "accounts", "money", 200, rules, "Police safe")
    eq({ ok, why, moved }, { true, nil, 200 })
    eq(p.calls, { { "remove", "money", 200, "Police safe" } })
    eq(p.money.money, 300)
    eq(store.cache.V.accounts, { money = 200 })
    eq(store.dirty.V, true)
    eq(contexts[1], { place = "vault:V", reason = "put" })
end)

test("a_move_without_a_reason_is_called_storage", function()
    fresh()
    local p = wallet({ money = 50 })
    store:move(p, "V", "put", "accounts", "money", 10, rules)
    eq(p.calls[1][4], "Storage")
end)

test("putting_more_money_than_the_player_has_changes_nothing", function()
    fresh()
    local p = wallet({ money = 100 })
    eq(store:move(p, "V", "put", "accounts", "money", 101, rules), false)
    eq(p.calls, {})
    eq(store.cache.V.accounts, {})
    eq(store.dirty, {})
end)

test("a_refused_removal_leaves_the_storage_empty", function()
    fresh()
    local p = wallet({ money = 100 }, true)
    eq(store:move(p, "V", "put", "accounts", "money", 10, rules), false)
    eq(store.cache.V.accounts, {})
    eq(store.dirty, {})
end)

test("taking_money_gives_it_to_the_player_and_drops_an_emptied_account", function()
    fresh({ black_money = 70 })
    local p = wallet({ black_money = 0 })
    local ok, why, moved = store:move(p, "V", "take", "accounts", "black_money", 70, rules)
    eq({ ok, why, moved }, { true, nil, 70 })
    eq(p.calls, { { "add", "black_money", 70, "Storage" } })
    eq(p.money.black_money, 70)
    eq(store.cache.V.accounts, {})
    eq(store.dirty.V, true)
end)

test("taking_part_of_the_money_keeps_the_rest", function()
    fresh({ money = 70 })
    eq(store:move(wallet({ money = 0 }), "V", "take", "accounts", "money", 20, rules), true)
    eq(store.cache.V.accounts, { money = 50 })
end)

test("a_refused_payment_puts_the_money_back_in_the_storage", function()
    fresh({ money = 70 })
    local p = wallet({ money = 0 }, true)
    eq(store:move(p, "V", "take", "accounts", "money", 70, rules), false)
    eq(store.cache.V.accounts, { money = 70 })
    eq(store.dirty, {})
end)

test("money_cannot_be_taken_beyond_the_balance_or_without_the_account", function()
    fresh({ money = 5 })
    eq(store:move(wallet({ money = 0 }), "V", "take", "accounts", "money", 6, rules), false)
    local p = wallet({})
    eq(store:move(p, "V", "take", "accounts", "money", 5, rules), false)
    eq(p.calls, {})
    eq(store.cache.V.accounts, { money = 5 })
end)

test("bank_is_not_a_storable_account_by_default", function()
    fresh()
    local p = wallet({ bank = 100 })
    local ok, why = store:move(p, "V", "put", "accounts", "bank", 10, rules)
    eq({ ok, why }, { false, "not_allowed" })
    eq(p.calls, {})
end)

test("a_stored_weapon_keeps_its_ammo_tint_and_components", function()
    fresh()
    local original = { "clip_extended", "flashlight" }
    local p = armed({ WEAPON_PISTOL = { ammo = 30, tintIndex = 4, components = original } })
    local ok, why, ammo = store:move(p, "V", "put", "weapon", "weapon_pistol", 1, rules)
    eq({ ok, why, ammo }, { true, nil, 30 })
    eq(p.calls, { { "removeWeapon", "WEAPON_PISTOL" } })
    original[1] = "changed"
    eq(store.cache.V.weapons.WEAPON_PISTOL, { { ammo = 30, tint = 4, components = { "clip_extended", "flashlight" } } })
end)

test("a_taken_weapon_gets_its_tint_and_components_back_in_order", function()
    fresh(nil, { WEAPON_PISTOL = { { ammo = 30, tint = 4, components = { "clip_extended", "flashlight" } } } })
    local p = armed()
    local ok, why, ammo = store:move(p, "V", "take", "weapon", "WEAPON_PISTOL", 1, rules)
    eq({ ok, why, ammo }, { true, nil, 30 })
    eq(p.calls, {
        { "addWeapon", "WEAPON_PISTOL", 30 },
        { "tint", "WEAPON_PISTOL", 4 },
        { "component", "WEAPON_PISTOL", "clip_extended" },
        { "component", "WEAPON_PISTOL", "flashlight" },
    })
    eq(store.cache.V.weapons, {})
end)

test("a_weapon_with_no_tint_sets_none", function()
    fresh(nil, { WEAPON_BAT = { { ammo = 0, tint = 0, components = {} } } })
    local p = armed()
    eq(store:move(p, "V", "take", "weapon", "WEAPON_BAT", 1, rules), true)
    eq(p.calls, { { "addWeapon", "WEAPON_BAT", 0 } })
end)

test("a_player_who_holds_the_weapon_cannot_take_a_second_one", function()
    fresh(nil, { WEAPON_BAT = { { ammo = 0, tint = 0, components = {} } } })
    local p = armed({ WEAPON_BAT = { ammo = 0, tintIndex = 0, components = {} } })
    local ok, why = store:move(p, "V", "take", "weapon", "WEAPON_BAT", 1, rules)
    eq({ ok, why }, { false, "has_weapon" })
    eq(#store.cache.V.weapons.WEAPON_BAT, 1)
    eq(store.dirty, {})
end)

test("tint_and_components_survive_a_save_and_a_reload", function()
    fresh()
    local p = armed({ WEAPON_SMG = { ammo = 120, tintIndex = 2, components = { "scope", "suppressor" } } })
    eq(store:move(p, "V", "put", "weapon", "WEAPON_SMG", 1, rules), true)
    eq(store:flush(), 1)
    store.cache.V = nil
    local back = armed()
    eq(store:move(back, "V", "take", "weapon", "WEAPON_SMG", 1, rules), true)
    eq(back.calls, {
        { "addWeapon", "WEAPON_SMG", 120 },
        { "tint", "WEAPON_SMG", 2 },
        { "component", "WEAPON_SMG", "scope" },
        { "component", "WEAPON_SMG", "suppressor" },
    })
end)
