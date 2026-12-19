local net, flags, pedAmmo, updates

local function boot(compat)
    net, flags, pedAmmo, updates = {}, {}, {}, {}
    Config = { Accounts = {}, RateLimits = {}, CustomInventory = true, AmmoTolerance = 5 }
    load_module("raven_core/config/compat.lua")

    for key, value in pairs(compat or {}) do
        Config.Compat[key] = value
    end

    Core = {}
    ESX = { Players = {} }
    exports = setmetatable({}, { __call = function() end })
    GetGameTimer = function() return 0 end
    SetTimeout = function() end
    AddEventHandler = function() end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    TriggerClientEvent = function() end
    load_module("raven_core/server/modules/guard.lua")
    Core.Flag = function(playerId, reason, detail) flags[#flags + 1] = { playerId, reason, detail } end
    GetPlayerPed = function() return 77 end
    joaat = function() return 1 end
    SetPedAmmo = function(ped, hash, ammo) pedAmmo[#pedAmmo + 1] = { ped, ammo } end
    load_module("raven_core/server/modules/inventory.lua")

    local weapon = { name = "WEAPON_PISTOL", ammo = 20 }
    ESX.Players[2] = {
        getWeapon = function(name) if name == "WEAPON_PISTOL" then return 1, weapon end end,
        updateWeaponAmmo = function(name, ammo)
            updates[#updates + 1] = { name, ammo }
            weapon.ammo = ammo
            return true
        end,
    }
    return weapon
end

local function report(name, ammo)
    source = 2
    net["esx:updateWeaponAmmo"](name, ammo)
    source = nil
end

test("ammo_going_down_is_stored", function()
    local weapon = boot()
    report("WEAPON_PISTOL", 12)
    eq(weapon.ammo, 12)
    eq(#flags + #pedAmmo, 0)
end)

test("ammo_going_up_is_reset_on_the_ped_and_flagged_past_the_tolerance", function()
    local weapon = boot()
    report("WEAPON_PISTOL", 23)
    eq(weapon.ammo, 20)
    eq(pedAmmo, { { 77, 20 } })
    eq(#flags, 0)
    report("WEAPON_PISTOL", 60)
    eq(weapon.ammo, 20)
    eq(#flags, 1)
    eq(flags[1][2], "ammo")
end)

test("inventory_owned_ammo_ignores_client_reports", function()
    local weapon = boot({ InventoryOwnsAmmo = true })
    report("WEAPON_PISTOL", 60)
    report("WEAPON_PISTOL", 10)
    eq(weapon.ammo, 20)
    eq(#updates + #flags + #pedAmmo, 0)
end)

test("inventory_owned_ammo_still_checks_the_input", function()
    local weapon = boot({ InventoryOwnsAmmo = true })
    report("WEAPON_PISTOL", -3)
    report("WEAPON_PISTOL", "lots")
    report("WEAPON_RPG", 5)
    report(nil, 5)
    eq(weapon.ammo, 20)
    eq(#updates, 0)
end)
