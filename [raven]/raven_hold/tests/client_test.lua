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

--@ Player 0 is this one. Their server id is 1, player n has server id n + 1 and ped 100 + n
function joaat(text) return text end
function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_hold" end
function GetResourceState(name) return world.running[name] and "started" or "missing" end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name:match("^raven_hold:(.+)$"), ... } end
function TriggerEvent(_, text, kind) world.notes[#world.notes + 1] = { text, kind } end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
function IsPauseMenuActive() return world.paused or false end
function PlayerId() return 0 end
function PlayerPedId() return world.own end
function GetActivePlayers()
    local out = {}
    for player in pairs(world.peds) do
        out[#out + 1] = player
    end
    table.sort(out)
    return out
end
function GetPlayerServerId(player) return player + 1 end
function GetPlayerFromServerId(id) return world.peds[id - 1] and id - 1 or -1 end
function GetPlayerPed(player) return player == 0 and world.own or 100 + player end
local function of(ped) return ped == world.own and world.peds[0] or world.peds[ped - 100] end
function GetEntityCoords(ped) return of(ped).at end
function DoesEntityExist(ped) return of(ped) ~= nil and 1 or false end
function IsEntityDead(ped) return of(ped).dead and 1 or false end
function IsPedDeadOrDying(ped) return of(ped).dead and 1 or false end
function IsPedInAnyVehicle(ped) return of(ped).vehicle and 1 or false end
function GetVehiclePedIsIn(ped) return of(ped).vehicle or 0 end
function GetVehiclePedIsTryingToEnter() return world.entering or 0 end
function IsPedRagdoll() return false end
function GetEntitySpeed(ped) return of(ped).speed or 0.0 end
function Player(id) return { state = world.peds[id - 1].state or {} } end
function HasAnimDictLoaded(dict) return world.dicts[dict] or false end
function DoesAnimDictExist() return true end
function RequestAnimDict(dict) world.dicts[dict] = true end
function RemoveAnimDict() end
function IsEntityPlayingAnim(_, _, clip) return world.clip == clip and 1 or false end
function TaskPlayAnim(_, _, clip) world.clip = clip world.plays = world.plays + 1 end
function ClearPedTasks() world.clip = nil end
function ClearPedTasksImmediately() world.clip = nil end
function SetCurrentPedWeapon(_, weapon) world.weapon = weapon end
function DisableControlAction(_, id) world.disabled[id] = true end
function GetPedBoneIndex(_, bone) return bone end
function AttachEntityToEntity(ped, other, bone, _, _, z) world.attached = { ped, other, bone, z } end
function IsEntityAttachedToEntity(ped, other) return world.attached and world.attached[1] == ped and world.attached[2] == other and 1 or false end
function DetachEntity() world.attached = nil end
function SetEntityCollision(_, on) world.collision = on end
function FreezeEntityPosition(_, on) world.frozen = on end
function GetOffsetFromEntityInWorldCoords() return vector3(7.0, 7.0, 7.0) end
function SetEntityCoords(_, x) world.moved = x end
function ShakeGameplayCam() world.shakes = true end
function StopGameplayCamShaking() world.shakes = false end
function GetEntityHealth() return world.health end
function SetEntityHealth(_, health) world.health = health end

local ESX = { IsPlayerLoaded = function() return true end, UI = { Menu = {
    Open = function(_, _, _, data, submit, cancel) world.menu = { data = data, submit = submit, cancel = cancel } end,
    Close = function() world.menu = nil end,
} } }

exports = setmetatable({
    raven_core = { getSharedObject = function()
        ESX.UI.Menu.RegisteredTypes = world and world.running.raven_menu and { default = {} } or {}
        return ESX
    end },
    raven_notify = {
        prompt = function(_, options) world.prompt = options end,
        hidePrompt = function() world.prompt = nil end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local function load(tweak)
    world = {
        time = 100000, own = 100, running = { raven_notify = true, raven_menu = true }, threads = {}, handlers = {}, sent = {}, notes = {}, commands = {}, keys = {}, dicts = {},
        disabled = {}, api = {}, plays = 0, health = 200,
        peds = { [0] = { at = vector3(0.0, 0.0, 0.0) }, { at = vector3(1.5, 0.0, 0.0) }, { at = vector3(1.0, 0.0, 0.0), dead = true }, { at = vector3(30.0, 0.0, 0.0) } },
    }
    local manifest = __read("raven_hold/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "client/pose.lua" and tweak then
                tweak(Config)
            end
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_hold/" .. path)
        end
    end
end

--@ Every thread runs once for each step of 500 ms
local function step(times)
    for _ = 1, times or 1 do
        world.disabled = {}
        world.time = world.time + 500
        local threads = world.threads
        world.threads = {}
        for _, thread in ipairs(threads) do
            local ok, err = coroutine.resume(thread)
            assert(ok, err)
            if coroutine.status(thread) ~= "dead" then
                world.threads[#world.threads + 1] = thread
            end
        end
    end
end

local function state(...) world.handlers["raven_hold:state"](...) end

local function use(name, ...)
    world.time = world.time + 1000
    world.commands[name](0, { ... })
end

local BODY, ARMS, PIGGYBACK, ESCORT = 1, 2, 3, 5

test("the key opens the list, and a pose asks for the nearest player it is for", function()
    load()
    eq(world.keys, { carry = "F9", carrybody = "", carryaccept = "E", carryrefuse = "Q" })
    use("carry")
    eq(#world.menu.data.elements, 4)
    eq(world.menu.data.elements[1], { label = "Carry a body", value = BODY })
    local closed = false
    world.menu.submit({ current = { value = ARMS } }, { close = function() closed = true end })
    eq(closed, true)
    eq(world.sent, { { "carry", 2, ARMS } })
end)

test("the quick command takes the nearest body, the name of a pose works without a menu", function()
    load()
    world.running.raven_menu = nil
    use("carrybody")
    use("carry", "Piggyback")
    eq(world.sent, { { "carry", 3, BODY }, { "carry", 2, PIGGYBACK } })
    use("carry")
    eq(world.notes[1], { "There is no menu. Type /carry and the name of a pose", "error" })
    use("carry", "nope")
    eq(world.notes[2][1], Config.Locale.no_pose)
end)

test("a pose for handcuffs is in no list, no command and no export of the client", function()
    load()
    use("carry")
    for _, element in ipairs(world.menu.data.elements) do
        assert(element.value ~= ESCORT)
    end
    use("carry", "escort")
    eq(world.notes[1][1], Config.Locale.no_pose)
    eq({ world.api.carry(2, "escort") }, { false, "no_pose" })
    eq(world.sent, {})
end)

test("who is walked along walks when the officer does and stands when they stand", function()
    load()
    state(2, 2, ESCORT)
    step()
    eq({ world.attached[2], world.clip }, { 101, "idle" })
    world.peds[1].speed = 1.4
    step()
    eq(world.clip, "walk")
    local plays = world.plays
    step(3)
    eq(world.plays, plays)
    world.peds[1].speed = 0.0
    step()
    eq(world.clip, "idle")
    state(0)
    step(2)
    eq({ world.attached, #world.threads }, { nil, 0 })
end)

test("nobody near, in a vehicle, dead, paused, or too fast: nothing is sent", function()
    load()
    world.peds[1].at, world.peds[2].at = vector3(9.0, 0.0, 0.0), vector3(9.0, 0.0, 0.0)
    use("carry", "arms")
    eq(world.notes[1][1], Config.Locale.nobody)
    use("carrybody")
    eq(world.notes[2][1], Config.Locale.no_body)
    world.peds[1].at = vector3(1.0, 0.0, 0.0)
    world.peds[0].vehicle = 5
    use("carry", "arms")
    world.peds[0].vehicle, world.peds[0].dead = nil, true
    use("carry", "arms")
    world.peds[0].dead, world.paused = nil, true
    use("carry", "arms")
    eq(#world.sent, 0)
    world.paused = false
    use("carry", "arms")
    world.commands.carry(0, { "arms" })
    eq(#world.sent, 1)
end)

test("while something is going on every key only ends it", function()
    load()
    state(1, 3, BODY)
    use("carry")
    use("carrybody")
    use("carry", "arms")
    eq(world.sent, { { "release" }, { "release" }, { "release" } })
    eq(world.menu, nil)
    eq({ world.api.carry(2, "arms") }, { false, "busy" })
end)

test("the question shows both keys and the time, and an answer goes out once", function()
    load()
    world.handlers["raven_hold:question"](7, ARMS, "Navin Sax")
    eq(world.prompt.text, "Navin Sax wants to carry you")
    eq(world.prompt.keys, { { key = "E", text = "Accept" }, { key = "Q", text = "Refuse" } })
    eq(world.prompt.fill, 6000)
    step()
    eq(world.disabled, { [44] = true })
    world.commands.carryaccept()
    world.commands.carryaccept()
    world.commands.carryrefuse()
    eq(world.sent, { { "answer", 7, true } })
    eq(world.prompt, nil)
    step(2)
    eq(#world.threads, 0)
end)

test("the keys do nothing without a question, and a question ends by time or by the server", function()
    load()
    world.commands.carryaccept()
    world.commands.carryrefuse()
    world.handlers["raven_hold:question"](7, ARMS, "A")
    step(13)
    eq(world.prompt, nil)
    world.commands.carryaccept()
    world.handlers["raven_hold:question"](8, ARMS, "A")
    world.handlers["raven_hold:question"]()
    eq(world.prompt, nil)
    world.commands.carryrefuse()
    eq(world.sent, {})
end)

test("without raven_notify the question is a message", function()
    load()
    world.running.raven_notify = nil
    world.handlers["raven_hold:question"](7, ARMS, "100% me")
    eq(world.notes[1][1], "100% me wants to carry you. E to accept, Q to refuse")
end)

test("who is carried hangs on the carrier, and stands free again afterwards", function()
    load()
    state(2, 2, ARMS)
    step()
    eq({ world.attached[1], world.attached[2], world.attached[3] }, { 100, 101, -1 })
    eq(world.clip, "base")
    eq(world.disabled[24], true)
    eq({ world.api.isCarried() }, { true, 2 })
    local plays = world.plays
    step(5)
    eq(world.plays, plays, "an animation that runs is not started again")
    state(0)
    eq({ world.attached, world.collision, world.clip }, { nil, true, nil })
    step(2)
    eq(#world.threads, 0)
    eq({ world.api.isCarried() }, { false })
end)

test("the carrier can come later, and a new ped is attached again", function()
    load()
    local ped = world.peds[1]
    world.peds[1] = nil
    state(2, 2, ARMS)
    step(3)
    eq(world.attached, nil)
    world.peds[1] = ped
    step()
    eq(world.attached[1], 100)
    world.own = 200
    step()
    eq(world.attached[1], 200)
end)

test("who waits for their carrier in another place does not fall, and hangs on them again", function()
    load()
    state(2, 2, ARMS)
    step()
    local carrier = world.peds[1]
    world.peds[1], world.attached = nil, nil
    step()
    eq({ world.frozen, world.collision }, { true, false })
    world.peds[1] = carrier
    step()
    eq({ world.frozen, world.attached[2] }, { false, 101 })
    world.collision = nil
    world.peds[1], world.attached = nil, nil
    step()
    eq({ world.frozen, world.collision }, { true, false }, "every time")
    state(0)
    eq({ world.frozen, world.collision }, { false, true })
    load()
    world.peds[0].dead = true
    state(2, 2, BODY)
    step()
    carrier = world.peds[1]
    world.peds[1], world.attached = nil, nil
    step()
    eq({ world.frozen, world.collision }, { true, false }, "a body is in nobody's way meanwhile")
    world.peds[0].dead = nil
    world.peds[1] = carrier
    step()
    eq({ world.frozen, world.collision, world.attached }, { false, true, nil }, "who got up meanwhile stands on the ground")
end)

test("a body is frozen on the carrier, released when it wakes up, and plays nothing", function()
    load()
    world.peds[0].dead = true
    state(2, 2, BODY)
    step()
    eq({ world.frozen, world.clip, world.attached[3] }, { true, nil, 0 })
    world.peds[0].dead = nil
    step()
    eq(world.frozen, false)
    world.peds[0].dead = true
    step()
    state(0)
    eq(world.frozen, false)
end)

test("a body comes out next to the vehicle, and can have a place of its own in there", function()
    load(function(config)
        config.Poses[1].vehicle = { pos = vector3(0.0, 0.0, 0.2), rot = vector3(0.0, 0.0, 0.0) }
    end)
    world.peds[0].dead = true
    state(2, 2, BODY)
    step()
    eq(world.attached[4], 0.7)
    world.peds[1].vehicle = 9
    step()
    eq(world.attached[4], 0.2)
    eq(world.moved, nil)
    state(0)
    eq(world.moved, 7.0)
end)

test("a body that got up somewhere else is not pulled back to its carrier", function()
    load()
    world.peds[0].dead = true
    state(2, 2, BODY)
    step()
    world.peds[0].dead, world.attached = nil, nil
    step(2)
    eq({ world.attached, world.frozen }, { nil, false })
    load()
    world.peds[0].state = { isDead = true }
    state(2, 2, BODY)
    step()
    eq(world.attached[1], 100, "down by the state, with health")
    load(function(config) config.Poses[1].who = "any" end)
    world.peds[0].dead = true
    state(2, 2, BODY)
    step()
    world.peds[0].dead, world.attached = nil, nil
    step(2)
    eq(world.attached, nil, "in a pose for both as well")
    state(2, 2, BODY)
    step()
    eq(world.attached[1], 100, "alive from the start")
end)

test("a body that is not on its carrier any more is not put next to the vehicle", function()
    load()
    world.peds[0].dead = true
    state(2, 2, BODY)
    world.peds[1].vehicle = 9
    step()
    world.attached = nil
    state(0)
    eq(world.moved, nil)
end)

test("a config without keys or controls takes the defaults", function()
    load(function(config)
        config.Keys = { menu = { command = "lift" }, accept = 5 }
        config.Blocked = { hands = "all" }
    end)
    eq(world.keys, { lift = "", carrybody = "", carryaccept = "E", carryrefuse = "Q" })
    state(1, 2, ARMS)
    step()
    eq(world.disabled, {})
end)

test("a body that is taken over hangs on the new carrier", function()
    load()
    world.peds[0].dead = true
    state(2, 2, BODY)
    step()
    state(2, 4, BODY)
    step()
    eq(world.attached[2], 103)
    step(2)
    eq(#world.threads, 1)
end)

test("the carrier has no weapon in hand and puts a living player down at a vehicle", function()
    load()
    state(1, 2, ARMS)
    step()
    eq({ world.weapon, world.clip, world.disabled[24] }, { "WEAPON_UNARMED", "idle", true })
    eq({ world.api.getCarried() }, { 2, "arms" })
    world.entering = 5
    step()
    eq(world.sent, { { "release" } })
end)

test("a carrier of a body keeps their hands and gets into a vehicle with it", function()
    load()
    state(1, 3, BODY)
    world.entering = 5
    step(3)
    eq({ world.weapon, world.sent, world.disabled }, { nil, {}, {} })
end)

test("an old body costs health down to the least, and it ends with the carrying", function()
    load(function(config) config.Features.rot = { every = 1, loss = 40, least = 130 } end)
    state(1, 3, BODY)
    world.handlers["raven_hold:rot"](true)
    step()
    eq({ world.health, world.shakes }, { 160, true })
    step(3)
    eq(world.health, 130)
    world.health = 200
    state(0)
    state(1, 3, BODY)
    step(3)
    eq({ world.health, world.shakes }, { 200, false }, "a new body is not an old one")
end)

test("hooks can refuse and hear what happened", function()
    load()
    Config.Hooks.WillCarry = function(id, pose) return not (id == 2 and pose == "arms"), "not_here" end
    use("carry", "arms")
    eq({ #world.sent, world.notes[1][1] }, { 0, Config.Locale.not_here })
    local heard = {}
    Config.Hooks.Carried = function(...) heard[#heard + 1] = { ... } end
    Config.Hooks.Released = function(...) heard[#heard + 1] = { ... } end
    state(1, 3, BODY)
    state(0)
    state(0)
    eq(heard, { { "carrier", 3, "body" }, { "carrier", 3, "body" } })
end)

test("the export asks the server, and release only when there is something to end", function()
    load()
    eq({ world.api.carry(2) }, { true })
    eq(world.sent[1], { "carry", 2, ARMS })
    eq({ world.api.carry(99) }, { false, "gone" })
    eq({ world.api.carry(2, "nope") }, { false, "no_pose" })
    eq(world.api.release(), false)
end)

test("a stop of the resource lets everyone go", function()
    load()
    state(2, 2, ARMS)
    step()
    world.handlers.onClientResourceStop("other")
    eq(world.attached ~= nil, true)
    world.handlers.onClientResourceStop("raven_hold")
    eq(world.attached, nil)
end)

test("what is switched off is not in the list and has no command", function()
    load(function(config) config.Features = { quick = false, living = false } end)
    eq({ world.commands.carrybody, world.commands.carryaccept, world.commands.carryrefuse }, {})
    use("carry")
    eq(#world.menu.data.elements, 1)
    world.handlers["raven_hold:question"](7, ARMS, "A")
    eq(world.prompt, nil)
    load(function(config) config.Features = { menu = false } end)
    use("carry")
    eq(world.menu, nil)
    use("carry", "body")
    eq(#world.sent, 1)
end)
