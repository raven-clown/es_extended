local running, events, feed, sent, commands, net, logged, printed, allowed

local function reset()
    running, events, feed, sent, commands, net, logged, printed, allowed = {}, {}, {}, {}, {}, {}, {}, {}, true
end

function GetResourceState(name)
    return running[name] and "started" or "missing"
end

function TriggerEvent(name, text)
    events[#events + 1] = { name, text }
end

function TriggerClientEvent(...)
    sent[#sent + 1] = { ... }
end

function BeginTextCommandThefeedPost(entry)
    feed = { entry = entry, parts = {} }
end

function AddTextComponentSubstringPlayerName(text)
    feed.parts[#feed.parts + 1] = text
end

function EndTextCommandThefeedPostTicker()
    feed.shown = true
end

function GetPlayerName()
    return "Somchai"
end

local say = print

local function client()
    reset()
    Config = {}
    load_module("raven_weather/config/functions/config.functions.client.lua")
end

test("a_running_core_shows_the_notification", function()
    for _, name in ipairs({ "raven_core", "es_extended" }) do
        client()
        running[name] = true
        Config.Notify("hello")
        eq(events, { { "esx:showNotification", "hello" } })
        eq(feed, {})
    end
end)

test("without_a_core_the_game_shows_it", function()
    client()
    Config.Notify("hello")
    eq(events, {})
    eq({ feed.parts, feed.shown }, { { "hello" }, true })
end)

test("raven_notify_shows_it_when_there_is_no_core", function()
    client()
    local got
    exports = { raven_notify = { push = function(_, options) got = options end } }
    running.raven_notify = true
    Config.Notify("hello", "error")
    eq(got, { text = "hello", kind = "error" })
    eq({ events, feed }, { {}, {} })
end)

test("a_long_message_is_cut_between_characters", function()
    for _, text in ipairs({ ("EXTRASUNNY "):rep(20), ("สภาพอากาศ "):rep(20) }) do
        client()
        Config.Notify(text)
        eq(table.concat(feed.parts), text)
        eq(#feed.parts > 1, true)
        for _, part in ipairs(feed.parts) do
            eq(#part <= 99, true)
            eq(utf8.len(part) ~= nil, true)
        end
    end
end)

local function logs()
    reset()
    Config = { LogCategory = "admin" }
    exports = { raven_logs = { log = function(_, entry)
        logged[#logged + 1] = entry
    end } }
    load_module("raven_weather/config/functions/config.functions.server.lua")
end

test("admin_changes_go_to_raven_logs_when_it_runs", function()
    logs()
    running.raven_logs = true
    Config.Log(5, "time", "time 10:00")
    Config.Log(0, "time", "time 11:00")
    eq(logged[1], { category = "admin", event = "weather:time", title = "World", message = "time 10:00", actor = 5 })
    eq(logged[2].actor, nil)
end)

test("the_console_has_what_staff_changed_with_and_without_raven_logs", function()
    logs()
    print = function(text)
        printed[#printed + 1] = text
    end
    Config.Log(5, "time", "time 10:00")
    print = say
    eq(printed, { "staff weather: Somchai (id 5) set time 10:00" })
    eq(logged, {})
end)

test("without_raven_core_the_lines_are_plain", function()
    logs()
    local kept, lines, before = Console, {}, print
    Console = nil
    LoadResourceFile = function() end
    load_module("raven_weather/server/console.lua")
    print = function(text)
        lines[#lines + 1] = text
    end
    Console.error("sql", "%d%% failed: %s", 5, "down")
    Console.info("sql", "not shown")
    Console.loaded(3, "weather types")
    Console.reply("100% done")
    print = before
    Console = kept
    eq(lines, { "error, sql: 5% failed: down", "100% done" })
end)

test("the_loader_is_the_same_file_everywhere", function()
    local own = __read("raven_weather/server/console.lua")
    eq(__read("raven_logs/server/console.lua"), own)
    eq(__read("nc_discordlogs/console.lua"), own)
    eq(__read("azael_dc-serverlogs/console.lua"), own)
end)

local function shared()
    reset()
    function vector3(x, y, z)
        return { x = x, y = y, z = z }
    end
    function RegisterCommand(name, fn)
        commands[name] = fn
    end
    function RegisterNetEvent(name, fn)
        net[name] = fn
    end
    function AddEventHandler() end
    function AddStateBagChangeHandler() end
    function CreateThread() end
    function GetResourceKvpString() end
    function SetResourceKvp() end
    function IsPlayerAceAllowed()
        return allowed
    end
    exports = function() end
    json = { encode = function() return "" end }
    GlobalState = {}
    Config = nil
    load_module("raven_weather/config/config.general.lua")
    load_module("raven_weather/config/config.locale.lua")
    load_module("raven_weather/shared/domain/clock.lua")
end

local function server()
    shared()
    Config.Log = function(...)
        logged[#logged + 1] = { ... }
    end
    load_module("raven_weather/shared/domain/state.lua")
    load_module("raven_weather/shared/domain/cycle.lua")
    load_module("raven_weather/server/main.lua")
end

test("command_answers_go_to_the_player_who_typed", function()
    server()
    allowed = false
    commands.weather(3, { "rain" })
    eq(sent, { { "raven_weather:notify", 3, "no_permission" } })
    allowed, sent = true, {}
    commands.weather(3, { "rain" })
    eq(sent, { { "raven_weather:notify", 3, "weather_set", "RAIN" } })
    eq(logged, { { 3, "weather", "weather RAIN" } })
end)

test("the_client_hands_an_answer_to_the_notify_function", function()
    shared()
    local shown = {}
    Config.Notify = function(text)
        shown[#shown + 1] = text
    end
    load_module("raven_weather/client/main.lua")
    net["raven_weather:notify"]("weather_set", "RAIN")
    net["raven_weather:notify"]("nothing")
    eq(shown, { "Weather set to RAIN" })
end)

test("the_old_name_is_left_free_for_its_own_resource", function()
    eq(__read("raven_weather/fxmanifest.lua"):match("provide"), nil)
end)
