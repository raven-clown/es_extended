local world

local vector = {
    __sub = function(a, b)
        return vector3(a.x - b.x, a.y - b.y, a.z - b.z)
    end,
    __len = function(v)
        return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
    end,
}
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, vector)
end
function GetConvar(_, value) return value end
function GetCurrentResourceName() return "raven_skin" end
function GetInvokingResource() return world.caller end
function GetResourceState() return "missing" end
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
    local co = coroutine.create(fn)
    assert(coroutine.resume(co))
    if coroutine.status(co) ~= "dead" then
        world.threads[#world.threads + 1] = co
    end
end
function Wait() coroutine.yield() end
function SetTimeout(_, fn) world.late[#world.late + 1] = fn end
function GetGameTimer() return world.now end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local box = {}
        fn(data or {}, function(value)
            box.count, box.value = (box.count or 0) + 1, value
        end)
        return box
    end
end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping() end
function joaat() return 5 end
function GetControlInstructionalButton() return "t_G" end
function IsPauseMenuActive() return false end

--@ One frame of the game
local function frame(ms)
    world.now = world.now + (ms or 16)
    local list = world.threads
    world.threads = {}
    for _, co in ipairs(list) do
        local ok, err = coroutine.resume(co)
        assert(ok, err)
        if coroutine.status(co) ~= "dead" then
            world.threads[#world.threads + 1] = co
        end
    end
end

function PlayerPedId() return world.ped end
function PlayerId() return 0 end
function GetPlayerServerId(player) return player + 10 end
function GetActivePlayers() return { 0, 1, 2 } end
function GetPlayerPed(player) return player == 0 and world.ped or 500 + player end
function GetEntityCoords(ped) return ped == 502 and vector3(90.0, 0.0, 0.0) or ped == 501 and vector3(2.0, 0.0, 0.0) or vector3(0.0, 0.0, 0.0) end
function GetEntityHeading() return world.heading end
function SetEntityHeading(_, heading) world.heading = heading end
function FreezeEntityPosition(ped, on) world.frozen[ped] = on or nil end
function SetPedCurrentWeaponVisible(ped, on) world.weapon[ped] = on end
function IsEntityDead() return world.dead == true end
function IsPedInAnyVehicle() return world.car == true end
function CreateCam() world.cams = world.cams + 1 return 9 end
function DestroyCam() world.cams = world.cams - 1 end
function RenderScriptCams(on) world.rendering = on end
function SetCamCoord(_, x, y, z) world.cam = vector3(x, y, z) end
function PointCamAtCoord(_, x, y, z) world.eye = vector3(x, y, z) end
function StartExpensiveSynchronousShapeTestLosProbe(x, y, z, toX, toY)
    world.ray = { vector3(x, y, z), math.deg(math.atan(-(toX - x), toY - y)) % 360 }
    return 1
end
function GetShapeTestResult()
    local wall = world.wall and world.wall(world.ray[2])
    return 2, wall and 1 or 0, wall and vector3(world.ray[1].x + wall, world.ray[1].y, world.ray[1].z) or vector3(0.0, 0.0, 0.0)
end
function GetAspectRatio() return 16 / 9 end
function SetEntityLocallyInvisible(ped) world.hidden[ped] = world.now end
function TaskPlayAnim() world.hands = true end
function StopAnimTask() world.hands = false end
function HasAnimDictLoaded() return true end
function IsScreenFadedIn() return world.fade ~= true end
function NetworkIsPlayerActive() return true end
function GetIsLoadingScreenActive() return false end
for _, name in ipairs({ "SetCamFov", "ClearPedTasks", "HideHudAndRadarThisFrame", "RequestAnimDict", "RemoveAnimDict", "DisableControlAction" }) do
    _G[name] = function() end
end
function DrawLightWithRange() world.lit = world.now end
function GetNumberOfPedDrawableVariations(ped) return ped == 1 and 100 or 200 end
function GetNumberOfPedTextureVariations(_, _, piece) return piece == 7 and 4 or 1 end
function GetNumberOfPedPropDrawableVariations() return 30 end
function GetNumberOfPedPropTextureVariations() return 2 end
function GetPedHeadOverlayNum() return 20 end
function GetNumHairColors() return 2 end
function GetNumMakeupColors() return 1 end
function GetPedHairRgbColor(i) return i, 2, 3 end
function GetPedMakeupRgbColor() return 9, 9, 9 end

local CONFIG <const> = { "general", "locale", "events", "features", "prices", "shops", "wardrobe", "locks", "staff", "pieces" }

local function boot(change)
    world = {
        handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, points = {}, notes = {}, keys = {}, commands = {}, threads = {}, now = 0, ped = 1, heading = 90.0, frozen = {}, weapon = {}, hidden = {}, cams = 0,
        tried = {}, editing = true,
    }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, name in ipairs(CONFIG) do
        load_module(("raven_skin/config/config.%s.lua"):format(name))
    end
    Config.Shops.police = { parts = { "torso" }, points = vector3(0.0, 0.0, 0.0), who = { jobs = { police = 1 } }, key = "G" }
    Config.Shops.vip = { parts = { "torso" }, points = vector3(0.0, 0.0, 0.0), who = { ranks = { vip = 1 } } }
    Config.Locks.list = { { part = "torso", pieces = { 5, { 8, 9 } }, who = { jobs = { police = 2 }, items = { gold = 3 } } } }
    if change then
        change(Config)
    end
    for _, name in ipairs({ "parts", "who", "locks", "features", "wire", "book" }) do
        load_module(("raven_skin/shared/domain/%s.lua"):format(name))
    end
    RavenPoints = {
        add = function(p) world.points[#world.points + 1] = p end, clear = function() world.points = {} end, refreshBlips = function() end,
        input = function(name, _, key, fn) world.keys[key] = { name = name, press = fn } end, active = function() return world.active end,
    }
    load_module("raven_skin/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.Bought = function(shop, parts) world.bought = { shop, parts } end
    Config.Hooks.Closed = function(shop) world.closed = shop end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "none", grade = 0 } end
    Config.FrameworkItemLabel = function(name) return "The " .. name end
    Config.FrameworkItemCount = function() return 0 end
    Config.FrameworkRank = function() return nil end
    Config.FrameworkGangs = function() return {} end
    Config.FrameworkMakeRoom = function() end
    Config.FrameworkEditing = function() return world.editing end
    Config.FrameworkPreview = function(changes)
        world.tried[#world.tried + 1] = changes
        if changes.sex and world.ped ~= changes.sex + 1 then
            world.ped = changes.sex + 1
        end
    end
    for _, name in ipairs({ "stage", "pieces", "window", "offer", "main" }) do
        load_module(("raven_skin/client/%s.lua"):format(name))
    end
    world.handlers.onClientResourceStart("raven_skin")
end

local function indexOf(name)
    for i, shop in ipairs(SkinWindow.book.shops) do
        if shop.name == name then
            return i
        end
    end
end

local function last(action)
    for i = #world.page, 1, -1 do
        if world.page[i].action == action then
            return world.page[i]
        end
    end
end

local NOTHING <const> = { { {}, {} }, { {}, {} }, {} }

local function open(name, skin, more)
    world.active = { key = name }
    local shop = SkinWindow.book.byName[name]
    world.keys[shop.key].press(world.active)
    more = more or {}
    world.handlers["raven_skin:window"](indexOf(name), 7, SkinParts.pack(skin or { sex = 0, torso_1 = 7 }), { 900, 5000 }, more.locks or NOTHING, more.closet)
end

local function sent(name)
    local count, found = 0, nil
    for _, message in ipairs(world.sent) do
        if message[1] == "raven_skin:" .. name then
            count, found = count + 1, message
        end
    end
    return count, found
end

test("shops show only for who may use them", function()
    boot()
    local function sees(name)
        for _, p in ipairs(world.points) do
            if p.key == name then
                return p.canSee()
            end
        end
    end
    eq({ sees("clothes"), sees("police"), sees("vip") }, { true, false, true })
    world.handlers["esx:setJob"]({ name = "police", grade = 1 })
    eq(sees("police"), true)
    eq({ world.keys.E.name, world.keys.G.name }, { "raven_skin", "raven_skin_g" })
end)

test("the page gets everything it needs, and the character stands in front of a camera", function()
    boot(function(config)
        config.Pieces.male = { torso = { [7] = "Hoodie" } }
    end)
    open("clothes")
    local page = last("open")
    eq({ page.name, page.mode, page.title, page.cash, page.bank, page.skin.torso_1, page.skin.helmet_1 }, { "clothes", "shop", "Clothes", 900, 5000, 7, -1 })
    eq({ page.parts[1].name, page.parts[1].price, page.limits.torso_1, page.limits.torso_2, page.limits.tshirt_2 }, { "torso", SkinWindow.book.byName.clothes.prices.torso, 99, 3, 0 })
    eq({ page.pieces, page.palettes.hair }, { { { "torso", 7, "Hoodie" } }, { { 0, 2, 3 }, { 1, 2, 3 } } })
    eq({ world.focus, world.cams, world.rendering, world.frozen[1], world.weapon[1] }, { true, 1, true, true, false })
    frame()
    eq({ world.hidden[501], world.hidden[502], world.lit }, { 16, nil, 16 })
end)

test("closing gives back everything, whatever closed it", function()
    local ways = {
        button = function() world.nui.close() end,
        server = function() world.handlers["raven_skin:shut"]() end,
        session = function() world.handlers["esx:skin:sessionChanged"](false) end,
        dead = function() world.dead = true frame() end,
        car = function() world.car = true frame() end,
        logout = function() world.handlers["esx:onPlayerLogout"]() end,
        script = function() world.out.close() end,
        block = function() world.out.block(true) end,
        stop = function() world.handlers.onResourceStop("raven_skin") end,
    }
    for name, close in pairs(ways) do
        boot()
        open("clothes")
        world.nui.hands({ on = true })
        world.nui.turn({ by = 0.4 })
        for _ = 1, 50 do
            frame()
        end
        eq(world.heading ~= 90.0, true, name)
        close()
        world.dead, world.car = nil, nil
        world.hidden = {}
        for _ = 1, 50 do
            frame()
        end
        eq({ world.focus, world.cams, world.rendering, world.frozen, world.weapon[1], world.heading, world.hands, world.hidden }, { false, 0, false, {}, true, 90.0, false, {} }, name)
        eq(#world.threads, 0, name)
        local count, message = sent("close")
        eq(count, (name == "server" or name == "stop") and 0 or 1, name)
        eq(message and message[2], count == 1 and 7 or nil, name)
    end
end)

test("a panel that opens in the frame the last one closed has one camera loop", function()
    boot()
    open("clothes")
    frame()
    world.handlers["raven_skin:shut"]()
    open("clothes")
    local drawn, light = 0, DrawLightWithRange
    DrawLightWithRange = function()
        drawn = drawn + 1
    end
    frame()
    drawn = 0
    frame()
    DrawLightWithRange = light
    eq(drawn, 1)
end)

test("a creator that was closed while it waited does not open any more", function()
    for number, wanted in pairs({ [3] = 0, [4] = 1 }) do
        boot()
        world.fade = true
        CreateThread(function()
            world.handlers["raven_skin:window"](-3, 3, SkinParts.pack({ sex = 0 }), { 0, 0 }, NOTHING)
        end)
        world.handlers["raven_skin:shut"]()
        if number == 4 then
            CreateThread(function()
                world.handlers["raven_skin:window"](-3, 4, SkinParts.pack({ sex = 0 }), { 0, 0 }, NOTHING)
            end)
        end
        world.fade = nil
        frame()
        local opened = 0
        for _, message in ipairs(world.page) do
            opened = opened + (message.action == "open" and 1 or 0)
        end
        eq(opened, wanted, number)
    end
end)

test("trying on shows it at once and answers with the new ends", function()
    boot()
    open("clothes", { sex = 0, torso_1 = 1 })
    eq(world.nui["try"]({ changes = { torso_1 = 7 } }).value, { ok = true, limits = { torso_1 = 99, torso_2 = 3 } })
    eq(world.tried[#world.tried], { torso_1 = 7 })
    eq(world.nui["try"]({ changes = { nonsense = 7, torso_1 = "x", torso_2 = 9000 } }).value.limits, { torso_1 = 99, torso_2 = 3 })
    eq(world.tried[#world.tried], { torso_2 = 255 })
end)

test("another body is another ped, and it stays on show", function()
    boot()
    open("surgery", { sex = 0 })
    world.nui.hands({ on = true })
    world.hands = nil
    local answer = world.nui["try"]({ changes = { sex = 1 } }).value
    eq({ answer.pieces ~= nil, world.ped }, { true, 2 })
    frame()
    eq({ world.frozen[2], world.weapon[2], world.hands }, { true, false, true })
end)

test("buying sends numbers and tells the hook", function()
    boot()
    open("clothes")
    local box = world.nui.buy({ changes = { torso_1 = 8, torso_2 = 1 }, way = "bank" })
    local _, message = sent("do")
    eq({ message[3], message[4], message[5] }, { SkinWire.DOES.buy, SkinParts.pack({ torso_1 = 8, torso_2 = 1 }), 2 })
    eq(box.value, nil)
    world.handlers["raven_skin:skin"](SkinParts.pack({ sex = 0, torso_1 = 8, torso_2 = 1 }))
    world.handlers["raven_skin:answer"](message[2], true)
    eq({ box.value, world.bought, last("skin").skin.torso_1 }, { { ok = true }, { "clothes", { "torso" } }, 8 })
    box = world.nui.buy({ changes = { torso_1 = 9 }, way = "cash" })
    _, message = sent("do")
    world.handlers["raven_skin:answer"](message[2], false, RavenNotice.new(Config.Locale).pack("piece_locked", "error", "torso"))
    eq(box.value, { ok = false, text = "You can not wear this: Top" })
end)

test("a request without an answer ends, and closing answers all of them once", function()
    boot()
    open("clothes")
    local first = world.nui.wear({ id = 3 })
    world.late[#world.late]()
    eq(first.value.ok, false)
    local second = world.nui.wear({ id = 3 })
    world.nui.close()
    world.late[#world.late]()
    eq({ second.count, second.value }, { 1, { ok = false } })
end)

test("locks read well", function()
    boot()
    open("clothes", nil, { locks = { { { 1 }, { SkinWire.packLock({ id = 4, sex = 0, part = "torso", piece = 30, colour = 2, who = { { kind = "nobody" } } }) } }, { { 1 }, {} }, { { 12, SkinParts.byName.hat.index } } },
        closet = { { SkinWire.outfit.pack({ id = 12, name = "Old", sex = 0, data = SkinParts.pack({ torso_1 = 3 }) }) }, 5 } })
    local page = last("open")
    eq(page.locks, {
        { part = "torso", pieces = { 5, 8, 9 }, why = "Police from grade 2, The gold x3" },
        { id = 4, part = "torso", sex = 0, pieces = { 30 }, colours = { 2 }, why = "nobody" },
    })
    eq(page.closet, { slots = 5, list = { { id = 12, name = "Old", sex = 0, clothes = { torso_1 = 3 }, shut = "hat" } } })
end)

test("nobody walks away from a creator, and it waits for the world", function()
    boot()
    world.fade = true
    CreateThread(function()
        world.handlers["raven_skin:window"](-3, 1, SkinParts.pack({ sex = 0 }), { 0, 0 }, NOTHING)
    end)
    eq(last("open"), nil)
    world.fade = nil
    frame()
    eq({ last("open").mode, last("open").idle, last("open").title }, { "creation", nil, "Your character" })
    world.nui.close()
    world.out.block(true)
    eq({ world.out.close(), world.out.isOpen(), (sent("close")) }, { false, "creation", 0 })
end)

test("the inventory is closed before a panel takes the mouse, whoever opened it", function()
    boot()
    local order = {}
    Config.FrameworkMakeRoom = function() order[#order + 1] = { "room", world.focus } end
    world.handlers["raven_skin:window"](-3, 1, SkinParts.pack({ sex = 0 }), { 0, 0 }, NOTHING)
    eq({ order, world.focus }, { { { "room" } }, true })
end)

test("the inventory of the config closes, and a stopped or failing one does no harm", function()
    boot()
    local closed, state = 0, "started"
    local before, room = GetResourceState, nil
    GetResourceState = function(name) return name == "raven_inventory" and state or "missing" end
    exports = setmetatable({}, { __call = function() end, __index = function(_, name)
        return ({ raven_core = { getSharedObject = function() return {} end }, raven_inventory = { close = function()
            closed = closed + 1
            assert(closed < 2, "boom")
        end } })[name]
    end })
    load_module("raven_skin/config/functions/config.framework.client.lua")
    room = Config.FrameworkMakeRoom
    room()
    room()
    state = "missing"
    room()
    GetResourceState = before
    eq(closed, 2)
end)

test("the hooks hear whether the character is new or made again", function()
    for _, again in ipairs({ false, true }) do
        boot()
        local heard = {}
        Config.Hooks.Creating = function(...) heard[#heard + 1] = { "creating", ... } end
        Config.Hooks.Created = function(...) heard[#heard + 1] = { "created", ... } end
        world.handlers["raven_skin:window"](-3, 1, SkinParts.pack({ sex = 0 }), { 0, 0 }, NOTHING, nil, nil, again or nil)
        world.nui.buy({ changes = {}, way = "cash" })
        local _, request = sent("do")
        world.handlers["raven_skin:answer"](request[2], true)
        eq(heard, { { "creating", again }, { "created", again } })
    end
end)

test("a window nobody waits for any more is closed again", function()
    boot()
    world.active = { key = "clothes" }
    world.keys.E.press(world.active)
    world.active = nil
    world.handlers["raven_skin:window"](indexOf("clothes"), 9, {}, { 0, 0 }, NOTHING)
    eq({ last("open"), sent("close") }, { nil, 1, { "raven_skin:close", 9, n = 2 } })
    world.car = true
    world.active = { key = "clothes" }
    world.keys.E.press(world.active)
    eq({ (sent("open")), world.notes[1][3] }, { 1, "in_vehicle" })
end)

test("the camera leaves the character in the middle of the free space, looks for room and stops at a wall", function()
    boot()
    open("clothes")
    world.nui.frame({ share = 0.3 })
    for _ = 1, 200 do
        frame()
    end
    --@ The character looks along heading 90, which is -x. The camera looks back, so the right of the picture is -y
    eq({ world.cam.x < -1, world.eye.y < -0.1, math.abs(world.cam.y - world.eye.y) < 0.01 }, { true, true, true })
    world.nui.close()

    boot(function(config)
        config.Look.side = "left"
    end)
    open("clothes")
    world.nui.frame({ share = 0.3 })
    for _ = 1, 200 do
        frame()
    end
    eq(world.eye.y > 0.1, true)

    boot()
    world.wall = function(heading) return math.abs(heading - 90) < 1 and 0.6 or nil end
    open("clothes")
    eq(math.abs(world.heading - 135.0) < 0.01, true)

    boot()
    world.wall = function() return 0.9 end
    open("clothes")
    for _ = 1, 200 do
        frame()
    end
    eq(#(world.cam - world.eye) < 0.8, true)
end)

test("the wheel stays between its ends", function()
    boot()
    open("clothes")
    world.nui.focus({ name = "head" })
    local ends = Config.View.zoom.head
    for way, wanted in pairs({ [1] = ends[1], [-1] = ends[2] }) do
        for _ = 1, 30 do
            world.nui.zoom({ by = way })
        end
        for _ = 1, 300 do
            frame()
        end
        eq(math.abs(#(world.cam - world.eye) - wanted) < 0.02, true, way)
    end
end)

test("staff get every part that can be locked, and names for the lists", function()
    boot()
    local lock = SkinWire.packLock({ id = 4, sex = 1, part = "mask", piece = 30, colour = -1, who = { { kind = "job", name = "police", level = 2, label = "Police" } }, by = "Ann", at = 5 }, true)
    world.handlers["raven_skin:window"](-2, 2, SkinParts.pack({ sex = 0 }), { 0, 0 }, NOTHING, nil, { { true, true, false, true, true, true, true, true }, { lock }, { { "police", "Police", { { 0, "Cadet" } } } }, { { 7, "Hawks" } }, { { "vip", "VIP", 3 } }, 44 })
    local page = last("open")
    eq({ page.mode, page.parts[1].name, page.staff.rights.unlock, page.staff.rights.lock, page.staff.target }, { "staff", "sex", false, true, 44 })
    eq(page.staff.locks[1], { id = 4, part = "mask", sex = 1, pieces = { 30 }, why = "Police from grade 2", who = { { 1, "police", 2, "Police" } }, by = "Ann", at = 5 })
    eq({ #page.staff.fixed, page.staff.fixed[1].id, page.staff.fixed[1].part, page.staff.fixed[1].sex, page.staff.fixed[1].pieces }, { 1, "c1", "torso", nil, { 5, 8, 9 } })
    eq({ page.staff.jobs, page.staff.gangs, page.staff.ranks }, { { { name = "police", label = "Police", grades = { { name = 0, label = "Cadet" } } } }, { { name = 7, label = "Hawks" } }, { { name = "vip", label = "VIP", most = 3 } } })
    world.nui.lock({ sex = 0, part = "torso", piece = 5, who = { { 1, "police", 2, "Police" }, { 2, 7, 1, "Hawks" } } })
    local _, message = sent("do")
    eq({ table.unpack(message, 3) }, { SkinWire.DOES.lock, 0, SkinParts.byName.torso.index, 5, -1, { { 1, "police", 2 }, { 2, 7, 1 } }, { "Police", "Hawks" } })
    world.handlers["raven_skin:lock"](4)
    eq(last("lock").gone, 4)
    world.handlers["raven_skin:undo"](2)
    eq(last("undo").left, 2)
end)

test("a player hears about one new lock without who made it", function()
    boot()
    open("clothes")
    world.handlers["raven_skin:lock"](SkinWire.packLock({ id = 4, sex = 1, part = "mask", piece = 30, colour = -1, who = { { kind = "job", name = "police", level = 2, label = "Police" } } }))
    eq(last("lock").lock, { id = 4, part = "mask", sex = 1, pieces = { 30 }, why = "Police from grade 2" })
    world.handlers["raven_skin:marks"]({ { 12, SkinParts.byName.mask.index } })
    eq(last("marks").marks, { { id = 12, part = "mask" } })
    world.handlers["raven_skin:locks"]({ { {}, {} }, { {}, {} }, {} })
    eq({ last("locks").locks, last("marks").marks }, { {}, {} })
end)

test("some grades of a job read as what they are", function()
    boot(function(config)
        config.Locks.list = { { part = "torso", pieces = 5, who = { jobs = { police = { 2, 4 } } } } }
    end)
    open("clothes", nil, { locks = { { { 1 }, {} }, { {}, {} }, {} } })
    eq(last("open").locks[1].why, "Police grade 2, 4")
end)

test("an offer is answered with a key, not by a press that was meant for something else", function()
    boot()
    world.handlers["raven_skin:offer"](6, 12, false, "Work")
    eq({ last("offer").offer.name, last("offer").offer.yes }, { "Player 12", "G" })
    world.commands["+raven_skin_yes"]()
    eq((sent("offer")), 0)
    world.now = 1500
    world.commands["+raven_skin_yes"]()
    world.commands["+raven_skin_yes"]()
    local count, message = sent("offer")
    eq({ count, message[2], message[3], last("offer").offer }, { 1, 6, true })
    world.active = { key = "clothes" }
    world.keys.E.press(world.active)
    eq((sent("open")), 0)
end)

test("the hud is off the screen while a panel is open", function()
    boot()
    local before, told = GetResourceState, {}
    load_module("raven_skin/config/functions/config.functions.client.lua")
    exports.raven_hud = { hide = function(_, on) told[#told + 1] = on end }
    Config.Hooks.Opened("clothes")
    Config.Hooks.Closed("clothes")
    eq(told, {})
    GetResourceState = function(name) return name == "raven_hud" and "started" or "missing" end
    open("clothes")
    eq(told, { true })
    SkinWindow.close()
    GetResourceState = before
    eq(told, { true, false })
end)

test("what is turned off is not there", function()
    boot(function(config)
        config.Features = { shops = false, wardrobe = false, locks = false, creation = false, staff = false, view = false }
    end)
    eq({ #world.points, next(world.commands), world.handlers["raven_skin:offer"] }, { 0 })
end)
