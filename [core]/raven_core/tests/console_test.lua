local lines, timers, events, convar, now, resource, configText, commands, states, threads, requests, versions, answer

local function boot(options)
    options = options or {}
    lines, timers, events, commands, threads = {}, {}, {}, {}, {}
    requests, versions, answer = {}, { raven_release = "1.0.0" }, nil
    convar, now, resource = "", 1000, options.resource or "raven_core"
    configText = options.config or __read("raven_core/config/console.lua")
    states = { raven_garage = "started", raven_logs = "started" }

    GetCurrentResourceName = function() return resource end
    GetGameTimer = function() return now end
    LoadResourceFile = function(_, path) return path == "config/console.lua" and configText or nil end
    GetConvar = function() return convar end
    SetConvar = function(_, value) convar = value end
    GetResourceMetadata = function(_, key) return versions[key] or "1.2.3" end
    json = { decode = function() return answer end }
    PerformHttpRequest = function(url, fn) requests[#requests + 1] = { url = url, fn = fn } end
    GetResourceState = function(name) return states[name] or "missing" end
    GetNumResources = function() return 0 end
    SetTimeout = function(ms, fn) timers[#timers + 1] = { at = now + ms, fn = fn } end
    TriggerEvent = function(name, ...) events[#events + 1] = { name, ... } end
    AddEventHandler = function(name, fn) commands[name] = fn end
    RegisterCommand = function(name, fn) commands[name] = fn end
    CreateThread = function(fn) threads[#threads + 1] = coroutine.wrap(fn) end
    Wait = function(ms) coroutine.yield(ms) end

    load_module("raven_core/console.lua")
end

local real = print
local function quiet(fn, ...)
    print = function(text)
        lines[#lines + 1] = (text:gsub("%^%d", ""))
    end
    local ok, err = pcall(fn, ...)
    print = real
    assert(ok, err)
end

local function advance(ms)
    now = now + ms
    local due, later = {}, {}
    for _, timer in ipairs(timers) do
        local list = timer.at <= now and due or later
        list[#list + 1] = timer
    end
    timers = later
    for _, timer in ipairs(due) do
        quiet(timer.fn)
    end
end

--@ Without the clock
local function text(index)
    return (lines[index]:gsub("^%d+:%d+:%d+ ", ""))
end

test("a_line_has_the_category_the_part_and_the_text", function()
    boot()
    quiet(Console.error, "save", "could not save %s: %s", "Somchai", "down")
    eq(text(1), "ERROR save       could not save Somchai: down")
    eq(lines[1]:match("^%d%d:%d%d:%d%d ") ~= nil, true)
end)

test("everything_important_is_on_and_info_is_off", function()
    boot()
    for _, name in ipairs({ "cheat", "error", "warning", "start", "join", "save", "staff" }) do
        eq(Console.shows(name, "x"), true, name)
    end
    eq(Console.shows("info", "x"), false)
end)

test("a_resource_a_part_and_a_category_of_one_resource_have_a_switch", function()
    boot({ config = [[return { Show = { info = false, raven_logs = false, ["raven_logs:sql"] = true, ["raven_garage:info"] = true, ["raven_garage:keys"] = false } }]] })
    eq(Console.shows("error", "discord", "raven_logs"), false)
    eq(Console.shows("error", "sql", "raven_logs"), true)
    eq(Console.shows("info", "watch", "raven_garage"), true)
    eq(Console.shows("error", "keys", "raven_garage"), false)
    eq(Console.shows("error", "keys", "raven_vault"), true)
    eq(Console.shows("info", "keys", "raven_vault"), false)
end)

test("only_takes_resources_parts_and_categories", function()
    boot({ config = [[return { Only = { "raven_garage", "raven_logs:discord", "save" } }]] })
    eq(Console.shows("error", "keys", "raven_garage"), true)
    eq(Console.shows("error", "discord", "raven_logs"), true)
    eq(Console.shows("error", "sql", "raven_logs"), false)
    eq(Console.shows("save", "all", "raven_core"), true)
    eq(Console.shows("error", "keys", "raven_core"), false)
end)

test("a_cheat_line_is_hidden_only_by_name", function()
    boot({ config = [[return { Show = { raven_core = false, ["raven_core:guard"] = false }, Only = { "save" } }]] })
    eq(Console.shows("cheat", "guard"), true)
    convar = "cheat=0"
    eq(Console.shows("cheat", "guard"), false)
    convar = "raven_core:cheat=0"
    eq(Console.shows("cheat", "guard"), false)
    eq(Console.shows("cheat", "x", "raven_logs"), true)
end)

test("the_live_switches_win_over_the_config", function()
    boot()
    convar = "save=0 raven_logs:discord=1 only=raven_logs,save nonsense =1 x=7"
    local show, only = Console.parse(convar)
    eq(show, { save = false, ["raven_logs:discord"] = true })
    eq(only, { "raven_logs", "save" })
    eq(Console.shows("save", "all"), true, "asked for by name in only")
    convar = "save=0"
    eq(Console.shows("save", "all"), false)
    convar = ""
    eq(Console.shows("save", "all"), true)
end)

test("a_name_cannot_color_the_line_or_start_a_new_one", function()
    boot()
    quiet(Console.warning, "x", "%s came in", "^1^^11Bad\nERROR fake\27[31m")
    eq(#lines, 1)
    eq(text(1), "WARN  x          1Bad ERROR fake [31m came in")
end)

test("a_wrong_setting_is_told_and_never_raises", function()
    boot({ config = [[return {
        Show = { save = "no", info = true }, Only = "raven_garage", Clock = "%E", Accent = "%1", Look = { error = "red", cheat = { label = 5, color = "^6" } },
        Slow = { save = 2000, join = { "a" } }, Repeat = { Lines = "20", Seconds = -1, Categories = "error" }, Start = 5, Command = "a b", Secret = { 1 },
    }]] })
    quiet(load_module, "raven_core/console.lua")
    eq(#lines, 1)
    for _, name in ipairs({ "Show.save", "Only", "Clock", "Accent", "Look.error", "Look.cheat.label", "Slow.save", "Slow.join[1]", "Repeat.Lines", "Repeat.Seconds", "Repeat.Categories", "Start", "Command", "Secret[1]" }) do
        eq(lines[1]:find(name, 1, true) ~= nil, true, name)
    end
    eq(Console.shows("save", "all"), true)
    eq(Console.shows("info", "all"), true)
    eq(Console.isSlow(99999, "save"), false)
    quiet(Console.cheat, "guard", "%s was caught in %s", "p7", Console.time(5, "save"))
    eq(text(2), "CHEAT guard      p7 was caught in 5 ms")
end)

test("the_shipped_config_has_nothing_wrong", function()
    boot()
    quiet(load_module, "raven_core/console.lua")
    eq(lines, {})
end)

test("switching_off_a_category_of_a_resource_keeps_its_errors", function()
    boot({ config = [[return { Show = { ["raven_core:save"] = false } }]] })
    eq(Console.shows("save", "saveall"), false)
    eq(Console.shows("error", "character"), true)
    eq(Console.shows("error", "save"), true, "a part named like a category")
end)

test("a_lost_save_and_a_wrong_setting_are_never_counted_together", function()
    boot({ config = [[return { Repeat = { Lines = 2, Seconds = 10 } }]] })
    for i = 1, 6 do
        quiet(Console.each, "error", "character", "%s is lost", i)
        quiet(Console.warning, "config", "%s", "item " .. i)
    end
    eq(#lines, 12)
end)

test("a_line_that_is_off_is_not_put_together", function()
    boot()
    local made = 0
    local format = Console.format
    Console.format = function(...) made = made + 1 return format(...) end
    quiet(Console.info, "x", "%s", "a")
    eq(made, 0)
    quiet(Console.error, "x", "%s", "a")
    eq(made, 1)
end)

test("a_number_that_is_not_one_does_not_break_the_line", function()
    boot()
    eq({ Console.digits(0 / 0) ~= nil, Console.digits(math.huge), Console.digits(nil) }, { true, "inf", "nil" })
end)

test("a_line_with_the_wrong_values_is_still_printed", function()
    boot()
    quiet(Console.error, "x", "%d rows of %s", "many", nil)
    eq(text(1), "ERROR x          %d rows of %s (many, nil)")
    quiet(Console.error, "x", "100% of it")
    eq(text(2), "ERROR x          100% of it")
end)

test("numbers_have_commas_and_times_a_color", function()
    boot()
    eq({ Console.digits(0), Console.digits(12), Console.digits(123), Console.digits(1234), Console.digits(123456), Console.digits(1234567), Console.digits(-1234), Console.digits(12.9) },
        { "0", "12", "123", "1,234", "123,456", "1,234,567", "-1,234", "12" })
    eq({ Console.time(999, "join")[1], Console.time(1000, "join")[1], Console.time(3000, "join")[1] }, { "^2999 ms", "^31,000 ms", "^13,000 ms" })
    eq({ Console.isSlow(1999, "save"), Console.isSlow(2000, "save") }, { false, true })
end)

test("the_same_kind_of_line_is_counted_after_the_limit", function()
    boot({ config = [[return { Repeat = { Lines = 3, Seconds = 10 } }]] })
    for i = 1, 8 do
        quiet(Console.error, "sql", "query %d failed", i)
    end
    quiet(Console.error, "save", "another %d", 1)
    eq(#lines, 4)
    advance(10000)
    eq(#lines, 5)
    eq(text(5), "ERROR sql        5 more like this in 10 s, the last one: query 8 failed")
    quiet(Console.error, "sql", "query %d failed", 9)
    eq(#lines, 6)
end)

test("cheat_lines_of_different_players_do_not_hide_each_other", function()
    boot({ config = [[return { Repeat = { Lines = 2, Seconds = 10 } }]] })
    for id = 1, 6 do
        quiet(Console.cheat, "guard", "id %d was caught", id)
    end
    eq(#lines, 6)
end)

test("every_player_who_joins_has_a_line", function()
    boot()
    for id = 1, 50 do
        quiet(Console.join, "load", "Player%d is in", id)
        quiet(Console.error, "sql", "query %d failed", id)
    end
    eq(#lines, 70)
end)

test("a_broken_config_prints_everything_and_says_so", function()
    boot()
    configText = "return {"
    quiet(load_module, "raven_core/console.lua")
    eq(lines[1]:find("config/console.lua of raven_core has an error", 1, true) ~= nil, true)
    eq(Console.shows("info", "x"), true)
    quiet(Console.error, "x", "still here")
    eq(#lines, 2)
end)

test("a_resource_reports_what_it_loaded_once_per_moment", function()
    boot({ resource = "raven_garage" })
    now = 1450
    Console.loaded(12, "garages")
    Console.loaded(3, "pounds")
    quiet(Console.warning, "config", "odd")
    advance(0)
    eq(#events, 1)
    eq(events[1], { "raven_core:console:loaded", "raven_garage", { version = "1.2.3", began = 1000, ms = 450, loaded = { { 12, "garages" }, { 3, "pounds" } }, errors = 0, warnings = 1 } })
end)

local PLAIN <const> = [[return { Start = { Mark = false }, Updates = { Check = false }, Show = { info = false } }]]

local function collector(config)
    boot({ config = config or PLAIN })
    Core = { DatabaseConnected = true }
    load_module("raven_core/server/modules/updates.lua")
    load_module("raven_core/server/modules/console.lua")
end

local function entry(ms, loaded, errors)
    return { version = "1.0.0", began = 500, ms = ms, loaded = loaded or {}, errors = errors or 0, warnings = 0 }
end

local function run(ms)
    for _ = 1, ms // 250 do
        now = now + 250
        for i = #threads, 1, -1 do
            quiet(function()
                if not threads[i]() then
                    table.remove(threads, i)
                end
            end)
        end
    end
end

test("the_start_table_comes_when_it_is_quiet_with_one_row_each", function()
    collector()
    commands["raven_core:console:loaded"]("raven_garage", entry(450, { { 1200, "garages" } }))
    commands["raven_core:console:loaded"]("raven_logs", entry(12000, {}, 2))
    run(2500)
    eq(#lines, 0)
    run(1500)
    eq(#lines, 3)
    eq(text(1), "START summary    2 raven resources of 0 started ones, ready after 12,000 ms")
    eq(lines[2]:find("▌raven_garage +1.0.0 +450 ms +1,200 garages$") ~= nil, true, lines[2])
    eq(lines[3]:find("raven_logs +1.0.0 +12,000 ms +2 errors$") ~= nil, true, lines[3])
end)

test("a_resource_started_later_gets_its_own_row", function()
    collector()
    commands["raven_core:console:loaded"]("raven_garage", entry(450))
    run(4000)
    eq(#lines, 1)
    commands["raven_core:console:loaded"]("raven_logs", entry(90))
    run(4000)
    eq(#lines, 2)
    eq(lines[2]:find("raven_logs", 1, true) ~= nil, true)
    commands["raven_core:console:loaded"]("raven_logs", entry(95, {}, 1))
    run(4000)
    eq(#lines, 2, "a later problem does not print the row again")
end)

test("the_core_asks_the_resources_that_were_running_before_it", function()
    boot({ resource = "raven_logs" })
    Console.loaded(nil, "categories")
    advance(0)
    eq(#events, 1)
    eq(events[1][3].loaded, { { 0, "categories" } })
    commands["raven_core:console:ask"]()
    advance(0)
    eq(#events, 2)

    collector()
    eq(events[#events], { "raven_core:console:ask" })
    now = 9000000
    load_module("raven_core/server/modules/console.lua")
    commands["raven_core:console:loaded"]("raven_logs", entry(700))
    commands["raven_core:console:loaded"]("raven_core", { version = "1", began = now - 200, ms = 300, loaded = {} })
    commands["raven_core:console:loaded"]("broken", { ms = 5 })
    run(4000)
    eq(#lines, 3)
    eq(text(1), "START summary    2 raven resources of 0 started ones, ready after 300 ms")
end)

local CHECKED <const> = [[return { Start = { Mark = true, Name = "my town" }, Show = { info = true } }]]

test("versions_are_compared_by_number_and_nothing_else_is_taken", function()
    collector()
    eq(Updates.compare("1.9.0", "1.10.0"), -1)
    eq(Updates.compare("2.0.0", "1.10.9"), 1)
    eq(Updates.compare("1.2.3", "v1.2.3"), 0)
    eq(Updates.compare("1.2", "1.2.3"), nil)
    eq(Updates.compare(nil, {}), nil)

    answer = { release = "1.1.0", resources = { raven_logs = "2.0.0", raven_garage = "^1red", raven_bank = {}, [5] = "1.0.0" } }
    eq(Updates.read("{}"), true)
    eq({ Updates.stateOf("raven_logs", "1.9.9") }, { "old", "2.0.0" })
    eq(Updates.stateOf("raven_logs", "2.0.0"), "latest")
    eq(Updates.stateOf("raven_logs", "2.0.1"), "ahead")
    eq(Updates.stateOf("raven_garage", "1.0.0"), nil)
    eq(Updates.newRelease(), "1.1.0")

    for _, wrong in ipairs({ "text", 5, {}, { resources = "x" }, { resources = {} } }) do
        answer = wrong
        eq(Updates.read("{}"), false)
    end
    answer = { resources = { raven_logs = "9.0.0" } }
    eq(Updates.read(("x"):rep(70000)), false)
    eq(Updates.read(nil), false)
    eq(Updates.stateOf("raven_logs", "2.0.0"), "latest", "a wrong answer does not replace the last good one")
end)

test("one_request_asks_for_all_and_none_is_made_when_it_is_off", function()
    collector()
    eq(#requests, 0)
    eq(Updates.done(), true)
    collector(CHECKED)
    eq(#requests, 1)
    Updates.ask()
    eq(#requests, 1)
    Updates.ask(true)
    eq(#requests, 2)
end)

test("the_table_waits_for_the_versions_and_shows_them_under_the_raven", function()
    collector(CHECKED)
    commands["raven_core:console:loaded"]("raven_garage", entry(450))
    commands["raven_core:console:loaded"]("raven_logs", entry(90))
    run(4000)
    eq(#lines, 0, "the answer is not here yet")
    answer = { release = "1.0.0", resources = { raven_garage = "1.0.0", raven_logs = "1.1.0" } }
    quiet(requests[1].fn, 200, "{}")
    run(500)
    eq(#lines, 8)
    eq(lines[2]:find("my town 1.0.0", 1, true) ~= nil, true, lines[2])
    eq(lines[3]:find("2 raven resources of 0 started ones", 1, true) ~= nil, true, lines[3])
    eq(lines[4]:find("1 script has an update, github.com", 1, true) ~= nil, true, lines[4])
    eq(lines[7]:find("raven_garage +1.0.0 +latest +450 ms") ~= nil, true, lines[7])
    eq(lines[8]:find("raven_logs +1.0.0 +1.1.0 is out +90 ms") ~= nil, true, lines[8])
end)

test("one_script_gets_the_raven_too_and_raven_lib_counts_for_updates", function()
    collector(CHECKED)
    GetNumResources = function() return 2 end
    GetResourceByFindIndex = function(i) return i == 0 and "raven_lib" or "a_car_pack" end
    GetResourceState = function() return "started" end
    answer = { release = "1.0.0", resources = { raven_logs = "1.0.0", raven_lib = "9.0.0" } }
    quiet(requests[1].fn, 200, "{}")
    commands["raven_core:console:loaded"]("raven_logs", entry(90))
    run(4000)
    eq(#lines, 7)
    eq(lines[3]:find("1 raven resource of 2 started ones", 1, true) ~= nil, true, lines[3])
    eq(lines[4]:find("1 script has an update", 1, true) ~= nil, true, lines[4])

    lines = {}
    commands["raven_core:console:loaded"]("raven_garage", entry(90))
    run(4000)
    eq(#lines, 1, "a script started later is one line")
end)

test("no_answer_holds_the_table_only_for_a_moment", function()
    collector(CHECKED)
    commands["raven_core:console:loaded"]("raven_garage", entry(450))
    commands["raven_core:console:loaded"]("raven_logs", entry(90))
    run(9000)
    eq(#lines, 8)
    eq(lines[4]:find("not known right now", 1, true) ~= nil, true, lines[4])
    eq(lines[7]:find("raven_garage +1.0.0 +450 ms") ~= nil, true, lines[7])
    quiet(requests[1].fn, 404, nil)
    eq(#lines, 9)
    eq(text(9), "INFO  updates    the newest versions are not known, the answer was 404")
end)

test("the_command_asks_again_and_lists_every_version", function()
    collector(CHECKED)
    commands["raven_core:console:loaded"]("raven_logs", entry(90))
    commands["raven_core:console:loaded"]("raven_garage", entry(450))
    answer = { release = "1.2.0", resources = { raven_garage = "1.0.0", raven_logs = "0.9.0" } }
    quiet(requests[1].fn, 200, "{}")
    run(4000)
    lines = {}
    quiet(commands.console, 0, { "versions" })
    eq(#requests, 2)
    quiet(requests[2].fn, 200, "{}")
    run(500)
    eq(lines, { "  ▌raven_garage         1.0.0    latest", "  ▌raven_logs           1.0.0    newer", "  release 1.2.0 is out, github.com/raven-clown/es_extended/releases" })
end)

test("the_command_switches_and_checks_the_names", function()
    collector()
    quiet(commands.console, 0, { "save", "off" })
    eq(convar, "save=0")
    quiet(commands.console, 0, { "raven_logs:discord", "on" })
    eq(convar, "raven_logs:discord=1 save=0")
    quiet(commands.console, 0, { "only", "raven_garage", "cheat" })
    eq(convar, "raven_logs:discord=1 save=0 only=raven_garage,cheat")
    lines = {}
    quiet(commands.console, 0, { "raven_nothing", "off" })
    quiet(commands.console, 0, { "save=1 cheat", "off" })
    quiet(commands.console, 0, { "save", "maybe" })
    eq(#lines, 3)
    eq(convar, "raven_logs:discord=1 save=0 only=raven_garage,cheat")
    quiet(commands.console, 0, { "reset" })
    eq(convar, "")
    quiet(commands.console, 5, { "save", "off" })
    eq(convar, "", "a player cannot switch")
end)
