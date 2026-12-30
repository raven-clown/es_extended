local world, now

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, {
        __sub = function(a, b) return vector3(a.x - b.x, a.y - b.y, a.z - b.z) end,
        __add = function(a, b) return vector3(a.x + b.x, a.y + b.y, a.z + b.z) end,
        __mul = function(a, n) return vector3(a.x * n, a.y * n, a.z * n) end,
        __len = function(a) return math.floor(math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2)) end,
    })
end

vec3 = vector3
function vec4(x, y, z, w) return { x = x, y = y, z = z, w = w } end

local threads

local function start(fn, wake)
    threads[#threads + 1] = { co = coroutine.create(fn), wake = wake or now }
end

local function step()
    local list = threads
    threads = {}
    for _, thread in ipairs(list) do
        if thread.wake <= now then
            local ok, ms = coroutine.resume(thread.co)
            assert(ok, ms)
            if coroutine.status(thread.co) ~= "dead" then
                threads[#threads + 1] = { co = thread.co, wake = now + (ms or 0) }
            end
        else
            threads[#threads + 1] = thread
        end
    end
end

local function pass(ms)
    for _ = 1, ms // 50 do
        now = now + 50
        step()
    end
end

function CreateThread(fn) start(fn) end
function Wait(ms) coroutine.yield(ms) end
function SetTimeout(ms, fn) start(fn, now + ms) end
function GetGameTimer() return now end
function GetCurrentResourceName() return "raven_ambulance" end
function GetResourceState(name) return world.started[name] and "started" or "missing" end
function AddEventHandler(name, fn)
    world.handlers[name] = world.handlers[name] or {}
    table.insert(world.handlers[name], fn)
end
function RegisterNetEvent(name, fn)
    if fn then
        AddEventHandler(name, fn)
    end
end
local function hear(name, ...)
    local args = table.pack(...)
    for _, fn in ipairs(world.handlers[name] or {}) do
        start(function() fn(table.unpack(args, 1, args.n)) end)
    end
    step()
end
function TriggerEvent(name, ...) world.heard[#world.heard + 1] = table.pack(name, ...) end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function RegisterNUICallback(name, fn) world.nui[name] = fn end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.mapped[name] = key end
function GetControlInstructionalButton() return "t_K" end
function joaat() return 1 end
function IsPauseMenuActive() return world.paused end

function PlayerPedId() return 1 end
function PlayerId() return 0 end
function DoesEntityExist(ped) return world.peds[ped] ~= nil end
function IsEntityDead(ped) return world.peds[ped].dead end
IsPedFatallyInjured = IsEntityDead
function SetEntityHealth(ped, health)
    world.peds[ped].health, world.peds[ped].dead = health, health <= 0
end
function GetEntityHealth(ped) return world.peds[ped].health end
function GetEntityMaxHealth() return 200 end
function SetPedArmour(ped, armour) world.peds[ped].armour = armour end
function GetEntityCoords(ped) return world.peds[ped].at end
function SetEntityCoordsNoOffset(ped, x, y, z) world.peds[ped].at = vector3(x, y, z) end
function GetEntityHeading() return 0.0 end
function NetworkResurrectLocalPlayer(x, y, z)
    world.peds[1] = { at = vector3(x, y, z), health = 200, dead = false }
    world.risen = (world.risen or 0) + 1
end
function GetGroundZFor_3dCoord() return true, world.ground end
function GetActivePlayers() return world.players end
function GetPlayerPed(player) return world.peds[player + 1] and player + 1 or 0 end
function GetPlayerServerId(player) return player + 10 end
function GetPlayerFromServerId(id) return world.peds[id - 9] and id - 10 or -1 end
function Player(id) return { state = { isDead = world.peds[id - 9].dead } } end
function DisableAllControlActions() world.off = true end
function EnableControlAction(_, control) world.allowed[control] = true end
function CreateCam()
    world.cam = true
    return 7
end
function DestroyCam() world.cam = false end
function GetPedBoneCoords(ped)
    world.looks = ped
    return world.peds[ped].at
end
function SetCamCoord(_, x, y, z) world.camAt = vector3(x, y, z) end
function GetShapeTestResult() return 2, world.wall and 1 or 0, world.wall or vector3(0, 0, 0) end
function GetDisabledControlNormal() return 0.0 end
function IsDisabledControlJustPressed() return false end
function PushTimecycleModifier() world.grade = true end
function PopTimecycleModifier() world.grade = false end
function AddBlipForCoord()
    world.blips[#world.blips + 1] = true
    return #world.blips
end
function DoesBlipExist(blip) return world.blips[blip] end
function RemoveBlip(blip) world.blips[blip] = false end
function HasCollisionLoadedAroundEntity() return true end
function DoScreenFadeOut() world.dark = true end
function DoScreenFadeIn() world.dark = false end
function FreezeEntityPosition(_, on) world.frozen = on end
function GetStreetNameAtCoord(x) return x > 5000 and 0 or 5 end
function GetStreetNameFromHashKey() return "Alta Street" end
function GetNameOfZone() return "OCEANA" end
function GetLabelText(name) return "At " .. name end
function SetNewWaypoint(x, y) world.waypoints[#world.waypoints + 1] = { x, y } end
function SetNuiFocus(on) world.focus = on end
function PlaySoundFrontend() world.beeps = (world.beeps or 0) + 1 end
for _, name in ipairs({
    "SetCamFov", "RenderScriptCams", "PointCamAtCoord", "StartExpensiveSynchronousShapeTestLosProbe", "SetTimecycleModifier", "SetTimecycleModifierStrength", "HideHudAndRadarThisFrame",
    "ClearPedTasksImmediately", "RequestCollisionAtCoord", "ClearPedBloodDamage", "ResetPedVisibleDamage", "TaskTurnPedToFaceEntity",
    "SetBlipSprite", "SetBlipColour", "SetBlipScale", "SetBlipAsShortRange", "BeginTextCommandSetBlipName", "AddTextComponentSubstringPlayerName", "EndTextCommandSetBlipName",
}) do
    _G[name] = function() end
end

local function boot(change)
    now, threads = 100000, {}
    world = {
        handlers = {}, heard = {}, sent = {}, page = {}, nui = {}, commands = {}, mapped = {}, started = {}, allowed = {}, players = { 0 }, blips = {}, notes = {}, menus = {}, out = {}, items = {}, points = {}, waypoints = {},
        peds = { { at = vector3(0, 0, 10), health = 200, dead = false } }, ground = 0.0,
    }
    exports = setmetatable({
        raven_phone = {
            getWork = function(_, row) return (world.work or {})[row] or 0 end,
            buzzWork = function(_, row) world.buzzed = row end,
            canCallBack = function() return world.phone == true end,
            callBack = function(_, service, case)
                world.called = { service, case }
                return true
            end,
        },
        raven_notify = { push = function(_, options) world.notes[#world.notes + 1] = options end },
    }, { __call = function(_, name, fn) world.out[name] = fn end })
    Config, Console = nil, nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "death", "treatments", "calls", "dispatch" }) do
        load_module("raven_ambulance/config/config." .. file .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "features", "zones", "queue", "settings", "wait", "mode", "wire", "book" }) do
        load_module("raven_ambulance/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = { add = function(p) world.points[#world.points + 1] = p end, input = function(_, _, _, fn) world.press = fn end }
    load_module("raven_ambulance/config/functions/config.functions.client.lua")
    load_module("raven_ambulance/config/functions/config.phone.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.Progress = function(options)
        world.bar = options
        Wait(options.duration)
        return not options.stopped() and not world.cancel
    end
    Config.Hooks.StopProgress = function() end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "none", grade = 0 } end
    Config.FrameworkCount = function(item) return world.items[item] or 0 end
    Config.FrameworkItemLabel = function(name) return "The " .. name end
    Config.FrameworkWeaponLabel = function() return "Knuckle duster" end
    Config.FrameworkSpawned = function()
        world.spawns = (world.spawns or 0) + 1
        hear("esx:onPlayerSpawn")
    end
    Config.FrameworkMenu = function(name, data, submit)
        world.menus[name] = { data = data, pick = function(value)
            submit(value, { close = function() world.menus[name] = nil end })
        end }
        return true
    end
    Config.FrameworkMenuOpen = function(name) return world.menus[name] ~= nil end
    Config.FrameworkMenuClose = function(name) world.menus[name] = nil end
    for _, file in ipairs({ "camera", "screen", "keys", "down", "dispatch", "medic", "main" }) do
        load_module("raven_ambulance/client/" .. file .. ".lua")
    end
    hear("onClientResourceStart", "raven_ambulance")
    world.nui.ready({}, function(value) world.config = value end)
end

local function go(row, mode)
    local full = { left = 180, since = 0, giveup = 180, medics = 3, members = 4, call = 0, ring = 0, called = false, expires = true }
    for key, value in pairs(row or {}) do
        full[key] = value
    end
    hear("raven_ambulance:down", MedicWire.down.pack(full), mode and MedicMode.pack(MedicMode.read(mode), 0, os.time()) or nil, mode and 5 or nil)
end

local function key(name, up)
    world.commands[(up and "-" or "+") .. "raven_ambulance_" .. name]()
    step()
end

local function last(name)
    for i = #world.sent, 1, -1 do
        if world.sent[i][1] == "raven_ambulance:" .. name then
            return world.sent[i]
        end
    end
end

local function told(action)
    for i = #world.page, 1, -1 do
        if world.page[i].action == action then
            return world.page[i].value
        end
    end
end

local function duty(grade)
    hear("esx:setJob", { name = "ambulance", grade = grade or 1, onDuty = true })
end

test("the client says hello once it has a body, and not before", function()
    boot()
    eq(last("hello") ~= nil, true)
    boot()
    hear("esx:onPlayerLogout")
    go()
    eq({ world.out.isDown(), world.peds[1].dead }, { false, false })
end)

test("the server says down: the body falls, the screen comes, the controls go", function()
    boot()
    go({ left = 100, called = true })
    pass(50)
    eq({ world.out.isDown(), world.peds[1].dead, world.cam, world.grade, world.off }, { true, true, true, true, true })
    eq({ world.allowed[245], world.allowed[24] }, { true, nil })
    local view = world.page[#world.page].view
    eq({ view.style, view.left, view.called, view.members, view.keys.call, view.move, view.mode }, { "line", 100, true, 4, "K", true, nil })
    eq(world.heard[#world.heard], { "raven_ambulance:state", true, n = 2 })
    eq({ world.config.giveup, world.config.locale.call }, { 3000, "Call a medic" })
end)

test("a button only asks when it can be pressed, and not twice in a moment", function()
    boot()
    go()
    key("call")
    eq({ last("ask")[2], last("ask")[3] }, { MedicWire.ASK.call, nil })
    local count = #world.sent
    key("call")
    eq(#world.sent, count)
    boot()
    go({ call = 30, members = 0, medics = 1 })
    key("call")
    key("gang")
    eq(last("ask"), nil)
    pass(31000)
    key("call")
    eq(last("ask")[2], MedicWire.ASK.call)
    boot()
    go({ medics = false })
    key("call")
    eq(last("ask"), nil)
end)

test("giving up is held, letting go stops it", function()
    boot()
    go({ since = 200, giveup = 0 })
    key("leave")
    eq(told("hold"), { key = "leave", ms = 3000 })
    pass(1000)
    key("leave", true)
    eq(told("hold").ms, 0)
    pass(5000)
    eq(last("ask"), nil)
    key("leave")
    pass(3100)
    eq(last("ask")[2], MedicWire.ASK.giveup)
end)

test("the key of a button that has to wait does nothing", function()
    boot()
    go()
    key("leave")
    pass(4000)
    eq({ last("ask"), told("hold") }, { nil, nil })
end)

test("the pause menu keeps the keys, and hides the screen", function()
    boot()
    go({ giveup = 0 })
    key("leave")
    world.paused = true
    pass(100)
    eq(told("hidden"), true)
    key("call")
    eq({ last("ask"), told("hold").ms }, { nil, 0 })
    world.paused = false
    pass(100)
    eq(told("hidden"), false)
end)

test("the buttons of an event carry their place and the number of the death", function()
    boot()
    go({ giveup = false, members = 0 }, {
        name = "airdrop", lives = 1, actions = { { id = "a", kind = "respawn", wait = 2 }, { id = "b", kind = "leave", hold = 1 }, { id = "c", kind = "custom", on = false } },
    })
    key("respawn")
    key("move")
    key("vote")
    eq({ last("ask"), last("move") }, {})
    pass(2100)
    key("respawn")
    eq({ last("ask")[2], last("ask")[3] }, { MedicWire.PLUS + 1, 5 })
    key("leave")
    pass(1100)
    eq(last("ask")[2], MedicWire.PLUS + 2)
end)

test("a refresh keeps the screen and does not start over", function()
    boot()
    go()
    local count = #world.heard
    go({ left = 60, called = true })
    eq({ world.page[#world.page].view.left, #world.heard, world.cam }, { 60, count, true })
    go({ left = 60, giveup = 0 })
    key("leave")
    go({ left = 60, giveup = 0 })
    pass(3100)
    eq(last("ask")[2], MedicWire.ASK.giveup)
end)

test("a button that is held is let go when its place gets another action, and follows its own", function()
    local a, b, c = { id = "a", kind = "leave", hold = 2 }, { id = "b", kind = "custom" }, { id = "c", kind = "custom", key = "leave", hold = 2 }
    boot()
    go({ giveup = false }, { name = "airdrop", actions = { a, b } })
    key("leave")
    pass(500)
    go({ giveup = false }, { name = "airdrop", actions = { c } })
    eq(told("hold").ms, 0)
    pass(3000)
    eq(last("ask"), nil)
    boot()
    go({ giveup = false }, { name = "airdrop", actions = { a, b } })
    key("leave")
    pass(500)
    go({ giveup = false }, { name = "airdrop", actions = { b, a } })
    pass(2000)
    eq(last("ask")[2], MedicWire.PLUS + 2)
end)

test("the revive of another script that the server accepts takes the screen away", function()
    boot()
    go()
    world.peds[1].health, world.peds[1].dead = 200, false
    hear("raven_ambulance:accepted")
    pass(100)
    eq({ world.out.isDown(), world.cam, world.page[#world.page].action, world.risen }, { false, false, "hide", nil })
end)

test("a stop while somebody is moved gives back the picture and the body", function()
    boot()
    go()
    hear("raven_ambulance:up", 100, false, { 300.0, -500.0, 40.0, 90.0 })
    eq(world.dark, true)
    hear("onResourceStop", "raven_ambulance")
    eq({ world.dark, world.frozen }, { false, false })
end)

test("getting up here gives back the body, the view and the controls", function()
    boot()
    go()
    hear("raven_ambulance:up", 20, false, false)
    pass(1000)
    eq({ world.out.isDown(), world.peds[1].health, world.peds[1].dead, world.cam, world.grade, world.risen, world.spawns }, { false, 120, false, false, false, 1, 1 })
    eq({ world.page[#world.page].action, last("risen") ~= nil }, { "hide", true })
    world.off = false
    pass(200)
    eq({ world.off, world.heard[#world.heard][2] }, { false, false })
end)

test("getting up somewhere else, with armour", function()
    boot()
    go()
    hear("raven_ambulance:up", 100, 50, { 300.0, -500.0, 40.0, 90.0 })
    pass(1500)
    eq({ world.peds[1].at.x, world.peds[1].health, world.peds[1].armour }, { 300.0, 200, 50 })
end)

test("a treatment adds health, and nothing to a dead body", function()
    boot()
    world.peds[1].health = 120
    hear("raven_ambulance:heal", 50)
    eq(world.peds[1].health, 170)
    hear("raven_ambulance:heal", 100, 30)
    eq({ world.peds[1].health, world.peds[1].armour }, { 200, 30 })
    world.peds[1].dead, world.peds[1].health = true, 0
    hear("raven_ambulance:heal", 100)
    eq(world.peds[1].health, 0)
end)

test("a stuck body goes up a little, one under the map back on the ground", function()
    boot()
    hear("raven_ambulance:moved")
    eq(world.peds[1].at.z, 10)
    go()
    key("move")
    eq(last("move") ~= nil, true)
    hear("raven_ambulance:moved")
    eq(world.peds[1].at.z, 10.5)
    world.peds[1].at = vector3(0, 0, -40)
    hear("raven_ambulance:moved")
    eq(world.peds[1].at.z, 0.5)
    local count = #world.sent
    pass(2000)
    key("move")
    eq(#world.sent, count)
end)

test("the camera stays in front of a wall", function()
    boot()
    go()
    pass(3000)
    local far = #(world.camAt - vector3(0, 0, 10.35))
    world.wall = vector3(0, 1.0, 10.35)
    pass(50)
    eq({ far, #(world.camAt - vector3(0, 0, 10.35)) }, { 3, 0 })
end)

test("a teammate is watched while they stand, others never", function()
    boot()
    world.players = { 0, 1, 2 }
    world.peds[2] = { at = vector3(5, 0, 10), health = 200, dead = false }
    world.peds[3] = { at = vector3(9, 0, 10), health = 200, dead = false }
    go(nil, { name = "battle", style = "battle", watch = true, team = { 11, 12 }, actions = {} })
    hear("raven_ambulance:team", 2, 2, 5, { 11, 12, 40 }, { "Ivy", "Rowan", "Far" })
    key("next")
    pass(50)
    eq({ told("watch"), world.looks }, { "Ivy", 2 })
    world.peds[2].dead = true
    pass(100)
    eq({ told("watch"), world.looks }, { "Rowan", 3 })
    key("next")
    pass(50)
    eq({ told("watch"), world.looks }, { false, 1 })
    key("back")
    eq(told("watch"), "Rowan")
    hear("raven_ambulance:team", 0, 2, false, {}, {})
    pass(50)
    eq({ told("watch"), world.looks }, { false, 1 })
end)

test("without the screen there is only a message, and the keys still work", function()
    boot(function(config)
        config.Features.screen = false
    end)
    go()
    pass(100)
    eq({ #world.page, world.cam, world.grade, world.notes[1][3], world.notes[1][1] }, { 0, nil, nil, "time_left", "You get up in 3:00" })
    key("call")
    eq(last("ask")[2], MedicWire.ASK.call)
end)

test("the menu is for medics on duty who stand", function()
    boot()
    eq(world.out.openMenu(), false)
    duty()
    eq(world.out.openMenu(), true)
    eq(world.menus.medic_main.data.title, "Medics")
    world.commands[Config.Menu.command]()
    eq(world.menus.medic_main, nil)
    hear("esx:setJob", { name = "ambulance", grade = 1, onDuty = false })
    eq(world.out.openMenu(), false)
    duty()
    go()
    eq(world.out.openMenu(), false)
end)

test("the menu shows what is there, and asks for the nearest who fits", function()
    boot()
    duty()
    world.items.med_kit = 6
    world.players = { 0, 1, 2 }
    world.peds[2] = { at = vector3(1, 0, 10), health = 150, dead = false }
    world.peds[3] = { at = vector3(2, 0, 10), health = 0, dead = true }
    world.out.openMenu()
    local rows = {}
    for _, row in ipairs(world.menus.medic_main.data.elements) do
        rows[row.value] = row.right or true
    end
    eq({ rows.revive, rows.group, rows.carry, rows.bill, rows.saline }, { "The med_kit 6", "1", nil, nil, "None left" })
    world.menus.medic_main.pick("revive")
    eq(world.menus.medic_price.data.elements[2], { label = "Outside the city", right = "$2,000", rightStyle = "strong", value = 2 })
    world.menus.medic_price.pick(2)
    eq(last("do"), { "raven_ambulance:do", MedicWire.DOES.revive, 12, 2, n = 4 })
    eq(world.menus, {})
    world.out.openMenu()
    world.menus.medic_main.pick("heal")
    eq(last("do")[3], 11)
    world.peds[3].dead = false
    world.out.openMenu()
    world.menus.medic_main.pick("revive")
    world.menus.medic_price.pick(1)
    eq(world.notes[#world.notes][3], "nobody")
end)

test("the bar runs while the server works, and stopping it is told", function()
    boot()
    hear("raven_ambulance:work", MedicWire.DOES.revive, 5000, nil)
    eq({ world.bar.label, world.bar.duration }, { "Bringing them back", 5000 })
    pass(5100)
    eq(last("stop"), nil)
    world.cancel = true
    hear("raven_ambulance:work", MedicWire.DOES.heal, 1000, nil)
    pass(1100)
    eq({ last("stop") ~= nil, world.notes[#world.notes][3] }, { true, "cancelled" })
    boot()
    hear("raven_ambulance:work", MedicWire.DOES.heal, 1000, nil)
    hear("raven_ambulance:work", false)
    pass(1100)
    eq({ last("stop"), #world.notes }, { nil, 0 })
end)

test("calls stand on the map until they end, those of the gang for a while", function()
    boot()
    hear("raven_ambulance:call", 7, MedicWire.CALL.medic, "Ivy", 1.0, 2.0, 3.0)
    eq({ world.blips[1], world.notes[1] }, { true, { "Ivy needs a medic", "info", "call_medic" } })
    hear("raven_ambulance:call", 7, MedicWire.CALL.medic, "Ivy", 1.0, 2.0, 3.0, true)
    eq({ world.blips[1], world.blips[2], #world.notes }, { false, true, 1 })
    hear("raven_ambulance:callEnd", 7)
    eq(world.blips[2], false)
    hear("raven_ambulance:call", 8, MedicWire.CALL.gang, "Ivy", 1.0, 2.0, 3.0)
    pass(Config.Calls.gang.seconds * 1000 + 100)
    eq(world.blips[3], false)
    hear("raven_ambulance:call", 9, MedicWire.CALL.medic, "Ivy", 1.0, 2.0, 3.0)
    hear("raven_ambulance:callEnd")
    eq(world.blips[4], false)
end)

test("a call the medic turned off on the phone is only on the map, its sound and message can be off alone", function()
    boot()
    world.started.raven_phone, world.started.raven_notify = true, true
    local function ring(bits)
        world.work, world.buzzed = { down = bits }, nil
        hear("raven_ambulance:call", 7, MedicWire.CALL.medic, "Ivy", 1.0, 2.0, 3.0)
        return { #world.blips, #world.notes, world.buzzed }
    end
    eq(ring(1), { 1, 0 })
    eq(ring(8), { 2, 0, "down" })
    eq(ring(2), { 3, 1, "down" })
    eq(world.notes[1], { text = "Ivy needs a medic", kind = "info", sound = false })
    eq(ring(0), { 4, 2, "down" })
end)

test("a medic whose gang is called as well keeps the call of the medics", function()
    boot()
    hear("raven_ambulance:call", 7, MedicWire.CALL.medic, "Ivy", 1.0, 2.0, 3.0)
    hear("raven_ambulance:call", 7, MedicWire.CALL.gang, "Ivy", 1.0, 2.0, 3.0)
    pass(Config.Calls.gang.seconds * 1000 + 100)
    eq({ world.blips[1], world.blips[2] }, { true, false })
    hear("raven_ambulance:call", 7, MedicWire.CALL.gang, "Ivy", 1.0, 2.0, 3.0)
    hear("raven_ambulance:callEnd", 7)
    eq({ world.blips[1], world.blips[3] }, { false, false })
end)

local function center(config)
    for _, name in ipairs({ "dispatch", "zones", "history", "stats", "blacklist" }) do
        config.Features[name] = true
    end
end

local function case(n, more)
    local row = { n = n, name = "Ivy", x = 30.0, y = 40.0, z = 10.0, left = 600, count = 1, want = 1, medics = 0, seconds = 15 }
    for name, value in pairs(more or {}) do
        row[name] = value
    end
    return row
end

local function board(more)
    local out = {
        full = true, now = 500, cases = MedicWire.case.packAll({ { n = 4, name = "Ivy", x = 30, y = 40, called = 400, calls = 1, count = 1, want = 1, medics = {} } }),
        medics = MedicWire.medic.packAll({ { id = 10, name = "Rosa", state = MedicWire.STATE.queue, since = 300, place = 1 } }), moves = { 10, 0, 0, 90 }, info = { true, 3, 200 }, me = { 10, true, true },
    }
    for name, value in pairs(more or {}) do
        out[name] = value
    end
    return out
end

local function ops(name)
    local count = 0
    for _, entry in ipairs(world.sent) do
        if entry[1] == "raven_ambulance:dispatch" and entry[2] == MedicWire.OP[name] then
            count = count + 1
        end
    end
    return count
end

local function click(name, data)
    local answer
    world.nui[name](data or {}, function(value) answer = value end)
    step()
    return answer
end

test("with everything of the dispatch off there is no window, no key and no entry in the menu", function()
    boot()
    duty()
    eq({ world.commands.dispatch, world.commands["+raven_ambulance_take"], world.nui.op, world.config.window }, {})
    eq(world.out.openDispatch(), false)
    world.out.openMenu()
    eq(world.menus.medic_main.data.elements[1].value, "card")
    eq(ops("open"), 0)
end)

test("the window opens with the first board, only for a medic on duty who stands", function()
    boot(center)
    eq(world.out.openDispatch(), false)
    hear("raven_ambulance:board", board())
    eq({ told("board"), world.focus }, {})
    duty()
    eq({ world.out.openDispatch(), ops("open"), told("board") }, { true, 1, nil })
    hear("raven_ambulance:board", board())
    local got = told("board")
    eq({ world.focus, got.cases[1].name, got.cases[1].street, got.medics[1].state }, { true, "Ivy", "Alta Street", "queue" })
    hear("raven_ambulance:board", { now = 501, moves = { 10, 5, 5, 90 } })
    eq(told("board").moves[2], 5)
    eq({ world.out.openDispatch(), told("board"), world.focus, ops("close") }, { false, false, false, 1 })
    local count = #world.page
    hear("raven_ambulance:board", { now = 502 })
    eq(#world.page, count)
end)

test("whoever asked for help on the phone is called back from the case, the window makes room for the phone", function()
    local function look(phone)
        boot(center)
        world.started.raven_phone, world.phone = true, phone
        duty()
        world.out.openDispatch()
        local cases = { { n = 4, name = "", x = 30, y = 40, called = 400, calls = 1, count = 1, want = 1, medics = {}, service = true, call = 6 }, { n = 5, name = "Ivy", x = 1, y = 2, called = 400, calls = 1, count = 1, want = 1, medics = {} } }
        hear("raven_ambulance:board", board({ cases = MedicWire.case.packAll(cases) }))
        return told("board").cases
    end
    eq({ look(false)[1].call }, {})
    local cases = look(true)
    eq({ cases[1].call, cases[2].call }, { 6, nil })
    click("callBack", { id = 6 })
    eq({ world.called, world.focus, told("board") }, { { "ambulance", 6 }, false, false })
    world.called = nil
    click("callBack", { id = 6 })
    eq(world.called, nil)
end)

test("the window closes when the medic goes off duty, falls, or the server says so", function()
    boot(center)
    for i, stop in ipairs({
        function() hear("esx:setJob", { name = "ambulance", grade = 1, onDuty = false }) end,
        function()
            go()
            hear("raven_ambulance:state", true)
        end,
        function() hear("raven_ambulance:board", false) end,
        function() click("close") end,
    }) do
        if i == 3 then
            boot(center)
        end
        duty()
        world.out.openDispatch()
        hear("raven_ambulance:board", board())
        eq(world.focus, true, "number " .. i)
        stop()
        eq({ world.focus, told("board") }, { false, false }, "number " .. i)
    end
    eq(ops("close"), 1)
end)

test("the page can only ask for what the window has, and gets an answer in any case", function()
    boot(center)
    duty()
    eq(click("page", { name = "history" }), { failed = true })
    click("op", { name = "take", a = 4 })
    eq(ops("take"), 0)
    world.out.openDispatch()
    hear("raven_ambulance:board", board())
    click("op", { name = "take", a = 4 })
    click("op", { name = "fly" })
    eq({ ops("take"), last("dispatch")[3] }, { 1, 4 })
    eq(click("page", { name = "money" }), { failed = true })
    local rows
    world.nui.page({ name = "history", options = { mine = true } }, function(value) rows = value end)
    local sent = last("page")
    eq({ sent[3], sent[4] }, { MedicWire.PAGE.history, { mine = true } })
    hear("raven_ambulance:paged", sent[2] + 1, { rows = {} })
    eq(rows, nil)
    hear("raven_ambulance:paged", sent[2], { rows = MedicWire.old.packAll({ { id = 3, at = 100, name = "Ivy", how = MedicWire.END.giveup } }), more = true })
    eq({ rows.rows[1].how, rows.rows[1].name, rows.more }, { "giveup", "Ivy", true })
    local late, times = nil, 0
    world.nui.page({ name = "stats" }, function(value) late, times = value, times + 1 end)
    pass(8100)
    eq(late, { failed = true })
    hear("raven_ambulance:paged", last("page")[2], { rows = {} })
    eq(times, 1)
end)

test("a medic who is asked takes or passes with a key, without a question the keys do nothing", function()
    boot(center)
    duty()
    key("take")
    key("pass")
    key("more")
    eq(last("dispatch"), nil)
    hear("raven_ambulance:offer", MedicWire.job.pack(case(4)))
    pass(50)
    eq({ told("offer").street, told("offer").zone, told("offer").meters, told("far"), world.beeps }, { "Alta Street", 2, 50, 50, 1 })
    key("take")
    eq({ last("dispatch")[2], last("dispatch")[3] }, { MedicWire.OP.take, 4 })
    key("pass")
    eq(ops("pass"), 1)
    world.paused = true
    key("take")
    pass(600)
    eq({ ops("take"), told("cardsHidden") }, { 1, true })
    world.paused = false
    hear("raven_ambulance:offer", false)
    key("take")
    eq({ ops("take"), told("offer") }, { 1, false })
    pass(600)
    eq(told("cardsHidden"), false)
end)

test("the question can come without its sound, and somebody who only called says so", function()
    boot(center)
    duty()
    world.started.raven_phone, world.work = true, { queue = 2 }
    local entry = case(4)
    entry.name, entry.service = "", true
    hear("raven_ambulance:offer", MedicWire.job.pack(entry))
    eq({ world.beeps, world.buzzed, told("offer").name, told("offer").note }, { nil, "queue", "Hidden number", "Called for help, is not down" })
end)

test("the way to a case is set once, the distance follows, and nothing runs without a card", function()
    boot(center)
    duty()
    hear("raven_ambulance:job", MedicWire.job.pack(case(4)))
    hear("raven_ambulance:job", MedicWire.job.pack(case(4, { medics = 2 })))
    eq({ world.waypoints, told("job").medics }, { { { 30.0, 40.0 } }, 2 })
    world.peds[1].at = vector3(30, 0, 10)
    pass(600)
    eq(told("far"), 40)
    key("more")
    eq(ops("more"), 1)
    hear("raven_ambulance:job", MedicWire.job.pack(case(9, { x = 6000.0 })))
    eq({ #world.waypoints, told("job").street }, { 2, "At OCEANA" })
    hear("raven_ambulance:job", false)
    pass(1000)
    eq(#threads, 0)
end)

test("the place in the queue is on the screen until the medic goes off duty", function()
    boot(center)
    duty()
    hear("raven_ambulance:queue", 2, 5, 1)
    eq(told("queue"), { 2, 5, 1 })
    hear("esx:setJob", { name = "police", grade = 1, onDuty = true })
    eq(told("cards"), false)
    pass(1000)
    eq(#threads, 0)
end)

test("the cards do not need the screen of the dead, what belongs to that stays away", function()
    boot(function(config)
        center(config)
        config.Features.screen = false
    end)
    duty()
    hear("raven_ambulance:queue", 1, 1, 0)
    hear("raven_ambulance:line", MedicWire.LINE.place, 2, 5)
    eq({ told("queue"), told("line") }, { { 1, 1, 0 }, nil })
end)

test("somebody who called hears where the call stands", function()
    boot(center)
    go({ called = true })
    hear("raven_ambulance:line", MedicWire.LINE.coming, "Rosa", 640)
    eq(told("line"), { kind = "coming", a = "Rosa", b = 640 })
end)

test("the page gets the zones and the keys once", function()
    boot(center)
    local window = world.config.window
    eq({ window.zones[2], window.zones[4].areas, window.history, window.side, window.top, window.picture }, {
        { label = "In the city", price = 1500, areas = { { -2300, -3700, 1500, 480 } } }, false, true, "left", 34, false,
    })
    eq(world.config.keys, { take = "K", pass = "K", more = "K" })
    boot(function(config)
        config.Features.history = true
    end)
    eq({ world.config.window.dispatch, world.config.window.history, world.config.window.zones, world.commands["+raven_ambulance_take"] }, { false, true, {}, nil })
end)

test("with zones the medic has the price of the zone, and the ones that always go", function()
    boot(center)
    duty()
    world.players = { 0, 1 }
    world.peds[2] = { at = vector3(1, 0, 10), health = 0, dead = true }
    world.out.openMenu()
    eq(world.menus.medic_main.data.elements[1], { label = "Dispatch", value = "dispatch" })
    world.menus.medic_main.pick("revive")
    local list = world.menus.medic_price.data.elements
    eq(list[1], { label = "In the city", right = "$1,500", rightStyle = "strong", value = 0 })
    for i = 2, #list do
        eq(Config.Prices[list[i].value].always, true)
    end
    world.menus.medic_price.pick(0)
    eq(last("do"), { "raven_ambulance:do", MedicWire.DOES.revive, 11, 0, n = 4 })
end)

test("the menu opens the window", function()
    boot(center)
    duty()
    world.out.openMenu()
    world.menus.medic_main.pick("dispatch")
    eq({ world.menus, ops("open") }, { {}, 1 })
end)

test("stopping the resource leaves nothing behind", function()
    boot()
    go()
    hear("raven_ambulance:call", 7, MedicWire.CALL.medic, "Ivy", 1.0, 2.0, 3.0)
    hear("onResourceStop", "raven_ambulance")
    eq({ world.cam, world.grade, world.blips[1] }, { false, false, false })
end)
