local world, now, threads
local PHASE = { base = 1, intro = 2, fight = 3, result = 4, field = 5, final = 6, over = 7 }

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, {
        __sub = function(a, b) return vector3(a.x - b.x, a.y - b.y, a.z - b.z) end,
        __len = function(a) return math.floor(math.sqrt(a.x ^ 2 + a.y ^ 2 + a.z ^ 2)) end,
    })
end
vec3 = vector3
function vec4(x, y, z, w) return { x = x, y = y, z = z, w = w } end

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
function GetCurrentResourceName() return "raven_battleworld" end
function GetResourceState(name) return world.started[name] and "started" or "missing" end
function GetConvar(_, usual) return usual end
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
function TriggerEvent() end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function RegisterNUICallback(name, fn) world.nui[name] = fn end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.mapped[name] = key end
function GetControlInstructionalButton() return "t_K" end
function joaat(name)
    local hash = 0
    for i = 1, #name do
        hash = (hash * 31 + name:byte(i)) & 0x7fffffff
    end
    return hash
end
function IsPauseMenuActive() return world.paused == true end
function SetNuiFocus(on) world.focus = on end
function SetNuiFocusKeepInput(on) world.shared = on end
function GetResourceKvpString(name) return world.kvp[name] end
function SetResourceKvp(name, value) world.kvp[name] = value end

function PlayerPedId() return 1 end
function PlayerId() return 0 end
function DoesEntityExist(ped) return world.peds[ped] ~= nil end
function IsEntityDead(ped) return world.peds[ped].health <= 0 end
IsPedFatallyInjured = IsEntityDead
function SetEntityHealth(ped, health) world.peds[ped].health = health end
function GetEntityHealth(ped) return world.peds[ped].health end
function GetEntityMaxHealth() return 200 end
function SetPedArmour(ped, armour) world.peds[ped].armour = armour end
function GetEntityCoords(ped) return world.peds[ped].at end
function SetEntityCoordsNoOffset(ped, x, y, z) world.peds[ped].at = vector3(x, y, z) end
function GetEntityHeading() return 0.0 end
function NetworkResurrectLocalPlayer(x, y, z)
    world.peds[1].at, world.peds[1].health = vector3(x, y, z), 200
    world.risen = (world.risen or 0) + 1
end
function GetActivePlayers() return { 0 } end
function GetPlayerPed(player) return world.peds[player + 1] and player + 1 or 0 end
function GetPlayerFromServerId(id) return world.peds[id - 9] and id - 10 or -1 end
function FreezeEntityPosition(ped, on)
    if ped == 1 then
        world.frozen = on
    end
end
function HasCollisionLoadedAroundEntity() return true end
function DoScreenFadeOut() world.dark = true end
function DoScreenFadeIn() world.dark = false end
function GetSelectedPedWeapon() return world.hand end
function SetCurrentPedWeapon(ped, hash)
    if ped == 1 then
        world.hand = hash
    else
        world.peds[ped].hand = hash
    end
end
function GetGameplayCamRot() return { x = 0, y = 0, z = 0 } end
function DisableControlAction(_, control) world.off[control] = true end
function DisableAllControlActions() world.off.all = true end
function EnableControlAction() end
function IsDisabledControlJustPressed(_, control)
    if world.tapped == control then
        world.tapped = nil
        return true
    end
    return control == 22 and world.jump == true
end
function GetDisabledControlNormal(_, control) return world.mouse and world.mouse[control] or 0 end
function GetCamCoord() return world.camera end
function SetCamCoord(_, x, y, z) world.camera = vector3(x, y, z) end
function IsDisabledControlPressed(_, control) return world.held[control] == true end
function SetEntityVisible(ped, on) world.peds[ped].hidden = not on end
function SetEntityCollision(ped, on) world.peds[ped].loose = not on end
function SetPedCanBeTargetted(ped, on) world.peds[ped].untouched = not on end
function GetGameplayCamCoord() return vector3(0, 0, 0) end
function PlaySoundFrontend(_, name) world.sounds[#world.sounds + 1] = name end
function SetTimeScale(scale) world.speed = scale end
function CreateCam()
    world.cam = true
    return 7
end
function DestroyCam() world.cam = false end
function GetScreenCoordFromWorldCoord() return true, 0.5, 0.5 end
function ClonePed()
    world.clones = world.clones + 1
    local id = 1000 + world.clones
    world.peds[id] = { at = vector3(0, 0, 0), health = 200 }
    return id
end
function DeleteEntity(ped) world.peds[ped] = nil end
function HasAnimDictLoaded() return true end
function TaskPlayAnim(ped, _, clip) world.playing[ped], world.clip[ped] = true, clip end
function StartExpensiveSynchronousShapeTestLosProbe() return 1 end
function GetShapeTestResult() return 2, world.wall and 1 or 0, vector3(0, 0, 0) end
function SetFocusPosAndVel(x) world.focused = x end
function ClearFocus() world.focused = nil end
function StopAnimTask(ped) world.playing[ped] = nil end
function RegisterPedheadshotTransparent(ped)
    world.shots[ped] = true
    return ped
end
function UnregisterPedheadshot(handle) world.shots[handle] = nil end
function IsPedheadshotReady() return true end
function IsPedheadshotValid() return true end
function GetPedheadshotTxdString(handle) return "shot" .. handle end
function DrawMarker(kind, x, y, _, _, _, _, _, _, _, wide) world.drawn = { kind = kind, x = x, y = y, wide = wide, at = now } end
for _, name in ipairs({
    "RequestCollisionAtCoord", "ClearPedTasksImmediately", "SetEntityHeading", "SetGameplayCamRelativeHeading", "ClearPedBloodDamage", "ResetPedVisibleDamage", "RequestAnimDict", "RemoveAnimDict",
    "RenderScriptCams", "PointCamAtCoord", "SetCamFov", "SetEntityInvincible", "SetBlockingOfNonTemporaryEvents", "HideHudAndRadarThisFrame", "SetEntityLocallyInvisible", "GiveWeaponToPed", "NetworkSetEntityInvisibleToNetwork",
}) do
    _G[name] = function() end
end

local function boot(change)
    now, threads = 100000, {}
    world = {
        handlers = {}, sent = {}, page = {}, nui = {}, commands = {}, mapped = {}, started = {}, kvp = {}, out = {}, notes = {}, points = {}, off = {}, sounds = {}, playing = {}, shots = {}, banner = {}, clones = 0, held = {}, clip = {},
        peds = { { at = vector3(0, 0, 10), health = 200, armour = 0 } }, hand = joaat("WEAPON_UNARMED"), bags = 0, spawns = 0,
    }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "room", "match", "weapons", "arenas", "kits", "schedule", "challenge", "spectate", "prizes", "screen", "council", "history" }) do
        load_module("raven_battleworld/config/config." .. file .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "read", "features", "arena", "weapons", "kits", "calendar", "boards", "play", "tape", "prizes", "settings", "rules", "wire" }) do
        load_module("raven_battleworld/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = {
        add = function(point)
            world.points[#world.points + 1] = point
            return point
        end,
        remove = function(point)
            for i = #world.points, 1, -1 do
                if world.points[i] == point then
                    table.remove(world.points, i)
                end
            end
        end,
        refreshBlips = function() end,
        active = function() return world.near end,
    }
    load_module("raven_battleworld/config/functions/config.others.client.lua")
    load_module("raven_battleworld/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.FrameworkLoaded = function() return world.unborn ~= true end
    Config.FrameworkWeaponLabel = function(name) return "The " .. name end
    Config.FrameworkSpawned = function() world.spawns = world.spawns + 1 end
    Config.FrameworkCopy = function(look, x, y, z)
        world.clones = world.clones + 1
        local id = 1000 + world.clones
        world.peds[id] = { at = vector3(x, y, z), health = 200, look = look }
        return id
    end
    Config.Gang.hideBanner = function(on) world.banner[#world.banner + 1] = on end
    Config.Bag.rowKey = function(on) world.row = on end
    Config.Bag.close = function() world.bags = world.bags + 1 end
    for _, file in ipairs({ "screen", "keys", "window", "state", "body", "zone", "hand", "faces", "copies", "lens", "again", "scene", "pages", "council", "stands", "chat", "main" }) do
        load_module("raven_battleworld/client/" .. file .. ".lua")
    end
    world.nui.ready({}, function(value) world.config = value end)
end

local function phase(name, left, more)
    more = more or {}
    return { PHASE[name], left or 60000, more.round or 1, more.a or 0, more.b or 0, more.paused or 0, false, more.last or 0, 0, 0, false, 0 }
end

--@ Three a side: 1, 3, 5 against 2, 4, 6. The player is 1, server ids start at 10
local function enter(more)
    local rows = {}
    for i = 1, 6 do
        rows[i] = BattleWire.person.pack({ place = i, id = 9 + i, side = (i - 1) % 2 + 1, name = "P" .. i })
    end
    local data = {
        code = "K7QF2", place = 1, side = 1, arena = 1, size = 3, need = 3, time = 300, locker = 4, revives = 1, limits = { 3 }, people = rows,
        a = BattleWire.side.pack({ id = 1, name = "North", tag = "NTH", color = "#102030" }), b = BattleWire.side.pack({ id = 2, name = "South", tag = "STH" }), phase = phase("base"),
    }
    for key, value in pairs(more or {}) do
        data[key] = value
    end
    hear("raven_battleworld:enter", data)
end

local function to(name, left, more)
    hear("raven_battleworld:phase", phase(name, left, more))
end

local function key(name, up)
    local run = world.commands[(up and "-" or "+") .. "raven_battle_" .. name]
    if run then
        run()
        step()
    end
end

local function told(action)
    for i = #world.page, 1, -1 do
        if world.page[i].action == action then
            return world.page[i].value
        end
    end
end

local function count(action)
    local n = 0
    for _, message in ipairs(world.page) do
        n = n + (message.action == action and 1 or 0)
    end
    return n
end

--@ What was asked with raven_battleworld:do, by name
local function asked(name)
    local n = 0
    for _, entry in ipairs(world.sent) do
        n = n + (entry[1] == "raven_battleworld:do" and entry[2] == BattleWire.DO[name] and 1 or 0)
    end
    return n
end

local function sent(name)
    local n = 0
    for _, entry in ipairs(world.sent) do
        n = n + (entry[1] == "raven_battleworld:" .. name and 1 or 0)
    end
    return n
end

test("the page gets everything it can not know once, and later messages wait for it", function()
    boot()
    eq(world.config.look, "theme")
    eq(world.config.weapons[1].label, "The WEAPON_WRENCH")
    eq(world.config.arenas[1].name, Config.Locale.arenas.airport or "airport")
    eq(world.config.actions.join, BattleWire.DO.join)
    eq(world.config.pictures, "")
end)

test("a player keeps the look they picked, unless the config does not let them", function()
    boot()
    eq(world.out.setLook("slant"), true)
    eq({ BattleScreen.look(), told("look") }, { "slant", "slant" })
    eq(world.out.setLook("neon"), false)
    Config.LookChoice = false
    eq({ BattleScreen.look(), world.out.setLook("slant") }, { "theme", false })
end)

test("the window opens when the server says so, and only once", function()
    boot()
    eq(world.out.open(), true)
    eq(world.out.open(), false)
    eq({ sent("open"), world.focus }, { 1, nil })
    hear("raven_battleworld:window", { rooms = {}, gangs = {}, council = true })
    eq({ world.focus, told("window").council }, { true, true })
    world.nui.shut({}, function() end)
    eq({ world.focus, sent("shut") }, { false, 1 })
    world.nui.shut({}, function() end)
    eq(sent("shut"), 1)
end)

test("nobody opens it without a character, in the pause menu or against the hook", function()
    boot()
    world.unborn = true
    eq(world.out.open(), false)
    world.unborn, world.paused = false, true
    eq(world.out.open(), false)
    world.paused = false
    Config.Hooks.CanOpen = function() return false, "not_now" end
    eq(world.out.open(), false)
    eq(world.notes[1][3], "not_now")
    eq(#world.sent, 0)
end)

test("the page only asks for what is known", function()
    boot()
    world.nui["do"]({ 999, 1 }, function() end)
    world.nui["do"]("join", function() end)
    eq(#world.sent, 0)
    world.nui["do"]({ BattleWire.DO.join, "K7QF2", 1 }, function() end)
    eq(asked("join"), 1)
end)

test("the card that asks to join goes with its key, by itself, or once somebody is in", function()
    boot()
    local row = { "K7QF2", 1, 5, BattleWire.side.pack({ id = 1, name = "North" }), BattleWire.side.pack({ id = 2, name = "South" }), 20 }
    key("join")
    eq(asked("join"), 0)
    hear("raven_battleworld:ask", row)
    eq(told("ask").key, "K")
    key("join")
    eq({ asked("join"), world.sent[#world.sent][3], told("ask") }, { 1, "K7QF2", false })
    key("join")
    eq(asked("join"), 1)
    hear("raven_battleworld:ask", row)
    pass(20100)
    key("join")
    eq({ asked("join"), told("ask") }, { 1, false })
    --@ An old card does not take the new one away
    hear("raven_battleworld:ask", row)
    pass(15000)
    row[1] = "AAAAA"
    hear("raven_battleworld:ask", row)
    pass(6000)
    eq(told("ask").code, "AAAAA")
end)

test("a match hides the banner and closes the window, leaving gives everything back", function()
    boot()
    hear("raven_battleworld:window", { rooms = {} })
    enter()
    eq({ world.focus, world.banner[1], world.out.isInMatch(), #world.points, world.row }, { false, true, true, 1, false })
    eq(world.out.getMatch().arena, "airport")
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 60, 25)
    pass(500)
    eq({ world.out.isInMatch(), world.out.getMatch(), #world.points, world.banner[2], world.row }, { false, nil, 0, false, true })
    eq({ world.peds[1].at.x, world.peds[1].health, world.peds[1].armour, world.dark, world.frozen }, { 5.0, 160, 25, false, false })
    eq(count("leave"), 1)
end)

test("another character is not in the match any more, and has its keys", function()
    boot()
    enter()
    to("intro", 3000)
    hear("esx:onPlayerLogout")
    pass(100)
    eq({ world.out.isInMatch(), world.row, world.banner[#world.banner], world.frozen, count("leave") }, { false, true, false, false, 1 })
end)

test("somebody who is dead gets up before they are brought anywhere", function()
    boot()
    enter()
    world.peds[1].health = 0
    hear("raven_battleworld:go", 1.0, 2.0, 3.0, 0.0)
    pass(500)
    eq({ world.risen, world.spawns, world.peds[1].at.x, world.bags }, { 1, 1, 1.0, 1 })
end)

test("two ways at once end in the second one, seen and free", function()
    boot()
    enter()
    hear("raven_battleworld:go", 1.0, 2.0, 3.0, 0.0)
    pass(100)
    hear("raven_battleworld:go", 9.0, 2.0, 3.0, 0.0)
    pass(1000)
    eq({ world.peds[1].at.x, world.dark, world.frozen }, { 9.0, false, false })
end)

test("nobody moves before the round starts or during a pause", function()
    boot()
    enter()
    to("intro", 3000)
    pass(50)
    eq({ world.frozen, world.off[24] }, { true, true })
    to("fight", 300000)
    eq(world.frozen, false)
    world.off = {}
    pass(200)
    eq(world.off[24], nil)
    to("fight", 200000, { paused = 1 })
    eq(world.frozen, true)
    to("fight", 200000)
    eq(world.frozen, false)
end)

test("the lockers are only offered in the own base while nobody fights", function()
    boot()
    enter()
    eq(#told("prompts"), 0)
    world.points[1].onEnter()
    eq({ told("prompts")[1].what, told("prompts")[2].what, told("prompts")[2].name }, { "own", "gang", "North" })
    key("use")
    key("gang")
    eq(asked("locker"), 2)
    to("fight", 300000)
    eq(#told("prompts"), 0)
    key("use")
    key("gang")
    eq(asked("locker"), 2)
end)

test("a gang without a name of its own has no gang locker, and a room can turn lockers off", function()
    boot()
    enter({ a = BattleWire.side.pack({ id = 0, name = "" }) })
    world.points[1].onEnter()
    eq(#told("prompts"), 1)
    boot()
    enter({ locker = 1 })
    eq(#world.points, 0)
    boot(function(config) config.Features.locker = false end)
    enter()
    eq(#world.points, 0)
end)

test("after a round one key goes back to the base, once", function()
    boot()
    enter()
    to("field", 60000)
    eq(told("prompts")[1].what, "base")
    key("base")
    key("base")
    eq(asked("base"), 1)
    pass(700)
    eq(#told("prompts"), 0)
end)

test("the server hears about the hand when it changes, and not about empty ones first", function()
    boot()
    enter()
    to("fight", 300000)
    pass(1000)
    eq(sent("hand"), 0)
    world.hand = joaat("WEAPON_WRENCH")
    pass(1000)
    eq(sent("hand"), 1)
    world.hand = joaat("WEAPON_UNARMED")
    pass(1000)
    eq(sent("hand"), 2)
    to("field", 60000)
    world.hand = joaat("WEAPON_BAT")
    pass(1000)
    eq(sent("hand"), 2)
end)

test("a weapon that is one too many leaves the hand, another one stays", function()
    boot()
    enter()
    to("fight", 300000)
    world.hand = joaat("WEAPON_WRENCH")
    hear("raven_battleworld:hand", 1, BattleWire.HAND.most, true)
    eq({ world.hand, told("hand").limit, told("hand").label }, { joaat("WEAPON_UNARMED"), 3, "The WEAPON_WRENCH" })
    world.hand = joaat("WEAPON_BAT")
    hear("raven_battleworld:hand", 1, BattleWire.HAND.most, false)
    eq({ world.hand, count("hand") }, { joaat("WEAPON_BAT"), 1 })
end)

test("getting somebody up needs the key held, next to them", function()
    boot()
    enter()
    to("fight", 300000)
    world.peds[3] = { at = vector3(50, 0, 10), health = 0 }
    hear("raven_battleworld:kill", { 2, 3, 1 })
    pass(300)
    eq(told("lying") or false, false)
    world.peds[3].at = vector3(1, 0, 10)
    pass(300)
    eq(told("lying").place, 3)
    key("use")
    eq(asked("revive"), 1)
    hear("raven_battleworld:saving", 3, 5)
    pass(100)
    eq({ told("saving").seconds, world.playing[1] }, { 5, true })
    key("use", true)
    eq(asked("let"), 1)
    hear("raven_battleworld:saving", 0)
    pass(100)
    eq({ told("saving"), world.playing[1] }, { false, nil })
end)

test("a key that came up before the answer still lets go", function()
    boot()
    enter()
    to("fight", 300000)
    world.peds[3] = { at = vector3(1, 0, 10), health = 0 }
    hear("raven_battleworld:kill", { 2, 3, 1 })
    pass(300)
    key("use")
    key("use", true)
    eq(asked("let"), 0)
    hear("raven_battleworld:saving", 3, 5)
    pass(50)
    eq(asked("let"), 1)
end)

test("nobody is offered to be got up by somebody who lies as well, or from the other side", function()
    boot()
    enter()
    to("fight", 300000)
    world.peds[2] = { at = vector3(1, 0, 10), health = 0 }
    world.peds[3] = { at = vector3(1, 0, 10), health = 0 }
    hear("raven_battleworld:kill", { 1, 2, 1 })
    pass(300)
    eq(told("lying") or false, false)
    hear("raven_battleworld:kill", { 2, 1, 1 })
    hear("raven_battleworld:kill", { 2, 3, 1 })
    pass(300)
    eq(told("lying") or false, false)
end)

test("the ring points back until somebody is inside again or the round is over", function()
    boot()
    enter()
    to("fight", 300000)
    local arena = Config.Arenas[1]
    world.peds[1].at = vector3(arena.center.x, arena.center.y - arena.radius - 10, arena.center.z)
    hear("raven_battleworld:ring", true, 7.5)
    pass(50)
    eq({ told("ring").wait, told("back").far, told("back").turn }, { 7.5, 10, 0 })
    local before = count("back")
    pass(1000)
    eq(count("back"), before)
    world.peds[1].at = vector3(arena.center.x - arena.radius - 10, arena.center.y, arena.center.z)
    pass(200)
    eq(told("back").turn, 90)
    hear("raven_battleworld:ring", false)
    eq(told("ring"), false)
    hear("raven_battleworld:ring", true, 7.5)
    to("result", 3000)
    pass(200)
    eq(told("ring"), false)
end)

test("the ring takes a part of the health, and the last of it kills", function()
    boot()
    enter()
    hear("raven_battleworld:hurt", 5)
    eq(world.peds[1].health, 195)
    world.peds[1].health = 103
    hear("raven_battleworld:hurt", 5)
    eq(world.peds[1].health, 0)
    boot()
    hear("raven_battleworld:hurt", 5)
    eq(world.peds[1].health, 200)
end)

test("the loops of a match end with it", function()
    boot()
    enter()
    pass(3000)
    to("fight", 300000)
    pass(500)
    eq(world.drawn.at, now)
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 100, 0)
    pass(3000)
    local before, page = world.drawn.at, #world.page
    pass(2000)
    eq({ world.drawn.at, #world.page, #threads }, { before, page, 0 })
end)

test("a match straight after another one draws its own arena", function()
    boot()
    enter()
    pass(500)
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 100, 0)
    enter({ arena = 2, phase = phase("fight", 300000) })
    pass(1000)
    eq({ world.drawn.x, world.drawn.at }, { Config.Arenas[2].center.x, now })
end)

test("the table is there while its key is held, in a match", function()
    boot()
    key("table")
    eq(asked("table"), 0)
    enter()
    key("table")
    eq({ told("table"), asked("table") }, { true, 1 })
    pass(50)
    eq(world.off[37], true)
    key("table", true)
    eq({ told("table"), asked("table") }, { false, 2 })
    key("table")
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 100, 0)
    eq(told("table"), false)
end)

test("pictures of small matches are taken once and given back", function()
    boot()
    world.peds[2] = { at = vector3(0, 0, 0), health = 200 }
    enter()
    pass(4000)
    eq({ count("face"), world.shots[1], world.shots[2] }, { 2, true, true })
    to("intro", 3000)
    pass(4000)
    eq(count("face"), 2)
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 100, 0)
    eq(world.shots, {})
    boot()
    enter({ size = 15 })
    pass(4000)
    eq(count("face"), 0)
end)

test("the line of the winners is built and taken away again", function()
    boot()
    world.peds[3] = { at = vector3(0, 0, 0), health = 200 }
    enter()
    to("final", 60000)
    hear("raven_battleworld:final", { winner = 1, people = {} })
    world.nui.stage({ name = "victory", places = { 3, 1, 5, 99 } }, function() end)
    pass(300)
    eq({ world.cam, world.clones, #told("line") }, { true, 2, 3 })
    world.jump = true
    pass(50)
    eq(count("skip") > 0, true)
    world.nui.stage({ name = "summary" }, function() end)
    eq({ world.cam, world.peds[1001], world.peds[1002] }, { false, nil, nil })
    world.nui.stage({ name = false }, function() end)
    world.off, world.jump = {}, false
    pass(200)
    eq(world.off.all, nil)
end)

--@ Player 1 walks two metres a second for four seconds and brings 2 down after two of them, 5 is not on the server any more
local function moment(more)
    local steps, own, other = {}, {}, {}
    for i = 0, 20 do
        steps[i + 1] = i * 200
        table.move({ i * 40, 0, 0, 90 }, 1, 4, #own + 1, own)
        table.move(i <= 10 and { 500, 0, 0, 270 } or { false, false, false, false }, 1, 4, #other + 1, other)
    end
    local play = { who = 1, round = 2, span = 0, length = 4000, x = 100, y = 50, z = 10, steps = steps, people = { { 1, own }, { 2, other }, { 5, other } }, deeds = { { 2000, 1, 2, 2 } }, again = true }
    for key, value in pairs(more or {}) do
        play[key] = value
    end
    return play
end

test("the best moment is played again with copies, and nothing of it stays", function()
    boot()
    world.peds[2] = { at = vector3(0, 0, 0), health = 200 }
    enter()
    to("final", 60000)
    hear("raven_battleworld:play", moment())
    eq({ told("play").who, told("play").steps, told("play").deeds[1][3] }, { 1, nil, 2 })
    world.nui.stage({ name = "play" }, function() end)
    pass(1000)
    eq({ count("playing"), world.clones, world.focused, world.cam }, { 1, 2, 100.0, true })
    local hero, victim = 1001, 1002
    eq({ world.clip[hero], world.clip[victim] }, { "walk", "idle" })
    eq(world.peds[hero].at.x > 100 and world.peds[hero].at.x < 103, true)
    eq(world.peds[hero].hand, joaat(Config.Weapons[2].name or Config.Weapons[2]))
    pass(1100)
    eq({ world.clip[hero], world.clip[victim] }, { Config.Play.anims.swing.clip, "dead_a" })
    pass(5000)
    eq(math.floor(world.peds[hero].at.x + 0.5), 108)
    world.jump = true
    pass(50)
    eq(count("skip") > 0, true)
    world.nui.stage({ name = "summary" }, function() end)
    pass(100)
    eq({ world.cam, world.focused, world.peds[hero], world.peds[victim] }, { false, nil, nil, nil })
end)

test("the best moment is left out when its way never comes or nobody of it is there", function()
    boot()
    enter()
    to("final", 60000)
    world.nui.stage({ name = "play" }, function() end)
    pass(3000)
    eq({ count("playing"), world.cam, world.focused }, { 0, nil, nil })
    hear("raven_battleworld:play", moment({ who = 3, people = { { 3, moment().people[1][2] } } }))
    world.nui.stage({ name = false }, function() end)
    world.nui.stage({ name = "play" }, function() end)
    pass(500)
    eq({ count("playing"), count("skip"), world.focused }, { 0, 1, nil })
    hear("raven_battleworld:play", moment({ who = 3, again = false, steps = nil, people = { { 3 } } }))
    world.nui.stage({ name = false }, function() end)
    world.nui.stage({ name = "play" }, function() end)
    pass(500)
    eq({ count("playing"), count("skip"), world.focused }, { 0, 2, nil })
end)

test("without playing it again the player stands there in a pose", function()
    boot(function(config) config.Play.again = false end)
    enter()
    to("final", 60000)
    hear("raven_battleworld:play", moment({ again = false, x = 100.4, steps = false, people = { { 1 } } }))
    world.wall = true
    world.nui.stage({ name = "play" }, function() end)
    pass(500)
    eq({ count("playing"), world.clones, world.peds[1001].at.x, world.clip[1001] }, { 1, 1, 100.4, Config.Victory.anims[1].clip })
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 100, 0)
    pass(200)
    eq({ world.cam, world.focused, world.peds[1001] }, { false, nil, nil })
end)

test("a restart during the best moment gives everything back", function()
    boot()
    enter()
    to("final", 60000)
    hear("raven_battleworld:play", moment())
    world.nui.stage({ name = "play" }, function() end)
    pass(500)
    eq({ world.cam, world.focused }, { true, 100.0 })
    hear("onResourceStop", "raven_battleworld")
    eq({ world.cam, world.focused, world.peds[1001] }, { false, nil, nil })
end)

test("history, rankings and people come to the page with their names", function()
    boot()
    local side = BattleWire.side.pack({ id = 7, name = "North", tag = "N" })
    world.nui.find({ kind = "gangs", number = 1, args = { { 2, 0, 0, 1 } } }, function() end)
    eq(sent("find"), 0)
    eq(world.out.open("nowhere"), false)
    eq(world.out.open("history"), true)
    hear("raven_battleworld:window", { rooms = {}, gangs = {}, me = 4 })
    eq({ told("window").view, told("window").me }, { "history", 4 })
    world.nui.find({ kind = "gangs", number = 1, args = { { 2, 0, 0, 1 } } }, function() end)
    world.nui.find({ kind = "secrets", number = 2, args = {} }, function() end)
    world.nui.find("x", function() end)
    eq({ sent("find"), world.sent[#world.sent][2] }, { 1, BattleWire.FIND.gangs })
    hear("raven_battleworld:found", BattleWire.FIND.gangs, 1, { rows = { BattleWire.gang.pack({ gang = 7, matches = 3, wins = 2, losses = 1, points = 9 }) }, gangs = { side } })
    eq({ told("found").kind, told("found").data.rows[1].points, told("found").data.gangs["7"].name }, { "gangs", 9, "North" })
    hear("raven_battleworld:found", BattleWire.FIND.history, 2, { rows = { BattleWire.past.pack({ code = "K7QF2", a = side, b = side, scoreA = 3, scoreB = 1 }) } })
    eq({ told("found").data.rows[1].a.name, told("found").data.rows[1].scoreA }, { "North", 3 })
    hear("raven_battleworld:found", BattleWire.FIND.weapon, 3, { weapon = "WEAPON_OLD", rows = {}, gangs = {} })
    eq(told("found").data.names, { WEAPON_OLD = "The WEAPON_OLD" })
    hear("raven_battleworld:found", BattleWire.FIND.person, 4, {
        gang = side, line = { BattleWire.point.pack({ code = "K7QF2", other = side, arms = { { "WEAPON_GONE", 2 } } }) }, arms = { BattleWire.arm.pack({ weapon = 1, kills = 5 }) }, foes = { weapon = false },
    })
    local data = told("found").data
    eq({ data.gang.name, data.line[1].other.name, data.arms[1].kills, data.names.WEAPON_GONE }, { "North", "North", 5, "The WEAPON_GONE" })
    hear("raven_battleworld:found", BattleWire.FIND.match, 5, { match = BattleWire.past.pack({ code = "K7QF2", a = side, b = side }), people = { BattleWire.played.pack({ number = 4, name = "P" }) } })
    eq({ told("found").data.match.code, told("found").data.people[1].name }, { "K7QF2", "P" })
    hear("raven_battleworld:found", BattleWire.FIND.players, 6, false)
    eq(told("found").data, false)
    world.nui.amend({ code = "K7QF2", a = 2, b = 1, reason = "why" }, function() end)
    hear("raven_battleworld:amended", "K7QF2", true)
    eq({ sent("amend"), told("amended").ok }, { 1, true })
    local before = count("found")
    world.nui.shut({}, function() end)
    hear("raven_battleworld:found", BattleWire.FIND.players, 7, { rows = {}, gangs = {} })
    eq(count("found"), before)
    boot(function(config) config.Features.history, config.Features.results, config.Features.ranking, config.Features.stats, config.Features.play = false, false, false, false, false end)
    eq({ world.nui.find, world.nui.amend, world.out.open("ranking"), world.out.open("person") }, { nil, nil, false, false })
end)

test("a round counts down, starts and ends with its sounds, or without any", function()
    boot()
    enter()
    to("intro", 5000)
    pass(5000)
    eq(#world.sounds, 3)
    to("fight", 300000)
    pass(100)
    eq(world.sounds[4], "GO")
    to("result", 3000, { last = 1 })
    eq({ world.sounds[5], world.speed }, { "CHECKPOINT_PERFECT", 0.4 })
    pass(1000)
    eq(world.speed, 1.0)
    boot(function(config) config.Features.sounds, config.Features.slow = false, false end)
    enter()
    to("intro", 5000)
    pass(5000)
    to("result", 3000, { last = 2 })
    eq({ #world.sounds, world.speed }, { 0, nil })
end)

test("a client that never was in the match does nothing with what it hears", function()
    boot()
    local before = #world.page
    to("fight", 300000)
    hear("raven_battleworld:kill", { 1, 2, 1 })
    hear("raven_battleworld:live", { 1 << 10 })
    hear("raven_battleworld:people", {})
    hear("raven_battleworld:final", { people = {} })
    hear("raven_battleworld:ring", true, 5)
    hear("raven_battleworld:hand", 1, 1, true)
    world.nui.stage({ name = "winner" }, function() end)
    pass(200)
    eq(#world.page, before)
end)

--@ The same match for somebody of the council, who stands nowhere in it
local function watch(more)
    local whole = enter
    local rows = {}
    for i = 1, 6 do
        rows[i] = BattleWire.person.pack({ place = i, id = 9 + i, side = (i - 1) % 2 + 1, name = "P" .. i })
    end
    local data = {
        code = "K7QF2", place = 0, side = 1, arena = 1, size = 3, need = 3, time = 300, locker = 4, revives = 1, limits = { 3 }, people = rows,
        a = BattleWire.side.pack({ id = 1, name = "North" }), b = BattleWire.side.pack({ id = 2, name = "South" }), phase = phase("fight", 300000),
    }
    for key, value in pairs(more or {}) do
        data[key] = value
    end
    hear("raven_battleworld:watch", data)
    return whole
end

local function nui(name, data)
    world.nui[name](data or {}, function() end)
    step()
end

test("in council mode nobody sees or hits the body, and leaving gives it back", function()
    boot()
    hear("raven_battleworld:window", { rooms = {} })
    watch()
    pass(100)
    local ped = world.peds[1]
    eq({ ped.hidden, ped.loose, ped.untouched, world.frozen, world.focus, world.shared }, { true, true, true, true, true, true })
    eq({ world.out.isInMatch(), world.out.getMatch(), world.out.getCouncil() ~= nil, told("enter").watched }, { false, nil, true, true })
    --@ Nothing of the match itself runs for them
    eq({ #world.points, world.banner[1], sent("shut") }, { 0, true, 1 })
    eq(world.out.open(), false)
    nui("unwatch")
    eq(asked("unwatch"), 1)
    hear("raven_battleworld:unwatch")
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 60, 25)
    pass(500)
    eq({ ped.hidden, ped.loose, ped.untouched, world.frozen, world.focus, world.shared, world.out.getCouncil() }, { false, false, false, false, false, false, nil })
    eq({ ped.at.x, ped.health }, { 5.0, 160 })
end)

test("council mode flies, follows somebody until the next key, and stands still while somebody writes", function()
    boot()
    watch()
    pass(100)
    local from = world.peds[1].at
    world.held[32] = true
    pass(1000)
    local slow = world.peds[1].at.y - from.y
    eq(slow > 8 and slow < 16, true)
    world.held[21] = true
    pass(1000)
    eq(world.peds[1].at.y - from.y - slow > 30, true)
    world.held = {}
    world.peds[3] = { at = vector3(70, 80, 10), health = 200 }
    nui("follow", { place = 3 })
    eq(told("follow"), 3)
    pass(100)
    eq({ world.peds[1].at.x, world.peds[1].at.y }, { 70, 80 })
    nui("typing", { on = true })
    eq(world.shared, false)
    world.held[32] = true
    pass(500)
    eq({ world.peds[1].at.y, told("follow") }, { 80, 3 })
    nui("typing", { on = false })
    pass(100)
    eq({ world.shared, told("follow"), world.peds[1].at.y > 80 }, { true, 0, true })
    nui("follow", { place = 99 })
    eq(told("follow"), 0)
end)

test("names are only sent for people who are near, and not while they are off", function()
    boot()
    watch()
    world.peds[3], world.peds[4] = { at = vector3(20, 0, 0), health = 200 }, { at = vector3(900, 0, 0), health = 200 }
    pass(100)
    local list = told("names")
    local places = {}
    for i = 1, #list, 4 do
        places[list[i]] = { list[i + 1], list[i + 2] }
    end
    eq({ places[3], places[4] }, { { 500, 500 }, nil })
    nui("names", { on = false })
    pass(100)
    eq(#told("names"), 0)
    local before = count("names")
    pass(1000)
    eq(count("names"), before)
end)

test("what is put right goes to the server as a number, and only what is known", function()
    boot()
    watch()
    nui("fix", { code = "K7QF2", kind = BattleWire.LOG.score, value = "2:1", reason = "Wrong" })
    nui("fix", { code = "K7QF2", kind = 99 })
    nui("fix", { kind = BattleWire.LOG.score })
    eq(sent("fix"), 1)
    eq({ world.sent[#world.sent][2], world.sent[#world.sent][3], world.sent[#world.sent][5], world.sent[#world.sent][6] }, { "K7QF2", BattleWire.LOG.score, "2:1", "Wrong" })
end)

test("the chat takes the keyboard while it is open, and gives it back whatever happens", function()
    boot()
    key("chat")
    eq({ world.focus, told("chat") }, { nil, nil })
    enter()
    key("chat")
    eq({ world.focus, told("chat") }, { true, true })
    nui("say", { to = 1, text = "Left" })
    eq({ world.focus, told("chat"), sent("say"), world.sent[#world.sent][3] }, { false, false, 1, "Left" })
    key("chat")
    nui("say", { shut = true })
    eq({ world.focus, sent("say") }, { false, 1 })
    key("chat")
    nui("help", { what = "pause" })
    eq({ world.focus, asked("agree"), world.sent[#world.sent][3] }, { false, 1, 1 })
    nui("help", { what = "money" })
    eq(asked("agree") + asked("stuck"), 1)
    key("chat")
    hear("raven_battleworld:final", { people = {} })
    eq({ world.focus, told("chat") }, { false, false })
    key("chat")
    hear("raven_battleworld:left", 5.0, 6.0, 7.0, 90.0, 60, 25)
    pass(500)
    eq(world.focus, false)
end)

test("answering a report does not take the mouse away from council mode", function()
    boot()
    watch()
    nui("say", { to = -4, text = "On my way" })
    eq({ world.focus, world.sent[#world.sent][2] }, { true, -4 })
    key("chat")
    eq(told("chat"), nil)
end)

test("a report comes as a card with a key, until somebody took it", function()
    boot()
    local row = BattleWire.report.pack({ id = 4, code = "K7QF2", place = 2, side = 2, name = "P2", round = 1, text = "Help", age = 0 })
    hear("raven_battleworld:report", row, true)
    eq({ told("ask").report, told("ask").text, told("ask").key }, { 4, "Help", "K" })
    key("join")
    eq({ asked("claim"), world.sent[#world.sent][3], told("ask") }, { 1, 4, false })
    hear("raven_battleworld:report", row, true)
    hear("raven_battleworld:report", { 4 }, false)
    eq(told("ask"), false)
    key("join")
    eq(asked("claim"), 1)
end)

test("a second line of the same report leaves its card where it is", function()
    boot()
    local report = { id = 4, code = "K7QF2", place = 2, side = 2, name = "P2", round = 1, text = "Help", age = 0 }
    hear("raven_battleworld:report", BattleWire.report.pack(report), true)
    hear("raven_battleworld:report", BattleWire.report.pack(report), false)
    eq(told("ask").report, 4)
    report.by = "Rosa"
    hear("raven_battleworld:report", BattleWire.report.pack(report), false)
    eq(told("ask"), false)
end)

test("a window that comes too late does not take the mouse of council mode", function()
    boot()
    eq(world.out.open(), true)
    watch()
    pass(100)
    hear("raven_battleworld:window", { rooms = {}, gangs = {}, council = true })
    eq({ told("window"), sent("shut") }, { nil, 1 })
    nui("shut")
    eq({ world.focus, world.shared }, { true, true })
end)

test("features that are off leave no key and no way to the server", function()
    boot(function(config)
        for _, name in ipairs({ "watch", "correct", "chat", "reports", "unstuck", "agree" }) do
            config.Features[name] = false
        end
    end)
    eq({ world.mapped["+raven_battle_chat"], world.nui.say, world.nui.fix, world.nui.follow }, { nil, nil, nil, nil })
end)

test("a restart in council mode gives the body and the mouse back", function()
    boot()
    watch()
    pass(100)
    hear("onResourceStop", "raven_battleworld")
    eq({ world.peds[1].hidden, world.peds[1].loose, world.focus, world.frozen }, { false, false, false, false })
end)

--@ The player sits in the stands of a match. The server clock is 5000 behind theirs, person 1 walks to the east, 2 lies on the ground
local T
local function clock()
    return now - 5000
end

local function way(from, places)
    local row = { 0, T.way }
    for i = 0, 3 do
        local frame = { i * 250 }
        for _, place in ipairs(places or { 1, 2 }) do
            for _, value in ipairs({ place, place * 1000 + (place == 1 and (from - 95000 + i * 250) // 5 or 0), 0, 0, place == 2 and 1000 or 90 }) do
                frame[#frame + 1] = value
            end
        end
        row[#row + 1] = frame
    end
    return row
end

local function sit(more)
    T = BattleWire.TAPE
    local rows = {}
    for i = 1, 4 do
        rows[i] = BattleWire.person.pack({ place = i, id = 9 + i, side = (i - 1) % 2 + 1, name = "P" .. i, out = i == 2 or nil })
    end
    local data = {
        code = "K7QF2", place = 0, side = 1, arena = 1, size = 2, need = 3, time = 300, locker = 4, revives = 1, limits = {}, people = rows,
        a = BattleWire.side.pack({ id = 1, name = "North" }), b = BattleWire.side.pack({ id = 2, name = "South" }), phase = phase("fight", 100000),
    }
    local list = { { 4000, T.watch, data }, { 0, T.hands, { BattleWire.hand(1, 1) } }, way(clock()) }
    for _, row in ipairs(more or {}) do
        list[#list + 1] = row
    end
    hear("raven_battleworld:seat", list, { 0, 0, 0 }, 30, clock())
end

--@ Lets time pass, and the server sends on
local function watchOn(seconds, places, rows)
    for i = 1, seconds do
        local list = i == 1 and rows or {}
        list[#list + 1] = way(clock(), places)
        hear("raven_battleworld:tape", list, clock())
        pass(1000)
    end
end

local function copies()
    local n = 0
    for id in pairs(world.peds) do
        n = n + (id > 1000 and 1 or 0)
    end
    return n
end

test("watching from outside: the body stays, copies walk, and the clocks are as late as the match", function()
    boot()
    local at = world.peds[1].at
    sit()
    eq({ told("enter").stands, told("enter").watched, told("enter").phase.left, told("seat").delay }, { true, false, 96000, 30 })
    eq({ world.dark, world.out.isInMatch(), world.out.getSpectated(), world.row, world.banner[1] }, { true, false, "K7QF2", false, true })
    watchOn(3)
    eq({ copies(), world.dark, world.cam, world.frozen, world.off.all }, { 2, false, true, true, true })
    eq({ world.peds[1].at, told("follow") }, { at, 1 })
    local first
    for id, ped in pairs(world.peds) do
        first = id > 1000 and ped.hand and ped or first
    end
    --@ Two meters a second, 400 ms later than it arrived
    local where = first.at.x
    eq(math.abs(where - (10 + (clock() - 400 - 95000) / 500)) < 0.2, true)
    watchOn(1)
    eq(math.abs(first.at.x - where - 2) < 0.2, true)
    eq(#world.points, 0)
end)

test("nothing of the match comes to whoever watches any other way, and old rows after the end do nothing", function()
    boot()
    sit()
    watchOn(1)
    local before = count("phase")
    to("result", 3000)
    eq(count("phase"), before)
    hear("raven_battleworld:unseat")
    pass(1000)
    eq({ world.out.getSpectated(), copies(), world.cam, world.frozen, world.dark, world.row, told("leave") }, { nil, 0, false, false, false, true, nil })
    hear("raven_battleworld:tape", { way(clock()) }, clock())
    hear("raven_battleworld:looks", { { 1, { sex = 1 } } })
    pass(1000)
    eq(copies(), 0)
end)

test("the mouse goes on to the next one who stands, and the keys do the rest", function()
    boot()
    sit()
    watchOn(2, { 1, 2, 3, 4 })
    eq(copies(), 4)
    local from = told("follow")
    eq(from ~= 2, true)
    local seen = {}
    for _ = 1, 3 do
        world.tapped = 24
        pass(100)
        seen[told("follow")] = true
    end
    eq(seen, { [1] = true, [3] = true, [4] = true })
    eq(told("follow"), from)
    world.tapped = 25
    pass(100)
    eq(told("follow") ~= from, true)
    eq(#told("names") > 0, true)
    world.tapped = 74
    pass(100)
    eq(#told("names"), 0)
    world.tapped = 73
    pass(100)
    world.tapped = 73
    pass(100)
    eq(asked("rise"), 1)
    --@ Not while the pause menu is open
    world.paused, world.tapped = true, 24
    from = told("follow")
    pass(100)
    eq(told("follow"), from)
end)

test("when the one who is followed falls the camera goes on to who did it", function()
    boot()
    sit()
    watchOn(2, { 1, 2, 3, 4 })
    while told("follow") ~= 1 do
        world.tapped = 24
        pass(100)
    end
    watchOn(1, { 1, 2, 3, 4 }, { { 0, T.kill, { 4, 1, 1, false, false } } })
    eq({ told("follow"), told("kill").victim, told("kill").old }, { 1, 1, false })
    watchOn(3, { 1, 2, 3, 4 })
    eq(told("follow"), 4)
end)

test("a kill from before is not news", function()
    boot()
    sit({ { 3900, T.kill, { 1, 4, 1, false, false } } })
    eq({ told("kill").old, BattleHere.stands().people[4].out }, { true, true })
end)

test("a look that comes later changes the copy", function()
    boot()
    sit()
    watchOn(1)
    hear("raven_battleworld:looks", { { 1, { torso_1 = 5 } } })
    watchOn(1)
    local looks = 0
    for _, ped in pairs(world.peds) do
        looks = looks + (ped.look and 1 or 0)
    end
    eq({ copies(), looks }, { 2, 1 })
end)

test("whoever is hurt while watching asks to go back to the body, once", function()
    boot()
    sit()
    watchOn(1)
    world.peds[1].health = 150
    pass(500)
    world.peds[1].health = 120
    pass(500)
    eq(asked("rise"), 1)
end)

test("the table works while watching without asking the server, the window does not open", function()
    boot()
    sit()
    key("table")
    eq({ told("table"), asked("table") }, { true, 0 })
    key("table", true)
    eq(told("table"), false)
    eq(world.out.open(), false)
    hear("raven_battleworld:window", { rooms = {}, gangs = {} })
    eq(world.focus, nil)
end)

test("the hud is off the screen behind a big screen and while watching, each for its own reason", function()
    boot()
    local told = {}
    exports.raven_hud = { hide = function(_, on, reason) told[#told + 1] = { on, reason } end }
    enter()
    world.nui.stage({ name = "play" }, function() end)
    world.nui.stage({ name = false }, function() end)
    eq(told, {})
    world.started.raven_hud = true
    world.nui.stage({ name = "summary" }, function() end)
    world.nui.stage({ name = false }, function() end)
    eq(told, { { true, "screen" }, { false, "screen" } })
    boot()
    world.started.raven_hud, told = true, {}
    exports.raven_hud = { hide = function(_, on, reason) told[#told + 1] = { on, reason } end }
    sit()
    watchOn(1)
    eq(told, { { true, "seat" } })
    hear("onResourceStop", "raven_battleworld")
    eq(told, { { true, "seat" }, { false, "seat" } })
end)

test("without the feature there is nothing to sit on, and a restart lets the player go", function()
    boot(function(config)
        config.Features.spectate = false
    end)
    eq({ world.handlers["raven_battleworld:seat"], BattleHere.stands() }, { nil, nil })
    boot()
    sit()
    watchOn(1)
    hear("onResourceStop", "raven_battleworld")
    eq({ copies(), world.cam, world.frozen, world.dark, world.row }, { 0, false, false, false, true })
end)

test("the plans reach the page while the window is open", function()
    boot()
    hear("raven_battleworld:plans", {}, 1, 2, true)
    eq(told("plans"), nil)
    hear("raven_battleworld:window", { rooms = {}, gangs = {} })
    hear("raven_battleworld:plans", {}, 1, 2, true)
    eq(told("plans") ~= nil, true)
end)

test("a restart during the slow moment gives the usual speed back", function()
    boot()
    enter()
    to("fight", 300000)
    to("result", 3000, { last = 1 })
    eq(world.speed, 0.4)
    hear("onResourceStop", "raven_battleworld")
    eq(world.speed, 1.0)
end)

test("a restart in the middle of a match leaves the player free", function()
    boot()
    enter()
    to("intro", 3000)
    hear("onResourceStop", "raven_battleworld")
    eq({ world.frozen, world.banner[#world.banner], world.dark, world.row }, { false, false, false, true })
end)
