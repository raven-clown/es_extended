--@ The client with stand-ins for the natives: what the page gets, what is sent, and the screen while somebody is moved

local world

local function wake()
    for _ = 1, 4000 do
        local list = world.threads
        if #list == 0 then
            return
        end
        world.threads, world.now = {}, world.now + 50
        if world.each then
            world.each()
        end
        if world.dead then
            return
        end
        for _, thread in ipairs(list) do
            assert(coroutine.resume(thread))
            if coroutine.status(thread) ~= "dead" then
                world.threads[#world.threads + 1] = thread
            end
        end
    end
    error("a thread never ends")
end

function GetCurrentResourceName() return "raven_travel" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
function CreateThread(fn)
    local thread = coroutine.create(fn)
    assert(coroutine.resume(thread))
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = thread
    end
end
function Wait() coroutine.yield() end
function SetTimeout(_, fn) world.late[#world.late + 1] = fn end
function GetGameTimer() return world.now end
function DisableControlAction() end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local box = {}
        fn(data, function(value)
            box.count, box.value = (box.count or 0) + 1, value
        end)
        return box
    end
end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, {
        __sub = function(a, b) return vector3(a.x - b.x, a.y - b.y, a.z - b.z) end,
        __len = function(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) // 1 end,
    })
end
function PlayerPedId() return 7 end
function GetVehiclePedIsIn() return 9 end
function GetEntityCoords() return world.at end
function DoesEntityExist() return true end
function FreezeEntityPosition(entity, on) world.did[#world.did + 1] = { on and "freeze" or "free", entity } end
function RequestCollisionAtCoord() end
function HasCollisionLoadedAroundEntity() return world.loadedMap end
function DoScreenFadeOut() world.did[#world.did + 1] = { "dark" } end
function DoScreenFadeIn() world.did[#world.did + 1] = { "bright" } end
function SetGameplayCamRelativeHeading() end

local function at(x) return { x = x + 0.0, y = 0.0, z = 30.0, w = 0.0 } end

local function boot(change)
    world = { handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, notes = {}, keys = {}, commands = {}, inputs = {}, points = {}, threads = {}, did = {}, now = 0, ready = true, at = vector3(0.0, 0.0, 30.0), loadedMap = true, heard = {} }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features" }) do
        load_module("raven_travel/config/config." .. file .. ".lua")
    end
    Config.Points = { { name = "stations", points = { at(0), at(50) }, blip = { sprite = 1 } }, { name = "dock", points = at(90), key = "g", zones = { "first" }, text = "Boats" } }
    Config.Zones = {
        { name = "first", label = "First", list = { { name = "square", label = "Square", text = "Here", to = { at(1000), at(1010) }, price = 100, image = "sq" }, { name = "farm", to = at(3000), cars = at(3100), vehicle = "with", item = "ticket" } } },
        { name = "second", list = { { name = "club", to = at(5000), scene = "arena" } } },
    }
    if change then
        change(Config)
    end
    for _, file in ipairs({ "features", "book", "rules", "wire" }) do
        load_module("raven_travel/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = {
        clear = function() world.points = {} end, add = function(point) world.points[#world.points + 1] = point end, refreshBlips = function() end,
        active = function() return world.active end, input = function(command, _, key, fn) world.inputs[key], world.keys[command] = fn, key end,
    }
    load_module("raven_travel/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    for _, name in ipairs({ "Opened", "Closed", "Leaving", "Arrived" }) do
        Config.Hooks[name] = function(...) world.heard[#world.heard + 1] = { name, ... } end
    end
    Config.FrameworkLoaded = function() return world.ready end
    Config.FrameworkLabel = function(name) return "The " .. name end
    for _, name in ipairs({ "window", "journey", "main" }) do
        load_module(("raven_travel/client/%s.lua"):format(name))
    end
    world.handlers["esx:playerLoaded"]()
end

local function answer(...)
    world.handlers["raven_travel:answer"](world.sent[#world.sent][2], ...)
end

local function open(codes)
    world.active = world.points[1]
    world.inputs.E()
    answer(true, 1, codes or { 0, 5, -1 })
end

test("every place becomes a point, each key one binding", function()
    boot()
    eq({ #world.points, world.points[2].index, world.points[1].text, world.points[3].text }, { 3, 2, "[E] Travel", "Boats" })
    eq(world.keys, { raven_travel = "E", raven_travel_g = "G", raven_travel_stop = "X" })
    eq({ world.points[1].blip.name, world.points[3].blip }, { "Travel", nil })
    boot(function(config) config.Features.countdown = false config.Features.points = false end)
    eq({ #world.points, world.keys }, { 0, {} })
end)

test("the key at a point asks, the answer opens the window with words for the numbers", function()
    boot()
    world.inputs.E()
    eq(#world.sent, 0)
    world.active = world.points[1]
    world.inputs.G()
    eq(#world.sent, 0)
    world.inputs.E()
    eq(table.pack(table.unpack(world.sent[1], 1, world.sent[1].n)), table.pack("raven_travel:do", 1, 1, nil))
    world.inputs.E()
    eq({ #world.sent, world.focus }, { 1, nil })
    answer(true, 1, { 6 + 90 * 100, 5, -1 })
    local message = world.page[1]
    eq({ message.action, world.focus, world.out.isOpen(), world.heard[1][1] }, { "open", true, true, "Opened" })
    eq(message.states, { { index = 1, why = "closed", seconds = 90, text = Config.Locale.closed }, { index = 2, why = "no_item", seconds = 0, text = "You need The ticket" } })
    eq({ #message.zones, message.zones[1].label, message.zones[2].label }, { 2, "First", "second" })
    eq(message.zones[1].list[1], { index = 1, label = "Square", text = "Here", image = "sq", scene = "city", price = 100 })
end)

test("a click sends the number of the destination and nothing else", function()
    boot()
    open()
    local box = world.nui.go({ index = 1, price = 0, coords = { 1, 2, 3 } })
    eq(table.pack(table.unpack(world.sent[2], 1, world.sent[2].n)), table.pack("raven_travel:do", 2, 2, 1))
    answer(false, RavenNotice.new(Config.Locale).pack("no_money", "error"))
    eq({ box.count, box.value.ok, box.value.text, world.out.isOpen() }, { 1, false, Config.Locale.no_money, true })
    for _, data in ipairs({ {}, { index = 0 }, { index = 4 }, { index = "x" }, { index = 1.5 } }) do
        eq(world.nui.go(data).value, { ok = false })
    end
    eq({ world.nui.go("x").value, #world.sent }, { { ok = false }, 2 })
end)

test("the journey closes the window and shows the countdown, the key stops it", function()
    boot()
    open()
    local box = world.nui.go({ index = 1 })
    world.handlers["raven_travel:trip"](1, 5)
    eq({ box.value.ok, world.focus, world.out.isOpen(), world.out.getJourney() }, { false, false, false, "square" })
    local trip = world.page[#world.page]
    eq({ trip.action, trip.label, trip.seconds, trip.key }, { "trip", "Square", 5, "X" })
    answer(true)
    eq(box.count, 1)
    world.inputs.E()
    eq(#world.sent, 2)
    world.commands.raven_travel_stop()
    eq({ world.sent[3][3] }, { 3 })
    world.handlers["raven_travel:over"](RavenNotice.new(Config.Locale).pack("stopped", "error"))
    eq({ world.page[#world.page].action, world.notes[1], world.out.getJourney() }, { "trip_over", { Config.Locale.stopped, "error", "stopped" }, nil })
    eq(world.commands.raven_travel_stop(), false)
end)

test("a passenger sees the countdown without a key that does nothing for them", function()
    boot()
    world.handlers["raven_travel:trip"](2, 5, true)
    eq({ world.page[#world.page].seconds, world.page[#world.page].key }, { 5, nil })
    eq({ world.commands.raven_travel_stop(), #world.sent }, { false, 0 })
end)

test("a window that opens beside a point stays, one the player walked away from does not", function()
    boot()
    world.handlers["raven_travel:open"]()
    answer(true, 1, { 0, 0, 0 })
    eq(world.out.isOpen(), true)
    world.out.close()
    world.active = world.points[3]
    world.inputs.G()
    world.active = world.points[1]
    answer(true, 2, { 0, 0, 0 })
    eq(world.out.isOpen(), false)
end)

test("the screen is dark until the new place is loaded, and nobody falls", function()
    boot()
    world.handlers["raven_travel:trip"](1, 0)
    eq(#world.page, 0)
    world.loadedMap = false
    world.each = function()
        if world.now == 500 then
            world.at = vector3(1010.0, 0.0, 30.0)
        elseif world.now == 1500 then
            eq(world.did, { { "dark" }, { "freeze", 7 } })
            world.loadedMap = true
        end
    end
    CreateThread(function() world.handlers["raven_travel:leave"](1, 2, 0) end)
    wake()
    eq(world.did, { { "dark" }, { "freeze", 7 }, { "free", 7 }, { "bright" } })
    world.handlers["raven_travel:there"](1)
    eq({ world.notes[1], world.heard[#world.heard], world.out.getJourney() }, { { "Welcome to Square", "success", "arrived" }, { "Arrived", "square" }, nil })
end)

test("the driver holds the vehicle, a passenger nothing", function()
    for role, first in pairs({ [1] = { "freeze", 9 }, [2] = { "bright" } }) do
        boot()
        world.at = vector3(3100.0, 0.0, 30.0)
        CreateThread(function() world.handlers["raven_travel:leave"](2, 1, role) end)
        wake()
        eq(world.did[2], first)
        eq(world.did[#world.did], { "bright" })
    end
end)

test("whoever is never moved, or is told that it is over, sees again", function()
    for _, over in ipairs({ false, true }) do
        boot()
        world.each = function()
            if over and world.now == 700 then
                world.handlers["raven_travel:over"]()
            end
        end
        CreateThread(function() world.handlers["raven_travel:leave"](1, 1, 0) end)
        wake()
        eq({ world.did[#world.did - 1], world.did[#world.did] }, { { "free", 7 }, { "bright" } })
        local frees = 0
        for _, one in ipairs(world.did) do
            frees = frees + (one[1] == "bright" and 1 or 0)
        end
        eq(frees, 1)
    end
    boot()
    CreateThread(function() world.handlers["raven_travel:leave"](1, 1, 0) end)
    world.each = function()
        if world.now == 300 then
            world.handlers.onResourceStop("raven_travel")
            world.dead = true
        end
    end
    wake()
    eq({ world.did[#world.did - 1], world.did[#world.did] }, { { "free", 7 }, { "bright" } })
end)

test("a script and a hook keep the window closed", function()
    boot()
    world.caller = "game"
    open()
    world.out.block(true)
    eq(world.out.isOpen(), false)
    eq(world.out.open(), false)
    world.handlers.onResourceStop("game")
    Config.Hooks.CanOpen = function(point) return false, point == "stations" and "refused" end
    eq({ world.out.open(), world.notes[1] }, { false, { Config.Locale.refused, "error", "refused" } })
    Config.Hooks.CanOpen = function() return true end
    eq(world.out.open(), true)
    world.active = nil
    answer(true, 1, { 0, 0, 0 })
    eq(world.out.isOpen(), false)
    world.handlers["raven_travel:open"]()
    answer(true, 0, { 0, 0, 0 })
    eq({ world.out.isOpen(), world.out.close(), world.out.close() }, { true, true, false })
end)

test("a server that does not answer lets the player try again", function()
    boot()
    world.active = world.points[1]
    world.inputs.E()
    world.late[#world.late]()
    eq({ world.notes[1][1], #world.sent }, { Config.Locale.no_answer, 1 })
    world.inputs.E()
    eq(#world.sent, 2)
end)
