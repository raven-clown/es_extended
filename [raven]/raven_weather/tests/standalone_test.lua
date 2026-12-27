local running, events, feed, sent, commands, net, logged, printed, allowed

local asked = {}
local clock, thread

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

local handlers, threads, clock, states, reply, asked

local function alone(name, answer)
    handlers, threads, clock, states, asked = handlers or {}, threads or {}, clock or 1000, states or {}, asked or 0
    GetCurrentResourceName = function() return name or "raven_weather" end
    GetResourceMetadata = function() return "1.2.3" end
    GetGameTimer = function() return clock end
    GetResourceState = function(other) return states[other] or "missing" end
    LoadResourceFile = function() end
    AddEventHandler = function(event, fn)
        handlers[event] = handlers[event] or {}
        table.insert(handlers[event], fn)
    end
    TriggerEvent = function(event, ...)
        for _, fn in ipairs(handlers[event] or {}) do
            fn(...)
        end
    end
    CreateThread = function(fn) threads[#threads + 1] = coroutine.wrap(fn) end
    Wait = function() coroutine.yield() end
    SetTimeout = function() end
    json = { decode = function() return answer end }
    promise = { new = function() return { resolve = function(self, value) if self.value == nil then self.value = value end end } end }
    PerformHttpRequest = function(_, fn)
        asked = asked + 1
        fn(answer and 200 or 404, answer and "{}" or nil)
    end
    Citizen = { Await = function(one) return one.value end }
end

--@ Every name is a script of its own, with the console it would have
local function boot(names, answer, options, change, rounds)
    handlers, threads, clock, states, asked = {}, {}, 1000, states or {}, 0
    local lines, before, kept = {}, print, Console
    for _, name in ipairs(names) do
        alone(name, answer)
        Console = nil
        load_module("raven_weather/server/console.lua")
        clock = clock + 12
        Console.loaded(3, "things")
    end
    Config = Config or {}
    Config.StartReport = options
    if change then change() end
    print = function(text) lines[#lines + 1] = (text:gsub("%^%d", "")) end
    for _ = 1, rounds or 2 do
        for i = 1, #threads do pcall(threads[i]) end
    end
    print, Console, states = before, kept, nil
    return lines
end

test("one_script_without_raven_core_says_its_version_and_whether_a_newer_one_is_out", function()
    local lines = boot({ "raven_weather" }, { resources = { raven_weather = "1.10.0" } })
    eq(#lines, 6)
    eq(lines[2]:find("raven_weather 1.2.3", 1, true) ~= nil, true, lines[2])
    eq(lines[3]:find("3 things, ready after 12 ms", 1, true) ~= nil, true, lines[3])
    eq(lines[4]:find("1 script has an update, github.com", 1, true) ~= nil, true, lines[4])

    lines = boot({ "raven_weather" }, { resources = { raven_weather = "1.2.3" } })
    eq(lines[4]:find("everything is up to date", 1, true) ~= nil, true, lines[4])
    lines = boot({ "raven_weather" })
    eq(lines[4]:find("update", 1, true), nil, "no answer, nothing claimed")
    eq(#lines, 6)
end)

test("several_scripts_without_raven_core_share_one_report_and_one_request", function()
    local lines = boot({ "raven_weather", "raven_logs", "raven_notify" }, { resources = { raven_logs = "2.0.0", raven_notify = "1.0.0" } })
    eq(asked, 1)
    eq(#lines, 9)
    eq(lines[3]:find("3 scripts", 1, true) ~= nil, true, lines[3])
    eq(lines[7]:find("raven_logs +1.2.3 +2.0.0 is out +12 ms +3 things") ~= nil, true, lines[7])
    eq(lines[8]:find("raven_notify +1.2.3 +newer") ~= nil, true, lines[8])
end)

test("the_report_is_off_with_raven_core_and_with_its_switches", function()
    states = { raven_core = "started" }
    eq(boot({ "raven_weather" }), {})
    eq(asked, 0)
    eq(boot({ "raven_weather" }, nil, false), {})
    eq(asked, 0)
    local lines = boot({ "raven_weather" }, { resources = { raven_weather = "2.0.0" } }, { Mark = false, Updates = false })
    eq(asked, 0)
    eq(#lines, 1)
end)

--@ Each script reads its own config, whoever prints
local function choices(list)
    return function()
        local asks = handlers["raven:start:ask"]
        for i, options in ipairs(list) do
            local ask = asks[i]
            asks[i] = function()
                local before = Config.StartReport
                Config.StartReport = options
                ask()
                Config.StartReport = before
            end
        end
    end
end

test("each_script_decides_for_itself_what_the_shared_report_says_about_it", function()
    local three, newer = { "raven_weather", "raven_logs", "raven_notify" }, { resources = { raven_logs = "2.0.0", raven_notify = "2.0.0", raven_weather = "2.0.0" } }
    local lines = boot(three, newer, nil, choices({ {}, false, { Updates = false, Mark = false } }))
    eq(asked, 1)
    eq(#lines, 8)
    eq(table.concat(lines, "\n"):find("raven_logs", 1, true), nil)
    eq(lines[4]:find("1 script has an update", 1, true) ~= nil, true, lines[4])
    eq(lines[7]:find("raven_notify +1.2.3 +12 ms") ~= nil, true, lines[7])

    lines = boot(three, newer, nil, choices({ { Updates = false, Mark = false }, { Updates = false, Mark = false }, { Updates = false, Mark = false } }))
    eq({ asked, #lines }, { 0, 3 })
end)

test("when_the_script_that_prints_stops_before_it_is_done_another_one_prints", function()
    local lines = boot({ "raven_weather", "raven_logs", "raven_notify" }, nil, nil, function()
        local waits = Citizen.Await
        Citizen.Await = function(one)
            Citizen.Await = waits
            threads[1] = function() end
            coroutine.yield()
        end
    end, 4)
    eq(#lines, 9)
    eq(lines[3]:find("3 scripts", 1, true) ~= nil, true, lines[3])
end)

test("without_raven_core_the_lines_are_plain", function()
    logs()
    local kept, lines, before = Console, {}, print
    Console = nil
    LoadResourceFile = function() end
    alone()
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
    eq(__read("raven_notify/server/console.lua"), own)
    eq(__read("raven_minigames/server/console.lua"), own)
    eq(__read("raven_playersname/server/console.lua"), own)
    eq(__read("nc_discordlogs/console.lua"), __read("azael_dc-serverlogs/console.lua"))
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
    function PerformHttpRequest(url, run) asked[#asked + 1] = { url = url, run = run } end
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
    load_module("raven_weather/shared/domain/real.lua")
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

local function answer(code, degrees, at)
    local out = { current = { weather_code = code, temperature_2m = degrees }, hourly = { time = {}, temperature_2m = {}, weather_code = {}, precipitation_probability = {} } }
    for i = 1, 3 do
        out.hourly.time[i], out.hourly.temperature_2m[i], out.hourly.weather_code[i], out.hourly.precipitation_probability[i] = at + (i - 1) * 3600, 10.0 + i, i == 2 and 61 or 0, i * 10
    end
    return out
end

--@ Runs the server with its own clock. pass(seconds) lets the loop go on
local function real(off)
    local before, api, told = os.time, {}, {}
    asked, clock = {}, 1000000
    os.time = function() return clock end
    shared()
    exports = function(name, run) api[name] = run end
    CreateThread = function(run) thread = coroutine.wrap(run) end
    Wait = coroutine.yield
    json = { encode = function() return "" end, decode = function(value) return value end }
    Config.Log = function() end
    Config.Clock.Freeze = true
    Config.Real.Enabled = not off
    local kept = Console
    Console = { warning = function(...) told[#told + 1] = { ... } end, loaded = function() end }
    load_module("raven_weather/shared/domain/state.lua")
    load_module("raven_weather/shared/domain/cycle.lua")
    load_module("raven_weather/shared/domain/real.lua")
    load_module("raven_weather/server/main.lua")
    thread()
    return api, told, function(seconds)
        clock = clock + seconds
        thread()
    end, function()
        os.time, Console = before, kept
    end
end

test("it_rains_in_the_game_while_it_rains_there", function()
    local api, told, pass, done = real()
    eq(#asked, 1)
    eq(asked[1].url:find("latitude=34.0522&longitude=-118.2437", 1, true) ~= nil, true)
    asked[1].run(200, answer(61, 12.6, clock))
    eq({ GlobalState.raven_weather.weather, GlobalState.raven_degrees }, { "RAIN", 13 })
    pass(600)
    eq(#asked, 2)
    asked[2].run(200, answer(73, -1.2, clock))
    eq({ GlobalState.raven_weather.weather, GlobalState.raven_degrees }, { "XMAS", -1 })

    eq(api.setWeather("CLEAR"), true)
    pass(1200)
    eq(GlobalState.raven_weather.weather, "CLEAR")
    asked[3].run(200, answer(61, 9, clock))
    eq({ GlobalState.raven_weather.weather, GlobalState.raven_degrees }, { "CLEAR", 9 })
    pass(2400)
    asked[4].run(200, answer(61, 9, clock))
    eq(GlobalState.raven_weather.weather, "RAIN")
    eq(told, {})
    done()
end)

test("without_the_real_weather_nothing_is_asked", function()
    local api, _, pass, done = real(true)
    pass(90000)
    eq({ #asked, api.getForecast(), GlobalState.raven_degrees }, { 0 })
    eq(api.getState().real, nil)
    done()
end)

test("without_an_answer_the_last_forecast_goes_on", function()
    local api, told, pass, done = real()
    asked[1].run(0, nil)
    asked[1].run(500, "broken")
    eq({ #told, GlobalState.raven_weather.weather, api.getForecast() }, { 1, "EXTRASUNNY" })
    asked[1].run(200, answer(3, 20, clock))
    eq(GlobalState.raven_weather.weather, "OVERCAST")
    pass(3700)
    eq({ GlobalState.raven_weather.weather, GlobalState.raven_degrees }, { "RAIN", 12 })
    pass(3600)
    eq(GlobalState.raven_weather.weather, "EXTRASUNNY")
    pass(36000)
    eq(GlobalState.raven_weather.weather, "EXTRASUNNY")
    done()
end)

test("a_strange_answer_changes_nothing", function()
    shared()
    local Real = load_module("raven_weather/shared/domain/real.lua")
    local codes, valid = Config.Real.Codes, { RAIN = true, EXTRASUNNY = true }
    for _, value in ipairs({ "x", {}, { current = {} }, { current = { weather_code = 61 } }, { current = { weather_code = 3, temperature_2m = 5 } }, { current = { weather_code = "a", temperature_2m = {} } } }) do
        eq(Real.read(value, codes, valid, 1), nil)
    end
    local gap = answer(61, 5, 3600)
    gap.hourly.time[3] = 90000
    eq(#Real.read(gap, codes, valid, 1).sky, 2)
    eq(Real.read({ current = { weather_code = 61, temperature_2m = 5 } }, codes, valid, 1).sky, {})
    local first = answer(61, 5, 3600)
    first.hourly.time[1] = "soon"
    eq(Real.read(first, codes, valid, 1).sky, {})
end)

test("every_code_is_a_weather_the_server_accepts", function()
    shared()
    local known = {}
    for _, name in ipairs(Config.Types) do
        known[name] = true
    end
    for _, name in pairs(Config.Real.Codes) do
        eq(known[name], true)
    end
end)
