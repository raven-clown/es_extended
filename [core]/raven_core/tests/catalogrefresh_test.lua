local refresh = load_module("raven_core/server/functions/RefreshItems.lua")

local ROWS = {
    { name = "aed", label = "AED", weight = 2, limit = -1 },
    { name = "bread", label = "Bread", weight = 1, limit = 10 },
}

test("refresh_fires_items_refreshed_after_the_swap_and_the_player_update", function()
    ESX = { Players = {} }
    load_module("raven_core/shared/modules/catalog.lua")
    Core = {}
    Config = {}
    GlobalState = {}
    MySQL = { query = { await = function() return ROWS end } }
    local p = { inventory = { aed = { name = "aed", count = 2, label = "old", weight = 3, limit = -1 } }, weight = 6 }
    ESX.Players[1] = p
    local seen = {}
    TriggerEvent = function(name, ...)
        seen[#seen + 1] = {
            name = name,
            args = select("#", ...),
            label = ESX.Items.aed and ESX.Items.aed.label,
            held = p.inventory.aed.label,
            weight = p.weight,
            version = GlobalState["esx:items"],
        }
    end
    eq(refresh(), 2)
    eq(seen, { { name = "esx:itemsRefreshed", args = 0, label = "AED", held = "AED", weight = 4, version = Core.ItemCatalogVersion } })
end)

test("refresh_fires_items_refreshed_on_every_call", function()
    local names = {}
    TriggerEvent = function(name) names[#names + 1] = name end
    refresh()
    refresh()
    eq(names, { "esx:itemsRefreshed", "esx:itemsRefreshed" })
end)

test("version_tells_large_integers_apart", function()
    ESX = {}
    load_module("raven_core/shared/modules/catalog.lua")
    eq(ESX.CatalogVersion({ a = { "A", 1, 1000000 } }) ~= ESX.CatalogVersion({ a = { "A", 1, 1000001 } }), true)
    eq(ESX.CatalogVersion({ a = { "A", 123456789 } }) ~= ESX.CatalogVersion({ a = { "A", 123456780 } }), true)
end)

test("version_tells_close_fractions_apart", function()
    eq(ESX.CatalogVersion({ a = { "A", 0.1234567 } }) ~= ESX.CatalogVersion({ a = { "A", 0.1234568 } }), true)
end)

test("version_survives_a_json_round_trip_of_a_long_fraction", function()
    eq(ESX.CatalogVersion({ a = { "A", 0.10000000149011612 } }), ESX.CatalogVersion({ a = { "A", 0.10000000149012 } }))
end)

test("version_treats_whole_floats_as_integers", function()
    eq(ESX.CatalogVersion({ a = { "A", 1000001.0, 5.0 } }), ESX.CatalogVersion({ a = { "A", 1000001, 5 } }))
    eq(ESX.CatalogVersion({ a = { "A", -0.0 } }), ESX.CatalogVersion({ a = { "A", 0 } }))
end)

local net, timers, sent, now, bagHandler, rolls

local function client(spread)
    net, timers, sent, now, rolls = {}, {}, {}, 0, {}
    Config = { CatalogRefreshSpread = spread }
    Core = {}
    ESX = { PlayerData = {}, SecureNetEvent = function(name, fn) net[name] = fn end, SetPlayerData = function(k, v) ESX.PlayerData[k] = v end }
    load_module("raven_core/shared/modules/catalog.lua")
    GlobalState = {}
    exports = setmetatable({}, { __call = function() end })
    CreateThread = function() end
    Wait = function(ms) now = now + ms end
    GetGameTimer = function() return now end
    GetResourceKvpString = function() return nil end
    SetResourceKvp = function() end
    json = { encode = function() return "" end, decode = function() return nil end }
    SetTimeout = function(ms, fn) timers[#timers + 1] = { at = now + ms, ms = ms, fn = fn } end
    AddStateBagChangeHandler = function(_, _, fn) bagHandler = fn end
    TriggerServerEvent = function(name, known) sent[#sent + 1] = { name, known } end
    math.random = function(a, b)
        rolls[#rolls + 1] = { a, b }
        return 4000
    end
    load_module("raven_core/client/modules/catalog.lua")
end

local function advance(ms)
    now = now + ms
    local ran = true
    while ran do
        ran = false
        for i = 1, #timers do
            if timers[i].at <= now then
                local t = table.remove(timers, i)
                t.fn()
                ran = true
                break
            end
        end
    end
end

local function publish(v)
    GlobalState["esx:items"] = v
    bagHandler()
end

local DATA = { aed = { "AED", 1, 5 } }

test("first_catalog_at_join_is_fetched_at_once", function()
    client(15000)
    publish("v1")
    advance(0)
    eq(sent, { { "esx:itemCatalog", nil } })
    eq(#rolls, 0)
end)

test("runtime_refresh_waits_a_random_spread_before_fetching", function()
    client(15000)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    sent = {}
    publish("v2")
    advance(0)
    eq(sent, {})
    eq(rolls, { { 0, 14999 } })
    advance(3999)
    eq(sent, {})
    advance(1)
    eq(sent, { { "esx:itemCatalog", "v1" } })
end)

test("changes_during_the_wait_end_in_one_fetch_for_the_newest", function()
    client(15000)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    sent = {}
    publish("v2")
    advance(0)
    advance(1000)
    publish("v3")
    advance(1000)
    publish("v4")
    advance(0)
    eq(#rolls, 1)
    eq(#timers, 1)
    advance(2000)
    eq(sent, { { "esx:itemCatalog", "v1" } })
    net["esx:itemCatalog"]("v4", DATA)
    eq(Core.ItemCatalog(), DATA)
    advance(20000)
    eq(#sent, 1)
end)

test("each_new_refresh_after_an_answer_gets_its_own_spread", function()
    client(15000)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    publish("v2")
    advance(0)
    advance(4000)
    eq(#sent, 2)
    net["esx:itemCatalog"]("v2", DATA)
    sent = {}
    publish("v3")
    advance(0)
    eq(#rolls, 2)
    eq(sent, {})
    advance(4000)
    eq(sent, { { "esx:itemCatalog", "v2" } })
end)

test("a_spread_of_zero_fetches_at_once", function()
    client(0)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    sent = {}
    publish("v2")
    advance(0)
    eq(sent, { { "esx:itemCatalog", "v1" } })
    eq(#rolls, 0)
end)

test("a_missing_spread_uses_the_default", function()
    client(nil)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    publish("v2")
    advance(0)
    eq(rolls, { { 0, 14999 } })
end)

test("going_back_to_the_held_version_during_the_wait_fetches_nothing", function()
    client(15000)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    sent = {}
    publish("v2")
    advance(0)
    publish("v1")
    advance(5000)
    eq(sent, {})
    publish("v3")
    advance(0)
    eq(#rolls, 2)
end)

test("await_at_login_does_not_sit_out_the_spread", function()
    client(15000)
    publish("v1")
    advance(0)
    net["esx:itemCatalog"]("v1", DATA)
    publish("v2")
    advance(0)
    local before = now
    eq(Core.AwaitItemCatalog(5000), true)
    eq(now - before < 5000, true)
end)
