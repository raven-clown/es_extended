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
function GetCurrentResourceName() return "raven_stealjobs" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
function TriggerEvent(name, text, kind)
    if name == Config.EventRoute.notify then world.notes[#world.notes + 1] = { text, kind } end
end
function GetResourceState(name) return (name == "raven_notify" or name == "raven_inventory") and "started" or "missing" end
GlobalState = setmetatable({}, { __index = function(_, name) return world.state[name] end })
function AddStateBagChangeHandler(name, _, fn)
    world.move = function(value) fn("global", name, value) end
end
function DisableControlAction(_, id) world.disabled[id] = true end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function SetTimeout(_, fn) world.timeouts[#world.timeouts + 1] = fn end
function Wait() coroutine.yield() end
function GetGameTimer() return world.clock end
function PlayerPedId() return 1 end
function GetPlayerFromServerId(id) return id == 7 and 3 or -1 end
function GetPlayerPed(player) return player + 100 end
function GetEntityCoords(entity) return world.props[entity] or world.pos end
function GetEntityModel() return 5 end
function DoesEntityExist() return true end
function IsEntityDead() return world.dead and 1 or false end
function IsPedInAnyVehicle() return world.driving or false end
function IsPauseMenuActive() return false end
function FreezeEntityPosition(_, on) world.frozen = on end
function TaskStartScenarioInPlace(_, name) world.scenario = name end
function ClearPedTasks() world.scenario = nil end
function RequestAnimDict() end
function HasAnimDictLoaded() return true end
function RemoveAnimDict() end
function TaskPlayAnim(_, _, clip) world.clip = clip end
function GetEntityHeading() return 90.0 end
function SetEntityHeading(_, heading) world.heading = heading end
function GetHeadingFromVector_2d() return 45.0 end
function SetEntityHealth(_, health) world.health = health end
function GetEntityHealth() return world.health end
function SetPedToRagdoll(_, ms) world.ragdoll = ms end
function joaat(text) return text end
function GetClosestObjectOfType(x, y, z, reach, model)
    world.searches = world.searches + 1
    for entity, coords in pairs(world.props) do
        if world.models[entity] == model and #(coords - vector3(x, y, z)) <= reach then
            return entity
        end
    end
    return 0
end
function NetworkGetEntityIsNetworked(entity) return world.networked == entity end
function IsEntityAttached() return false end
function CreateModelHideExcludingScriptObjects(...) world.hides[#world.hides + 1] = { ... } end
function RemoveModelHide() world.shown = (world.shown or 0) + 1 end
function AddBlipForCoord() world.blips = world.blips + 1 return world.blips end
function AddBlipForRadius() world.blips = world.blips + 1 return world.blips end
function RemoveBlip(blip) world.removed[#world.removed + 1] = blip end
function GetStreetNameAtCoord() return 1, 2 end
function GetStreetNameFromHashKey(hash) return hash == 1 and "Grove St" or "Davis Ave" end
for _, name in ipairs({ "SetBlipSprite", "SetBlipColour", "SetBlipScale", "SetBlipDisplay", "SetBlipAsShortRange", "SetBlipAlpha", "SetBlipRoute",
    "BeginTextCommandSetBlipName", "AddTextComponentSubstringPlayerName", "EndTextCommandSetBlipName" }) do
    _G[name] = function() end
end

local ESX = {
    GetPlayerData = function() return { job = world.job } end,
    IsPlayerLoaded = function() return true end,
}

exports = setmetatable({
    raven_notify = {
        prompt = function(_, note) world.note = note end,
        hidePrompt = function() world.note = nil end,
        holdPrompt = function(_, on) world.holds[#world.holds + 1] = on end,
        progress = function(_, options) world.bar = options return coroutine.yield() end,
        cancelProgress = function() world.cancelled = (world.cancelled or 0) + 1 end,
        playSound = function(_, name) world.sounds[#world.sounds + 1] = name end,
        stopSound = function() end,
    },
    raven_inventory = { block = function(_, on) world.locked = on end },
    raven_core = { getSharedObject = function() return ESX end },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local HERE = vector3(10.0, 10.0, 30.0)
local AWAY = vector3(0.0, 0.0, 0.0)

local function load(job, state)
    world = {
        clock = 1000, state = state or {}, handlers = {}, sent = {}, notes = {}, threads = {}, commands = {}, api = {}, sounds = {}, keys = {}, holds = {}, props = {}, models = {},
        hides = {}, disabled = {}, timeouts = {}, removed = {}, blips = 0, searches = 0, health = 200, pos = AWAY, job = { name = "unemployed", grade = 0 },
    }
    Config, StealBook, StealRules, RavenPoints, RavenPointsRules, RavenPointsAdapter = nil, nil, nil, nil, nil, nil
    local manifest = __read("raven_stealjobs/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "config/jobs/*.lua" then
                local def = { name = "cable", label = "Cable", points = { { coords = HERE, heading = 15.0 } }, cooldown = 60, act = { scenario = "KNEEL", freeze = true }, effects = { success = { sound = "won" } } }
                for key, value in pairs(job or {}) do
                    def[key] = value
                end
                AddJob(def)
            else
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_stealjobs/" .. path)
            end
        end
    end
    world.handlers.onClientResourceStart("raven_stealjobs")
    world.scan, world.find = world.threads[1], job and job.models and world.threads[3] or nil
    world.old = 3
end

local function run(from)
    local i = from
    while i <= #world.threads do
        local thread = world.threads[i]
        if thread ~= world.scan and thread ~= world.find and coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
        i = i + 1
    end
end

local function stand(pos)
    world.pos = pos
    local from = #world.threads + 1
    if world.find then
        assert(coroutine.resume(world.find))
    end
    assert(coroutine.resume(world.scan))
    run(from)
end

local function net(name, ...)
    local from = #world.threads + 1
    world.handlers["raven_stealjobs:" .. name](...)
    run(from)
end

--@ Every thread goes on once after ms
local function pass(ms)
    world.clock = world.clock + ms
    run(world.old)
end

local function down() world.commands["+raven_stealjobs"]() end
local function up() world.commands["-raven_stealjobs"]() end

local function last() return world.sent[#world.sent] end

test("a_place_shows_its_text_asks_for_its_cooldown_and_the_key_starts", function()
    load()
    stand(HERE)
    eq({ world.note.text, world.note.place, world.note.style, world.note.hold, world.keys["+raven_stealjobs"] }, { "[E] Steal (Cable)", "world", "card", nil, "E" })
    eq(world.sent, { { "raven_stealjobs:look", 1, 1 } })
    down()
    eq(last(), { "raven_stealjobs:start", 1, 1 })
    down()
    eq(#world.sent, 2)
end)

test("the_text_counts_the_cooldown_down_and_the_key_waits", function()
    load()
    stand(HERE)
    net("cool", 1, 1, 62)
    eq(world.note.text, "Again in 1:02")
    pass(1000)
    eq(world.note.text, "Again in 1:01")
    down()
    up()
    eq(#world.sent, 1)
    pass(61000)
    eq(world.note.text, "[E] Steal (Cable)")
    down()
    eq(#world.sent, 2)
end)

test("a_key_that_has_to_be_held_starts_after_its_time", function()
    load({ hold = 800, prompt = { style = "plain", place = "screen" } })
    stand(HERE)
    eq({ world.note.hold, world.note.style, world.note.place }, { 800, "plain", "screen" })
    local from = #world.threads + 1
    down()
    run(from)
    up()
    eq({ #world.sent, world.holds }, { 1, { true, false } })
    from = #world.threads + 1
    down()
    run(from)
    world.clock = world.clock + 900
    run(from)
    eq(last(), { "raven_stealjobs:start", 1, 1 })
end)

test("with_holding_letting_go_tells_the_server", function()
    load({ holding = true, show = "prompt" })
    stand(HERE)
    down()
    net("started", 1)
    net("working", 5000)
    eq({ world.note.text, world.note.fill, world.bar }, { "[E] Keep holding", 5000, nil })
    up()
    eq(last(), { "raven_stealjobs:stop", true })
end)

test("letting_go_before_the_answer_counts_too", function()
    load({ holding = true })
    stand(HERE)
    down()
    up()
    eq(last(), { "raven_stealjobs:stop", true })
    load()
    stand(HERE)
    down()
    up()
    eq(last()[1], "raven_stealjobs:start")
end)

test("the_bar_the_pose_and_the_bag_during_a_theft", function()
    load({ working = "[E] Cutting" })
    stand(HERE)
    down()
    net("started", 1)
    eq({ world.locked, world.scenario, world.note }, { true, nil, nil })
    net("working", 5000)
    eq({ world.scenario, world.frozen, world.heading, world.bar.label, world.bar.duration, world.bar.cancel }, { "KNEEL", true, 15.0, "Cutting", 5000, true })
    eq({ world.disabled[24], world.api.isStealing(), world.api.getTheft().job }, { true, true, "cable" })
    net("ended", 1, 60, 2)
    eq({ world.locked, world.scenario, world.frozen, world.cancelled, world.sounds, world.note.text }, { false, nil, false, 1, { "won" }, "Again in 1:00" })
    eq({ world.api.isStealing(), world.notes }, { false, {} })
end)

test("the_cancel_key_only_works_when_the_job_lets_it", function()
    load({ show = "prompt" })
    stand(HERE)
    world.commands.raven_stealjobs_cancel()
    down()
    net("started", 1)
    net("working", 5000)
    eq({ world.note.text, world.note.keys }, { "Stealing", { { key = "X", text = "Stop stealing" } } })
    world.commands.raven_stealjobs_cancel()
    eq(last(), { "raven_stealjobs:stop" })
    load({ cancel = false })
    stand(HERE)
    down()
    net("started", 1)
    net("working", 5000)
    eq({ world.api.stop(), world.bar.cancel }, { false, false })
end)

test("a_refusal_frees_the_key", function()
    load()
    stand(HERE)
    down()
    up()
    net("refused")
    down()
    eq(#world.sent, 3)
end)

test("props_of_the_map_are_found_and_sent_by_where_they_are", function()
    load({ models = { "bin" }, points = false, cooldown = { point = 5, player = 5 } })
    world.props[50], world.models[50] = vector3(10.0, 11.0, 29.2), "bin"
    stand(AWAY)
    stand(HERE)
    eq(world.note.coords, vector3(10.0, 11.0, 30.0))
    eq(world.sent[1], { "raven_stealjobs:look", 1, vector3(10.0, 11.0, 29.2) })
    down()
    eq(last(), { "raven_stealjobs:start", 1, vector3(10.0, 11.0, 29.2) })
    net("refused")
    net("cool", 1, vector3(10.1, 11.0, 29.2), 30, true)
    eq({ world.note.text, world.notes[1][1] }, { "Again in 0:30", "Again in 0:30" })
    stand(AWAY)
    eq(world.note, nil)
end)

test("props_of_other_scripts_and_blocked_zones_do_not_count", function()
    load({ models = { "bin" }, points = false, cooldown = { player = 5 }, blocks = { coords = HERE, radius = 5.0 }, hideBlocked = true })
    world.props[50], world.models[50] = vector3(10.0, 11.0, 30.0), "bin"
    stand(HERE)
    eq({ world.note, world.searches, #world.hides }, { nil, 0, 1 })
    load({ models = { "bin" }, points = false, cooldown = { player = 5 } })
    world.props[50], world.models[50], world.networked = vector3(10.0, 11.0, 30.0), "bin", 50
    stand(HERE)
    eq(world.note, nil)
    world.networked = nil
    world.driving = true
    stand(HERE)
    eq(world.note, nil)
end)

test("a_point_that_is_gone_shows_nothing", function()
    load({ gone = true }, { raven_stealjobs = { ["1"] = {} } })
    stand(HERE)
    eq(world.note, nil)
    world.move({ ["1"] = { 1 } })
    stand(HERE)
    eq(world.note.text, "[E] Steal (Cable)")
end)

test("points_that_move_are_told_when_the_job_wants_it", function()
    load({ points = { HERE, AWAY }, roam = { show = 1, minutes = 5, tell = true } }, { raven_stealjobs = { ["1"] = { 1 } } })
    world.move({ ["1"] = { 2 } })
    eq(world.notes, { { "Cable can be found somewhere else now", "info" } })
end)

test("only_the_jobs_that_may_see_it", function()
    load({ notJobs = { police = true } })
    world.handlers[Config.EventRoute.setJob]({ name = "police", grade = 0 })
    stand(HERE)
    eq(world.note, nil)
end)

test("a_failure_can_hurt_but_never_kills", function()
    load({ after = { failed = { duration = 2000, act = { scenario = "FALL" }, hurt = 500, ragdoll = 900 } } })
    stand(HERE)
    down()
    net("started", 1)
    net("working", 5000)
    net("ended", 2, 0, 0)
    eq({ world.health, world.ragdoll, world.scenario, world.locked, world.notes[1][2] }, { 105, 900, "FALL", true, "error" })
    up()
    down()
    eq(last()[1], "raven_stealjobs:start")
    eq(#world.sent, 2)
    pass(2000)
    eq({ world.scenario, world.locked }, { nil, false })
end)

test("the_cooldown_of_somebody_close_by_shows_at_once", function()
    load()
    stand(HERE)
    net("nearby", 7, 1, 1, 0, 4000)
    net("nearby", 7, 1, 1, 1, 90)
    eq({ world.note.text, world.sounds }, { "Again in 1:30", { "won" } })
    net("nearby", 7, 1, 1, 1, 30)
    eq(world.note.text, "Again in 1:30")
end)

test("an_officer_gets_a_message_and_a_blip_for_a_while", function()
    load({ alert = { blip = { radius = 50.0 } } })
    local before = world.blips
    net("alert", 1, HERE)
    eq({ world.notes, world.blips - before }, { { { "Cable near Grove St / Davis Ave", "error" } }, 2 })
    world.timeouts[1]()
    eq(#world.removed, 2)
    Config.Hooks.Alert = function() return true end
    net("alert", 1, HERE)
    eq(#world.notes, 1)
end)

test("a_reset_frees_the_place_somebody_stands_at", function()
    load()
    stand(HERE)
    net("cool", 1, 1, 90)
    net("reset", 1)
    eq({ world.note.text, last() }, { "[E] Steal (Cable)", { "raven_stealjobs:look", 1, 1 } })
    net("cool", 1, 1, 30)
    eq(world.note.text, "Again in 0:30")
end)

test("a_late_answer_still_counts_down_on_the_way_back", function()
    load()
    stand(HERE)
    stand(AWAY)
    net("cool", 1, 1, 5)
    stand(HERE)
    pass(1000)
    eq(world.note.text, "Again in 0:04")
    pass(4000)
    eq(world.note.text, "[E] Steal (Cable)")
end)

test("height_lifts_the_reach_and_not_the_prop", function()
    load({ height = 1.0, object = { model = "box" }, ped = { model = "guard" } })
    local seen
    local add = RavenPoints.add
    RavenPoints.add = function(p) seen = p return add(p) end
    world.handlers.onClientResourceStart("raven_stealjobs")
    eq({ seen.coords.z, seen.object.offset, seen.ped.offset }, { 31.0, -1.0, -2.0 })
end)

test("a_script_can_take_the_key", function()
    load()
    stand(HERE)
    world.caller = "cuffs"
    world.api.block(true)
    down()
    up()
    eq(#world.sent, 1)
    world.handlers.onResourceStop("cuffs")
    eq(world.api.steal(), true)
end)

test("stopping_gives_the_player_back", function()
    load({ models = { "bin" }, points = false, cooldown = { player = 5 }, blocks = { coords = AWAY, radius = 5.0 }, hideBlocked = true })
    world.props[50], world.models[50] = vector3(10.0, 11.0, 30.0), "bin"
    stand(HERE)
    down()
    net("started", 1)
    net("working", 5000)
    world.handlers.onResourceStop("raven_stealjobs")
    eq({ world.locked, world.scenario, world.frozen, world.shown }, { false, nil, false, 1 })
end)
