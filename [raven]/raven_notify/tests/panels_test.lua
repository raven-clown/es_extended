local world

local place = {}
place.__index = place
place.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, place) end
place.__len = function(a) return (a.x * a.x + a.y * a.y + a.z * a.z) ^ 0.5 end
function vector3(x, y, z) return setmetatable({ x = x, y = y, z = z }, place) end

local function boot(side, older)
    world = { exported = {}, events = {}, net = {}, nui = {}, page = {}, sent = {}, timers = {}, now = 0, ped = {}, commands = {}, ace = {}, threads = {} }
    GetConvar = function(_, fallback) return fallback end
    GetCurrentResourceName = function() return "raven_notify" end
    GetInvokingResource = function() return world.invoking end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    RegisterKeyMapping = function() end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    TriggerServerEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    TriggerEvent = function(...) world.fired = { ... } end
    SetNuiFocus = function(on) world.focus = on end
    NetworkIsSessionStarted = function() return 1 end
    IsPauseMenuActive = function() return false end
    IsPlayerAceAllowed = function(_, ace) return world.ace[ace] or false end
    GetPlayerName = function() return "Som" end
    GetResourceState = function() return "missing" end
    GetGameTimer = function() return world.now end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { at = world.now + ms, fn = fn } end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() coroutine.yield() end
    PlayerPedId = function() return 1 end
    world.at = { [1] = vector3(0.0, 0.0, 0.0) }
    GetEntityCoords = function(entity) return world.at[entity] end
    DoesEntityExist = function(entity) return world.at[entity] and 1 or false end
    GetScreenCoordFromWorldCoord = function(x, y, z) return not world.behind and 1 or false, x / 10, z / 10 end
    IsEntityDead = function() return world.dead and 1 or false end
    IsPedRagdoll = function() return false end
    FreezeEntityPosition = function(_, on) world.ped.frozen = on end
    ClearPedTasks = function() world.ped.cleared = (world.ped.cleared or 0) + 1 end
    DisableControlAction = function(_, control) world.ped.off = control end
    promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
    Citizen = { Await = function(p) while p.value == nil do coroutine.yield() end return p.value end, CreateThreadNow = function(fn) fn() end }
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function() return { push = function(_, options) world.pushed = options end } end,
    })
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/row.lua",
        "raven_notify/config/config.general.lua", "raven_notify/config/config.templates.lua", "raven_notify/config/config.panels.lua",
        "raven_notify/config/config.sounds.lua", "raven_notify/config/config.events.lua", "raven_notify/shared/domain/calls.lua",
        "raven_notify/shared/domain/note.lua", "raven_notify/shared/domain/look.lua", "raven_notify/shared/domain/panels.lua", "raven_notify/shared/domain/sound.lua",
        ("raven_notify/config/functions/config.functions.%s.lua"):format(side),
    }) do
        load_module(path)
    end
    if older then
        Config.EventRoute = nil
    end
    if side == "client" then
        load_module("raven_lib/adapters/act.lua")
        load_module("raven_notify/client/main.lua")
        load_module("raven_notify/client/sound.lua")
        load_module("raven_notify/client/panels.lua")
        load_module("raven_notify/client/prompts.lua")
        load_module("raven_notify/client/progress.lua")
        world.nui.ready({}, function(setup) world.setup = setup end)
    else
        load_module("raven_notify/server/send.lua")
        load_module("raven_notify/server/main.lua")
        load_module("raven_notify/server/panels.lua")
        load_module("raven_notify/server/control.lua")
    end
end

local function fire(name, from, ...)
    source = from
    for _, fn in ipairs(world.events[name]) do
        fn(...)
    end
end

local function pass(ms)
    local stop = world.now + ms
    while true do
        table.sort(world.timers, function(a, b) return a.at < b.at end)
        local next = world.timers[1]
        if not next or next.at > stop then
            break
        end
        table.remove(world.timers, 1)
        world.now = next.at
        next.fn()
    end
    world.now = stop
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
    end
end

local function names(list)
    local out = {}
    for i, entry in ipairs(list) do
        out[i] = entry.action or entry[1]
    end
    return out
end

test("an_announcement_takes_its_look_from_the_sender", function()
    boot("client")
    eq(world.exported.announce({ text = " Hello ", sender = "admin", seconds = 3, by = "Som" }), true)
    local note = world.page[1].note
    eq({ note.text, note.title, note.by, note.kind, note.icon, note.duration, note.position, note.style },
        { "Hello", "Admin", "Som", "warning", "shield", 3000, "top-center", "card" })
    world.exported.announce("plain")
    eq({ world.page[2].note.title, world.page[2].note.duration }, { "System", 10000 })
    eq({ world.exported.announce("  "), world.exported.announce({}), #world.page }, { false, false, 2 })
end)

test("the_server_sends_an_announcement_without_field_names", function()
    boot("server")
    eq(world.exported.announce(-1, { text = "Event", sender = "staff", seconds = 5 }), true)
    eq(world.sent[1], { "raven_notify:announce", -1, "Event", 3, 5 })
    eq(world.exported.announce({ 1, 2 }, "x"), true)
    eq({ #world.sent, world.exported.announce(-1, "") }, { 3, false })
end)

test("only_who_may_announce_gets_the_form_and_only_their_senders", function()
    boot("server")
    world.commands.announce(4, {})
    eq(world.sent[1], { "raven_notify:answer", 4, 2 })
    world.ace["raven_notify.announce.staff"] = 1
    world.commands.announce(4, {})
    eq(world.sent[2], { "raven_notify:compose", 4, { 3 } })
end)

test("the_server_checks_what_the_form_sent", function()
    boot("server")
    world.ace["raven_notify.announce.staff"] = 1
    local function try(...)
        world.sent = {}
        fire("raven_notify:sendAnnounce", 4, ...)
        return world.sent[#world.sent][3]
    end
    eq({ try(1, "as system"), #world.sent }, { 2, 1 }, "not a sender of this player")
    eq({ try(3, "  "), try(9, "x"), try({}, {}), try("x", nil) }, { 4, 4, 4, 4 })
    eq(try(3, "Hi", 9999, 9999), 1)
    eq({ world.sent[1][3], world.sent[1][4], world.sent[1][5], world.sent[1][6] }, { "Hi", 3, 600 })
    eq({ try(3, "again"), #world.sent }, { 3, 1 })
    pass(5000)
    Config.Hooks.WillAnnounce = function() return false end
    eq(try(3, "stopped"), 2)
end)

test("an_announcement_repeats_until_a_new_one_or_the_player_leaves", function()
    boot("server")
    world.ace["raven_notify.announce.admin"] = true
    local function texts()
        local out = {}
        for _, entry in ipairs(world.sent) do
            out[#out + 1] = entry[1] == "raven_notify:announce" and entry[3] or nil
        end
        return out
    end
    fire("raven_notify:sendAnnounce", 4, 2, "a", 10, 3)
    pass(60000)
    fire("raven_notify:sendAnnounce", 4, 2, "b", 10, 3)
    pass(60000)
    fire("playerDropped", 4)
    pass(600000)
    eq(texts(), { "a", "a", "b", "b" })
end)

test("the_console_announces_as_the_first_sender", function()
    boot("server")
    local printed
    local before = print
    print = function(text) printed = text end
    world.commands.announce(0, { "Back", "soon" })
    print = before
    eq({ world.sent[1][3], world.sent[1][4], printed ~= nil }, { "Back soon", 1, true })
end)

test("a_countdown_reaches_players_who_join_later_once", function()
    boot("server")
    world.invoking = "jobs"
    eq(world.exported.countdown(-1, { id = "restart", title = "Restart", seconds = 60 }), "restart")
    world.exported.countdown(3, { seconds = 60 })
    eq(world.exported.countdown(-1, { seconds = 0 }), nil)
    pass(15000)
    world.sent = {}
    fire("raven_notify:late", 9)
    fire("raven_notify:late", 9)
    eq(world.sent, { { "raven_notify:countdown", 9, { "restart", 45.0, 60, "Restart", [10] = false } } }, "and without the sound of the start")
    fire("onResourceStop", nil, "jobs")
    eq({ names(world.sent)[2], names(world.sent)[3], #world.sent }, { "raven_notify:countdownStop", "raven_notify:countdownStop", 3 })
    world.sent = {}
    fire("raven_notify:late", 10)
    eq(world.sent, {})
end)

test("a_countdown_ends_once_and_not_when_it_was_stopped", function()
    boot("client")
    local id = world.exported.countdown({ seconds = 5, title = "Event" })
    pass(4000)
    eq(world.fired, nil)
    pass(1000)
    eq(world.fired, { "raven_notify:countdownEnded", id })
    world.fired = nil
    world.exported.countdown({ id = "a", seconds = 5 })
    pass(1000)
    world.exported.countdown({ id = "a", seconds = 9 })
    pass(5000)
    eq(world.fired, nil, "the second one runs longer")
    eq({ world.exported.stopCountdown("a"), world.exported.stopCountdown("a") }, { true, false })
    pass(9000)
    eq(world.fired, nil)
end)

test("a_joining_player_sees_the_part_that_is_left", function()
    boot("client")
    fire("raven_notify:countdown", nil, { "restart", 45, 60, "Restart" })
    local note = world.page[1].note
    eq({ note.id, note.seconds, note.of, note.title, note.kind, note.icon }, { "restart", 45, 60, "Restart", "error", "clock" })
end)

test("a_countdown_the_config_knows_travels_as_its_id", function()
    boot("server")
    Config.Countdowns.vehicles = { title = "Clean-up", text = "Stay in your vehicle", kind = "error", style = "ring", position = "middle-right" }
    world.exported.countdown(-1, { id = "vehicles", seconds = 60 })
    eq(world.sent[1], { "raven_notify:countdown", -1, { "vehicles", 60 } })
    boot("client")
    Config.Countdowns.vehicles = { title = "Clean-up", text = "Stay in your vehicle", kind = "error", style = "ring", position = "middle-right" }
    fire("raven_notify:countdown", nil, { "vehicles", 60 })
    local note = world.page[1].note
    eq({ note.title, note.text, note.kind, note.icon, note.style, note.position },
        { "Clean-up", "Stay in your vehicle", "error", "error", "ring", "middle-right" })
    world.exported.countdown({ id = "vehicles", seconds = 9, title = "Mine", style = "bar" })
    eq({ world.page[2].note.title, world.page[2].note.text, world.page[2].note.style }, { "Mine", "Stay in your vehicle", "bar" })
end)

test("the_marks_and_the_last_seconds_of_a_countdown", function()
    boot("client")
    local heard, marks = {}, {}
    Config.Hooks.PlaySound = function(sound) heard[#heard + 1] = { world.now, sound.name } return true end
    Config.Hooks.OnCountdownMark = function(id, left) marks[#marks + 1] = { world.now, id, left } end
    Config.Countdown.marks = { { at = 60, sound = { name = "minute", set = "X" } }, 20, { at = 300 }, { at = "x" }, {} }
    Config.Countdown.tick, Config.Countdown.lastSeconds = { name = "tick", set = "X" }, 3
    world.exported.countdown({ id = "a", seconds = 90 })
    pass(120000)
    eq(marks, { { 30000, "a", 60 }, { 70000, "a", 20 } })
    eq(heard, { { 30000, "minute" }, { 87000, "tick" }, { 88000, "tick" }, { 89000, "tick" } })
    heard, marks = {}, {}
    world.exported.countdown({ id = "a", seconds = 90 })
    world.exported.stopCountdown("a")
    pass(120000)
    eq({ #heard, #marks }, { 0, 0 })
end)

test("announcements_of_the_config_come_by_the_clock_and_by_the_minutes", function()
    local now, players = 0, 1
    local before = { os.time, os.date }
    os.time = function() return now end
    os.date = function() return ("%02d:%02d"):format(now // 3600 % 24, now // 60 % 60) end
    local set
    local load = load_module
    load_module = function(path)
        load(path)
        if path == "raven_notify/config/config.panels.lua" then
            Config.Announce.auto = set
        end
    end
    GetNumPlayerIndices = function() return players end
    set = {
        { text = "Join us", sender = "staff", every = 2 }, { text = "Event", at = { "00:03", "9:05" }, seconds = 5 },
        { text = "never" }, { text = " ", every = 1 }, { text = "bad", at = { "soon" } },
    }
    boot("server")
    load_module = load
    local function run(seconds)
        world.sent = {}
        for _ = 1, seconds do
            now = now + 1
            pass(1)
        end
        local out = {}
        for i, entry in ipairs(world.sent) do
            out[i] = { entry[2], entry[3], entry[4], entry[5] }
        end
        return out
    end
    eq(#world.threads, 1)
    eq(run(240), { { -1, "Join us", 3, 10 }, { -1, "Event", 1, 5 }, { -1, "Join us", 3, 10 } })
    players = 0
    eq(run(240), {}, "nobody is there")
    players = 1
    Config.Hooks.WillAnnounce = function(source, entry) entry.text = "changed" return source == 0 end
    eq(run(120), { { -1, "changed", 3, 10 } })
    os.time, os.date = before[1], before[2]
end)

test("a_sender_may_ask_for_a_job_and_speak_only_to_it", function()
    boot("server")
    GetResourceState = function() return "started" end
    local wanted
    exports = { raven_core = {
        meetsRequirement = function(_, source, require) wanted = require return source == 4 end,
        getSharedObject = function() return { GetExtendedPlayers = function() return { 4, 6 } end } end,
    } }
    Config.Announce.senders[4] = { name = "radio", label = "Radio", require = { jobs = { police = 0 } }, to = { job = "police" } }
    fire("raven_notify:sendAnnounce", 5, 4, "Help")
    eq(world.sent, { { "raven_notify:answer", 5, 2 } })
    eq(wanted, { jobs = { police = 0 } })
    world.sent = {}
    fire("raven_notify:sendAnnounce", 4, 4, "Help")
    eq({ #world.sent, world.sent[1][2], world.sent[2][2], world.sent[3] }, { 3, 4, 6, { "raven_notify:answer", 4, 1 } })
end)

test("panels_make_their_sounds_and_a_sender_its_own", function()
    boot("client")
    local heard = {}
    Config.Hooks.PlaySound = function(sound) heard[#heard + 1] = sound.name return true end
    world.exported.announce("a")
    world.exported.prompt("[E] Open")
    eq(heard, {})
    local function named(name) return { name = name, set = "X" } end
    Config.Announce.sound, Config.Prompt.sound, Config.Progress.sound = named("bell"), named("key"), named("work")
    Config.Announce.senders[2].sound = named("admin")
    world.exported.announce("a")
    world.exported.announce({ text = "a", sender = "admin" })
    world.exported.prompt("[E] Close")
    world.exported.Progressbar("Work", 1000)
    eq(heard, { "bell", "admin", "key", "work" })
    heard = {}
    world.exported.announce({ text = "a", sender = "admin", sound = "beep" })
    world.exported.announce({ text = "a", sound = false })
    world.exported.countdown({ seconds = 5, sound = "warning" })
    eq(heard, { "CONFIRM_BEEP", "5_SEC_WARNING" })
end)

--@ Runs what the server sent on a client
local function deliver(sent)
    boot("client")
    for _, event in ipairs(sent) do
        fire(event[1], nil, table.unpack(event, 3, event.n or #event))
    end
end

test("the_server_shows_and_hides_what_the_client_can", function()
    boot("server")
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = table.pack(...) end
    world.invoking = "shop"
    eq(world.exported.prompt(4, "[E] Shop"), true)
    eq({ world.exported.prompt(4, {}), #world.sent }, { false, 1 })
    world.exported.TextUI(4, "[E] Shop", "error")
    world.exported.HideUI(4)
    world.exported.move(4, "bottom", 10, 90)
    world.exported.hide(4, true)
    world.exported.clear(4)
    deliver(world.sent)
    eq(names(world.page), { "prompt", "prompt", "prompt", "move", "hidden" })
    eq({ world.page[1].note.text, world.page[2].note.kind, world.page[3].note, world.page[4].y }, { "[E] Shop", "error", nil, 90 })
    world.page = {}
    fire("raven_notify:stopped", nil, "shop")
    eq(names(world.page), { "hidden", "move" }, "both go back with the resource")
    fire("raven_notify:call", nil, 99, false)
end)

test("a_sound_from_the_server_plays_by_its_number", function()
    boot("server")
    world.invoking = "robbery"
    eq({ world.exported.playSound(4, "beep"), world.exported.playSound(4, "nope") }, { true, false })
    eq(math.type(world.sent[1][5]), "integer")
    local id = world.exported.playSound(-1, "alarm.ogg", { loop = true, volume = 0.4 })
    eq({ id, world.sent[2][4], world.sent[2][6] }, { "server1", "robbery", { id = "server1", loop = true, volume = 0.4 } })
    world.exported.stopSound(-1, id)
    local sent, heard = world.sent, {}
    PlaySoundFrontend = function(_, name) heard[#heard + 1] = name end
    deliver(sent)
    eq({ heard, names(world.page), world.page[1].file, world.page[1].loop }, { { "CONFIRM_BEEP" }, { "sound", "soundStop" }, "../sounds/alarm.ogg", true })
end)

test("a_sound_at_a_place_fades_with_the_distance_and_ends_with_its_resource", function()
    boot("client")
    local at = { x = 0, y = 0, z = 0 }
    GetEntityCoords = function() return at end
    world.invoking = "robbery"
    local id = world.exported.playSound("alarm.ogg", { loop = true, volume = 1, coords = { x = 10, y = 0, z = 0 }, distance = 20 })
    eq({ id, world.page[1].volume }, { "s1", 0.25 })
    pass(200)
    eq(#world.page, 1, "nothing moved")
    at = { x = 10, y = 0, z = 0 }
    pass(200)
    eq(world.page[2], { action = "soundVolume", list = { { "s1", 1.0 } } })
    fire("onClientResourceStop", nil, "other")
    eq(#world.page, 2)
    fire("onClientResourceStop", nil, "robbery")
    eq(world.page[3], { action = "soundStop", id = "s1" })
    pass(200)
    eq({ coroutine.status(world.threads[#world.threads]), world.exported.stopSound("s1") }, { "dead", false })
end)

test("a_game_sound_that_goes_on_can_be_stopped", function()
    boot("client")
    local played, stopped, released = {}, nil, nil
    GetSoundId = function() return 7 end
    PlaySoundFrontend = function(number) played[#played + 1] = number end
    StopSound = function(number) stopped = number end
    ReleaseSoundId = function(number) released = number end
    world.exported.playSound("beep")
    local id = world.exported.playSound({ name = "ALARM", set = "X", loop = true })
    eq({ played, world.exported.stopSound(id), stopped, released }, { { -1, 7 }, true, 7, 7 })
    eq({ world.exported.playSound("nope"), world.exported.playSound({}), world.exported.playSound() }, {})
    Config.Sounds = false
    eq(world.exported.playSound("beep"), nil)
end)

test("a_bar_from_the_server_waits_for_the_player", function()
    boot("server")
    world.invoking = "jobs"
    local result = "waiting"
    local function begin(target)
        result = "waiting"
        world.sent = {}
        CreateThread(function()
            result = world.exported.progress(target, { label = "Search", duration = 5000, onFinish = print })
        end)
        return world.sent[1]
    end
    local sent = begin(4)
    eq({ sent[1], sent[2], sent[4], sent[5] }, { "raven_notify:progress", 4, "jobs", { label = "Search", duration = 5000 } })
    fire("raven_notify:progressEnd", 5, sent[3], true)
    pass(0)
    eq(result, "waiting", "somebody else")
    fire("raven_notify:progressEnd", 4, sent[3], true)
    pass(0)
    eq(result, false, "too early to be true")
    sent = begin(4)
    pass(5000)
    fire("raven_notify:progressEnd", 4, sent[3], true)
    pass(0)
    eq(result, true)
    sent = begin(4)
    fire("raven_notify:progressEnd", 4, sent[3])
    pass(0)
    eq(result, nil, "it could not start")
    begin(4)
    fire("playerDropped", 4)
    pass(0)
    eq(result, false)
    begin(4)
    pass(15000)
    pass(0)
    eq(result, false, "no answer")
    begin(-1)
    eq({ result, #world.sent }, { nil, 0 })
end)

test("the_client_answers_the_server_about_its_bar", function()
    boot("client")
    world.sent = {}
    CreateThread(function()
        fire("raven_notify:progress", nil, 3, "jobs", { label = "Search", duration = 1000 })
    end)
    CreateThread(function()
        fire("raven_notify:progress", nil, 4, "jobs", { label = "Search", duration = 1000 })
    end)
    eq(world.sent, { { "raven_notify:progressEnd", 4 } }, "one at a time")
    pass(1000)
    pass(0)
    eq(world.sent[2], { "raven_notify:progressEnd", 3, true })
end)

test("the_form_opens_from_a_script_for_who_may_use_it", function()
    boot("server")
    eq({ world.exported.compose(4), #world.sent }, { false, 0 })
    world.ace["raven_notify.announce.staff"] = 1
    eq(world.exported.compose(4, "Hello"), true)
    eq(world.sent[1], { "raven_notify:compose", 4, { 3 }, "Hello" })
end)

test("nothing_keeps_running_once_the_panels_are_gone", function()
    boot("client")
    local function running()
        pass(0)
        local count = 0
        for _, thread in ipairs(world.threads) do
            count = count + (coroutine.status(thread) == "suspended" and 1 or 0)
        end
        return count
    end
    local idle = running()
    world.exported.announce("a")
    local number = world.page[1].note.serial
    world.exported.countdown({ id = "a", seconds = 5 })
    world.exported.prompt("[E] Open")
    eq(running(), idle + 1)
    world.nui.announceGone({ number }, function() end)
    world.exported.hidePrompt()
    eq(running(), idle + 1, "the countdown still shows")
    pass(5000)
    eq(running(), idle)
end)

test("a_prompt_shown_every_frame_is_sent_once", function()
    boot("client")
    world.invoking = "shop"
    for _ = 1, 50 do
        world.exported.TextUI("[E] Open")
    end
    eq(#world.page, 1)
    world.exported.TextUI("[E] Open", "error")
    eq({ #world.page, world.page[2].note.kind }, { 2, "error" })
    world.exported.HideUI()
    world.exported.HideUI()
    eq({ #world.page, world.page[3].note }, { 3 })
end)

test("the_last_prompt_shows_and_the_one_before_comes_back", function()
    boot("client")
    world.invoking = "shop"
    world.exported.prompt("[E] Shop")
    world.invoking = "garage"
    world.exported.prompt({ keys = { { key = "E", text = "Open" }, { key = "G", text = "Store" }, { text = "no key" } } })
    eq(#world.page[2].note.keys, 2)
    fire("onClientResourceStop", nil, "garage")
    eq(world.page[3].note.text, "[E] Shop")
    eq(world.exported.prompt({}), false)
end)

test("progress_runs_to_the_end_or_is_stopped", function()
    boot("client")
    local result
    CreateThread(function()
        result = world.exported.progress({ label = "Search", duration = 1000, freeze = true, disable = { move = true } })
    end)
    eq({ world.ped.frozen, world.ped.off ~= nil, world.exported.isProgressActive() }, { true, true, true })
    eq(world.exported.progress({ duration = 1000 }), nil, "one at a time")
    pass(1000)
    pass(0)
    eq({ result, world.ped.frozen, world.page[2].action, world.page[2].done }, { true, false, "progressEnd", true })
    result = nil
    CreateThread(function()
        result = world.exported.progress({ duration = 1000 })
    end)
    world.commands.raven_notify_cancel()
    pass(0)
    eq({ result, world.exported.isProgressActive() }, { false, false })
end)

test("a_bar_that_may_not_be_cancelled_keeps_going_but_ends_with_the_player", function()
    boot("client")
    local ended
    local options = { FreezePlayer = true, cancel = false, onFinish = function() ended = "finish" end, onCancel = function() ended = "cancel" end }
    eq(world.exported.Progressbar("Rob", 5000, options), true)
    eq(world.exported.Progressbar("Rob", 5000), false)
    world.commands.raven_notify_cancel()
    eq(ended, nil)
    world.dead = true
    pass(100)
    eq({ ended, world.ped.frozen, options.label }, { "cancel", false })
end)

test("the_bar_of_a_stopped_resource_ends", function()
    boot("client")
    world.invoking = "jobs"
    world.exported.Progressbar("Work", 5000, { FreezePlayer = true })
    fire("onClientResourceStop", nil, "other")
    eq(world.exported.isProgressActive(), true)
    fire("onClientResourceStop", nil, "jobs")
    eq({ world.exported.isProgressActive(), world.ped.frozen }, { false, false })
end)

test("the_form_takes_the_mouse_and_gives_it_back", function()
    boot("client")
    world.nui.compose({ sender = 1, text = "x" }, function() end)
    eq(world.sent, { { "raven_notify:late" } }, "closed forms send nothing")
    fire("raven_notify:compose", nil, { 2, 3 })
    eq({ world.focus, world.page[1].allowed }, { true, { 2, 3 } })
    world.nui.compose({ sender = 2, text = "Hi", seconds = 5, times = 2 }, function() end)
    eq(world.sent[2], { "raven_notify:sendAnnounce", 2, "Hi", 5, 2 })
    fire("raven_notify:answer", nil, 3)
    eq(world.page[2], { action = "composeAnswer", key = "slow" })
    world.nui.composeClose({}, function() end)
    eq(world.focus, false)
    fire("raven_notify:answer", nil, 1)
    eq(world.pushed, { text = Config.Texts.sent, kind = "success" })
end)

local function logout()
    eq(world.net["esx:onPlayerLogout"], true, "the game only delivers it to a resource that registered it")
    fire("esx:onPlayerLogout")
end

test("leaving_the_character_works_without_the_file_of_the_events", function()
    boot("client", true)
    fire("raven_notify:compose", nil, { 2 })
    local worked, held = "waiting", "waiting"
    CreateThread(function() worked = world.exported.progress({ label = "Work", duration = 5000 }) end)
    CreateThread(function() held = world.exported.hold({ text = "[E] Search", hold = 1000 }) end)
    logout()
    pass(100)
    eq({ worked, held, world.focus }, { false, false, false })
end)

test("leaving_the_character_closes_the_form_and_what_is_running", function()
    boot("client")
    logout()
    eq({ world.page, world.focus }, { {} }, "nothing to close")
    fire("raven_notify:compose", nil, { 2, 3 })
    local worked, held = "waiting", "waiting"
    CreateThread(function() worked = world.exported.progress({ label = "Work", duration = 5000, freeze = true }) end)
    CreateThread(function() held = world.exported.hold({ text = "[E] Search", hold = 1000 }) end)
    world.exported.countdown({ id = "restart", seconds = 600 })
    world.page = {}
    logout()
    pass(100)
    eq({ worked, held, world.focus, world.ped.frozen, world.exported.isProgressActive() }, { false, false, false, false, false })
    local ended = {}
    for _, message in ipairs(world.page) do
        ended[message.action] = true
    end
    eq({ ended.composeEnd, ended.progressEnd, ended.countdownStop }, { true, true }, "a countdown is for everyone and goes on")
    fire("raven_notify:compose", nil, { 2 })
    eq(world.focus, true, "the next one can open it")
end)

test("a_long_text_is_cut_without_delay", function()
    boot("server")
    local text = "x" .. (" "):rep(100000) .. "x"
    local before = os.clock()
    world.exported.announce(-1, text)
    fire("raven_notify:sendAnnounce", 4, 1, text)
    eq({ os.clock() - before < 1, #world.sent[1][3] }, { true, 300 })
end)

test("the_same_countdown_can_run_for_many_players", function()
    boot("server")
    world.invoking = "jobs"
    for player = 1, 3 do
        world.exported.countdown(player, { id = "timer", seconds = 600 })
    end
    world.exported.stopCountdown(2, "timer")
    world.sent = {}
    fire("onResourceStop", nil, "jobs")
    local stopped = {}
    for i, entry in ipairs(world.sent) do
        stopped[i] = entry[2]
    end
    table.sort(stopped)
    eq(stopped, { 1, 3 })
end)

test("a_countdown_of_one_player_does_not_replace_the_one_of_everyone", function()
    boot("server")
    world.exported.countdown(-1, { id = "restart", seconds = 600 })
    world.exported.countdown(5, { id = "restart", seconds = 60 })
    world.sent = {}
    fire("raven_notify:late", 9)
    eq(#world.sent, 1)
    world.exported.stopCountdown(-1, "restart")
    world.sent = {}
    fire("raven_notify:late", 10)
    eq(#world.sent, 0)
end)

test("one_bar_at_a_time_also_when_the_hook_waits", function()
    boot("client")
    Config.Hooks.CanStartProgress = function() coroutine.yield() return true end
    local first, second = "waiting", "waiting"
    CreateThread(function() first = world.exported.progress({ label = "A", duration = 1000, freeze = true }) end)
    CreateThread(function() second = world.exported.progress({ label = "B", duration = 1000 }) end)
    for _ = 1, 5 do
        pass(1000)
    end
    eq({ first, second, world.ped.frozen }, { true, nil, false })
end)

test("a_game_sound_ends_when_a_file_takes_its_id", function()
    boot("client")
    local stopped
    GetSoundId = function() return 7 end
    PlaySoundFrontend, ReleaseSoundId = function() end, function() end
    StopSound = function(number) stopped = number end
    world.exported.playSound({ name = "ALARM", set = "X", loop = true }, { id = "alarm" })
    world.exported.playSound("bell.ogg", { id = "alarm" })
    eq({ stopped, names(world.page) }, { 7, { "sound" } })
end)

test("the_server_stops_every_sound_of_a_resource", function()
    boot("server")
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = table.pack(...) end
    world.invoking = "event"
    eq(world.exported.playSound(4, "music.ogg"), true)
    world.exported.stopSound(4)
    deliver(world.sent)
    eq(names(world.page), { "sound", "soundStop" })
end)

test("prompts_of_every_frame_are_sent_once", function()
    boot("client")
    local heard = 0
    Config.Hooks.PlaySound = function() heard = heard + 1 return true end
    Config.Prompt.sound = "click"
    world.invoking = "shop"
    for _ = 1, 60 do
        world.exported.prompt({ keys = { { key = "E", text = "Open" } } })
    end
    eq({ #world.page, heard }, { 1, 1 })
    world.exported.prompt({ keys = { { key = "E", text = "Close" } } })
    eq(#world.page, 2)
    for _ = 1, 60 do
        world.invoking = "a"
        world.exported.TextUI("[E] A")
        world.invoking = "b"
        world.exported.TextUI("[E] B")
    end
    eq({ #world.page, world.page[4].note.text }, { 4, "[E] B" })
end)

test("what_the_core_shows_belongs_to_the_script_that_asked", function()
    boot("client")
    world.invoking = "raven_core"
    world.exported.TextUI("[E] Open", nil, "shop")
    world.exported.Progressbar("Work", 5000, nil, "shop")
    fire("onClientResourceStop", nil, "shop")
    eq({ world.page[#world.page].note, world.exported.isProgressActive() }, { nil, false })
    world.invoking = "other"
    world.exported.TextUI("[E] Open", nil, "shop")
    fire("onClientResourceStop", nil, "shop")
    eq({ world.exported.HideUI() }, { true }, "only the core speaks for others")
end)

test("messages_stay_hidden_until_the_last_one_shows_them", function()
    boot("client")
    world.invoking = "cutscene"
    world.exported.hide(true)
    world.invoking = "menu"
    world.exported.hide(true)
    world.exported.hide(false)
    eq({ #world.page, world.page[1].value }, { 1, true })
    fire("onClientResourceStop", nil, "cutscene")
    eq(world.page[2].value, false)
end)

test("a_stop_of_raven_notify_leaves_nothing_behind", function()
    boot("client")
    fire("raven_notify:compose", nil, { 1 })
    fire("onResourceStop", nil, "other")
    eq(world.focus, true)
    fire("onResourceStop", nil, "raven_notify")
    eq(world.focus, false)
    boot("server")
    local result = "waiting"
    CreateThread(function() result = world.exported.progress(4, { duration = 5000 }) end)
    fire("onResourceStop", nil, "raven_notify")
    pass(0)
    eq(result, false)
end)

test("a_bar_without_length_still_finishes", function()
    boot("client")
    local done
    eq(world.exported.Progressbar("Work", 0, { onFinish = function() done = true end }), true)
    pass(100)
    eq(done, true)
end)

test("the_page_gets_what_the_panels_need", function()
    boot("client")
    local setup = world.setup.panels
    eq({ #setup.announce.senders, setup.announce.senders[2].label, setup.cancelKey, setup.countdown.lastSeconds }, { 3, "Admin", "BACK", 10 })
end)

local function last(action)
    for i = #world.page, 1, -1 do
        if world.page[i].action == action then
            return world.page[i]
        end
    end
end

local function count(action)
    local n = 0
    for _, message in ipairs(world.page) do
        n = n + (message.action == action and 1 or 0)
    end
    return n
end

test("a_prompt_in_the_world_follows_its_place", function()
    boot("client")
    world.invoking = "bins"
    world.exported.prompt({ text = "[E] Search", coords = vector3(5.0, 0.0, 1.0), place = "world", offset = 1.0 })
    eq({ world.page[1].action, world.page[2].action, world.page[2].note.world }, { "promptAt", "prompt", true })
    eq({ last("promptAt").x, last("promptAt").y }, { 0.5, 0.2 })
    pass(0)
    pass(0)
    eq(count("promptAt"), 1, "nothing moved")
    world.at[1] = vector3(1.0, 0.0, 0.0)
    pass(0)
    eq(count("promptAt"), 2, "closer is larger")
    eq(last("promptAt").s > 0.8, true)
    world.behind = true
    pass(0)
    eq(last("promptAt").x, -1)
    world.behind, world.at[1] = nil, vector3(-50.0, 0.0, 0.0)
    pass(0)
    eq({ last("promptAt").x, count("promptAt") }, { -1, 3 })
    world.exported.hidePrompt()
    pass(0)
    for _, thread in ipairs(world.threads) do
        eq(coroutine.status(thread), "dead")
    end
end)

test("a_prompt_follows_an_entity_until_it_is_gone", function()
    boot("client")
    world.at[7] = vector3(2.0, 0.0, 0.0)
    world.exported.prompt({ text = "[E] Search", entity = 7, place = "world" })
    eq(last("promptAt").x, 0.2)
    world.at[7] = vector3(3.0, 0.0, 0.0)
    pass(0)
    eq(last("promptAt").x, 0.3)
    world.at[7] = nil
    pass(0)
    eq(last("promptAt").x, -1)
end)

test("the_config_decides_where_a_prompt_with_a_place_shows", function()
    boot("client")
    world.exported.prompt({ text = "[E] Open", coords = vector3(1.0, 0.0, 0.0) })
    eq({ world.page[1].action, world.page[1].note.world }, { "prompt" })
    Config.Prompt.place, Config.Prompt.style = "world", "plain"
    world.exported.prompt({ text = "[E] Open 2", coords = vector3(1.0, 0.0, 0.0) })
    eq({ last("prompt").note.world, last("prompt").note.style }, { true, "plain" })
    world.exported.prompt("[E] No place")
    eq(last("prompt").note.world, nil)
end)

test("a_text_that_only_counts_down_stays_quiet_and_behind", function()
    boot("client")
    local heard = 0
    Config.Hooks.PlaySound = function() heard = heard + 1 return true end
    world.exported.prompt({ id = "a", text = "Again in 0:05", sound = "beep" })
    world.exported.prompt({ id = "a", text = "Again in 0:04", sound = "beep" })
    eq({ last("prompt").note.text, heard }, { "Again in 0:04", 1 })
    world.exported.prompt({ id = "b", text = "[E] Open" })
    world.exported.prompt({ id = "a", text = "Again in 0:03" })
    eq(last("prompt").note.text, "[E] Open")
    world.exported.hidePrompt("b")
    eq(last("prompt").note.text, "Again in 0:03")
end)

test("a_script_with_its_own_key_fills_the_prompt", function()
    boot("client")
    world.invoking = "bins"
    eq(world.exported.holdPrompt(true), false)
    world.exported.prompt({ text = "[E] Search", hold = 1500 })
    eq(last("prompt").note.hold, 1500)
    eq(world.exported.holdPrompt(true), true)
    eq(last("promptHold").on, true)
    world.exported.prompt({ text = "[E] Search" })
    eq(world.exported.holdPrompt(true), false, "this one is only pressed")
end)

local function ask(options)
    local answer = "waiting"
    CreateThread(function() answer = world.exported.hold(options) end)
    return function() return answer end
end

test("hold_waits_until_the_key_was_down_long_enough", function()
    boot("client")
    world.invoking = "bins"
    local answer = ask({ text = "[E] Search", hold = 1000 })
    pass(5000)
    eq(answer(), "waiting")
    world.commands["+raven_notify_hold"]()
    pass(600)
    world.commands["-raven_notify_hold"]()
    pass(600)
    eq(answer(), "waiting", "it starts over")
    world.commands["+raven_notify_hold"]()
    pass(600)
    eq(answer(), "waiting")
    pass(400)
    pass(0)
    eq(answer(), true)
    eq(last("prompt").note, nil)
end)

test("hold_ends_when_the_player_leaves_or_the_script_stops", function()
    boot("client")
    world.invoking = "bins"
    local answer = ask({ text = "[E] Search", coords = vector3(0.0, 0.0, 0.0), range = 2.0 })
    world.at[1] = vector3(3.0, 0.0, 0.0)
    pass(100)
    pass(0)
    eq(answer(), false)
    world.at[1] = vector3(0.0, 0.0, 0.0)
    answer = ask({ text = "[E] Search" })
    local second = ask({ text = "[E] Other" })
    pass(0)
    eq({ answer(), second() }, { false, "waiting" })
    fire("onClientResourceStop", nil, "bins")
    pass(0)
    eq(second(), false)
    answer = ask({ text = "[E] Search" })
    fire("onResourceStop", nil, "raven_notify")
    pass(0)
    eq(answer(), false)
    eq(world.exported.cancelHold(), false)
    eq(world.exported.hold("text"), nil)
end)
