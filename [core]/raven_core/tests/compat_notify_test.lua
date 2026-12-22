local exported, handlers, states, feed, calls

local function boot(notify, resourceStates)
    exported, handlers, feed, calls = {}, {}, {}, {}
    states = resourceStates or {}
    Config = {}
    load_module("raven_core/config/compat.lua")

    for key, value in pairs(notify or {}) do
        Config.Compat.Notify[key] = value
    end

    Core = {}
    ESX = {}
    GetCurrentResourceName = function() return "raven_core" end
    GetResourceState = function(name) return states[name] or "missing" end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    BeginTextCommandThefeedPost = function(entry) feed[#feed + 1] = { "begin", entry } end
    AddTextComponentSubstringPlayerName = function(text) feed[#feed + 1] = { "text", text } end
    EndTextCommandThefeedPostTicker = function(blink, brief) feed[#feed + 1] = { "end", blink, brief } end

    local function target(resource)
        return setmetatable({}, {
            __index = function(_, exportName)
                return function(_, ...)
                    calls[#calls + 1] = { resource, exportName, ... }
                end
            end,
        })
    end

    exports = setmetatable({}, {
        __call = function(_, name, fn) exported[name] = fn end,
        __index = function(_, resource) return target(resource) end,
    })
    load_module("raven_core/client/modules/notify.lua")
end

test("esx_notify_gets_the_notification_when_it_runs", function()
    boot(nil, { esx_notify = "started" })
    Core.Notify(nil, nil, "hello", "Title", "top-right")
    eq(calls, { { "esx_notify", "Notify", "info", 5000, "hello", "Title", "top-right" } })
    eq(feed, {})
end)

test("the_game_feed_is_used_when_no_notify_resource_runs", function()
    boot()
    Core.Notify("error", 3000, "hello")
    eq(calls, {})
    eq(feed, { { "begin", "STRING" }, { "text", "hello" }, { "end", false, true } })
end)

test("the_feed_puts_the_title_above_the_message", function()
    boot()
    Core.Notify("info", 3000, "body", "Head")
    eq(feed[2], { "text", "Head~n~body" })
end)

test("a_configured_resource_wins_while_it_is_started", function()
    boot({ resource = "my_notify", export = "Push" }, { my_notify = "started", esx_notify = "started" })
    Core.Notify("success", 2000, "done")
    eq(calls, { { "my_notify", "Push", "success", 2000, "done" } })
end)

test("a_configured_resource_that_is_stopped_falls_back", function()
    boot({ resource = "my_notify" }, { my_notify = "stopped", esx_notify = "started" })
    Core.Notify("success", 2000, "done")
    eq(calls, { { "esx_notify", "Notify", "success", 2000, "done" } })
end)

test("the_core_itself_as_resource_is_ignored", function()
    boot({ resource = "raven_core" }, { raven_core = "started" })
    Core.Notify("info", 1000, "x")
    eq(calls, {})
    eq(#feed, 3)
end)

test("raven_notify_comes_before_esx_notify", function()
    boot(nil, { raven_notify = "started", esx_notify = "started" })
    Core.Notify("error", 3000, "no", nil, nil)
    eq(calls, { { "raven_notify", "Notify", "error", 3000, "no" } })
end)

test("items_go_to_raven_notify_only_while_it_runs", function()
    boot(nil, { raven_notify = "started" })
    eq(Core.NotifyItem("bread", "Bread", -2), true)
    eq(calls, { { "raven_notify", "item", "bread", "Bread", -2 } })
    states.raven_notify = "stopped"
    eq(Core.NotifyItem("bread", "Bread", 1), false)
    boot({ items = false }, { raven_notify = "started" })
    eq({ Core.NotifyItem("bread", "Bread", 1), #calls }, { false, 0 })
end)

test("the_notify_export_takes_esx_notify_arguments", function()
    boot()
    exported.Notify("info", 1000, "via export")
    eq(feed[2], { "text", "via export" })
end)

test("esx_notify_calls_are_answered_while_it_is_not_installed", function()
    boot()
    local fn
    handlers["__cfx_export_esx_notify_Notify"](function(f) fn = f end)
    fn("info", 1000, "old script")
    eq(feed[2], { "text", "old script" })
end)

test("the_alias_stays_quiet_once_esx_notify_is_started_later", function()
    boot()
    states.esx_notify = "started"
    local fn
    handlers["__cfx_export_esx_notify_Notify"](function(f) fn = f end)
    eq(fn, nil)
end)

test("the_alias_answers_for_an_installed_esx_notify_that_is_stopped", function()
    boot(nil, { esx_notify = "stopped" })
    local got
    handlers["__cfx_export_esx_notify_Notify"](function(fn) got = fn end)
    eq(got, Core.Notify)
end)

test("raven_notify_gets_what_was_left_out_as_it_is", function()
    boot(nil, { raven_notify = "started" })
    Core.Notify(nil, nil, "hello")
    eq(calls, { { "raven_notify", "Notify", nil, nil, "hello" } })
end)

test("no_alias_when_it_is_off", function()
    boot({ alias = false })
    eq(handlers["__cfx_export_esx_notify_Notify"], nil)
end)

test("bars_and_prompts_go_to_raven_notify_while_it_runs", function()
    boot(nil, { raven_notify = "started", esx_progressbar = "started", esx_textui = "started" })
    local function open()
        return setmetatable({}, { __index = function(t, key)
            t[key] = open()
            return t[key]
        end })
    end
    ESX = open()
    RegisterNetEvent, joaat = function() end, function(name) return name end
    GetInvokingResource = function() return "shop" end
    load_module("raven_core/client/functions.lua")
    ESX.Progressbar("Work", 1000, { FreezePlayer = true })
    ESX.CancelProgressbar()
    ESX.TextUI("[E] Open", "info")
    ESX.HideUI()
    eq(calls, {
        { "raven_notify", "Progressbar", "Work", 1000, { FreezePlayer = true }, "shop" }, { "raven_notify", "CancelProgressbar" },
        { "raven_notify", "TextUI", "[E] Open", "info", "shop" }, { "raven_notify", "HideUI", "shop" },
    })
    calls = {}
    states.raven_notify = "stopped"
    ESX.Progressbar("Work", 1000)
    ESX.TextUI("[E] Open")
    eq({ calls[1][1], calls[2][1] }, { "esx_progressbar", "esx_textui" })
end)

test("show_notification_routes_through_the_core", function()
    local code = __read("raven_core/client/functions.lua")
    local body = code:match("function ESX%.ShowNotification%(message, notifyType, length, title, position%)(.-)\nend")
    assert(body, "ESX.ShowNotification not found")
    eq(body:match("Core%.Notify%(notifyType, length, message, title, position%)") ~= nil, true)
    eq(body:find("esx_notify", 1, true), nil)
end)
