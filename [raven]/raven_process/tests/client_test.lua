local world

local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(v)
    return math.abs(v.x) + math.abs(v.y)
end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

local function effect(name)
    return function(value, spot, hold)
        world.effects[#world.effects + 1] = { name, value, spot, hold }
        local run = { on = true }
        run.stop = function()
            run.on = false
        end
        world.runs[#world.runs + 1] = run
        return run
    end
end

local function natives()
    AddEventHandler = function(name, fn)
        world.events[name] = fn
    end
    RegisterNetEvent = function(name, fn)
        world.events[name] = fn
    end
    TriggerServerEvent = function(name, ...)
        world.sent[#world.sent + 1] = { name:gsub("raven_process:", ""), ... }
    end
    TriggerEvent = function(name, text, kind)
        world.told[#world.told + 1] = { text, kind }
    end
    RegisterCommand = function(name, fn)
        world.commands[name] = fn
    end
    RegisterKeyMapping = function() end
    RegisterNUICallback = function(name, fn)
        world.nui[name] = fn
    end
    SendNUIMessage = function(message)
        world.page[#world.page + 1] = message
    end
    SetNuiFocus = function(on)
        world.focus = on
    end
    SetTimeout = function(ms, fn)
        world.timers[#world.timers + 1] = { at = world.now + ms, fn = fn }
    end
    CreateThread = function(fn)
        world.threads[#world.threads + 1] = fn
    end
    GetGameTimer = function()
        return world.now
    end
    IsPauseMenuActive = function()
        return false
    end
    GetControlInstructionalButton = function(_, code)
        return world.bound and "t_" .. world.bound or ""
    end
    joaat = function()
        return 1
    end
    PlayerPedId = function()
        return 1
    end
    GetPlayerPed = function(player)
        return player
    end
    GetPlayerFromServerId = function(id)
        return world.near[id] and id or -1
    end
    GetEntityCoords = function(ped)
        return world.near[ped] or vector3(0, 0, 0)
    end
    DoesEntityExist = function()
        return true
    end
    SetEntityHeading = function(_, heading)
        world.heading = heading
    end
    GetHeadingFromVector_2d = function()
        return 42.0
    end
    GetConvar = function(_, value)
        return value
    end
    GetCurrentResourceName = function()
        return "raven_process"
    end
    GetInvokingResource = function()
        return world.invoking
    end
    GetResourceState = function(name)
        return world.started[name] or "missing"
    end
    exports = setmetatable({
        raven_core = {
            getSharedObject = function()
                return {
                    IsPlayerLoaded = function()
                        return true
                    end,
                    GetPlayerData = function()
                        return { job = world.job, inventory = world.bag, accounts = { { name = "money", money = 50, label = "Cash" } } }
                    end,
                }
            end,
            GetItemInfo = function(_, name)
                return "the " .. name
            end,
        },
    }, { __call = function(_, name, fn)
        world.out[name] = fn
    end })
end

local function points()
    RavenPoints = {
        add = function(p)
            p.alive = true
            world.points[#world.points + 1] = p
            return p
        end,
        clear = function()
            world.points = {}
        end,
        refreshBlips = function() end,
        active = function()
            return world.at
        end,
        retext = function(p, text)
            p.text = text
        end,
        input = function(name, _, _, fn)
            world.commands[name] = function()
                if world.at then
                    fn(world.at)
                end
            end
        end,
    }
    RavenEffects = { play = effect("play"), clear = function() end }
    RavenAct = { start = function(act)
        local run = { on = true, act = act }
        run.stop = function()
            run.on = false
        end
        world.act = run
        return run
    end }
end

local RICE <const> = { item = "rice", count = 2 }

local function recipe(name, over)
    local out = { name = name, takes = { RICE }, gives = { { item = name } }, duration = 1000, most = 10 }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function place(way, over)
    local out = { name = "mill", label = "Mill", way = way, points = { vector3(1, 0, 0) }, recipes = { recipe("flour"), recipe("bran") } }
    if way == "chain" then
        out.points = nil
        out.stations = { { label = "Wash", points = vector3(1, 0, 0) }, { label = "Smelt", points = vector3(20, 0, 0) }, { label = "Cast", points = vector3(40, 0, 0) } }
    end
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function boot(places, change)
    world = {
        events = {}, commands = {}, nui = {}, sent = {}, told = {}, page = {}, timers = {}, threads = {}, now = 100000, near = {}, started = {}, out = {}, points = {}, effects = {}, runs = {},
        job = { name = "none", grade = 0 }, bag = { { name = "rice", count = 7 } },
    }
    natives()
    points()
    Config = nil
    for _, path in ipairs({ "notice.lua", "things.lua" }) do
        load_module("raven_lib/shared/domain/" .. path)
    end
    load_module("raven_lib/adapters/hooks.lua")
    for _, name in ipairs({ "general", "features", "effects", "locale", "events", "extensions" }) do
        load_module(("raven_process/config/config.%s.lua"):format(name))
    end
    Config.Places = places
    if change then
        change(Config)
    end
    for _, path in ipairs({
        "shared/domain/book.lua", "shared/domain/rules.lua", "config/functions/config.framework.client.lua", "config/functions/config.functions.client.lua", "client/view.lua",
        "client/furnace.lua", "client/main.lua",
    }) do
        load_module("raven_process/" .. path)
    end
    world.nui.ready({}, function() end)
    world.events.onClientResourceStart("raven_process")
    world.at = world.points[1]
    world.page = {}
end

local function wait(ms)
    world.now = world.now + ms
    local due = {}
    for i = #world.timers, 1, -1 do
        if world.timers[i].at <= world.now then
            table.insert(due, 1, table.remove(world.timers, i).fn)
        end
    end
    for _, fn in ipairs(due) do
        fn()
    end
end

local function fire(name, ...)
    world.events["raven_process:" .. name](...)
end

local function press(name)
    world.commands[name and "raven_process_" .. name or "raven_process"]()
end

local function page(action)
    for i = #world.page, 1, -1 do
        if world.page[i].action == action then
            return world.page[i]
        end
    end
end

local function ask(name, data)
    world.nui[name](data, function() end)
end

test("a press asks for as many rounds as the bag pays for and nothing else", function()
    boot({ place("steady") })
    press()
    eq(world.sent, { { "start", 1, 1, 1, 3 } })
    press()
    eq(#world.sent, 1, "one question at a time")
    wait(1600)
    press()
    eq(#world.sent, 2)
end)

test("who has nothing hears it without asking the server", function()
    boot({ place("steady") })
    world.bag = {}
    press()
    eq({ #world.sent, world.told[1] }, { 0, { "You need 2 more the rice", "error" } })
end)

test("the arrow keys go through the recipes and stop at who may not make them", function()
    boot({ place("steady", { recipes = { recipe("flour"), recipe("bran"), recipe("gold", { jobs = "miner" }) } }) })
    eq(world.at.text, "[E] the flour  [LEFT] [RIGHT] Other")
    press("after")
    eq(world.at.text, "[E] the bran  [LEFT] [RIGHT] Other")
    press("after")
    eq(world.at.text, "[E] the flour  [LEFT] [RIGHT] Other")
    press("before")
    press()
    eq(world.sent[1][4], 2)
end)

test("without the arrows there is one recipe", function()
    boot({ place("steady") }, function(config)
        config.Features.arrows = false
    end)
    eq({ world.at.text, world.commands.raven_process_after }, { "[E] the flour" })
end)

test("the key on the prompt is the one the player uses", function()
    boot({ place("steady") })
    world.bound = "G"
    press("after")
    eq(world.at.text:sub(1, 3), "[G]")
end)

test("a place of another job is not there, and comes with the job", function()
    boot({ place("steady", { jobs = { miner = 1 } }) })
    eq(world.at.canSee(), false)
    world.events["esx:setJob"]({ name = "miner", grade = 1 })
    eq(world.at.canSee(), true)
end)

test("the panel follows the work, and everything ends with it", function()
    boot({ place("steady") })
    press()
    fire("started", 1, 1, 1, 3, 900)
    local work = page("work")
    eq({ work.way, work.rounds, work.duration, work.held, work.takes[1].label, world.at.text }, { "steady", 3, 900, { 7 }, "the rice" })
    fire("round", 1, 900, { 2 }, true)
    eq({ page("round").done, page("round").made, page("round").lucky }, { 1, { 2 }, true })
    eq(world.out.getWork(), { place = "mill", recipe = "flour", way = "steady", rounds = 3, done = 1 })
    press("stop")
    eq(world.sent[#world.sent], { "stop" })
    fire("ended", 1, { 2 })
    eq({ world.act.on, world.out.getWork(), page("ended").made }, { false, nil, { 2 } })
    for _, run in ipairs(world.runs) do
        eq(run.on, run ~= world.runs[2] and run.on, "the work effect is over")
    end
    eq(page("hide"), nil)
    wait(1500)
    eq({ page("hide") ~= nil, world.at.text ~= nil }, { true, true })
end)

test("by hand the count goes on while the player stays", function()
    boot({ place("hand") })
    for i = 1, 2 do
        wait(1600)
        press()
        fire("started", 1, 1, 1, 1, 900)
        eq(page("work").done, i - 1)
        fire("round", 1, 0, { 2 })
        fire("ended", 1, { 2 })
    end
    eq(page("ended").made, { 4 })
    world.at.onExit()
    eq(page("hide") ~= nil, true)
    wait(20000)
    press()
    fire("started", 1, 1, 1, 1, 900)
    eq(page("work").done, 0)
end)

test("new goods in the bag reach the panel once", function()
    boot({ place("steady") })
    press()
    fire("started", 1, 1, 1, 3, 900)
    world.page = {}
    world.bag[1].count = 4
    for _ = 1, 5 do
        world.events["esx:addInventoryItem"]()
    end
    wait(200)
    eq({ #world.page, page("bag").held, page("bag").can }, { 1, { 4 }, 2 })
end)

test("a chain shows the way to one station at a time", function()
    boot({ place("chain") })
    eq({ world.points[1].hidden, world.points[2].hidden, world.points[3].hidden }, { false, true, true })
    press()
    fire("started", 1, 1, 1, 3, 900)
    fire("station", 1, 3)
    eq({ world.points[2].hidden, world.points[3].hidden, world.act.on, page("station").stars }, { false, true, false, 3 })
    press()
    eq(world.sent[#world.sent][1], "start", "the first station is not the next one")
    world.at = world.points[2]
    press()
    eq(world.sent[#world.sent], { "next" })
    fire("next", 2, 1, 800)
    eq({ page("next").index, world.act.on, world.out.getWork().station }, { 2, true, 2 })
    fire("station", 2, 1)
    fire("next", 3, 1, 800)
    fire("station", 3, 2)
    fire("ended", 3, { 3 })
    eq({ world.points[2].hidden, world.points[3].hidden, page("ended").made }, { true, true, { 3 } })
end)

test("furnaces open where the player stands and close when they leave", function()
    boot({ place("furnace", { furnaces = 2 }) })
    press()
    eq(world.sent[1], { "open", 1, 1 })
    fire("furnaces", 1, 1, { { 1, 2, 5, 0, 1000, 3 } })
    local oven = page("oven")
    eq({ world.focus, oven.slots, #oven.recipes, oven.own, oven.bag[1].can, world.out.getOpen() }, { true, 2, 2, { 1, 2 }, 3, "mill" })
    ask("fill", { slot = 2, recipe = 1 })
    eq(world.sent[2], { "fill", 1, 1, 2, 1, 10 })
    ask("take", { slot = 1 })
    ask("empty", { slot = 1 })
    eq({ world.sent[3], world.sent[4] }, { { "take", 1, 1, 1 }, { "empty", 1, 1, 1 } })
    fire("furnaces", 1, 1, {})
    eq(page("ovenRows").rows, {})
    world.at.onExit()
    eq({ world.focus, world.out.getOpen(), page("ovenClose") ~= nil }, { false, nil, true })
    ask("take", { slot = 1 })
    eq(#world.sent, 4, "a closed window asks nothing")
end)

test("nonsense from the page is not sent on", function()
    boot({ place("furnace") })
    press()
    fire("furnaces", 1, 1, {})
    ask("fill", { slot = 1, recipe = 99 })
    ask("fill", {})
    ask("choose", { recipe = 99 })
    eq(#world.sent, 1)
end)

test("an answer that comes after the player walked on opens nothing", function()
    boot({ place("furnace") })
    press()
    world.at = nil
    fire("furnaces", 1, 1, {})
    eq({ world.focus, world.out.getOpen() }, {})
end)

test("another script can take the keys away", function()
    boot({ place("steady") })
    world.invoking = "my_scene"
    world.out.block(true)
    press()
    eq(#world.sent, 0)
    world.events.onResourceStop("my_scene")
    press()
    eq(#world.sent, 1)
end)

test("a hook can say no with a reason", function()
    boot({ place("steady") })
    Config.Hooks.CanWork = function()
        return false, "closed_over"
    end
    press()
    eq({ #world.sent, world.told[1] }, { 0, { "Closed", "error" } })
end)

test("the work of others is seen, and forgotten when they are gone", function()
    boot({ place("steady", { effects = { work = "grinding" } }) })
    fire("nearby", 5, 1, 1, 1, 0, 1)
    eq(#world.effects, 0, "nobody there")
    world.near[5] = vector3(1, 0, 0)
    fire("nearby", 5, 1, 1, 1, 0, 1)
    local run = world.runs[#world.runs]
    eq(run.on, true)
    fire("nearby", 5, 1, 1, 1, 0, 4)
    eq(run.on, false)
    fire("nearby", 5, 99, 1, 1, 0, 1)
    fire("nearby", 5, 1, 9, 9, 0, 1)
end)

test("with only the core everything still runs, and stopping gives all back", function()
    boot({ place("steady") }, function(config)
        config.Features.hud = false
    end)
    press()
    fire("started", 1, 1, 1, 3, 900)
    eq(#world.page, 0)
    world.events.onResourceStop("raven_process")
    eq({ world.act.on, world.out.getWork() }, { false })
end)
