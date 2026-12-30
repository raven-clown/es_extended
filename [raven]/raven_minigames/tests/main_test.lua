local world

local function boot(side, change)
    world = { exported = {}, events = {}, net = {}, nui = {}, page = {}, sent = {}, timers = {}, now = 0, threads = {}, focus = {}, off = {}, sounds = {}, health = 200, told = {} }
    GetCurrentResourceName = function() return "raven_minigames" end
    GetInvokingResource = function() return world.invoking end
    GetResourceState = function(name) return world.core and name == "raven_core" and "started" or "missing" end
    GetConvar = function(_, fallback) return fallback end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        AddEventHandler(name, fn)
    end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function() end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    TriggerServerEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    SetNuiFocus = function(on, mouse) world.focus = { on, mouse } end
    SetNuiFocusKeepInput = function(on) world.keep = on end
    GetPlayerName = function(id) return not (world.gone or {})[id] and "p" .. id or nil end
    GetGameTimer = function() return world.now end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { at = world.now + ms, fn = fn } end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() coroutine.yield() end
    PlayerPedId = function() return 1 end
    IsEntityDead = function() return world.dead and 1 or false end
    IsPedRagdoll = function() return false end
    GetEntityHealth = function() return world.health end
    GetPedArmour = function() return world.armor or 0 end
    FreezeEntityPosition = function(_, on) world.frozen = on end
    ClearPedTasks = function() world.cleared = true end
    TaskStartScenarioInPlace = function(_, name) world.scenario = name end
    DisableControlAction = function(_, control) world.off[control] = true end
    PlaySoundFrontend = function(_, name) world.sounds[#world.sounds + 1] = name end
    promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
    Citizen = { Await = function(p) while p.value == nil do coroutine.yield() end return p.value end, CreateThreadNow = function(fn) fn() end }
    exports = setmetatable({ raven_core = { flag = function() world.banned = true end, report = not world.oldCore and function(_, ...) world.flag = { ... } return true end or nil } }, { __call = function(_, name, fn) world.exported[name] = fn end })
    Console.warning = function(part, text, ...) world.told[#world.told + 1] = part .. ": " .. text:format(...) end
    Console.cheat = Console.warning
    Console.time = function(ms) return { ms } end
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua", "raven_lib/adapters/act.lua",
        "raven_minigames/config/config.general.lua", "raven_minigames/config/config.features.lua", "raven_minigames/config/config.games.lua", "raven_minigames/config/config.presets.lua",
        "raven_minigames/config/config.events.lua", "raven_minigames/shared/domain/games.lua", ("raven_minigames/config/functions/config.functions.%s.lua"):format(side),
        side == "server" and "raven_minigames/config/functions/config.framework.server.lua" or "raven_minigames/shared/domain/games.lua",
        ("raven_minigames/%s/main.lua"):format(side),
    }) do
        if path == "raven_minigames/shared/domain/games.lua" and change then
            change(Config)
        end
        load_module(path)
    end
    if side == "client" then
        world.nui.ready({}, function(setup) world.setup = setup end)
    end
end

local function fire(name, from, ...)
    source = from
    for _, fn in ipairs(world.events[name]) do
        fn(...)
    end
end

local function pass(ms)
    world.now = world.now + ms
    for i = #world.timers, 1, -1 do
        if world.timers[i].at <= world.now then
            table.remove(world.timers, i).fn()
        end
    end
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
    end
end

local function run(fn)
    local result = {}
    CreateThread(function()
        result.won, result.stats = fn()
        result.done = true
    end)
    return result
end

local function over(data)
    world.nui.over(data, function() end)
    pass(10)
end

test("a_game_is_won_and_the_script_gets_the_answer", function()
    boot("client")
    eq(world.setup.cancelKey, "ESCAPE")
    local result = run(function() return world.exported.start("repair", { rounds = 2 }) end)
    eq({ world.page[1].action, world.page[1].note.rounds, world.focus, world.scenario }, { "start", 2, { true, false }, "WORLD_HUMAN_HAMMERING" })
    eq({ world.exported.isPlaying(), world.exported.start("bar") }, { true }, "one at a time")
    world.nui.sound({ serial = 1, name = "hit" }, function() end)
    pass(3000)
    over({ serial = 9, reason = "won" })
    eq(result.done, nil, "the answer of another game")
    over({ serial = 1, reason = "won", perfect = 1, misses = 0 })
    eq({ result.won, result.stats.reason, result.stats.perfect, result.stats.time }, { true, "won", 1, 3010 })
    eq({ world.focus, world.cleared, world.exported.isPlaying(), #world.page }, { { false, false }, true, false, 1 })
    eq(world.sounds, { "CONFIRM_BEEP", "CHALLENGE_UNLOCKED" })
end)

test("the_mouse_shows_only_in_the_games_that_need_it", function()
    boot("client")
    run(function() return world.exported.start("targets") end)
    eq(world.focus, { true, true })
end)

test("dying_and_a_script_that_stops_lose_the_game", function()
    boot("client")
    world.invoking = "robbery"
    local first = run(function() return world.exported.start("bar") end)
    world.dead = true
    pass(100)
    pass(100)
    eq({ first.won, first.stats.reason, world.page[2] }, { false, "stopped", { action = "stop", serial = 1 } })
    eq(world.exported.start("bar"), nil, "not while dead")
    world.dead = false
    local second = run(function() return world.exported.start("bar") end)
    fire("onClientResourceStop", nil, "other")
    eq(world.exported.isPlaying(), true)
    fire("onClientResourceStop", nil, "robbery")
    pass(10)
    eq(second.won, false)
end)

test("leaving_the_character_ends_the_game_and_gives_the_player_back", function()
    for _, older in ipairs({ false, true }) do
        boot("client", older and function(config) config.EventRoute = nil end or nil)
        local result = run(function() return world.exported.start("targets") end)
        eq(world.focus, { true, true })
        eq(world.net["esx:onPlayerLogout"], true, "the game only delivers it to a resource that registered it")
        fire("esx:onPlayerLogout")
        pass(10)
        eq({ result.won, result.stats.reason, world.focus, world.exported.isPlaying() }, { false, "stopped", { false, false }, false })
        eq(world.page[#world.page], { action = "stop", serial = 1 })
    end
end)

test("damage_and_walking_are_settings", function()
    boot("client")
    Config.StopWhen.damage = true
    local result = run(function() return world.exported.start("bar", { move = true }) end)
    eq({ world.keep, world.off[264], world.off[200], world.off[1] }, { true, true, true }, "the pause menu stays shut")
    world.health = 150
    pass(10)
    pass(10)
    eq({ result.won, world.keep }, { false, false })
end)

test("a_page_that_never_answers_does_not_keep_the_player", function()
    boot("client")
    local result = run(function() return world.exported.start("bar") end)
    pass(20000 + 800 + 5001)
    pass(10)
    eq({ result.won, world.focus }, { false, { false, false } })
end)

test("the_hook_can_refuse_and_older_scripts_get_false", function()
    boot("client")
    Config.Hooks.WillStart = function(note) return note.game ~= "bar" end
    eq(world.exported.start("bar"), nil)
    eq(world.exported.Minigame("bar", { success = 2 }), false)
end)

test("the_server_starts_one_and_gets_the_answer", function()
    boot("client")
    local games = RavenGames.new(Config)
    CreateThread(function() fire("raven_minigames:start", nil, 41, games.pack("ring", { rounds = 2 })) end)
    eq(world.page[1].note.rounds, 2)
    CreateThread(function() fire("raven_minigames:start", nil, 42, games.pack("bar")) end)
    eq(world.sent, { { "raven_minigames:over", 42 } })
    pass(5000)
    over({ serial = 1, reason = "lost", perfect = 0, misses = 2 })
    eq(world.sent[2], { "raven_minigames:over", 41, 2, 0, 2 })
    fire("raven_minigames:stop", nil, 41)
end)

test("the_server_gives_up_while_the_hook_waits", function()
    boot("client")
    Config.Hooks.WillStart = function()
        Wait(0)
        return true
    end
    local place = RavenGames.new(Config).pack("bar")
    CreateThread(function() fire("raven_minigames:start", nil, 41, place) end)
    fire("raven_minigames:stop", nil, 41)
    pass(10)
    eq({ #world.page, world.exported.isPlaying(), world.sent }, { 0, false, { { "raven_minigames:over", 41 } } })
end)

test("a_game_belongs_to_the_script_that_asked_even_when_the_hook_waits", function()
    boot("server")
    Config.Hooks.WillStart = function()
        Wait(0)
        return true
    end
    world.invoking = "robbery"
    local result = run(function() return world.exported.start(4, "bar") end)
    world.invoking = nil
    pass(10)
    eq(world.exported.isPlaying(4), true)
    fire("onResourceStop", nil, "robbery")
    pass(10)
    eq(result.won, false)
end)

test("server_waits_for_the_player_and_checks_the_answer", function()
    boot("server")
    eq(world.told, {})
    local result = run(function() return world.exported.start(4, "bar", { rounds = 2 }) end)
    local sent = world.sent[1]
    eq({ sent[1], sent[2], sent[3], type(sent[4]), sent[5][2] }, { "raven_minigames:start", 4, 1, "number", 2 })
    eq(world.exported.isPlaying("4"), true)
    eq(world.exported.start(4, "bar"), nil, "one at a time")
    pass(4000)
    fire("raven_minigames:over", 5, 1, 1, 0, 0)
    fire("raven_minigames:over", 4, 7, 1, 0, 0)
    eq(result.done, nil)
    fire("raven_minigames:over", 4, 1, 1, 99, "x")
    pass(10)
    eq({ result.won, result.stats }, { true, { reason = "won", perfect = 2, misses = 0, time = 4000 } })
    fire("raven_minigames:over", 4, 1, 1, 0, 0)
end)

test("an_answer_that_comes_too_soon_is_lost_and_told", function()
    boot("server")
    local refused
    Config.Hooks.OnRefused = function(...) refused = { ... } end
    Config.Log = function(...) world.logged = { ... } end
    local result = run(function() return world.exported.start(4, "balance") end)
    pass(2000)
    fire("raven_minigames:over", 4, 1, 1, 0, 0)
    pass(10)
    eq({ result.won, result.stats.reason, refused[1], refused[3], refused[4] }, { false, "refused", 4, 2000, 6200 })
    eq(world.told, { "games: p4 (id 4) won balance in 2000 ms, it takes at least 6200 ms and counts as lost" })
    eq({ world.logged[1], world.logged[2]:match("^balance won in 2000 ms") }, { 4, "balance won in 2000 ms" })
end)

test("a_win_that_can_not_be_goes_to_the_anticheat_when_it_runs", function()
    boot("server")
    world.core = true
    Config.Log = function(...) world.logged = { ... } end
    run(function() return world.exported.start(4, "balance") end)
    pass(2000)
    fire("raven_minigames:over", 4, 1, 1, 0, 0)
    eq(world.told, {})
    eq(world.flag, { 4, "minigames", "won balance in 2000 ms, it takes at least 6200 ms and counts as lost" })
    eq({ world.logged[1], world.logged[4] }, { 4, true })
    exports.raven_core.report = nil
    run(function() return world.exported.start(4, "balance") end)
    pass(2000)
    fire("raven_minigames:over", 4, world.sent[#world.sent][3], 1, 0, 0)
    eq({ #world.told, world.logged[4], world.banned }, { 1, false }, "a core from before 3.11.0")
    Config.FrameworkFlag = nil
    local last = run(function() return world.exported.start(4, "balance") end)
    pass(2000)
    fire("raven_minigames:over", 4, world.sent[#world.sent][3], 1, 0, 0)
    pass(10)
    eq({ #world.told, last.done, last.won }, { 2, true, false }, "a config from before")
end)

test("an_answer_that_can_not_be_is_lost", function()
    boot("server")
    local over = 0
    Config.Hooks.OnOver = function() over = over + 1 end
    local function answer(ms, ...)
        local result = run(function() return world.exported.start(4, "bar") end)
        pass(ms)
        fire("raven_minigames:over", 4, world.sent[#world.sent][3], ...)
        pass(10)
        return { result.won, result.stats and result.stats.reason }
    end
    eq(answer(9000, 1, 0, 50), { false, "refused" }, "too many mistakes")
    eq(answer(9000), { false, "stopped" }, "could not start, after a while")
    eq(answer(100, 77), { false, "stopped" }, "a reason that is not there")
    eq(over, 3)
    eq(answer(100), {})
    eq(over, 3)
end)

test("nobody_waits_forever", function()
    boot("server")
    local result = run(function() return world.exported.start(4, "bar") end)
    fire("playerDropped", 4)
    pass(10)
    eq({ result.won, result.stats.reason }, { false, "stopped" })

    result = run(function() return world.exported.start(4, "bar") end)
    fire("raven_minigames:over", 4, 2)
    pass(10)
    eq({ result.done, result.won, result.stats }, { true })

    result = run(function() return world.exported.start(4, "bar") end)
    pass(31000)
    pass(10)
    eq({ result.won, result.stats.reason, world.sent[#world.sent] }, { false, "time", { "raven_minigames:stop", 4, 3 } })

    world.invoking = "robbery"
    result = run(function() return world.exported.start(4, "bar") end)
    fire("onResourceStop", nil, "robbery")
    pass(10)
    eq(result.won, false)
    world.invoking = nil

    result = run(function() return world.exported.start(4, "bar") end)
    fire("onResourceStop", nil, "raven_minigames")
    pass(10)
    eq({ result.done, result.won, result.stats }, { true }, "a restart of the games is not a loss")
end)

test("the_server_refuses_a_game_that_is_off", function()
    boot("server", function(config) config.Features.bar = false end)
    world.invoking = "robbery"
    json = { encode = function(list) return table.concat(list, "+") end }
    eq({ world.exported.start(4, "bar"), world.exported.start(4, "repair"), world.exported.start(4, { "bar", "repair" }), world.sent }, { nil, nil, nil, {} })
    eq(world.told, {
        "games: robbery asked for the game bar, which is switched off",
        "games: robbery asked for the game repair, which is switched off",
        "games: robbery asked for the game bar+repair, which is switched off",
    })
end)

test("the_client_does_not_open_a_game_that_is_off", function()
    boot("client", function(config) config.Features.bar = false end)
    local result = run(function() return world.exported.start("bar") end)
    eq({ result.done, result.won, world.exported.isPlaying(), world.focus }, { true, nil, false, {} })
end)

test("a_name_that_is_not_there_is_told_with_the_script_that_asked", function()
    boot("server")
    world.invoking = "robbery"
    eq(world.exported.start(4, "nothing"), nil)
    eq(world.exported.start(-1, "bar"), nil)
    world.gone = { [9] = true }
    eq(world.exported.start(9, "bar"), nil)
    eq(world.told, { "games: robbery asked for the game nothing, which is not in the config" })
end)
