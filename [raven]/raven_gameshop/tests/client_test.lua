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
function GetCurrentResourceName() return "raven_gameshop" end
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

local BOX <const> = { name = "box", label = "Box", kind = "random", prizes = { { item = "gem" }, { item = "crown", rarity = "legendary" }, { nothing = true } } }
local BALL <const> = { name = "ball", label = "Ball", kind = "random", style = "reel", item = false, cost = 10, prizes = { { item = "gem", count = { 1, 5 } }, { weapon = "WEAPON_BAT" }, { item = "ring", stock = 3 } } }
local NONE <const> = { left = {}, limits = {} }

--@ An events file from before the logout was in it
local older = false

local function load(window, extra)
    world = {
        state = {}, page = {}, nui = {}, items = {}, handlers = {}, fromServer = {}, sent = {}, notes = {}, threads = {}, commands = {}, api = {}, particles = {}, sounds = {}, silenced = {}, moved = {}, pos = vector3(0.0, 0.0, 0.0),
        job = { name = "unemployed", grade = 0 },
    }
    Config, GameshopBook, GameshopRules, RavenPoints, RavenPointsRules, RavenPointsAdapter = nil, nil, nil, nil, nil, nil
    local manifest = __read("raven_gameshop/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "config/sets/*.lua" then
                AddSet(BOX)
                AddSet(BALL)
                local machine = { name = "gacha", label = "Gacha", sets = { "ball", "box" }, points = { { coords = BENCH, radius = 1.5 } }, act = "press", effects = { start = "coin", won = "shine", rare = "sparks" } }
                for key, value in pairs(extra or {}) do
                    machine[key] = value
                end
                AddMachine(machine)
            elseif path ~= "config/config.lists.lua" and path ~= "config/config.machines.lua" then
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_gameshop/" .. path)
                if path == "config/config.events.lua" and older then
                    Config.EventRoute.playerLogout = nil
                end
                if path == "config/config.topup.lua" then
                    Config.Packages, Config.Promotions = {}, {}
                    Config.Store.featured, Config.Store.sections = {}, { { name = "boxes", label = "Boxes", sets = "ball" } }
                end
                if path == "config/config.general.lua" then
                    for key, value in pairs(window or {}) do
                        Config.Window[key] = value
                    end
                end
            end
        end
    end
    world.handlers.onClientResourceStart("raven_gameshop")
    world.scan = world.threads[1]
    world.sent = {}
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
    world.handlers["raven_gameshop:" .. name](...)
    step(from)
end

local function page(action)
    local out = {}
    for _, message in ipairs(world.page) do
        if message.action == action then
            out[#out + 1] = message
        end
    end
    return out
end

--@ ball is 1 and box is 2, by name. The prizes of ball are 1 to 3, the ones of box 4 to 6
test("the_client_asks_for_the_sets_of_other_scripts", function()
    load()
    world.handlers.onClientResourceStart("raven_gameshop")
    eq(world.sent, { { "raven_gameshop:ready" } })
end)

test("the_key_asks_and_the_answer_opens_the_window", function()
    load()
    world.commands.raven_gameshop()
    eq(world.sent, {})
    stand(BENCH)
    eq(world.text, "[E] Gacha")
    world.commands.raven_gameshop()
    eq(world.sent, { { "raven_gameshop:look", 1, 1, 1 } })
    world.items = { { name = "gem", count = 2 } }
    net("show", 1, 1, 1, { left = { 2 }, limits = {}, waiting = 4 })
    local open = page("open")[1]
    eq({ world.focus, open.title, #open.tabs, open.tab, open.set.style, open.held }, { true, "Gacha", 2, 1, "reel", { ["account:money"] = 40 } })
    eq({ open.state.left, #open.state.chances, open.state.waiting, open.set.prizes[1].most }, { { { 3, 2 } }, 3, 4, 5 })
    eq({ world.api.getOpen(), world.commands.raven_gameshop(), #world.sent }, { "ball", nil, 1 })
end)

test("a_draw_plays_in_the_window_and_the_server_hears_when_it_is_over", function()
    load()
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    eq(world.nui.open({ count = 2, picks = {} }), { ok = true })
    eq(world.sent, { { "raven_gameshop:open", 2, {} } })
    net("drawn", 1, { 1, 1, 4, 1, 3, 3, 1, 0 }, { left = { 2 }, limits = {} })
    local drawn = page("drawn")[1]
    eq({ #drawn.results, drawn.results[1].count, drawn.results[1].guaranteed, drawn.results[2].prize.name, drawn.state.left }, { 2, 4, true, "ring", { { 3, 2 } } })
    eq({ world.notes, world.nui.open({ count = 1 }).ok }, { {}, false })
    world.nui.seen()
    world.nui.seen()
    eq(world.sent[#world.sent], { "raven_gameshop:seen" })
    eq(#world.sent, 2)
    eq(world.nui.open({ count = 1 }).ok, true)
end)

test("closing_early_says_what_came_out", function()
    load()
    net("show", 2, 0, 0, NONE)
    world.nui.open({ count = 1, picks = {} })
    net("drawn", 2, { 5, 5, 1, 0, 6, 6, 1, 0 }, NONE)
    world.nui.close({})
    eq({ world.focus, world.sent[#world.sent] }, { false, { "raven_gameshop:leave" } })
    eq(world.notes, { { "You got crown", "success" } })
end)

test("closing_early_says_the_same_thing_once", function()
    load()
    net("show", 2, 0, 0, NONE)
    world.nui.open({ count = 3, picks = {} })
    net("drawn", 2, { 5, 5, 1, 0, 5, 5, 1, 0, 4, 4, 2, 0 }, NONE)
    world.nui.close({})
    eq(#world.notes, 2)
end)

test("an_opening_without_anything_still_ends", function()
    load()
    net("show", 2, 0, 0, NONE)
    world.nui.open({ count = 1, picks = {} })
    net("drawn", 2, {}, NONE)
    eq({ #page("drawn")[1].results, page("drawn")[1].results[1].prize.kind }, { 1, "nothing" })
    world.nui.seen()
    eq(world.sent[#world.sent], { "raven_gameshop:seen" })
end)

test("without_a_window_what_waits_is_taken_first", function()
    load({ enable = false })
    net("show", 2, 0, 0, { left = {}, limits = {}, waiting = 2 })
    eq(world.sent, { { "raven_gameshop:take" }, { "raven_gameshop:leave" } })
end)

test("the_window_closes_when_the_player_dies", function()
    load()
    net("show", 2, 0, 0, NONE)
    IsEntityDead = function() return 1 end
    step(1)
    IsEntityDead = function() return false end
    eq({ world.focus, #page("close") }, { false, 1 })
end)

test("without_a_window_it_opens_at_once_and_tells", function()
    load({ enable = false })
    net("show", 2, 0, 0, NONE)
    eq(world.sent, { { "raven_gameshop:open", 1, {} } })
    net("drawn", 2, { 4, 4, 1, 0 }, NONE)
    eq({ #world.page, world.notes, world.sent[2] }, { 0, { { "You got gem", "success" } }, { "raven_gameshop:leave" } })
    net("show", 2, 0, 0, NONE)
    net("refused")
    eq(world.sent[4], { "raven_gameshop:leave" })
end)

test("an_item_can_start_at_once_with_the_window", function()
    load({ instant = true })
    net("show", 2, 0, 0, NONE)
    eq({ #page("open"), world.sent }, { 1, { { "raven_gameshop:open", 1, {} } } })
    --@ A new offer in the open window is not another opening
    net("show", 2, 0, 0, NONE)
    eq({ #page("open"), #world.sent }, { 2, 1 })
    world.nui.close({})
    net("show", 2, 0, 0, { left = {}, limits = {}, waiting = 1 })
    eq(#world.sent, 2)
end)

test("a_script_gives_a_prize_with_the_picture", function()
    load()
    net("drawn", 2, { 5, 5, 1, 0 }, NONE)
    eq({ page("open")[1].options.showOnly, #page("drawn")[1].results }, { true, 1 })
end)

test("the_window_closes_when_the_player_walks_away_or_time_is_up", function()
    load()
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    stand(vector3(200.0, 0.0, 0.0))
    eq({ world.focus, world.sent[1] }, { false, { "raven_gameshop:leave" } })
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    eq({ world.focus, #world.sent }, { false, 2 })
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    net("late", true)
    eq({ world.focus, world.notes[#world.notes][1] }, { false, Config.Locale.time_closed })
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    world.nui.close({ why = "idle" })
    eq(world.notes[#world.notes][1], Config.Locale.idle_closed)
end)

test("the_turn_can_open_the_window", function()
    load(nil, { people = 1, queue = { open = true } })
    stand(BENCH)
    net("turn", 1, 1)
    eq({ world.sent[1], world.notes[1][1] }, { { "raven_gameshop:look", 1, 1, 1 }, "Gacha is free, it is your turn" })
end)

test("a_tab_shows_the_other_set_of_the_machine", function()
    load()
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    world.nui.tab({ index = 2 })
    world.nui.tab({ index = 9 })
    eq(world.sent, { { "raven_gameshop:look", 1, 1, 2 } })
    net("show", 2, 1, 1, NONE)
    eq({ page("open")[2].tab, page("open")[2].set.name }, { 2, "box" })
end)

test("the_machine_and_the_player_move_while_it_plays", function()
    load()
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    net("drawn", 1, { 1, 1, 1, 0 }, { left = { 3 }, limits = {} })
    eq(#world.sounds, 1)
    world.nui.seen()
    eq(#world.sounds, 2)
    net("nearby", 7, 1, 1, 0)
    net("nearby", 7, 1, 1, 2)
    net("nearby", 8, 1, 1, 2)
    net("nearby", 7, 9, 1, 2)
end)

test("sets_of_other_scripts_come_in_their_order", function()
    load()
    local function raw(name)
        return { name = name, kind = "all", free = true, prizes = { { item = name } } }
    end
    net("add", 2, raw("two"))
    eq(world.sent, { { "raven_gameshop:ready" } })
    net("sets", { { raw = raw("one"), gone = true }, { raw = raw("two") } })
    net("add", 2, raw("two"))
    net("show", 4, 0, 0, NONE)
    eq(page("open")[1].set.name, "two")
    net("announce", "Ann", 4, 8, 3)
    eq(world.notes[#world.notes][1], "Ann got two x3 from two")
    net("gone", "two")
    net("add", 3, raw("two"))
    net("show", 5, 0, 0, NONE)
    eq(page("open")[2].set.prizes[1].id, 9)
end)

test("a_script_takes_the_machines_away_and_gives_them_back", function()
    load()
    world.caller = "cuffs"
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    world.api.block(true)
    eq({ world.focus, world.api.open() }, { false, false })
    world.handlers.onResourceStop("cuffs")
    eq(world.api.open(), true)
end)

test("the_window_plays_the_sounds_of_the_config", function()
    load()
    world.nui.sound({ name = "won" })
    eq(world.sounds, {})
    net("show", 2, 0, 0, NONE)
    world.nui.sound({ name = "won" })
    world.nui.sound({ name = "x" })
    eq(world.sounds, { { "success" } })
end)

local QR <const> = { name = "qr", kind = "promptpay", label = "QR", account = "0812345678", names = { "Ann" } }

local function shop()
    load(nil, { store = true })
    Config.FrameworkHeld = Config.FrameworkHeld or function() return {} end
end

test("the_shop_opens_with_what_the_client_knows_and_the_numbers_of_the_server", function()
    shop()
    world.commands[Config.Store.command]()
    eq(world.sent[#world.sent], { "raven_gameshop:enter" })
    world.handlers["raven_gameshop:store"]({ customs = { donate = 5 }, promos = {}, sets = {}, packages = {}, channels = {} })
    local got = page("store")
    local store = got[#got].store
    eq({ store.label, #store.sections, #store.sets, store.sets[1].label, store.topup }, { Config.Store.label, 1, 1, "Ball", nil })
    eq(world.nui.visit({ index = 2 }), { ok = true })
    eq(world.sent[#world.sent], { "raven_gameshop:visit", 2 })
    eq(world.nui.history({ kind = 1 }), { ok = true })
    eq(world.nui.proof({ kind = 1, text = ("x"):rep(600) }), { ok = false })
    world.nui.leave({})
    eq({ world.sent[#world.sent], world.nui.visit({ index = 2 }) }, { { "raven_gameshop:exit" }, { ok = false } })
end)

test("a_box_opened_from_the_shop_closes_back_into_it", function()
    shop()
    world.handlers["raven_gameshop:store"]({ customs = {}, promos = {}, sets = {}, packages = {}, channels = {} })
    net("show", 2, 0, 0, NONE)
    eq(#page("open"), 1)
    world.nui.close({})
    eq({ #page("leave"), world.nui.visit({ index = 2 }) }, { 0, { ok = true } })
    world.api.close()
    eq(#page("leave"), 1)
end)

local function logout()
    eq(world.fromServer["esx:onPlayerLogout"], true, "the game only delivers it to a resource that registered it")
    world.handlers["esx:onPlayerLogout"]()
end

test("leaving_the_character_closes_the_shop_and_the_box_in_it", function()
    for _, old in ipairs({ true, false }) do
        older = old
        shop()
        world.handlers["raven_gameshop:store"]({ customs = {}, promos = {}, sets = {}, packages = {}, channels = {} })
        net("show", 2, 0, 0, { left = {}, limits = {}, store = true })
        eq(world.focus, true)
        logout()
        eq({ world.focus, #page("close"), #page("leave"), world.api.getOpen(), GameshopWindow.fronted() }, { false, 1, 1, nil, false })
    end
end)

test("leaving_the_character_ends_a_draw_without_words_for_the_next_one", function()
    load()
    stand(BENCH)
    net("show", 1, 1, 1, { left = { 3 }, limits = {} })
    net("drawn", 1, { 1, 1, 1, 0 }, { left = { 3 }, limits = {} })
    logout()
    eq({ world.focus, world.notes, world.scenario, RavenPoints.active() }, { false, {} })
    world.handlers["esx:playerLoaded"]({ job = world.job })
    stand(BENCH)
    world.commands.raven_gameshop()
    eq(world.sent[#world.sent], { "raven_gameshop:look", 1, 1, 1 })
end)

test("a_box_that_comes_while_the_shop_closes", function()
    shop()
    local numbers = { term = NONE.term, left = {}, limits = {}, store = true }
    world.handlers["raven_gameshop:store"]({ customs = {}, promos = {}, sets = {}, packages = {}, channels = {} })
    net("show", 2, 0, 0, numbers)
    world.nui.leave({})
    eq({ #page("close"), #page("leave"), world.focus }, { 1, 1, false })
    net("show", 2, 0, 0, numbers)
    eq({ #page("open"), world.sent[#world.sent][1] }, { 1, "raven_gameshop:leave" })
end)
