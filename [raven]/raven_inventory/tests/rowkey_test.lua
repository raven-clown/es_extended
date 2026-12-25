local keys, handlers, out, sent = {}, {}, {}, {}
local invoker

local function load()
    keys, handlers, out, sent = {}, {}, {}, {}
    local now = 0
    Inv = { HotbarShown = function() end, IsDead = function() return false end }
    Config = {
        Shortcuts = { enabled = true, slots = 7, toggleKey = "TAB" }, Locale = { GAME = { hotbar_slot = "Slot %d", hotbar_row = "Row" } },
        FrameworkLoaded = function() return true end, FrameworkKey = function(name, _, _, run) keys[name] = run end,
    }
    GetGameTimer = function() now = now + 100 return now end
    GetInvokingResource = function() return invoker end
    GetCurrentResourceName = function() return "raven_inventory" end
    RegisterNUICallback = function() end
    SendNUIMessage = function(message) sent[#sent + 1] = message.mode end
    SetTimeout = function() end
    AddEventHandler = function(name, run) handlers[name] = run end
    exports = function(name, run) out[name] = run end
    load_module("raven_inventory/client/shortcuts.lua")
end

local function twice()
    keys.raven_shortcut_toggle()
    keys.raven_shortcut_toggle()
    return #sent
end

test("the_key_of_the_row_is_off_until_every_resource_gives_it_back", function()
    load()
    eq(twice(), 1)
    invoker = "a"
    out.rowKey(false)
    invoker = "b"
    out.rowKey(false)
    eq(twice(), 1)
    out.rowKey(true)
    eq(twice(), 1)
    invoker = "a"
    out.rowKey(true)
    eq(twice(), 2)
end)

test("a_resource_that_stops_gives_the_key_back", function()
    load()
    invoker = "a"
    out.rowKey(false)
    eq(twice(), 0)
    handlers.onClientResourceStop("a")
    eq(twice(), 1)
end)
