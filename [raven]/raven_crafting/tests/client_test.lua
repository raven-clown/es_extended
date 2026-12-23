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

function GetCurrentResourceName() return "raven_crafting" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(_, _, _, key) world.key = key end
function TriggerEvent(name, text, kind)
    if name == Config.EventRoute.notify then world.notes[#world.notes + 1] = { text, kind } end
end
function GetResourceState(name) return name == "raven_notify" and "started" or "missing" end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
function GetGameTimer() return 0 end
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
function GetPedBoneIndex() return 0 end
function StartParticleFxNonLoopedOnPedBone(name, ped) world.particles[#world.particles + 1] = { name, ped } end

local ESX = {
    GetPlayerData = function() return { job = world.job } end,
    IsPlayerLoaded = function() return true end,
}

exports = setmetatable({
    raven_notify = {
        prompt = function(_, text) world.text = text end,
        hidePrompt = function() world.text = nil end,
        progress = function(_, options) world.bar = options return coroutine.yield() end,
        cancelProgress = function() world.cancelled = (world.cancelled or 0) + 1 end,
        playSound = function(_, name, options) world.sounds[#world.sounds + 1] = { name, options.distance } end,
    },
    raven_core = { getSharedObject = function() return ESX end },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local BENCH = vector3(10.0, 10.0, 30.0)

local function load(extra)
    world = {
        handlers = {}, sent = {}, notes = {}, threads = {}, commands = {}, api = {}, particles = {}, sounds = {}, pos = vector3(0.0, 0.0, 0.0),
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
            end
        end
    end
    world.handlers.onClientResourceStart("raven_crafting")
    world.scan = world.threads[1]
end

local function step(from, ...)
    for i = from, #world.threads do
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
    net("nearby", 7, 1, 1, 1, 1)
    eq(world.particles, { { "ent_dst_elec_fire_sp", 103 } })
    net("nearby", 8, 1, 1, 1, 1)
    net("nearby", 7, 9, 1, 1, 1)
    eq(#world.particles, 1)
end)

test("stopping_the_resource_lets_the_player_go", function()
    load()
    stand(BENCH)
    net("started", 1, 1, 1, 1)
    world.handlers.onResourceStop("raven_crafting")
    eq({ world.frozen, world.scenario }, { false })
end)
