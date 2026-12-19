local CATALOG = {
    bread = { "Bread", 0.5, -1 },
    water = { "Water", 0.5 },
}

local net, fired, toServer, threads, notes

local function loadEvents(compat)
    net, fired, toServer, threads, notes = {}, {}, {}, {}, {}
    Config = { InventoryNotifyLimit = 8 }
    load_module("raven_core/config/compat.lua")

    for key, value in pairs(compat or {}) do
        Config.Compat[key] = value
    end

    Core = {
        ItemCatalog = function() return CATALOG end,
        AwaitItemCatalog = function() return true end,
        ApplyWeaponCosmetics = function() end,
    }
    ESX = {
        PlayerData = {},
        serverId = 12,
        UI = { ShowInventoryItemNotification = function(add, label, count) notes[#notes + 1] = { add, label, count } end },
        SecureNetEvent = function(name, fn) net[name] = fn end,
        RegisterClientCallback = function() end,
        SetPlayerData = function(key, val) ESX.PlayerData[key] = val end,
    }
    load_module("raven_core/shared/modules/catalog.lua")
    SetTimeout = function() end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    AddEventHandler = function() end
    AddStateBagChangeHandler = function() end
    TriggerEvent = function(name, ...) fired[#fired + 1] = { name, ... } end
    TriggerServerEvent = function(name, ...) toServer[#toServer + 1] = { name, ... } end
    GetGameTimer = function() return 0 end
    CreateThread = function(fn) threads[#threads + 1] = fn end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    local code = __read("raven_core/client/modules/events.lua"):gsub("`[%w_]+`", "0")
    assert(load(code, "@events.lua"))()
end

local function login(counts)
    net["esx:playerLoad"]({ inventory = counts }, false, {})
    fired, notes = {}, {}
end

local function named(name)
    local out = {}
    for _, call in ipairs(fired) do
        if call[1] == name then
            out[#out + 1] = call
        end
    end
    return out
end

local function count(name)
    for _, entry in ipairs(ESX.PlayerData.inventory) do
        if entry.name == name then
            return entry.count
        end
    end
    return 0
end

test("sync_fires_local_item_events_by_default", function()
    loadEvents()
    login({ bread = 1, water = 2 })
    net["esx:inventorySync"]({ 1, "bread", 3, "water", 0 })
    eq(named("esx:addInventoryItem"), { { "esx:addInventoryItem", "bread", 3 } })
    eq(named("esx:removeInventoryItem"), { { "esx:removeInventoryItem", "water", 0 } })
    eq(#named("esx:onAddInventoryItem"), 0)
end)

test("net_item_events_switch_stops_the_local_copies_after_sync", function()
    loadEvents({ ItemNetEvents = true })
    login({ bread = 1, water = 2 })
    net["esx:inventorySync"]({ 1, "bread", 3, "water", 0 })
    eq(count("bread"), 3)
    eq(#named("esx:addInventoryItem"), 0)
    eq(#named("esx:removeInventoryItem"), 0)
    eq(#notes, 2)
end)

test("net_item_event_before_its_sync_packet_notifies_once", function()
    loadEvents({ ItemNetEvents = true })
    login({ bread = 1 })
    net["esx:addInventoryItem"]("bread", 4)
    net["esx:inventorySync"]({ 1, "bread", 4 })
    eq(count("bread"), 4)
    eq(notes, { { true, "Bread", 3 } })
    net["esx:removeInventoryItem"]("bread", 0)
    net["esx:inventorySync"]({ 2, "bread", 0 })
    eq(count("bread"), 0)
    eq(#notes, 2)
end)

test("full_inventory_still_fires_local_events_with_the_net_switch_on", function()
    loadEvents({ ItemNetEvents = true })
    login({ bread = 1 })
    net["esx:inventoryFull"](5, { bread = 2 })
    eq(named("esx:addInventoryItem"), { { "esx:addInventoryItem", "bread", 2 } })
end)

test("net_item_events_before_the_player_loads_are_ignored", function()
    loadEvents({ ItemNetEvents = true })
    net["esx:addInventoryItem"]("bread", 4)
    net["esx:removeInventoryItem"]("bread", 0)
    eq(ESX.PlayerData.inventory, nil)
    eq(#fired + #notes, 0)
end)

test("client_on_add_fires_with_player_id_name_and_total_when_a_count_goes_up", function()
    loadEvents({ ClientOnAddItem = true })
    login({ bread = 1, water = 2 })
    net["esx:inventorySync"]({ 1, "bread", 3, "water", 1 })
    eq(named("esx:onAddInventoryItem"), { { "esx:onAddInventoryItem", 12, "bread", 3 } })
    net["esx:inventoryFull"](2, { bread = 3, water = 4 })
    eq(named("esx:onAddInventoryItem")[2], { "esx:onAddInventoryItem", 12, "water", 4 })
end)

test("client_on_add_follows_net_item_events_when_both_are_on", function()
    loadEvents({ ClientOnAddItem = true, ItemNetEvents = true })
    login({})
    net["esx:addInventoryItem"]("bread", 2)
    net["esx:inventorySync"]({ 1, "bread", 2 })
    net["esx:removeInventoryItem"]("bread", 1)
    eq(named("esx:onAddInventoryItem"), { { "esx:onAddInventoryItem", 12, "bread", 2 } })
end)

local function runWeaponLoops(ammoSequence)
    ESX.PlayerLoaded = true
    ESX.PlayerData.ped = 1
    ESX.GetWeaponFromHash = function() return { name = "WEAPON_PISTOL" } end
    GetSelectedPedWeapon = function() return 5 end
    local i = 0
    GetAmmoInPedWeapon = function()
        i = math.min(i + 1, #ammoSequence)
        return ammoSequence[i]
    end
    GetPedParachuteState = function() return 1 end
    Wait = function() error("stop") end
    StartServerSyncLoops()
    for _, thread in ipairs(threads) do
        pcall(thread)
    end
end

test("core_reports_ammo_by_default", function()
    loadEvents()
    runWeaponLoops({ 10, 9 })
    eq(toServer, { { "esx:updateWeaponAmmo", "WEAPON_PISTOL", 9 }, { "esx:updateWeaponAmmo", "GADGET_PARACHUTE", 0 } })
end)

test("core_stops_reporting_ammo_when_the_inventory_owns_it", function()
    loadEvents({ InventoryOwnsAmmo = true })
    local applied = 0
    Core.ApplyWeaponCosmetics = function() applied = applied + 1 end
    runWeaponLoops({ 10, 9 })
    eq(toServer, {})
    eq(applied, 1)
end)
