local CATALOG = {
    aed = { "AED", 1, 5 },
    bread = { "Bread", 0.5, -1 },
    water = { "Water", 0.5 },
}

local net, local_, fired, toServer, now, dataSets, timers

local function stubClient()
    net, local_, fired, toServer, now, dataSets, timers = {}, {}, {}, {}, 0, {}, {}
    SetTimeout = function(ms, fn) timers[#timers + 1] = { at = now + ms, fn = fn } end
    Config = { InventoryNotifyLimit = 8 }
    Core = {
        ItemCatalog = function() return CATALOG end,
        AwaitItemCatalog = function() return true end,
    }
    ESX = {
        PlayerData = {},
        UI = { ShowInventoryItemNotification = function() end },
        SecureNetEvent = function(name, fn) net[name] = fn end,
        RegisterClientCallback = function() end,
        SetPlayerData = function(key, val)
            ESX.PlayerData[key] = val
            dataSets[#dataSets + 1] = key
        end,
    }
    load_module("raven_core/shared/modules/catalog.lua")
    RegisterNetEvent = function(name, fn) net[name] = fn end
    AddEventHandler = function(name, fn) local_[name] = fn end
    AddStateBagChangeHandler = function() end
    TriggerEvent = function(name, ...) fired[#fired + 1] = { name, ... } end
    TriggerServerEvent = function(name, ...) toServer[#toServer + 1] = { name, ... } end
    GetGameTimer = function() return now end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
end

local function loadEvents()
    stubClient()
    local code = __read("raven_core/client/modules/events.lua"):gsub("`[%w_]+`", "0")
    assert(load(code, "@events.lua"))()
end

local function login(counts)
    net["esx:playerLoad"]({ inventory = counts }, false, {})
    fired = {}
end

local function counts()
    local out = {}
    for _, entry in ipairs(ESX.PlayerData.inventory) do
        out[entry.name] = entry.count
    end
    return out
end

local function entry(name)
    for _, e in ipairs(ESX.PlayerData.inventory) do
        if e.name == name then
            return e
        end
    end
end

test("first_packet_after_login_sets_the_baseline", function()
    loadEvents()
    login({ bread = 1 })
    net["esx:inventorySync"]({ 40, "bread", 3 })
    eq(counts(), { bread = 3 })
    eq(#toServer, 0)
    net["esx:inventorySync"]({ 41, "water", 2 })
    eq(counts(), { bread = 3, water = 2 })
    eq(#toServer, 0)
end)

test("new_entries_carry_the_catalog_limit", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "aed", 2, "water", 1 })
    eq(entry("aed"), { name = "aed", count = 2, label = "AED", weight = 1, limit = 5 })
    eq(entry("water").limit, nil)
end)

test("a_gap_applies_newer_counts_and_asks_for_the_full_inventory", function()
    loadEvents()
    login({ bread = 1 })
    net["esx:inventorySync"]({ 1, "bread", 2 })
    net["esx:inventorySync"]({ 3, "bread", 5 })
    eq(counts(), { bread = 5 })
    eq(toServer, { { "esx:inventoryResync" } })
end)

test("an_older_rev_is_not_applied_and_asks_for_the_full_inventory", function()
    loadEvents()
    login({ bread = 1 })
    net["esx:inventorySync"]({ 5, "bread", 2 })
    net["esx:inventorySync"]({ 4, "bread", 9 })
    net["esx:inventorySync"]({ 5, "bread", 9 })
    eq(counts(), { bread = 2 })
    eq(#toServer, 1)
end)

local function advanceTo(at)
    now = at
    local ran = true
    while ran do
        ran = false
        for i = 1, #timers do
            if timers[i].at <= now then
                table.remove(timers, i).fn()
                ran = true
                break
            end
        end
    end
end

test("resync_requests_are_limited_to_one_per_three_seconds", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventorySync"]({ 3, "bread", 2 })
    net["esx:inventoryFull"](3, { bread = 2 })
    now = 2999
    net["esx:inventorySync"]({ 5, "bread", 3 })
    eq(#toServer, 1)
    now = 3000
    net["esx:inventorySync"]({ 7, "bread", 4 })
    eq(#toServer, 2)
end)

test("a_throttled_resync_is_sent_once_the_gap_has_passed", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventorySync"]({ 3, "bread", 2 })
    advanceTo(100)
    net["esx:inventoryFull"](3, { bread = 2 })
    advanceTo(1000)
    net["esx:inventorySync"]({ 5, "bread", 3 })
    advanceTo(1500)
    net["esx:inventorySync"]({ 7, "bread", 4 })
    advanceTo(2000)
    net["esx:inventorySync"]({ 9, "bread", 5 })
    eq(#toServer, 1)
    eq(#timers, 1)
    advanceTo(2999)
    eq(#toServer, 1)
    advanceTo(3000)
    eq(toServer, { { "esx:inventoryResync" }, { "esx:inventoryResync" } })
    advanceTo(30000)
    eq(#toServer, 2)
    eq(#timers, 0)
end)

test("no_second_resync_while_the_answer_is_on_its_way", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventorySync"]({ 3, "bread", 2 })
    advanceTo(3000)
    net["esx:inventorySync"]({ 5, "bread", 3 })
    advanceTo(5000)
    net["esx:inventorySync"]({ 7, "bread", 4 })
    advanceTo(9999)
    eq(#toServer, 1)
    eq(#timers <= 1, true)
    advanceTo(10000)
    eq(#toServer, 2)
    advanceTo(40000)
    eq(#toServer, 2)
end)

test("a_lost_answer_allows_another_request_later", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventorySync"]({ 3, "bread", 2 })
    advanceTo(12000)
    net["esx:inventorySync"]({ 5, "bread", 3 })
    eq(#toServer, 2)
end)

test("an_answer_cancels_a_waiting_retry", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventorySync"]({ 3, "bread", 2 })
    advanceTo(1000)
    net["esx:inventorySync"]({ 5, "bread", 3 })
    advanceTo(2000)
    net["esx:inventoryFull"](5, { bread = 3 })
    advanceTo(40000)
    eq(#toServer, 1)
end)

test("login_cancels_a_waiting_retry", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventorySync"]({ 3, "bread", 2 })
    advanceTo(1000)
    net["esx:inventorySync"]({ 5, "bread", 3 })
    login({})
    advanceTo(40000)
    eq(#toServer, 1)
end)

test("full_inventory_listeners_see_the_new_inventory", function()
    loadEvents()
    login({ bread = 2, water = 1 })
    local seen = {}
    TriggerEvent = function(name, item)
        local e = entry(item)
        seen[#seen + 1] = { name, item, e and e.count or 0 }
    end
    net["esx:inventoryFull"](8, { bread = 5, aed = 3 })
    table.sort(seen, function(a, b) return a[1] .. a[2] < b[1] .. b[2] end)
    eq(seen, { { "esx:addInventoryItem", "aed", 3 }, { "esx:addInventoryItem", "bread", 5 }, { "esx:removeInventoryItem", "water", 0 } })
end)

test("login_resets_the_baseline", function()
    loadEvents()
    login({})
    net["esx:inventorySync"]({ 9, "bread", 1 })
    login({})
    net["esx:inventorySync"]({ 1, "bread", 1 })
    eq(counts(), { bread = 1 })
    eq(#toServer, 0)
end)

test("full_inventory_replaces_the_list_and_fires_changes", function()
    loadEvents()
    login({ bread = 2, water = 1 })
    net["esx:inventoryFull"](8, { bread = 2, aed = 3 })
    eq(counts(), { bread = 2, aed = 3 })
    eq(entry("aed").limit, 5)
    table.sort(fired, function(a, b) return a[1] .. a[2] < b[1] .. b[2] end)
    eq(fired, { { "esx:addInventoryItem", "aed", 3 }, { "esx:removeInventoryItem", "water", 0 } })
    eq(dataSets, { "inventory" })
    net["esx:inventorySync"]({ 9, "bread", 1 })
    eq(counts(), { bread = 1, aed = 3 })
    eq(#toServer, 0)
end)

test("packets_before_login_are_ignored", function()
    loadEvents()
    net["esx:inventorySync"]({ 1, "bread", 1 })
    net["esx:inventoryFull"](1, { bread = 1 })
    eq(ESX.PlayerData.inventory, nil)
    eq(#toServer, 0)
end)

test("malformed_packets_are_ignored", function()
    loadEvents()
    login({ bread = 1 })
    net["esx:inventorySync"]("x")
    net["esx:inventorySync"]({ "bread", 2 })
    net["esx:inventoryFull"](2, "x")
    eq(counts(), { bread = 1 })
end)

test("legacy_add_event_entries_carry_the_limit", function()
    loadEvents()
    login({})
    net["esx:addInventoryItem"]("aed", 2, false, "AED", 1)
    eq(entry("aed"), { name = "aed", count = 2, label = "AED", weight = 1, limit = 5 })
end)

local function loadCore()
    stubClient()
    local itemInfo = function(_, name)
        local def = CATALOG[name]
        if def then
            return def[1], def[2], def[3]
        end
    end
    local shared = ESX
    exports = { raven_core = { getSharedObject = function() return shared end, GetItemInfo = itemInfo } }
    GetCurrentResourceName = function() return "other" end
    GetInvokingResource = function() return "raven_core" end
    IsDuplicityVersion = function() return false end
    GetResourceState = function() return "started" end
    LoadResourceFile = function() return "return {}" end
    ESX.IsPlayerLoaded = function() return false end
    ESX.GetPlayerData = function() return {} end
    ESX.Trace = function() end
    load_module("raven_core/core.lua")
    ESX.PlayerData = { inventory = {} }
end

test("imports_skip_the_rev_and_apply_counts", function()
    loadCore()
    ESX.PlayerData.inventory = { { name = "bread", count = 1, label = "Bread", weight = 0.5, limit = -1 } }
    net["esx:inventorySync"]({ 12, "bread", 4, "aed", 2 })
    eq(counts(), { bread = 4, aed = 2 })
    eq(entry("aed"), { name = "aed", count = 2, label = "AED", weight = 1, limit = 5 })
    net["esx:inventorySync"]({ 13, "bread", 0 })
    eq(counts(), { aed = 2 })
end)

test("imports_replace_the_inventory_on_full", function()
    loadCore()
    ESX.PlayerData.inventory = { { name = "bread", count = 1, label = "Bread", weight = 0.5, limit = -1 } }
    net["esx:inventoryFull"](3, { aed = 1, water = 2 })
    eq(counts(), { aed = 1, water = 2 })
    eq(entry("aed").limit, 5)
    eq(entry("water").label, "Water")
end)

test("imports_legacy_add_event_entries_carry_the_limit", function()
    loadCore()
    net["esx:addInventoryItem"]("aed", 2, false, "AED", 1)
    eq(entry("aed"), { name = "aed", count = 2, label = "AED", weight = 1, limit = 5 })
end)

test("get_item_info_returns_label_weight_and_limit", function()
    stubClient()
    local registered = {}
    exports = setmetatable({}, { __call = function(_, name, fn) registered[name] = fn end })
    CreateThread = function() end
    SetResourceKvp = function() end
    GlobalState = {}
    json = { encode = function() return "" end }
    load_module("raven_core/client/modules/catalog.lua")
    net["esx:itemCatalog"]("abcd1234", CATALOG)
    eq({ registered.GetItemInfo("aed") }, { "AED", 1, 5 })
    eq({ registered.GetItemInfo("water") }, { "Water", 0.5 })
    eq({ registered.GetItemInfo("nope") }, {})
end)
