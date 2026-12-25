load_module("raven_optimize/shared/domain/props.lua")

local V = {}
V.__index = V
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x }, V) end
V.__len = function(a) return math.abs(a.x) end
local function vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

local HASH <const> = { hammer = 11, phone = 22, bag = 33, bomb = 44 }
local function hash(name) return HASH[name] or 99 end

local function catalog()
    return OptimizeProps.new({
        named = { phone = { model = "phone", bone = 28422 }, bag = { model = "bag", bone = 24818, pos = { x = 0.1, y = 0, z = 0 }, rot = { x = 0, y = -90, z = 0 } }, bad = {} },
        models = { "hammer" }, most = 2, offset = 1.5, hash = hash,
    })
end

test("a named prop is one number", function()
    local c = catalog()
    eq({ c.named, c.problems }, { 2, { "bad" } })
    eq({ c.pack("bag"), c.pack("phone") }, { 1, 2 })
    eq({ select(2, c.pack("bad")), select(2, c.pack("nope")) }, { "unknown", "unknown" })
    local bag = c.open(1)
    eq({ bag.model, bag.bone, bag.x, bag.ry, bag.key }, { 33, 24818, 0.1, 270.0, "1" })
end)

test("a prop without a name comes back as it was given", function()
    local c = catalog()
    local packed = c.pack({ model = "hammer", bone = 57005, pos = vec(0.1, -0.05, 0.0), rot = vec(80.0, 180.0, -10.5) })
    eq(packed, { 11, 57005, 100, -50, 0, 800, 1800, 3495 })
    local prop = c.open(packed)
    eq({ prop.x, prop.y, prop.rx, prop.rz }, { 0.1, -0.05, 80.0, 349.5 })
end)

test("only models of the config and places near the bone", function()
    local c = catalog()
    eq({ c.pack({ model = "bomb" }) }, { nil, "model" })
    eq({ c.pack({ model = "hammer", pos = vec(0, 0, 9) }) }, { nil, "offset" })
    for _, wrong in ipairs({ {}, { model = "hammer", bone = -1 }, { model = "hammer", bone = 1.5 }, { model = "hammer", pos = 4 }, { model = "hammer", pos = { x = 1 } },
        { model = "hammer", rot = vec(0 / 0, 0, 0) }, { model = "hammer", rot = vec(math.huge, 0, 0) } }) do
        eq({ c.pack(wrong) }, { nil, "wrong" })
    end
    eq({ c.pack(7) }, { nil, "wrong" })
end)

test("what a player sends is read again", function()
    local c = catalog()
    local good = { 11, 57005, 0, 0, 0, 0, 0, 0 }
    for _, wrong in ipairs({ 3, 0, 1.5, "phone", { 44, 57005, 0, 0, 0, 0, 0, 0 }, { 11, 57005, 9000, 0, 0, 0, 0, 0 }, { 11, 57005, 0, 0, 0, 0, 0, 4000 }, { 11, 57005 },
        { 11, 70000, 0, 0, 0, 0, 0, 0 }, { 11, 57005, 0.5, 0, 0, 0, 0, 0 } }) do
        local list, clean = c.list({ wrong })
        eq({ #list, clean }, { 0, false })
    end
    local long = { table.unpack(good) }
    long[9] = ("x"):rep(1000)
    eq(c.list({ long })[1].packed, good)
    local list, clean = c.list({ 1, 1 })
    eq({ #list, clean }, { 1, true })
    eq(select(2, c.list({ 1, 2, 1 })), false)
    eq(select(2, c.list("x")), false)
end)

local world
local function common()
    world = { exported = {}, events = {}, timers = {}, now = 1000, state = {}, sent = {}, resource = "phone_script", lines = {}, near = { [1] = 0.0 }, objects = {}, count = 0, threads = {}, sets = 0 }
    GetCurrentResourceName = function() return "raven_optimize" end
    GetInvokingResource = function() return world.resource end
    GetGameTimer = function() return world.now end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { ms = ms, fn = fn } end
    AddEventHandler = function(name, fn) world.events[name] = fn end
    RegisterNetEvent = AddEventHandler
    joaat = hash
    exports = setmetatable({}, { __call = function(_, name, fn) world.exported[name] = fn end })
    Player = function(id)
        world.state[id] = world.state[id] or {}
        return { state = setmetatable({ set = function(_, key, value) world.sets = world.sets + 1 world.state[id][key] = value if world.set then world.set("player:" .. id, key, value) end end }, { __index = world.state[id] }) }
    end
    vector3 = vec
    Config = nil
    load_module("raven_optimize/config/config.props.lua")
    Config.Props = { phone = { model = "phone" }, bag = { model = "bag" } }
    Config.Models = { "hammer" }
    Config.MostProps = 2
end

local function server()
    common()
    GetPlayerName = function(id) return id == 5 and "Ann" or nil end
    AddStateBagChangeHandler = function(_, _, fn) world.bag, world.set = fn, fn end
    Console = { loaded = function() end, error = function() end, cheat = function(_, text, ...) world.lines[#world.lines + 1] = text:format(...) end }
    GetResourceState = function() return world.core and "started" or "missing" end
    exports.raven_core = { flag = function() world.banned = true end, report = function(_, ...) world.flag = { ... } return true end }
    load_module("raven_optimize/config/functions/config.framework.server.lua")
    load_module("raven_optimize/server/props.lua")
end

local function from(id, value)
    source = id
    world.events["raven_optimize:props"](value)
end

test("the server passes on what is allowed, quick changes together", function()
    server()
    from(5, { 2 })
    eq(world.state[5].opt, { { 2 }, {} })
    from(5, {})
    from(5, { 1 })
    eq({ world.sets, #world.timers }, { 1, 1 })
    world.now = 1250
    world.timers[1].fn()
    eq({ world.state[5].opt, world.sets }, { { { 1 }, {} }, 2 })
    world.now = 2000
    from(5, { 1 })
    eq(world.sets, 2)
    from(5, {})
    eq(world.state[5].opt, false)
end)

test("a list with something else in it changes nothing and is told once", function()
    server()
    from(5, { 1 })
    world.now = 9000
    from(5, { { 44, 1, 0, 0, 0, 0, 0, 0 } })
    from(5, "x")
    eq(world.state[5].opt, { { 1 }, {} })
    eq(world.lines, { "Ann (5) sent props that are not allowed" })
    world.core, world.now = true, 90000
    from(5, "x")
    eq({ #world.lines, world.flag }, { 1, { 5, "optimize", "sent props that are not allowed" } })
    exports.raven_core.report, world.now = nil, 190000
    from(5, "x")
    eq({ #world.lines, world.banned }, { 2 }, "a core from before 3.11.0")
    Config.FrameworkFlag, world.now = nil, 290000
    from(5, "x")
    eq(#world.lines, 3, "a config from before")
    from(6, { 1 })
    eq(world.state[6], nil)
end)

test("a state the client wrote itself is put right after a moment", function()
    server()
    world.exported.attach(5, "a", "bag")
    world.exported.attach(5, "b", "bag")
    world.timers = {}
    local function write(value)
        world.state[5].opt = value
        world.bag("player:5", "opt", value)
    end
    write(world.state[5].opt)
    eq(#world.timers, 0)
    write(false)
    write({ { 2 }, {} })
    eq({ #world.timers, #world.lines }, { 1, 1 })
    world.timers[1].fn()
    eq(world.state[5].opt, { {}, { 1, 1 } })
    server()
    world.bag("player:5", "opt", nil)
    world.bag("player:6", "opt", "x")
    world.bag("entity:7", "opt", "x")
    eq(#world.timers, 0)
    world.state[5] = { opt = { { 1 }, {} } }
    write({ { 1 }, {} })
    world.timers[1].fn()
    eq(world.state[5].opt, false)
end)

test("server scripts put props on, and they go with the script", function()
    server()
    eq({ world.exported.attach(5, "back", "bag") }, { true })
    eq(world.state[5].opt, { {}, { 1 } })
    eq({ world.exported.attach(6, "back", "bag") }, { false, "offline" })
    eq({ world.exported.attach(5, "back", "nope") }, { false, "unknown" })
    world.now = 2000
    eq(world.exported.attach("5", "hand", "phone"), true)
    eq({ world.exported.attach(5, "third", "phone") }, { false, "full" })
    world.resource = "other"
    eq({ world.exported.detach(5, "back"), world.exported.detach(9, "back") }, { false, false })
    world.now = 3000
    world.events.onResourceStop("phone_script")
    eq(world.state[5].opt, false)
    world.now = 9000
    world.exported.attach(5, "back", "bag")
    world.events.onResourceStop("raven_optimize")
    eq({ world.state[5].opt, world.lines }, { false, {} })
    source = 5
    world.events.playerDropped()
    Config.ShareProps = false
    eq({ world.exported.attach(5, "back", "bag") }, { false, "off" })
end)

local function run()
    local threads = world.threads
    world.threads = {}
    for _, thread in ipairs(threads) do
        if coroutine.status(thread) ~= "dead" then
            assert(coroutine.resume(thread))
        end
        if coroutine.status(thread) ~= "dead" then
            world.threads[#world.threads + 1] = thread
        end
    end
end

local function client()
    common()
    world.visible, world.loaded = {}, true
    PlayerId = function() return 1 end
    PlayerPedId = function() return 101 end
    GetPlayerServerId = function(player) return player end
    GetPlayerFromServerId = function(id) return world.near[id] and id or -1 end
    GetPlayerPed = function(player) return world.near[player] and (world.peds and world.peds[player] or player + 100) or 0 end
    GetActivePlayers = function()
        local list = {}
        for id in pairs(world.near) do list[#list + 1] = id end
        return list
    end
    GetEntityCoords = function(ped) return vec(world.near[ped % 100], 0.0, 0.0) end
    DoesEntityExist = function(entity) return (entity < 1000 or world.objects[entity] ~= nil) and 1 or false end
    DeleteEntity = function(object) world.objects[object] = nil end
    IsModelInCdimage = function(model) return model ~= 33 and 1 or false end
    RequestModel, SetModelAsNoLongerNeeded, SetEntityCollision = function() end, function() end, function() end
    HasModelLoaded = function() return world.loaded and 1 or false end
    CreateObjectNoOffset = function(model, _, _, _, networked)
        world.count = world.count + 1
        world.objects[1000 + world.count] = { model = model, networked = networked }
        return 1000 + world.count
    end
    GetPedBoneIndex = function(_, bone) return bone end
    AttachEntityToEntity = function(object, ped) world.objects[object].ped = ped end
    IsEntityAttachedToEntity = function(object, ped) return world.objects[object].ped == ped and 1 or false end
    IsEntityVisible = function(ped) return world.visible[ped] == nil and 1 or false end
    SetEntityVisible = function(object, on) world.objects[object].hidden = not on end
    AddStateBagChangeHandler = function(_, _, fn) world.bag = fn end
    TriggerServerEvent = function(name, value) world.sent[#world.sent + 1] = value end
    CreateThread = function(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
    Wait = function() coroutine.yield() end
    load_module("raven_optimize/client/main.lua")
    run()
end

local function objects()
    local list = {}
    for _, object in pairs(world.objects) do
        list[#list + 1] = ("%d on %s%s"):format(object.model, object.ped, object.hidden and " hidden" or "")
    end
    table.sort(list)
    return list
end

test("the own prop shows at once and is nobody else's object", function()
    client()
    eq(world.exported.attach("hand", "phone"), true)
    run()
    eq(objects(), { "22 on 101" })
    eq(world.objects[1001].networked, false)
    eq(world.sent, { { 2 } })
    eq(world.exported.attach("hand", { model = "hammer" }), true)
    run()
    eq({ objects(), #world.sent, #world.timers }, { { "11 on 101" }, 1, 1 })
    eq(world.exported.detach("hand"), true)
    eq(objects(), {})
    world.timers[1].fn()
    eq(world.sent[2], {})
    eq(world.exported.detach("hand"), false)
end)

test("a prop taken off while its model loads never shows", function()
    client()
    world.loaded = false
    world.exported.attach("hand", "phone")
    run()
    world.exported.detach("hand")
    world.loaded = true
    run()
    eq(objects(), {})
end)

test("others show and go with the distance, the ped and the state", function()
    client()
    world.near[2] = 40.0
    world.bag("player:2", "opt", { { 2 }, {} })
    world.state[2] = { opt = { { 2 }, {} } }
    run()
    run()
    eq(objects(), { "22 on 102" })
    world.near[2] = 65.0
    run()
    eq(objects(), { "22 on 102" })
    world.near[2] = 75.0
    run()
    eq(objects(), {})
    world.near[2] = 65.0
    run()
    run()
    eq(objects(), {})
    world.near[2] = 10.0
    run()
    run()
    eq(objects(), { "22 on 102" })
    world.visible[102] = false
    run()
    eq(objects(), { "22 on 102 hidden" })
    world.peds = { [2] = 202 }
    run()
    run()
    eq(objects(), { "22 on 202" })
    world.now = world.now + 1000
    world.bag("player:2", "opt", false)
    eq(objects(), {})
    world.bag("player:9", "opt", { { 2 }, {} })
    world.near[2] = nil
    run()
    eq(objects(), {})
end)

test("a state somebody wrote themselves shows nothing", function()
    client()
    world.near[2] = 5.0
    for _, value in ipairs({ "x", 7, { "x", "y" }, { { { 44, 1, 0, 0, 0, 0, 0, 0 } }, {} }, { { 99 } } }) do
        world.now = world.now + 1000
        world.bag("player:2", "opt", value)
        run()
    end
    eq(objects(), {})
end)

test("a state that changes all the time is drawn once per gap", function()
    client()
    world.near[2] = 5.0
    for i = 1, 50 do
        world.state[2] = { opt = { { i % 2 == 0 and 2 or { 11, 1, 0, 0, 0, 0, 0, 0 } }, {} } }
        world.bag("player:2", "opt", world.state[2].opt)
        for _, thread in ipairs(world.threads) do
            if coroutine.status(thread) == "suspended" and thread ~= world.threads[1] then coroutine.resume(thread) end
        end
    end
    eq({ world.count, #world.timers }, { 1, 1 })
    world.now = world.now + 250
    world.timers[1].fn()
    run()
    eq(objects(), { "22 on 102" })
end)

test("a lost prop comes back, a model that is missing is tried again later", function()
    client()
    world.exported.attach("hand", "phone")
    run()
    world.objects = {}
    run()
    run()
    eq(objects(), { "22 on 101" })
    world.exported.attach("back", "bag")
    run()
    run()
    eq(#world.threads, 1)
    IsModelInCdimage = function() return 1 end
    world.now = world.now + 30000
    run()
    run()
    eq(objects(), { "22 on 101", "33 on 101" })
end)

test("props go with the script that put them on", function()
    client()
    world.exported.attach("hand", "phone")
    run()
    world.events.onClientResourceStop("other")
    eq(#objects(), 1)
    world.events.onClientResourceStop("phone_script")
    eq(objects(), {})
    world.exported.attach("hand", "phone")
    run()
    world.events.onResourceStop("other")
    eq(#objects(), 1)
    world.events.onResourceStop("raven_optimize")
    eq(objects(), {})
end)

test("an action takes its prop through here and makes its own when it cannot", function()
    client()
    ClearPedTasks, FreezeEntityPosition = function() end, function() end
    CreateObject = function(...) return CreateObjectNoOffset(...) end
    load_module("raven_lib/adapters/act.lua")
    exports.raven_optimize = { attach = function(_, ...) return world.exported.attach(...) end, detach = function(_, ...) return world.exported.detach(...) end }
    GetResourceState = function() return "started" end
    local act = RavenAct.start({ prop = { model = "hammer", pos = vec(0.1, 0.0, 0.0) } }, -1)
    run()
    eq({ objects(), world.objects[1001].networked }, { { "11 on 101" }, false })
    act.stop()
    eq(objects(), {})
    local out = print
    print = function(line) world.lines[#world.lines + 1] = line end
    act = RavenAct.start({ prop = { model = "bomb" } }, -1)
    print = out
    run()
    eq({ objects(), world.objects[1002].networked, #world.lines }, { { "44 on 101" }, true, 1 })
    act.stop()
    eq(objects(), {})
    GetResourceState = function() return "missing" end
    act = RavenAct.start({ prop = { model = 11 } }, -1)
    run()
    eq(world.objects[1003].networked, true)
    act.stop()
    eq(objects(), {})
end)
