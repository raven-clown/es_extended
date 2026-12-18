local now, timers, sent, handlers, netHandlers, exported

local function boot(interval, perTick)
    now, timers, sent, handlers, netHandlers, exported = 0, {}, {}, {}, {}, {}
    Config = { Accounts = {}, RateLimits = {}, InventorySyncInterval = interval, InventorySyncPerTick = perTick }
    Core = {}
    ESX = { Players = {} }
    GetGameTimer = function() return now end
    SetTimeout = function(ms, fn) timers[#timers + 1] = { at = now + (ms or 0), fn = fn } end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        handlers[name][#handlers[name] + 1] = fn
    end
    RegisterNetEvent = function(name, fn) netHandlers[name] = fn end
    TriggerClientEvent = function(name, target, ...) sent[#sent + 1] = { name, target, ... } end
    GetPlayerName = function(id) return "p" .. id end
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    load_module("raven_core/server/modules/guard.lua")
end

local function tick(ms)
    now = now + (ms or 0)
    local due, keep = {}, {}

    for i = 1, #timers do
        if timers[i].at <= now then
            due[#due + 1] = timers[i]
        else
            keep[#keep + 1] = timers[i]
        end
    end

    timers = keep

    for i = 1, #due do
        due[i].fn()
    end
end

local function join(id, inventory)
    local xPlayer = { source = id, inventory = inventory or {} }
    ESX.Players[id] = xPlayer
    return xPlayer
end

local function drop(id)
    source = id
    for _, fn in ipairs(handlers.playerDropped or {}) do
        fn("left")
    end
    ESX.Players[id] = nil
end

local function sorted(packet)
    local out = { packet[1] }
    local pairsList = {}

    for i = 2, #packet, 2 do
        pairsList[#pairsList + 1] = { packet[i], packet[i + 1] }
    end

    table.sort(pairsList, function(a, b) return a[1] < b[1] end)

    for i = 1, #pairsList do
        out[#out + 1] = pairsList[i][1]
        out[#out + 1] = pairsList[i][2]
    end

    return out
end

test("first_change_is_sent_at_once_with_rev_1", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 3)
    eq(sent, { { "esx:inventorySync", 1, { 1, "bread", 3 } } })
    eq(#timers, 0)
end)

test("changes_inside_the_window_are_coalesced_and_sent_when_it_ends", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    now = 10
    Core.QueueInventorySync(p, "bread", 2)
    Core.QueueInventorySync(p, "water", 5)
    Core.QueueInventorySync(p, "bread", 4)
    eq(#sent, 1)
    tick(39)
    eq(#sent, 1)
    tick(1)
    eq(#sent, 2)
    eq(sent[2][1], "esx:inventorySync")
    eq(sorted(sent[2][3]), { 2, "bread", 4, "water", 5 })
end)

test("a_quiet_player_gets_the_leading_edge_again", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    now = 50
    Core.QueueInventorySync(p, "bread", 2)
    eq(sent[2], { "esx:inventorySync", 1, { 2, "bread", 2 } })
end)

test("a_change_soon_after_a_send_waits_for_the_window", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    now = 49
    Core.QueueInventorySync(p, "bread", 2)
    eq(#sent, 1)
    tick(1)
    eq(sent[2], { "esx:inventorySync", 1, { 2, "bread", 2 } })
end)

test("rev_counts_packets_per_player", function()
    boot(50)
    local a, b = join(1), join(2)
    Core.QueueInventorySync(a, "bread", 1)
    Core.QueueInventorySync(b, "bread", 1)
    Core.QueueInventorySync(a, "bread", 2)
    tick(50)
    Core.QueueInventorySync(a, "bread", 3)
    tick(50)
    local revs = {}
    for i = 1, #sent do
        revs[#revs + 1] = sent[i][2] .. ":" .. sent[i][3][1]
    end
    eq(revs, { "1:1", "2:1", "1:2", "1:3" })
end)

test("interval_zero_sends_every_change", function()
    boot(0)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    Core.QueueInventorySync(p, "bread", 2)
    Core.QueueInventorySync(p, "water", 1)
    eq(sent, {
        { "esx:inventorySync", 1, { 1, "bread", 1 } },
        { "esx:inventorySync", 1, { 2, "bread", 2 } },
        { "esx:inventorySync", 1, { 3, "water", 1 } },
    })
    eq(#timers, 0)
end)

test("flush_sends_pending_changes_now", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    Core.QueueInventorySync(p, "bread", 2)
    Core.FlushInventory(p)
    eq(sent[2], { "esx:inventorySync", 1, { 2, "bread", 2 } })
    tick(50)
    eq(#sent, 2)
end)

test("flush_with_nothing_pending_sends_nothing", function()
    boot(50)
    local p = join(1)
    Core.FlushInventory(p)
    Core.QueueInventorySync(p, "bread", 1)
    Core.FlushInventory(p)
    eq(#sent, 1)
end)

test("flushed_player_queued_again_waits_a_full_window", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    now = 10
    Core.QueueInventorySync(p, "bread", 2)
    Core.FlushInventory(p)
    now = 20
    Core.QueueInventorySync(p, "bread", 3)
    tick(30)
    eq(#sent, 2)
    tick(10)
    eq(#sent, 3)
    eq(sent[3][3], { 3, "bread", 3 })
end)

test("flush_export_takes_a_player_id", function()
    boot(50)
    local p = join(7)
    Core.QueueInventorySync(p, "bread", 1)
    Core.QueueInventorySync(p, "bread", 2)
    exported.flushInventory(7)
    exported.flushInventory("7")
    exported.flushInventory(99)
    eq(#sent, 2)
    eq(sent[2][3], { 2, "bread", 2 })
end)

test("per_tick_cap_spreads_players_and_keeps_order", function()
    boot(50, 2)
    local players = {}
    for id = 1, 5 do
        players[id] = join(id)
        Core.QueueInventorySync(players[id], "bread", 1)
    end
    for id = 1, 5 do
        Core.QueueInventorySync(players[id], "bread", 2)
    end
    sent = {}
    tick(50)
    eq(#sent, 2)
    tick(0)
    eq(#sent, 4)
    tick(0)
    eq(#sent, 5)
    local order = {}
    for i = 1, #sent do
        order[i] = sent[i][2]
    end
    eq(order, { 1, 2, 3, 4, 5 })
    tick(100)
    eq(#sent, 5)
end)

test("cap_skips_flushed_and_dropped_players_without_using_a_slot", function()
    boot(50, 2)
    local players = {}
    for id = 1, 4 do
        players[id] = join(id)
        Core.QueueInventorySync(players[id], "bread", 1)
        Core.QueueInventorySync(players[id], "bread", 2)
    end
    Core.FlushInventory(players[1])
    drop(2)
    sent = {}
    tick(50)
    eq(#sent, 2)
    eq({ sent[1][2], sent[2][2] }, { 3, 4 })
end)

test("steady_traffic_over_the_cap_delivers_every_final_count_in_order", function()
    boot(50, 50)
    local players = {}
    for id = 1, 300 do
        players[id] = join(id)
    end
    for t = 1, 120 do
        for id = 1, 300 do
            Core.QueueInventorySync(players[id], "bread", t)
            Core.QueueInventorySync(players[id], "item" .. (t % 7), t)
        end
        tick(16)
    end
    local guard = 0
    while #timers > 0 and guard < 1000 do
        tick(16)
        guard = guard + 1
    end
    local last, revs = {}, {}
    for i = 1, #sent do
        local id, packet = sent[i][2], sent[i][3]
        eq(packet[1], (revs[id] or 0) + 1, "rev of " .. id)
        revs[id] = packet[1]
        for k = 2, #packet, 2 do
            if packet[k] == "bread" then
                last[id] = packet[k + 1]
            end
        end
    end
    for id = 1, 300 do
        eq(last[id], 120, "final bread of " .. id)
    end
end)

test("a_late_timer_loses_nothing", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    Core.QueueInventorySync(p, "bread", 2)
    Core.QueueInventorySync(p, "water", 9)
    tick(5000)
    eq(sorted(sent[2][3]), { 2, "bread", 2, "water", 9 })
end)

test("dropped_player_is_cleaned_up", function()
    boot(50)
    local p = join(1)
    Core.QueueInventorySync(p, "bread", 1)
    Core.QueueInventorySync(p, "bread", 2)
    drop(1)
    tick(50)
    eq(#sent, 1)
    local again = join(1)
    Core.QueueInventorySync(again, "bread", 1)
    eq(sent[2], { "esx:inventorySync", 1, { 1, "bread", 1 } })
end)

test("a_replaced_player_object_gets_no_stale_changes", function()
    boot(50)
    local old = join(1)
    Core.QueueInventorySync(old, "bread", 1)
    Core.QueueInventorySync(old, "bread", 2)
    local new = join(1)
    tick(50)
    eq(#sent, 1)
    Core.QueueInventorySync(new, "water", 1)
    eq(sent[2], { "esx:inventorySync", 1, { 1, "water", 1 } })
end)

test("resync_answers_with_the_full_inventory_and_next_rev", function()
    boot(50)
    local p = join(3, { bread = { name = "bread", count = 4 }, water = { name = "water", count = 1 } })
    Core.QueueInventorySync(p, "bread", 3)
    Core.QueueInventorySync(p, "bread", 4)
    source = 3
    netHandlers["esx:inventoryResync"]()
    eq(sent[2], { "esx:inventoryFull", 3, 2, { bread = 4, water = 1 } })
    tick(50)
    eq(#sent, 2)
    Core.QueueInventorySync(p, "water", 2)
    tick(50)
    eq(sent[3], { "esx:inventorySync", 3, { 3, "water", 2 } })
end)

test("resync_is_rate_limited_per_player", function()
    boot(50)
    join(3, {})
    join(4, {})
    source = 3
    netHandlers["esx:inventoryResync"]()
    netHandlers["esx:inventoryResync"]()
    netHandlers["esx:inventoryResync"]()
    source = 4
    netHandlers["esx:inventoryResync"]()
    eq(#sent, 3)
    now = 10000
    source = 3
    netHandlers["esx:inventoryResync"]()
    eq(#sent, 4)
end)

test("resync_from_a_player_not_loaded_is_ignored", function()
    boot(50)
    source = 9
    netHandlers["esx:inventoryResync"]()
    eq(#sent, 0)
end)

local function loadPlayers()
    Core.LoadFunctionFolder = function() end
    Core.PlayerFunctionOverrides = {}
    Config.Functions = { Player = {} }
    Config.MaxWeight = 24
    Player = function() return { state = { set = function() end } } end
    ExecuteCommand = function() end
    ESX.Trace = function() end
    load_module("raven_core/server/classes/player/players.lua")
end

test("trigger_event_sends_pending_items_first", function()
    boot(50)
    loadPlayers()
    local xPlayer = CreateExtendedPlayer({ playerId = 5, identifier = "x", license = "l", group = "user", name = "n", job = { name = "j", grade = 0 }, accounts = {}, inventory = {}, loadout = {}, metadata = {} })
    ESX.Players[5] = xPlayer
    Core.QueueInventorySync(xPlayer, "bread", 1)
    Core.QueueInventorySync(xPlayer, "bread", 2)
    xPlayer.triggerEvent("shop:bought", "bread")
    eq(sent[2], { "esx:inventorySync", 5, { 2, "bread", 2 } })
    eq(sent[3], { "shop:bought", 5, "bread" })
    xPlayer.triggerEvent("other")
    eq(#sent, 4)
end)
