local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

local world

function GetConvar(_, default) return default end
function GetCurrentResourceName() return "raven_crafting" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn)
    world.fromServer[name] = true
    world.handlers[name] = fn or world.handlers[name]
end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(_, _, _, key) world.key = key end
function TriggerEvent(name, text, kind)
    if name == Config.EventRoute.notify then world.notes[#world.notes + 1] = { text, kind } end
end
function GetResourceState(name) return name == "raven_notify" and "started" or "missing" end
GlobalState = setmetatable({}, { __index = function(_, name) return world.state[name] end })
function AddStateBagChangeHandler(name, _, fn)
    world.move = function(value)
        world.state[name] = value
        fn("global", name, value)
    end
end
function DisableControlAction() end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
function GetGameTimer() return world.clock or 0 end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local answer
        fn(data, function(value) answer = value end)
        return answer
    end
end
function PlayerPedId() return 1 end
function GetPlayerFromServerId(id) return id == 7 and 3 or -1 end
function GetPlayerPed(player) return player + 100 end
function GetEntityCoords() return world.pos end
function DoesEntityExist() return true end
function IsEntityDead() return world.dead and 1 or false end
function IsPedInAnyVehicle() return false end
function IsPauseMenuActive() return false end
function FreezeEntityPosition(_, on) world.frozen = on end
function TaskStartScenarioInPlace(_, name) world.scenario = name end
function ClearPedTasks() world.scenario = nil end
function RequestAnimDict() end
function HasAnimDictLoaded() return true end
function RemoveAnimDict() end
function TaskPlayAnim() end
function RequestNamedPtfxAsset() end
function HasNamedPtfxAssetLoaded() return true end
function RemoveNamedPtfxAsset() end
function UseParticleFxAssetNextCall() end
function GetEntityHeading() return 90.0 end
function SetEntityHeading(entity, heading) world.moved[#world.moved + 1] = { entity, "heading", heading } end
function GetHeadingFromVector_2d() return 45.0 end
function SetEntityCoordsNoOffset(entity, x, y, z) world.moved[#world.moved + 1] = { entity, x, y, z } end
function PlayEntityAnim(entity, clip, dict, _, loop) world.moved[#world.moved + 1] = { entity, dict, clip, loop } end
function StopEntityAnim(entity) world.moved[#world.moved + 1] = { entity, "stopped" } end
function DrawLightWithRange() world.light = (world.light or 0) + 1 end
function GetOffsetFromEntityInWorldCoords(entity, x, y, z) return vector3(entity + x, y, z) end
function StartParticleFxNonLoopedAtCoord(name, x) world.particles[#world.particles + 1] = { name, "at", x } end
function DeleteEntity() end
function ShakeGameplayCam(_, much) world.shaken = much end
function GetPedBoneIndex() return 0 end
function StartParticleFxNonLoopedOnPedBone(name, ped) world.particles[#world.particles + 1] = { name, ped } end

local ESX = {
    GetPlayerData = function() return { job = world.job, inventory = world.items, accounts = { { name = "money", money = 40 } }, loadout = {} } end,
    IsPlayerLoaded = function() return true end,
}

exports = setmetatable({
    raven_notify = {
        prompt = function(_, note) world.text = note.text end,
        hidePrompt = function() world.text = nil end,
        progress = function(_, options) world.bar = options return coroutine.yield() end,
        cancelProgress = function() world.cancelled = (world.cancelled or 0) + 1 end,
        playSound = function(_, name, options)
            world.sounds[#world.sounds + 1] = { name, options.distance }
            return options.loop and "loop" .. #world.sounds or nil
        end,
        stopSound = function(_, id) world.silenced[#world.silenced + 1] = id end,
    },
    raven_core = { getSharedObject = function() return ESX end },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local BENCH = vector3(10.0, 10.0, 30.0)

local function load(extra, window, change)
    world = {
        state = {}, page = {}, nui = {}, items = {}, handlers = {}, fromServer = {}, sent = {}, notes = {}, threads = {}, commands = {}, api = {}, particles = {}, sounds = {}, silenced = {}, moved = {}, pos = vector3(0.0, 0.0, 0.0),
        job = { name = "unemployed", grade = 0 },
    }
    Config, CraftBook, CraftRules, RavenPoints, RavenPointsRules, RavenPointsAdapter = nil, nil, nil, nil, nil, nil
    local manifest = __read("raven_crafting/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "config/tables/*.lua" then
                local def = { name = "bench", label = "Bench", points = { { coords = BENCH, radius = 1.5 } }, act = "cook", recipes = {
                    { gives = { item = "sword" }, uses = { item = "iron" }, effects = { success = "shine", failed = "click" }, most = 4, label = "Sword",
                        methods = { {}, { name = "sure", cost = 5 } } },
                    { gives = { item = "axe" }, uses = { item = "iron" } },
                } }
                for key, value in pairs(extra or {}) do
                    def[key] = value
                end
                AddTable(def)
            else
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_crafting/" .. path)
                if path == "config/config.general.lua" and Config.Window then
                    Config.Window.enable = window ~= nil
                    for key, value in pairs(window or {}) do
                        Config.Window[key] = value
                    end
                end
            end
        end
        if change and block == "shared_scripts" then
            change()
        end
    end
    world.handlers.onClientResourceStart("raven_crafting")
    world.scan = world.threads[1]
end

local function step(from, ...)
    local i = from - 1
    while i < #world.threads do
        i = i + 1
        if world.threads[i] ~= world.scan and coroutine.status(world.threads[i]) == "suspended" then
            assert(coroutine.resume(world.threads[i], ...))
        end
    end
end

local function stand(pos)
    world.pos = pos
    local from = #world.threads + 1
    assert(coroutine.resume(world.scan))
    step(from)
end

local function net(name, ...)
    local from = #world.threads + 1
    world.handlers["raven_crafting:" .. name](...)
    step(from)
end

test("the_key_opens_the_table_and_the_answer_lists_what_it_makes", function()
    load()
    world.commands.raven_crafting()
    eq(world.sent, {})
    stand(BENCH)
    eq({ world.text, world.key }, { "[E] Bench", "E" })
    world.commands.raven_crafting()
    eq(world.sent, { { "raven_crafting:open", 1, 1 } })
    net("opened", 1, 1, {}, {})
    eq(world.notes, { { "Bench makes: sword, axe", "info" }, { "/craft name amount", "info" } })
end)

test("the_vaults_of_the_table_are_listed_with_their_number", function()
    load({ vaults = { { source = "raven_vault", vault = "home", label = "Home" }, { source = "raven_vault", vault = "gang" } } })
    net("opened", 1, 1, {}, { { 1, false, {} }, { 2, "Gang safe", {} } })
    eq(world.notes[3], { "Vaults you can add as a third number: 1 Home, 2 Gang safe", "info" })
end)

test("a_table_of_another_job_shows_nothing", function()
    load({ jobs = { police = 1 } })
    stand(BENCH)
    eq(world.text, nil)
    world.handlers[Config.EventRoute.setJob]({ name = "police", grade = 1 })
    stand(BENCH)
    eq(world.text, "[E] Bench")
end)

test("a_dead_player_only_uses_the_tables_that_allow_it", function()
    load()
    world.dead = true
    stand(BENCH)
    eq(world.text, nil)
    load({ whileDead = true })
    AddTable({ name = "other", points = {}, recipes = {} })
    world.dead = true
    stand(BENCH)
    eq(world.text, "[E] Bench")
end)

test("the_command_stops_a_craft_that_runs", function()
    load()
    stand(BENCH)
    net("started", 1, 1, 1, 2)
    world.commands.craft(1, {})
    eq(world.sent, { { "raven_crafting:stop" } })
end)

test("a_bar_that_comes_after_the_end_is_not_shown", function()
    load()
    stand(BENCH)
    net("started", 1, 1, 1, 1)
    local from = #world.threads + 1
    world.handlers["raven_crafting:round"](1)
    world.handlers["raven_crafting:ended"](0, 0)
    step(from)
    eq(world.bar, nil)
end)

test("the_pose_comes_back_after_a_game", function()
    load({ game = "ring" })
    stand(BENCH)
    net("started", 1, 1, 1, 1)
    world.scenario, world.frozen = nil, false
    net("round", 1)
    eq({ world.scenario, world.frozen }, { "PROP_HUMAN_BBQ", true })
end)

test("the_command_sends_numbers_only", function()
    load()
    world.commands.craft(1, { "sword" })
    eq({ #world.sent, world.notes[1][1] }, { 0, Config.Locale.no_table })
    stand(BENCH)
    world.commands.craft(1, { "sword", "9" })
    eq(world.sent[1], { "raven_crafting:start", 1, 1, 1, 1, 4 })
    eq(world.api.craft("sword", { method = "sure", count = 2, protect = 1 }), true)
    eq({ world.sent[2][5], world.sent[2][6], world.sent[2][8] }, { 2, 2, 1 })
    eq(world.api.craft("nothing"), false)
    eq({ #world.sent, world.notes[2][1] }, { 2, Config.Locale.no_recipe })
end)

test("a_craft_moves_the_player_shows_the_bar_and_gives_everything_back", function()
    load()
    stand(BENCH)
    net("started", 1, 1, 1, 2)
    eq({ world.scenario, world.frozen }, { "PROP_HUMAN_BBQ", true })
    net("round", 1)
    eq(world.bar, { label = "Crafting Sword (1 of 2)", duration = 3000 })
    eq(world.api.getCraft(), { table = "bench", recipe = "sword", method = "1", count = 2, round = 1 })
    net("made", 1)
    eq(#world.particles, 1)
    eq(world.sounds, { { "success", 6.0 } })
    net("round", 2)
    net("made", 3)
    eq(world.sounds[2], { "click" })
    eq(world.notes, { { "Crafting Sword failed", "error" } })
    net("ended", 1, 1)
    eq({ world.scenario, world.frozen, world.api.getCraft() }, { nil, false })
    eq(world.notes[2], { "1 of 2 worked", "success" })
end)

test("cancelling_the_bar_stops_the_craft_and_a_late_one_does_not", function()
    load()
    stand(BENCH)
    net("started", 1, 1, 1, 2, 9000)
    net("round", 1)
    eq(world.bar.duration, 9000)
    local first = #world.threads
    net("made", 1)
    eq(world.cancelled, 1)
    net("round", 2)
    assert(coroutine.resume(world.threads[first], false))
    eq(world.sent, {})
    assert(coroutine.resume(world.threads[#world.threads], false))
    eq(world.sent, { { "raven_crafting:stop" } })
end)

test("a_block_takes_the_key_away_until_its_script_gives_it_back_or_stops", function()
    load()
    stand(BENCH)
    world.caller = "handcuffs"
    world.api.block(true)
    world.commands.raven_crafting()
    eq(world.api.craft("sword"), false)
    eq(world.sent, {})
    world.handlers.onResourceStop("handcuffs")
    world.commands.raven_crafting()
    eq(#world.sent, 1)
end)

test("a_craft_close_by_shows_its_effect_on_that_player", function()
    load()
    net("nearby", 7, 1, 1, 1, 1, 1)
    eq(world.particles, { { "ent_dst_elec_fire_sp", 103 } })
    net("nearby", 8, 1, 1, 1, 1, 1)
    net("nearby", 7, 9, 1, 1, 1, 1)
    eq(#world.particles, 1)
end)

local WORK <const> = {
    { sound = "hum", loop = true, distance = 5.0, object = { move = "press", size = 1.0, speed = 1000 }, camera = 0.2 },
    { every = 500, sound = { "hit" }, particles = { dict = "core", name = "bits", at = "table" }, light = { at = "table", duration = 100 } },
}

local function worked(extra)
    extra = extra or {}
    extra.effects = { work = WORK, failed = { object = { dict = "d", clip = "c", duration = 300 } } }
    load(extra)
    stand(BENCH)
    RavenPoints.active().object_entity = 50
end

test("the_prop_moves_while_somebody_works_and_goes_back", function()
    worked()
    net("started", 1, 2, 1, 1)
    eq(world.moved, { { 1, "heading", 45.0 } })
    net("round", 1)
    eq(world.sounds, { { "hum", 5.0 }, { "hit" } })
    eq({ world.particles[1], world.shaken }, { { "bits", "at", 50.0 }, 0.2 })
    world.clock = 500
    step(1)
    eq(world.moved[#world.moved], { 50, 10.0, 10.0, 29.0 })
    eq(#world.sounds, 3)
    net("made", 3)
    step(1)
    eq(world.silenced, { "loop1" })
    eq(world.moved[#world.moved - 1], { 50, 10.0, 10.0, 30.0 })
    local still = #world.moved
    step(1)
    eq(world.sounds[4], nil)
    eq(world.moved[still + 1], nil)
end)

test("the_prop_plays_an_animation_of_its_own", function()
    worked()
    net("started", 1, 2, 1, 1)
    net("made", 3)
    eq(world.moved[2], { 50, "d", "c", false })
    world.clock = 400
    step(1)
    eq(world.moved[3], { 50, "stopped" })
end)

test("the_newest_action_of_a_prop_is_never_cut_off_by_an_older_one", function()
    local press = { object = { dict = "d", clip = "work" } }
    load({ effects = { work = press, success = { object = { dict = "d", clip = "win", duration = 400 } } } })
    stand(BENCH)
    RavenPoints.active().object_entity = 50
    world.clock = 0
    net("started", 1, 2, 1, 1)
    net("round", 1)
    net("made", 1)
    step(1)
    local clips = {}
    for _, row in ipairs(world.moved) do
        if row[1] == 50 then
            clips[#clips + 1] = row[3] or row[2]
        end
    end
    eq(clips, { "work", "win" })
    world.clock = world.clock + 500
    step(1)
    eq(world.moved[#world.moved], { 50, "stopped" })
end)

test("work_close_by_ends_with_the_craft_or_by_itself", function()
    worked()
    net("nearby", 7, 1, 1, 2, 1, 0)
    eq({ #world.sounds, world.shaken }, { 2 })
    net("nearby", 7, 1, 1, 2, 1, 5)
    eq(world.silenced, { "loop1" })
    net("nearby", 7, 1, 1, 2, 1, 0, 9000)
    step(1)
    eq(world.silenced, { "loop1", "loop3" })
end)

test("stopping_the_resource_ends_the_work_and_puts_the_prop_back", function()
    worked()
    net("started", 1, 2, 1, 1)
    net("round", 1)
    world.clock = 500
    step(1)
    world.handlers.onResourceStop("raven_crafting")
    local last = {}
    for i = #world.moved - 1, #world.moved do
        last[#last + 1] = world.moved[i]
    end
    eq({ world.silenced, last }, { { "loop1" }, { { 50, 10.0, 10.0, 30.0 }, { 50, "heading", 90.0 } } })
end)

test("stopping_the_resource_lets_the_player_go", function()
    load()
    stand(BENCH)
    net("started", 1, 1, 1, 1)
    world.handlers.onResourceStop("raven_crafting")
    eq({ world.frozen, world.scenario }, { false })
end)

local function shown(action)
    local out = {}
    for _, message in ipairs(world.page) do
        if message.action == action then
            out[#out + 1] = message
        end
    end
    return out[#out], #out
end

local function openBench(extra, window)
    load(extra, window or {})
    stand(BENCH)
    world.commands.raven_crafting()
    net("opened", 1, 1, {}, {})
end

local function logout()
    eq(world.fromServer["esx:onPlayerLogout"], true, "the game only delivers it to a resource that registered it")
    world.handlers["esx:onPlayerLogout"]()
end

test("leaving_the_character_closes_the_table", function()
    openBench({ people = 1 })
    eq(world.focus, true)
    logout()
    eq({ world.focus, select(2, shown("close")), world.sent[#world.sent], world.api.getOpen() }, { false, 1, { "raven_crafting:close" } })
    eq({ world.text, RavenPoints.active() }, {})
    world.handlers["esx:playerLoaded"]({ job = world.job })
    stand(BENCH)
    world.commands.raven_crafting()
    eq(world.sent[#world.sent], { "raven_crafting:open", 1, 1 })
end)

test("leaving_the_character_ends_the_craft_without_a_bar_for_the_next_one", function()
    openBench()
    Config.Progress = true
    local over = {}
    Config.Hooks.Stopped = function(craft, made, failed) over = { craft.recipe, made, failed } end
    net("started", 1, 1, 1, 4)
    net("round", 1)
    net("made", 1)
    net("round", 2)
    net("made", 3)
    net("round", 3)
    local threads = #world.threads
    logout()
    step(threads + 1)
    eq({ world.frozen, world.scenario, world.bar, world.api.getCraft(), over }, { false, nil, nil, nil, { "sword", 1, 1 } })
    net("ended", 1, 1)
    eq({ over, world.notes }, { { "sword", 1, 1 }, {} }, "the late answer of the server says nothing")
end)

test("a_table_that_was_still_asked_for_does_not_open_after_leaving_the_character", function()
    load({ people = 1 }, {})
    stand(BENCH)
    world.commands.raven_crafting()
    logout()
    net("opened", 1, 1, {}, {})
    eq({ world.focus, #world.page, world.sent[#world.sent] }, { nil, 0, { "raven_crafting:close" } })
    world.handlers["esx:playerLoaded"]({ job = world.job })
    stand(BENCH)
    net("opened", 1, 1, {}, {})
    eq(world.focus, true)
end)

test("an_older_config_without_the_event_still_closes_the_table", function()
    load(nil, {}, function() Config.EventRoute.playerLogout = nil end)
    stand(BENCH)
    net("opened", 1, 1, {}, {})
    logout()
    eq(world.focus, false)
end)

test("the_window_gets_labels_and_what_the_player_carries", function()
    load({ vaults = { { source = "raven_vault", vault = "home", label = "Home" } } }, {})
    world.items = { { name = "iron", count = 7 }, { name = "bread", count = 3 }, { name = "sword", count = 0 } }
    stand(BENCH)
    net("opened", 1, 1, { { 1, 2 } }, { { 1, false, { [1] = 9 } } }, { { 2, 1, 1 }, { 1, 0, 2 } })
    local open = shown("open")
    eq({ world.focus, #world.notes, open.held }, { true, 0, { ["item:iron"] = 7, ["account:money"] = 40 } })
    eq({ open.names["item:axe"], open.table.recipes[1].label, #open.table.recipes[1].methods }, { "axe", "Sword", 2 })
    eq(open.state.denied, { { recipe = 2, method = 1, why = "no_access" }, { recipe = 1, method = 0, why = "unavailable" } })
    eq({ open.state.vaults[1].label, open.state.vaults[1].place, open.state.counters[1] }, { "Home", 1, { counter = 1, points = 2 } })
    local things = CraftBook.new(Config).tables[1].things
    eq(open.state.vaults[1].held, { [things[1].kind .. ":" .. things[1].name] = 9 })
end)

local function closes()
    local count = 0
    for _, row in ipairs(world.sent) do
        count = count + (row[1] == "raven_crafting:close" and 1 or 0)
    end
    return count
end

test("only_a_table_for_a_few_people_tells_that_its_window_closed", function()
    openBench()
    world.api.close()
    eq(closes(), 0)
    openBench({ people = 1 })
    eq(shown("open").table.idle, 60)
    eq(world.nui.close({ why = "idle" }), { ok = true })
    eq({ closes(), world.notes[1][1] }, { 1, Config.Locale.idle_closed })
    load({ people = 1 }, {})
    net("opened", 1, 1, {}, {})
    eq(closes(), 1)
end)

test("the_idle_time_of_the_config_is_for_tables_without_their_own", function()
    openBench(nil, { idle = 90 })
    eq(shown("open").table.idle, 90)
    openBench({ idle = false }, { idle = 90 })
    eq(shown("open").table.idle, nil)
end)

test("a_table_has_a_time_and_a_window_of_its_own", function()
    openBench({ time = 90, look = { colors = { accent = "#fff" } }, window = { search = false, messages = true, layout = "grid" } })
    local sent = shown("open")
    eq({ sent.table.time, sent.search, sent.table.layout, sent.look.colors.accent, sent.look.scale }, { 90, false, "grid", "#fff", Config.Look.scale })
    eq(world.nui.close({ why = "time" }), { ok = true })
    eq(world.notes[#world.notes][1], Config.Locale.time_closed)
    openBench({ time = { seconds = 90, waiting = true } })
    eq(shown("open").table.time, nil)
    openBench({ people = 1 })
    net("late", 1, true)
    eq(world.notes[#world.notes][1], Config.Locale.time_closed)
end)

test("the_next_in_line_hears_it_and_the_window_can_open_by_itself", function()
    load({ people = 1 }, {})
    stand(BENCH)
    net("turn", 1, 1)
    eq({ world.notes[1][1], #world.sent }, { Config.Locale.your_turn:format("Bench"), 0 })
    load({ people = 1, queue = { open = true } }, {})
    stand(BENCH)
    net("turn", 1, 1)
    eq(world.sent, { { "raven_crafting:open", 1, 1 } })
    net("opened", 1, 1, {}, {})
    net("late", 1)
    eq({ world.api.getOpen(), closes() }, { nil, 1 })
end)

test("a_window_never_opens_for_a_player_who_walked_on", function()
    load(nil, {})
    stand(BENCH)
    stand(vector3(0.0, 0.0, 0.0))
    net("opened", 1, 1, {}, {})
    eq({ #world.page, world.focus }, { 0 })
end)

test("leaving_the_table_a_block_or_a_script_closes_the_window", function()
    openBench()
    eq(world.api.getOpen(), "bench")
    stand(vector3(0.0, 0.0, 0.0))
    eq({ world.focus, world.api.getOpen(), select(2, shown("close")) }, { false, nil, 1 })
    openBench()
    world.api.block(true)
    eq(world.focus, false)
    openBench()
    eq({ world.api.close(), world.api.close(), world.focus }, { true, false, false })
end)

test("the_window_asks_with_numbers_and_shows_the_answer_itself", function()
    openBench()
    local answer = world.nui.craft({ recipe = 1, method = 1, count = 2, boost = { ["1"] = 0 }, protect = 0, vault = 0 })
    eq(answer, { ok = true })
    eq(world.sent[2], { "raven_crafting:start", 1, 1, 1, 1, 2, { [1] = 0 }, 0, 0 })
    net("started", 1, 1, 1, 2)
    net("round", 1)
    eq({ shown("round").round, world.bar }, { 1 })
    net("made", 1, 3, { { 2, 1, 60 } })
    eq({ shown("made").outcome, shown("made").points, shown("made").counters }, { "success", 3, { { counter = 2, points = 1, left = 60 } } })
    net("round", 2)
    net("made", 3)
    net("ended", 1, 1)
    eq({ #world.notes, shown("ended").made, world.focus }, { 0, 1, true })
    eq(world.nui.craft({ recipe = "x" }), { ok = false })
    eq({ shown("text").text, #world.notes }, { Config.Locale.no_recipe, 0 })
end)

test("closing_the_window_brings_the_bar_for_the_rest_of_the_time", function()
    openBench()
    net("started", 1, 1, 1, 1, 5000)
    net("round", 1)
    world.clock = 2000
    local from = #world.threads + 1
    world.nui.close({})
    step(from)
    eq({ world.bar.duration, world.focus }, { 3000, false })
    world.commands.raven_crafting()
    net("opened", 1, 1, {}, {})
    eq({ world.cancelled, shown("open").craft.passed, world.focus }, { 1, 2000, true })
end)

test("a_game_hides_the_window_until_the_craft_is_over", function()
    openBench({ game = "ring" })
    net("started", 1, 1, 1, 1)
    eq({ world.focus, shown("aside").on }, { false, true })
    eq(world.nui.craft({ recipe = 1, method = 1, count = 1 }), { ok = false })
    net("round", 1)
    net("made", 3)
    eq(#world.notes, 1)
    net("ended", 0, 1)
    eq({ world.focus, shown("aside").on }, { true, false })
end)

test("the_window_can_close_on_its_own", function()
    openBench(nil, { stay = false })
    net("started", 1, 1, 1, 1)
    net("round", 1)
    eq({ world.focus, world.bar.duration }, { false, 3000 })
    openBench(nil, { closeWhenDone = true })
    net("started", 1, 1, 1, 1)
    net("round", 1)
    net("made", 1)
    net("ended", 1, 0)
    eq(world.focus, false)
end)

test("the_window_follows_the_bag_and_only_sends_changes", function()
    load(nil, {})
    world.items = { { name = "iron", count = 7 } }
    stand(BENCH)
    local first = #world.threads + 1
    net("opened", 1, 1, {}, {})
    step(first)
    eq(select(2, shown("held")), 0)
    world.items[1].count = 5
    step(first)
    eq({ shown("held").held["item:iron"], select(2, shown("held")) }, { 5, 1 })
    world.nui.close({})
    step(first)
    eq(coroutine.status(world.threads[first]), "dead")
end)

test("the_recipe_looked_at_last_comes_back", function()
    openBench()
    eq(shown("open").pick, nil)
    world.nui.pick({ recipe = 2 })
    world.nui.close({})
    net("opened", 1, 1, {}, {})
    eq(shown("open").pick, 2)
end)

test("a_stop_of_the_resource_gives_the_mouse_back", function()
    openBench()
    world.handlers.onResourceStop("raven_crafting")
    eq(world.focus, false)
end)

test("a_table_that_moves_is_only_there_where_the_server_says", function()
    load({ points = { { coords = BENCH }, { coords = vector3(500.0, 0.0, 0.0) } }, roam = { minutes = 30, tell = true } })
    stand(BENCH)
    eq(world.text, nil)
    world.move({ ["1"] = { 1 } })
    stand(BENCH)
    eq(world.text, "[E] Bench")
    world.move({ ["1"] = { 2 } })
    stand(BENCH)
    eq({ world.text, world.notes }, { nil, { { "Bench is somewhere else now", "info" } } })
end)

test("a_recipe_that_gives_nothing_has_a_picture_and_words_of_its_own", function()
    openBench({ recipes = { { name = "parcel", label = "Parcel", image = "box.png", uses = { item = "iron" }, verb = "deliver", send = { export = "a:b" } },
        { gives = { item = "axe" }, uses = { item = "iron" }, verb = "Repair" } } })
    local recipes = shown("open").table.recipes
    eq({ recipes[1].image, recipes[1].methods[1].gives, recipes[1].methods[1].button, recipes[2].methods[1].button }, { "box.png", {}, "Hand in", "Repair" })
    world.nui.close({})
    net("started", 1, 1, 1, 1)
    net("round", 1)
    eq(world.bar.label, "Handing in Parcel (1 of 1)")
    net("made", 1)
    net("made", 3)
    eq(world.notes, { { "You handed in Parcel", "success" }, { "Parcel was not accepted", "error" } })
end)

test("every_verb_can_be_filled_in", function()
    load()
    for name, words in pairs(Config.Locale.verbs) do
        for _, code in ipairs({ "crafting", "crafted", "failed" }) do
            eq(type((words[code] or Config.Locale[code]):format("Thing", 1, 2)), "string", name)
        end
    end
end)

test("a_craft_of_another_table_stays_out_of_the_open_window", function()
    load(nil, {})
    stand(BENCH)
    net("opened", 1, 1, {}, {})
    AddTable({ name = "z", points = {}, recipes = {} })
    world.handlers["raven_crafting:started"](9, 1, 1, 1)
    eq(select(2, shown("started")), 0)
end)

test("the_result_of_a_window_that_closes_itself_comes_as_a_message", function()
    openBench(nil, { closeWhenDone = true })
    net("started", 1, 1, 1, 1)
    net("round", 1)
    net("made", 2)
    net("ended", 1, 0)
    eq(world.notes, { { "Guaranteed: you made Sword", "success" } })
    openBench(nil, { closeWhenDone = true })
    net("started", 1, 1, 1, 3)
    net("made", 1)
    net("made", 3)
    net("ended", 1, 1)
    eq(world.notes, { { "1 of 2 worked", "success" } })
end)

test("limits_and_opening_hours_reach_the_window", function()
    load({ recipes = { { gives = { item = "axe" }, uses = { item = "iron" }, limit = { { count = 3, hours = 1 }, { count = 9, every = "day", per = "server" } } } } }, {})
    stand(BENCH)
    net("opened", 1, 1, { { 2, 4, 60 } }, {}, nil, nil, { { 0, 0, true, 300 }, { 1, 1, false } })
    local open = shown("open")
    eq(open.table.recipes[1].methods[1].limits, { { counter = 1, count = 3, per = "player" }, { counter = 2, count = 9, per = "server" } })
    eq(open.state.hours, { { recipe = 0, method = 0, open = true, left = 300 }, { recipe = 1, method = 1, open = false } })
    eq({ open.table.layout, open.table.position, open.table.side, open.table.stage }, { "auto", "right", 3, 8 })
end)
