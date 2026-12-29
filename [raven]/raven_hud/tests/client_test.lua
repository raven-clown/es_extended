local world

function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_hud" end
function GetInvokingResource() return world.caller end
function GetResourceState(name) return world.running[name] and "started" or "missing" end
function CreateThread(fn)
    local thread = coroutine.create(fn)
    local ok, wait = coroutine.resume(thread)
    assert(ok, wait)
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = { thread, world.time + wait }
    end
end
function Wait(ms)
    if coroutine.isyieldable() then
        coroutine.yield(ms)
    end
end
function AddEventHandler(name, fn)
    world.handlers[name] = world.handlers[name] or {}
    table.insert(world.handlers[name], fn)
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function TriggerEvent(name, ...) world.told[#world.told + 1] = { name, ... } end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function RegisterNUICallback(name, fn) world.nui[name] = fn end
function SendNUIMessage(message)
    world.messages = world.messages + 1
    if message.action == "sound" then
        world.sounds[#world.sounds + 1] = message.name
        return
    end
    for group, values in pairs(message) do
        if group ~= "action" then
            world.page[group] = world.page[group] or {}
            for name, value in pairs(values) do
                world.page[group][name] = value
            end
        end
    end
end
function SetNuiFocus(on) world.focus = on end
function SetNuiFocusKeepInput(on) world.keep = on end
function IsNuiFocused() return world.focus == true end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
function GetResourceKvpString(key) return world.kvp[key] end
function SetResourceKvp(key, value) world.kvp[key] = value end
function AddStateBagChangeHandler(key, _, fn) world.bags[key] = fn end
function GetStateBagValue() end
function joaat(name) return "hash:" .. name end

function PlayerPedId() return 1 end
function PlayerId() return 0 end
function GetPlayerServerId() return 204 end
function IsPauseMenuActive() return world.paused and 1 or false end
function IsScreenFadedOut() return world.dark == true end
function IsPlayerSwitchInProgress() return false end
function GetEntityHealth() return world.health end
function GetEntityMaxHealth() return 200 end
function GetPedArmour() return 45 end
function GetPlayerMaxArmour() return 100 end
function GetPlayerSprintStaminaRemaining() return 18.0 end
function IsPedSwimmingUnderWater() return world.under == true end
function GetPlayerUnderwaterTimeRemaining() return world.air end
function GetClockHours() return 21 end
function GetClockMinutes() return 14 end
function GetLocalTime() return 2026, 12, 29, 1, 2, 3 end

function GetActiveScreenResolution() return 1920, 1080 end
function SetScriptGfxAlign() end
function ResetScriptGfxAlign() end
function GetScriptGfxPosition() return 0.025, 0.975 end
function SetMinimapComponentPosition(name) world.placed[name] = (world.placed[name] or 0) + 1 end
function SetBigmapActive() end
function IsRadarHidden() return not world.radar end
function DisplayRadar(on) world.radar = on end
function RequestScaleformMovie() return 5 end
function HasScaleformMovieLoaded() return true end
function BeginScaleformMovieMethod() end
function ScaleformMovieMethodAddParamInt() end
function EndScaleformMovieMethod() end

local function car() return world.vehicles[world.vehicle] end
function GetVehiclePedIsIn() return world.vehicle end
function IsPedInAnyVehicle() return world.vehicle ~= 0 end
function GetPedInVehicleSeat(vehicle, seat) return vehicle == world.vehicle and seat == world.seat and 1 or 0 end
function IsVehicleSeatFree(_, seat) return seat ~= world.seat and seat ~= world.other end
function GetEntityModel(vehicle) return world.vehicles[vehicle].model end
function GetVehicleModelNumberOfSeats() return 4 end
function GetVehicleClass(vehicle) return world.vehicles[vehicle].class end
function IsThisModelAQuadbike() return false end
function GetVehicleEstimatedMaxSpeed() return 60.0 end
function GetVehicleHighGear() return 6 end
function GetVehicleHandlingFloat() return 65.0 end
function GetEntitySpeed() return world.speed / 3.6 end
function GetEntitySpeedVector() return { x = 0.0, y = world.speed / 3.6, z = 0.0 } end
function GetIsVehicleEngineRunning() return car().engine end
function GetVehicleCurrentRpm() return 0.66 end
function GetVehicleCurrentGear() return 4 end
function GetVehicleIndicatorLights() return 1 end
function GetVehicleHandbrake() return false end
function GetVehicleWheelBrakePressure() return 0.0 end
function GetVehicleLightsState() return 1, 1, 0 end
function GetEntityHeading() return 90.0 end
function GetEntityCoords() return { x = 0.0, y = 0.0, z = 1240.0 } end
function GetVehicleFuelLevel() return car().fuel end
function GetVehicleEngineHealth() return 910.0 end
function GetVehicleDoorLockStatus() return 1 end
function GetTyreHealth() return 1000.0 end
function IsVehicleTyreBurst(_, id) return id == car().burst end
function GetIsDoorValid(_, door) return door ~= 3 end
function GetVehicleDoorAngleRatio(vehicle, door) return world.vehicles[vehicle].open[door] and 1.0 or 0.0 end
function SetVehicleDoorOpen(vehicle, door) world.vehicles[vehicle].open[door] = true end
function SetVehicleDoorShut(vehicle, door) world.vehicles[vehicle].open[door] = nil end
function SetVehicleEngineOn(vehicle, on) world.vehicles[vehicle].engine = on end
function SetPedIntoVehicle(_, _, seat) world.seat = seat end
function RollDownWindow(_, index) world.windows[index] = "down" end
function RollUpWindow(_, index) world.windows[index] = "up" end
function SetVehicleIndicatorLights(_, side, on) world.blink[side] = on end
function NetworkDoesNetworkIdExist(id) return id > 1000 end
function NetworkGetEntityFromNetworkId(id) return id - 1000 end
function DoesEntityExist(vehicle) return world.vehicles[vehicle] ~= nil end
function GetEntityFromStateBagName() return world.appears or 0 end
function Entity(vehicle) return { state = world.vehicles[vehicle].state or {} } end
function IsEntityAVehicle(vehicle) return world.vehicles[vehicle].ped == nil end
function GetGamePool() return { 7, 8, 9 } end
function NetworkGetEntityIsNetworked(vehicle) return vehicle ~= 9 end
function NetworkGetNetworkIdFromEntity(vehicle) return vehicle + 1000 end
function IsEntityDead() return world.health == 0 and 1 or false end
function GetLabelText() return "Riata" end
function GetDisplayNameFromVehicleModel() return "RIATA" end
function GetVehicleNumberPlateText() return " RVN 509 " end
function SetFlyThroughWindscreenParams(speed) world.throw = speed end
function ResetFlyThroughWindscreenParams() world.throw = nil end
function SetPedConfigFlag(_, flag, on) world.flags[flag] = on end
function DisableControlAction(_, control) world.blocked[control] = world.time end
function IsDisabledControlJustPressed() return false end
function DisablePlayerFiring() end

local function boot(tweak)
    world = {
        time = 1000, running = { raven_core = true }, threads = {}, handlers = {}, told = {}, sent = {}, nui = {}, page = {}, sounds = {}, messages = 0,
        commands = {}, keys = {}, kvp = {}, bags = {}, placed = {}, radar = true, vehicle = 0, seat = -1, speed = 0, health = 186, air = 10.0,
        windows = {}, blink = {}, flags = {}, blocked = {}, api = {}, moves = {}, loaded = true,
        vehicles = { [7] = { class = 1, model = 70, open = {}, engine = true, fuel = 64.0 }, [8] = { class = 8, model = 80, open = {}, engine = true, fuel = 50.0, burst = 4 }, [9] = { class = 13, model = 90, open = {} } },
    }
    LocalPlayer = { state = {} }
    GlobalState = { hudDuty = { 12, 4 } }
    exports = setmetatable({
        raven_core = {
            getSharedObject = function() return { IsPlayerLoaded = function() return world.loaded end } end,
            getStatus = function(_, name) return name == "hunger" and 72 or 54 end,
        },
        raven_notify = { move = function(_, position, x, y) world.moves[position] = x and { x, y } or "home" end },
        raven_police = { isCuffed = function() return world.cuffed == true end },
    }, { __call = function(_, name, fn) world.api[name] = fn end })
    Console, Config, RavenHooks = nil, nil, nil
    local manifest = __read("raven_hud/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "client/page.lua" and tweak then
                tweak(Config, world)
            end
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_hud/" .. path)
        end
    end
    world.nui.ready(nil, function(setup) world.setup = setup end)
end

local function pass(ms)
    local till = world.time + ms
    while world.time < till do
        world.time = world.time + 10
        local threads = world.threads
        world.threads = {}
        for _, entry in ipairs(threads) do
            if entry[2] <= world.time then
                local ok, wait = coroutine.resume(entry[1])
                assert(ok, wait)
                entry[2] = world.time + (wait or 0)
            end
            if coroutine.status(entry[1]) ~= "dead" then
                world.threads[#world.threads + 1] = entry
            end
        end
    end
end

local function fire(name, ...)
    for _, fn in ipairs(world.handlers[name] or {}) do
        fn(...)
    end
end

local function drive(vehicle, seat, speed)
    world.vehicle, world.seat, world.speed = vehicle, seat or -1, speed or 0
    pass(600)
end

local function last(list) return list[#list] end

test("the plate has everything about the player", function()
    boot()
    pass(300)
    eq(world.page.me, { hp = 86, armour = 45, run = 82, id = 204, date = "29/12/2026", clock = "21:14", food = 72, water = 54, air = false })
    eq(world.page.duty, { police = 12, medics = 4 })
    eq(world.page.voice, { range = false, name = false })
    eq({ world.page.view.shown, world.page.view.car, world.page.view.mode }, { true, false, "corner" })
end)

test("nothing goes to the page while nothing changes", function()
    boot()
    pass(300)
    local before = world.messages
    pass(5000)
    eq(world.messages, before)
    world.health = 150
    pass(300)
    eq({ world.messages, world.page.me.hp }, { before + 1, 50 })
end)

test("air only shows under water and counts from the longest breath", function()
    boot()
    world.under, world.air = true, 20.0
    pass(300)
    eq(world.page.me.air, 100)
    world.air = 5.0
    pass(300)
    eq(world.page.me.air, 25)
    world.under = false
    pass(300)
    eq(world.page.me.air, false)
end)

test("food and water come with the event of the framework", function()
    boot()
    fire("esx:status:tick", { hunger = 14.4, thirst = 38 })
    pass(300)
    eq({ world.page.me.food, world.page.me.water }, { 14, 38 })
    fire("esx:status:tick", { thirst = 38 })
    pass(300)
    eq({ world.page.me.food, world.page.me.water }, { false, 38 })
end)

test("the voice comes and goes with its resource", function()
    boot()
    world.running["pma-voice"] = true
    world.bags.proximity(nil, nil, { index = 2, distance = 3.0, mode = "Normal" })
    eq(world.page.voice, { range = 2, name = "Normal" })
    fire("onClientResourceStop", "pma-voice")
    eq(world.page.voice, { range = false, name = false })
end)

test("a car fills the dials, and they are gone on foot", function()
    boot()
    drive(7, -1, 128)
    local car = world.page.car
    eq({ car.kind, car.speed, car.gear, car.rpm, car.fuel, car.body, car.turn, car.lamp, car.top, car.gears }, { "car", 128, 4, 5.3, 64, 91, 1, 1, 280, 6 })
    eq({ car.tyres, car.doors, car.lock, car.hand }, { { 100, 100, 100, 100 }, 0, false, false })
    eq(world.page.view.car, true)
    drive(0)
    eq(world.page.view.car, false)
    local before = world.messages
    pass(3000)
    eq(world.messages, before)
end)

test("a bike has two tyres and no belt, a bicycle only a speed", function()
    boot()
    drive(8, -1, 60)
    eq({ world.page.car.kind, world.page.car.tyres, world.page.car.belt }, { "bike", { 100, 0 }, 0 })
    drive(9, -1, 19)
    eq({ world.page.car.kind, world.page.car.speed }, { "slow", 19 })
end)

test("a fuel script can answer for the tank", function()
    boot()
    Config.Hooks.Fuel = function() return 33.4 end
    drive(7)
    eq(world.page.car.fuel, 33)
end)

test("the map shows in a vehicle only and goes back when we stop", function()
    boot()
    pass(300)
    eq(world.radar, false)
    drive(7)
    eq({ world.radar, world.page.view.map, world.placed.minimap }, { true, true, 1 })
    fire("onResourceStop", "raven_hud")
    eq(world.placed.minimap, 2)
end)

test("without the map feature the radar of the game is left alone", function()
    boot(function(config) config.Features.map = false end)
    pass(300)
    eq({ world.radar, world.page.view.map, world.placed.minimap }, { true, false })
end)

test("several resources hide it, it comes back with the last one", function()
    boot()
    pass(300)
    world.caller = "raven_phone"
    world.api.hide(true)
    world.caller = "raven_skin"
    world.api.hide(true)
    eq({ world.page.view.shown, world.api.isShown() }, { false, false })
    world.api.hide(false)
    eq(world.page.view.shown, false)
    fire("onClientResourceStop", "raven_phone")
    eq(world.page.view.shown, true)
end)

test("it hides by itself in the pause menu, in the dark and while down", function()
    for _, case in ipairs({ "paused", "dark" }) do
        boot()
        world[case] = true
        pass(300)
        eq(world.page.view.shown, false)
        world[case] = false
        pass(300)
        eq(world.page.view.shown, true)
    end
    boot()
    world.running.raven_ambulance = true
    LocalPlayer.state.isDead = true
    pass(300)
    eq(world.page.view.shown, false)
    boot(function(config) config.Features.hide = { down = false } end)
    world.running.raven_ambulance = true
    LocalPlayer.state.isDead = true
    pass(300)
    eq(world.page.view.shown, true)
end)

test("without a script for it the game says who is down", function()
    boot()
    drive(7)
    world.commands.belt()
    world.health = 0
    pass(300)
    eq({ world.page.view.shown, world.api.openPanel(), world.api.setBelt(false) }, { false, false, false })
    world.health = 200
    pass(300)
    eq({ world.page.view.shown, world.api.openPanel() }, { true, true })
end)

test("the panel lets go of a player who goes down, also when the rest stays", function()
    boot(function(config) config.Features.hide = false end)
    drive(7)
    world.commands.carpanel()
    eq(world.focus, true)
    world.health = 0
    pass(1000)
    eq({ world.focus, world.page.view.shown }, { false, true })
end)

test("the panel knows doors, tyres and the lock without the dials", function()
    boot(function(config) config.Features.dials = false end)
    world.vehicles[7].open[1] = true
    world.vehicles[7].burst = 5
    drive(7)
    world.commands.carpanel()
    eq({ world.page.panel.doors, world.page.panel.tyres, world.page.panel.lock, world.page.car }, { 2, { 100, 100, 100, 0 }, false, nil })
end)

test("before there is a character nothing shows", function()
    boot()
    world.loaded = false
    pass(300)
    eq(world.page.view.shown, false)
end)

test("the notifications make room for both layouts and go home", function()
    boot()
    pass(300)
    eq(world.moves, {})
    world.running.raven_notify = true
    fire("onClientResourceStart", "raven_notify")
    pass(300)
    eq(world.moves["bottom-right"], { 30, 70 })
    drive(7)
    eq({ world.moves["bottom-right"], world.moves["bottom-left"] }, { { 30, 302 }, { 30, 280 } })
    world.commands.hud(0, {})
    eq({ world.moves["bottom-right"], world.moves["bottom-center"] }, { { 30, 70 }, { 0, 210 } })
    drive(0)
    eq({ world.moves["bottom-center"], world.moves["bottom-left"] }, { "home", "home" })
    world.paused = true
    pass(300)
    eq(world.moves["bottom-right"], "home")
end)

test("the layout is remembered, or the same for everybody", function()
    boot()
    world.commands.hud(0, { "middle" })
    eq({ world.page.view.mode, world.kvp["raven_hud:mode"], world.api.getMode() }, { "middle", "middle", "middle" })
    world.commands.hud(0, { "left" })
    eq({ last(world.told)[2], world.api.getMode() }, { Config.Locale.mode_wrong, "middle" })
    boot(function(config) config.Mode.lock = true end)
    eq({ world.commands.hud, world.api.setMode("middle"), world.api.getMode() }, { nil, false, "corner" })
end)

test("the belt clicks, tells the server once and keeps a player in the seat", function()
    boot()
    drive(7, -1, 90)
    eq({ world.flags[32], world.page.car.belt }, { true, 2 })
    world.commands.belt()
    pass(200)
    eq({ world.flags[32], world.page.car.belt, last(world.sounds), world.api.isBelted() }, { false, 3, "buckle", true })
    eq(world.sent, { { "raven_hud:belt", true } })
    world.commands.belt()
    eq({ world.flags[32], last(world.sounds) }, { true, "unbuckle" })
end)

test("quick presses are one message and then how it ended", function()
    boot()
    drive(7)
    for _ = 1, 11 do
        world.commands.belt()
        pass(50)
    end
    pass(3000)
    eq(world.api.isBelted(), true)
    eq(last(world.sent), { "raven_hud:belt", true })
    eq(#world.sent <= 3, true)
    local count = #world.sent
    world.commands.belt()
    world.commands.belt()
    pass(3000)
    eq(#world.sent <= count + 2, true)
    eq(last(world.sent), { "raven_hud:belt", true })
end)

test("a stop of the resource gives the game its rules back", function()
    boot()
    drive(7)
    world.commands.belt()
    eq({ world.flags[32], world.throw ~= nil }, { false, true })
    fire("onResourceStop", "raven_hud")
    eq({ world.flags[32], world.throw }, { true, nil })
end)

test("driving without it beeps three times", function()
    boot()
    drive(7, -1, 90)
    pass(20000)
    eq(world.sounds, { "warning", "warning", "warning" })
end)

test("getting out and changing the seat open it, and the game gets its rules back", function()
    boot()
    drive(7, 0, 0)
    world.commands.belt()
    world.seat = 1
    pass(700)
    eq({ world.api.isBelted(), last(world.sent) }, { false, { "raven_hud:belt", false } })
    world.commands.belt()
    drive(0)
    eq({ world.api.isBelted(), world.throw, world.flags[32] }, { false, nil, true })
end)

test("no belt on a bike, in cuffs, while down, or when it is turned off", function()
    boot()
    drive(8)
    world.commands.belt()
    eq(last(world.told)[2], Config.Locale.no_belt)
    drive(7)
    world.running.raven_police, world.cuffed = true, true
    world.commands.belt()
    eq({ last(world.told)[2], world.api.isBelted() }, { Config.Locale.cuffed, false })
    boot(function(config) config.Features.belt = false end)
    drive(7, -1, 90)
    eq({ world.commands.belt, world.page.car.belt, world.flags[32], #world.sounds }, { nil, 0, nil, 0 })
end)

test("with keep the door stays shut until it is open", function()
    boot(function(config) config.Features.belt = { keep = true } end)
    drive(7)
    eq(world.blocked[75], nil)
    world.commands.belt()
    pass(100)
    eq(world.time - world.blocked[75] <= 10, true)
    world.commands.belt()
    local at = world.time
    pass(100)
    eq(world.blocked[75] <= at, true)
end)

test("closed again right away there is still one loop that keeps the player in", function()
    boot(function(config) config.Features.belt = { keep = true } end)
    drive(7)
    pass(1000)
    local before = #world.threads
    world.api.setBelt(true)
    world.api.setBelt(false)
    world.api.setBelt(true)
    pass(2000)
    eq(#world.threads, before + 1)
end)

test("the panel shows the car, and lets go of everything when it closes", function()
    boot()
    drive(7, 0)
    world.other = -1
    world.commands.carpanel()
    eq({ world.focus, world.keep, world.page.view.panel }, { true, true, true })
    local panel = world.page.panel
    eq({ panel.plate, panel.name, panel.driver, panel.seats, panel.there, panel.usable, panel.engine }, { "RVN 509", "Riata", false, { 1, 2, 0, 0 }, 55, 10, true })
    world.nui.close(nil, function() end)
    eq({ world.focus, world.keep, world.page.view.panel }, { false, false, false })
    pass(1000)
    local at = world.blocked[1]
    pass(500)
    eq(world.blocked[1], at)
end)

test("opening it again and again leaves one loop", function()
    boot()
    drive(7)
    for _ = 1, 9 do
        world.commands.carpanel()
    end
    pass(1000)
    eq(#world.threads, 4)
end)

test("a press goes to the server, a second one right after it does not", function()
    boot()
    drive(7)
    world.commands.carpanel()
    local function press(action, index)
        world.nui.use({ action = action, index = index }, function() end)
    end
    press(1, 0)
    press(1, 0)
    eq(world.sent, { { "raven_hud:use", 1, 0 } })
    pass(500)
    press(99, 0)
    press("x", nil)
    eq(#world.sent, 1)
    press(3, 0)
    eq(last(world.sent), { "raven_hud:use", 3, 0 })
end)

test("a passenger is told why, and nothing is sent", function()
    boot()
    drive(7, 0)
    eq({ world.api.use("engine") }, { false, "driver" })
    eq({ world.api.use("door", 0) }, { false, "side" })
    eq({ world.api.use("roof", 0) }, { false, "wrong" })
    eq(world.sent, {})
end)

test("the panel closes when the player gets out or everything is hidden", function()
    boot()
    drive(7)
    world.commands.carpanel()
    drive(0)
    eq(world.focus, false)
    drive(8)
    eq(world.api.openPanel(), false)
end)

test("what the server agreed to happens to the vehicle", function()
    boot()
    drive(7, 0)
    fire("raven_hud:do", 1007, 1, 1)
    eq(world.vehicles[7].open[1], true)
    fire("raven_hud:do", 1007, 1, 1)
    eq(world.vehicles[7].open[1], nil)
    fire("raven_hud:do", 1007, 1, 3)
    eq(world.vehicles[7].open[3], nil)
    fire("raven_hud:do", 1007, 4, 0)
    eq(world.vehicles[7].open[5], true)
    fire("raven_hud:do", 1007, 6, 0)
    eq(world.vehicles[7].engine, false)
    fire("raven_hud:do", 1007, 5, 2)
    eq({ world.seat, world.flags[184] }, { 2, true })
    fire("raven_hud:do", 1007, 5, 9)
    eq({ world.seat, last(world.told)[2] }, { 2, Config.Locale.no_seat })
    fire("raven_hud:do", 5, 1, 1)
    fire("raven_hud:do", 1055, 1, 1)
end)

test("windows and hazard lights follow the state of the vehicle, also when it comes back into sight", function()
    boot()
    world.appears = 7
    local windows = world.bags.hudWindows
    windows("entity:1007", nil, 5)
    eq(world.windows, { [0] = "down", [2] = "down" })
    windows("entity:1007", nil, 4)
    eq(world.windows, { [0] = "up", [2] = "down" })
    world.windows = {}
    windows("entity:1007", nil, 4)
    eq(world.windows, { [2] = "down" })
    windows("entity:1007", nil, nil)
    eq(world.windows, { [2] = "up" })
    world.bags.hudHazard("entity:1007", nil, true)
    eq(world.blink, { [0] = true, true })
end)

test("windows that were down before a restart close", function()
    boot(function(_, now) now.vehicles[7].state = { hudWindows = 3 } end)
    world.appears = 7
    world.bags.hudWindows("entity:1007", nil, 2)
    eq(world.windows, { [0] = "up", [1] = "down" })
    world.bags.hudWindows("entity:1007", nil, 0)
    eq(world.windows, { [0] = "up", [1] = "up" })
end)

test("a state that changes while its vehicle is not there leaves one thread and the last value", function()
    boot()
    local before = #world.threads
    for mask = 1, 9 do
        world.bags.hudWindows("entity:1007", nil, mask)
    end
    eq(#world.threads, before + 1)
    world.appears = 7
    pass(300)
    eq(world.windows, { [0] = "down", [3] = "down" })
    world.vehicles[7].ped, world.windows = true, {}
    world.bags.hudWindows("entity:1007", nil, 15)
    eq(world.windows, {})
end)

test("without dials, belt and panel a vehicle has no loop", function()
    boot(function(config)
        config.Features.dials, config.Features.belt, config.Features.panel = false, false, false
    end)
    pass(300)
    local before = #world.threads
    drive(7)
    eq({ #world.threads, world.radar }, { before, true })
    drive(0)
    eq(world.radar, false)
end)

test("with everything off nothing is asked for and nothing fails", function()
    boot(function(config)
        for name in pairs(config.Features) do
            config.Features[name] = false
        end
    end)
    drive(7, -1, 90)
    eq({ world.page.car, world.page.voice, world.page.duty, world.page.me, world.commands.belt, world.commands.carpanel }, { nil, nil, nil, nil, nil, nil })
    eq({ world.radar, world.sent }, { true, {} })
end)
