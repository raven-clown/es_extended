local fired, handlers

local function boot(compat)
    fired, handlers = {}, {}
    Config = {}
    load_module("raven_core/config/compat.lua")

    for key, value in pairs(compat or {}) do
        Config.Compat[key] = value
    end

    Core = { RegisterPlayerMethod = function() end, MarkPlayerDirty = function() end, CommandSuggestions = {} }
    ESX = { Players = {} }
    AddEventHandler = function(name, fn) handlers[name] = fn end
    TriggerEvent = function(...) fired[#fired + 1] = { ... } end
    TriggerClientEvent = function() end
    TriggerLatentClientEvent = function() end
    ExecuteCommand = function() end
    Player = function() return { state = { set = function() end } } end
    load_module("raven_core/server/modules/compat.lua")
end

local setName = load_module("raven_core/server/classes/player/functions/setName.lua")
local setGroup = load_module("raven_core/server/classes/player/functions/setGroup.lua")

local function player()
    local self = { source = 4, name = "Old Name", group = "user", license = "steam:a" }
    self.triggerEvent = function() end
    return self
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

test("set_name_fires_the_name_event_with_id_and_new_name", function()
    boot()
    local p = player()
    setName(p, "New Name")
    eq(p.name, "New Name")
    eq(named("nc:setPlayerName"), { { "nc:setPlayerName", 4, "New Name" } })
end)

test("set_group_fires_the_group_event_after_the_core_event", function()
    boot()
    local p = player()
    setGroup(p, "admin")
    eq(named("nc:setPlayerGroup"), { { "nc:setPlayerGroup", 4, "admin", "user" } })
    eq({ fired[1][1], fired[2][1] }, { "esx:playerDataChanged", "esx:setGroup" })
    eq(fired[#fired][1], "nc:setPlayerGroup")
end)

test("load_announces_name_then_group_without_a_last_group", function()
    boot()
    local p = player()
    Core.AnnouncePlayerLoaded(p)
    eq(fired, { { "nc:setPlayerName", 4, "Old Name" }, { "nc:setPlayerGroup", 4, "user" } })
end)

test("nothing_is_fired_when_the_switch_is_off", function()
    boot({ NameGroupEvents = false })
    local p = player()
    setName(p, "X")
    setGroup(p, "admin")
    Core.AnnouncePlayerLoaded(p)
    eq(#named("nc:setPlayerName"), 0)
    eq(#named("nc:setPlayerGroup"), 0)
    eq(named("esx:setGroup"), { { "esx:setGroup", 4, "admin", "user" } })
end)

test("item_changes_stay_off_the_net_by_default", function()
    boot()
    eq(handlers["esx:onAddInventoryItem"], nil)
    eq(handlers["esx:onRemoveInventoryItem"], nil)
end)

test("net_item_events_send_each_change_to_the_owner_as_name_and_total", function()
    boot({ ItemNetEvents = true })
    local sent = {}
    TriggerClientEvent = function(...) sent[#sent + 1] = { ... } end
    source = ""
    handlers["esx:onAddInventoryItem"](4, "bread", 3)
    handlers["esx:onRemoveInventoryItem"](4, "bread", 0)
    source = 9
    handlers["esx:onAddInventoryItem"](4, "bread", 99)
    source = nil
    handlers["esx:onAddInventoryItem"]("4", "bread", 1)
    eq(sent, { { "esx:addInventoryItem", 4, "bread", 3 }, { "esx:removeInventoryItem", 4, "bread", 0 } })
end)

test("loaded_announces_after_the_player_is_registered_and_before_player_loaded", function()
    local code = __read("raven_core/server/loaded.lua")
    local registered = code:find("ESX.Players[playerId] = xPlayer", 1, true)
    local announced = code:find("Core.AnnouncePlayerLoaded(xPlayer)", 1, true)
    local loaded = code:find('TriggerEvent("esx:playerLoaded"', 1, true)
    assert(registered and announced and loaded, "markers missing")
    assert(registered < announced and announced < loaded, "announce must sit between registering the player and esx:playerLoaded")
end)
