local handlers, reports, warnings, cancelled, now = {}, {}, {}, 0, 0
local PISTOL <const>, TURRET <const>, UNARMED <const> = 453432689, -123456, -1569615261
local owned, hand, vehicle, admins, exempted = {}, {}, {}, {}, {}
local entities = { [555] = { owner = 7 }, [556] = { owner = 8 }, [800] = { owner = 8, player = true } }

local function boot(onHit, extra)
    handlers, reports, warnings, cancelled, now = {}, {}, {}, 0, 100000
    owned, hand, vehicle, admins, exempted = {}, { [7] = PISTOL }, {}, {}, {}
    Config = { AntiCheat = { Weapons = { OnHit = onHit, Whitelist = { [999] = true } } } }
    for k, v in pairs(extra or {}) do Config[k] = v end
    ESX = {
        Players = { [7] = { hasWeapon = function(name) return owned[name] == true end } },
        GetWeaponFromHash = function(hash) return hash == PISTOL and { name = "WEAPON_PISTOL" } or nil end,
    }
    Core = {
        IsPlayerAdmin = function(id) return admins[id] == true end,
        IsAntiCheatExempt = function(id, check) return exempted[id] == check end,
        Report = function(...) reports[#reports + 1] = { ... } return true end,
    }
    Console = { warning = function(_, text) warnings[#warnings + 1] = text end }
    GetHashKey = function() return UNARMED end
    GetGameTimer = function() return now end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    CancelEvent = function() cancelled = cancelled + 1 end
    GetPlayerPed = function(id) return id * 100 end
    GetSelectedPedWeapon = function(ped) return hand[ped // 100] or UNARMED end
    GetVehiclePedIsIn = function(ped) return vehicle[ped // 100] or 0 end
    NetworkGetEntityFromNetworkId = function(id) return id end
    DoesEntityExist = function(entity) return entities[entity] ~= nil end
    GetEntityType = function() return 1 end
    IsPedAPlayer = function(entity) return entities[entity].player == true end
    NetworkGetEntityOwner = function(entity) return entities[entity].owner end
    load_module("raven_core/server/modules/weaponhits.lua")
end

local function hit(times, data)
    data = data or {}
    data.weaponType = data.weaponType or PISTOL
    data.damageType = data.damageType or 3
    for _ = 1, times do
        now = now + 100
        handlers.weaponDamageEvent("7", data)
    end
end

test("weapon_hits_are_only_checked_when_turned_on", function()
    for _, value in ipairs({ false, "x", {}, { Enabled = false } }) do
        boot(value)
        eq(handlers.weaponDamageEvent, nil)
    end
    boot(nil)
    eq({ handlers.weaponDamageEvent, Core.WeaponLost }, {})
    boot(true, { CustomInventory = true })
    eq({ #warnings, handlers.weaponDamageEvent }, { 1 })
    boot(true)
    eq(type(handlers.weaponDamageEvent), "function")
end)

test("several_hits_with_a_weapon_nobody_gave_are_reported", function()
    boot(true)
    hit(2)
    eq(#reports, 0)
    hit(1)
    eq({ reports, cancelled }, { { { 7, "weaponHit", "WEAPON_PISTOL, 3 hits without owning it" } }, 0 })
    boot({ Enabled = true, Hits = 2, Block = true })
    hit(3)
    eq({ #reports, cancelled }, { 2, 2 })
end)

test("hits_far_apart_do_not_add_up", function()
    boot(true)
    hit(2)
    now = now + 40000
    hit(2)
    eq(#reports, 0)
end)

test("honest_shooters_are_left_alone", function()
    boot(true)
    owned.WEAPON_PISTOL = true
    hit(10)
    owned.WEAPON_PISTOL = nil
    Core.WeaponLost(7, "WEAPON_PISTOL")
    hit(10)
    eq(#reports, 0, "it was taken away a moment ago")
    now = now + 5000
    admins[7] = true
    hit(5)
    admins[7], exempted[7] = nil, "weapon"
    hit(5)
    exempted[7] = nil
    hit(5, { weaponType = UNARMED })
    hit(5, { weaponType = UNARMED & 0xFFFFFFFF })
    hit(5, { weaponType = 999 })
    ESX.Players[7].dropping = true
    hit(5)
    eq(#reports, 0)
    ESX.Players[7].dropping = nil
    hit(3)
    eq(#reports, 1)
end)

test("hits_of_peds_are_not_the_players", function()
    boot(true)
    hand[7] = nil
    hit(5)
    eq(#reports, 0, "not in the hand of the player")
    hand[7] = PISTOL
    hand[5] = PISTOL
    hit(5, { damageType = 2, parentGlobalId = 555 })
    eq(#reports, 0, "the event names another ped with that weapon")
    hand[7] = nil
    hit(3, { damageType = 2, parentGlobalId = 700 })
    eq(#reports, 1, "the event names the player")
end)

test("a_bomb_that_goes_off_later_is_no_cheat", function()
    boot(true)
    ESX.GetWeaponFromHash = function() return { name = "WEAPON_STICKYBOMB", throwable = true } end
    Core.WeaponLost(7, "WEAPON_STICKYBOMB")
    now = now + 20000
    hand[7] = nil
    hit(5, { damageType = 2, parentGlobalId = 700 })
    eq(#reports, 0)
    hand[7] = PISTOL
    hit(3, { damageType = 2, parentGlobalId = 700 })
    eq(#reports, 1, "in the hand it counts")
end)

test("a_new_character_starts_over", function()
    boot(true)
    hit(2)
    source = ""
    handlers["esx:playerLoaded"](7)
    hit(5)
    eq(#reports, 0, "grace for everything the last one had")
    now = now + 5000
    hit(2)
    eq(#reports, 0)
    hit(1)
    eq(#reports, 1)
end)

test("a_name_that_does_not_hold_up_excuses_nobody", function()
    for _, id in ipairs({ 555, 556, 800, 12345 }) do
        boot(true)
        hit(3, { damageType = 2, parentGlobalId = id })
        eq({ id, #reports }, { id, 1 })
        boot(true)
        hand[7] = nil
        hit(3, { damageType = 2, parentGlobalId = id })
        eq({ id, #reports }, { id, 0 })
    end
end)

test("a_weapon_missing_from_the_list_counts_on_foot_and_in_hand", function()
    boot(true)
    hit(5, { weaponType = TURRET })
    hand[7], vehicle[7] = TURRET, 50
    hit(5, { weaponType = TURRET })
    eq(#reports, 0)
    vehicle[7] = nil
    hit(3, { weaponType = TURRET & 0xFFFFFFFF })
    eq(reports[1][3], (TURRET & 0xFFFFFFFF) .. ", 3 hits without owning it")
end)

test("broken_events_and_strangers_do_nothing", function()
    boot(true)
    handlers.weaponDamageEvent("9", { weaponType = PISTOL })
    handlers.weaponDamageEvent("7", nil)
    handlers.weaponDamageEvent("7", { weaponType = "x" })
    handlers.weaponDamageEvent("7", { weaponType = 1.5 })
    hit(2)
    source = 7
    handlers.playerDropped()
    hit(2)
    eq(#reports, 0)
end)

test("removing_a_weapon_tells_the_check", function()
    boot(true)
    local gone = {}
    Core.WeaponLost = function(...) gone[#gone + 1] = { ... } end
    Core.MarkPlayerDirty = function() end
    Core.Ledger = function() end
    joaat, RemoveWeaponFromPed, SetPedAmmo = function() return 1 end, function() end, function() end
    local remove = load(__read("raven_core/server/classes/player/functions/removeWeapon.lua"))()
    local player = { source = 7, loadout = { { name = "WEAPON_PISTOL", label = "Pistol", components = {} } }, triggerEvent = function() end }
    remove(player, "WEAPON_BAT")
    remove(player, "WEAPON_PISTOL")
    eq(gone, { { 7, "WEAPON_PISTOL" } })
    Core.WeaponLost = nil
    player.loadout[1] = { name = "WEAPON_PISTOL", label = "Pistol", components = {} }
    remove(player, "WEAPON_PISTOL")
    eq(#player.loadout, 0)
end)
