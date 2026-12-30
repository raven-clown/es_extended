--@ The camera of the phone in the game of one player

local world
local ui = {}

local vector = { __sub = function(a, b) return vector3(a.x - b.x, a.y - b.y, a.z - b.z) end, __len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end }
function vector3(x, y, z) return setmetatable({ x = x, y = y, z = z }, vector) end
function GetGameTimer() return world.time end
function GetFrameTime() return 0.016 end
function PlayerPedId() return 1 end
function GetVehiclePedIsIn() return world.car or 0 end
function GetEntityHeading(id) return id == 1 and world.heading or world.carHeading end
function GetEntityCoords() return vector3(10.0, 20.0, 30.0) end
function GetPedBoneCoords() return vector3(10.0, 20.0, 30.5) end
function IsEntityDead() return world.dead == true end
function IsPedSwimming() return false end
function IsPedRagdoll() return false end
function IsPedStill() return not world.walks end
function SetEntityHeading(_, value) world.heading = value end
function SetGameplayCamRelativeHeading(value) world.walk = value end
function GetRenderingCam() return world.busy and 5 or world.renders and 9 or -1 end
function CreateCam() world.cams = world.cams + 1 return 9 end
function DestroyCam() world.cams = world.cams - 1 end
function RenderScriptCams(on) world.renders = on end
function SetCamNearClip() end
function SetCamCoord(_, x, y, z) world.at = { x, y, z } end
function SetCamRot(_, tilt, roll, heading) world.tilt, world.roll, world.way = tilt, roll, heading end
function SetEntityLocallyInvisible() world.unseen = world.time end
function DisableAllControlActions() world.keys = {} end
function EnableControlAction(_, key) world.keys[key] = true end
function GetDisabledControlNormal(_, key) return (world.mouse or {})[key] or 0.0 end
function IsDisabledControlJustPressed(_, key) return world.press == key end
function SetCamNearDof(_, value) world.near = value end
function SetCamFarDof(_, value) world.farthest = value end
function SetCamUseShallowDofMode(_, value) world.shallow = value end
function SetCamDofStrength() end
function SetUseHiDof() world.soft = world.time end
function SetCamFov(_, angle) world.angle = angle end
function StartExpensiveSynchronousShapeTestLosProbe() return 1 end
function GetShapeTestResult() return 2, world.wall and 1 or 0, world.wall end
function DrawLightWithRange() world.flashes = world.flashes + 1 end
function HideHudAndRadarThisFrame() world.hidden = world.hidden + 1 end
function HideHelpTextThisFrame() end
function RegisterNUICallback(name, fn) ui[name] = fn end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end

local function frames(count)
    for _ = 1, count do
        world.time = world.time + 16
        for i = #world.threads, 1, -1 do
            local ok, why = coroutine.resume(world.threads[i])
            if not ok then
                error(why, 0)
            end
            if coroutine.status(world.threads[i]) == "dead" then
                table.remove(world.threads, i)
            end
        end
    end
end

local Camera

local function start()
    world = { time = 1000, heading = 90.0, carHeading = 180.0, cams = 0, hidden = 0, flashes = 0, threads = {}, arms = {}, told = {}, hooks = {} }
    Config = { Walk = true }
    load_module("raven_phone/config/config.camera.lua")
    load_module("raven_phone/shared/domain/view.lua")
    PhoneHand = { other = function(arm) world.arms[#world.arms + 1] = arm and arm.name or "none" end, hide = function() world.propless = world.time end }
    RavenHooks = { run = function(name) world.hooks[#world.hooks + 1] = name end }
    Camera = load_module("raven_phone/client/camera.lua")
    Camera.focus = function() world.focus = Camera.isOn() end
    Camera.send = function(action, data) world.told[#world.told + 1] = { action, data } end
end

local function call(name, data)
    local got
    ui[name](data or {}, function(value) got = value end)
    return got
end

--@ The mouse goes that many degrees to the right and down
local function mouse(x, y)
    world.mouse = { [1] = x / Config.Camera.mouse, [2] = y / Config.Camera.mouse }
    frames(1)
    world.mouse = nil
end

local function near(a, b)
    eq(math.abs(a - b) < 0.01, true)
end

test("the_zoom_shows_less_of_the_middle_and_stays_within_its_steps", function()
    start()
    local View = PhoneView
    near(View.angle(50.0, 1.0), 50.0)
    near(View.angle(50.0, 2.0), 2 * math.deg(math.atan(math.tan(math.rad(25)) / 2)))
    eq(View.angle(50.0, 0.01), 120.0)
    eq({ View.zoom(0.1, { 0.5, 1, 10 }), View.zoom(99, { 0.5, 1, 10 }), View.zoom("x", { 0.5, 1, 10 }) }, { 0.5, 10.0, 1.0 })
    eq({ View.between(350.0, 10.0), View.between(10.0, 350.0) }, { 20.0, -20.0 })
end)

test("the_camera_starts_where_the_player_looks_and_leaves_nothing_behind", function()
    start()
    eq(Camera.start(false), true)
    eq({ world.cams, world.renders, Camera.isOn(), world.focus }, { 1, true, true, true })
    near(world.way, 90.0)
    near(world.at[1], 10.0 - 0.35)
    near(world.at[3], 30.62)
    frames(5)
    eq(world.hidden >= 5, true)
    eq(Camera.start(false), true)
    eq(world.cams, 1)
    Camera.stop()
    Camera.stop()
    frames(2)
    eq({ world.cams, world.renders, #world.threads, world.focus, world.arms, world.hooks }, { 0, false, 0, false, { "cellphone_photo_idle", "none" }, { "CameraOn", "CameraOff" } })
end)

test("the_mouse_turns_the_player_who_stands_and_the_way_of_one_who_walks", function()
    start()
    Camera.start(false)
    mouse(-35, -200)
    frames(60)
    near(world.way, 125.0)
    near(world.heading, 125.0)
    near(world.tilt, 75.0)
    world.walks = true
    mouse(35, 0)
    frames(60)
    near(world.heading, 125.0)
    near(world.walk, -35.0)
    eq({ world.keys[30], world.keys[249], world.keys[24], world.keys[1] }, { true, true, nil, nil })
    eq({ world.unseen, world.propless }, { world.time, world.time })
    world.press = 241
    frames(40)
    world.press = nil
    frames(60)
    near(world.angle, PhoneView.angle(50.0, 10.0))
    eq(world.told[#world.told], { "camera", { zoom = 10.0 } })
    Camera.stop()
end)

test("a_selfie_looks_at_the_face_and_stays_in_front_of_it", function()
    start()
    Camera.start(false)
    eq(call("cameraFront", { on = true }), { on = true })
    frames(1)
    --@ It looks back at the face
    near(math.abs(PhoneView.between(world.way, 270.0)) < 12 and 1 or 0, 1)
    eq(world.tilt < 0, true)
    near(world.at[1], 10.0 - 0.72)
    eq(world.unseen < world.time, true)
    mouse(400, 0)
    frames(80)
    eq(world.heading, 90.0)
    local way = math.rad(140.0)
    near(world.at[1], 10.0 - math.sin(way) * 0.72 + math.cos(way) * 0.12)
    call("cameraPose", { pose = 1 })
    call("cameraPose", { pose = 99 })
    eq(world.arms, { "cellphone_photo_idle", "selfie", "peace", "selfie" })
    Camera.stop()
    Config.Camera.front = false
    Camera.start(true)
    eq(call("cameraFront", { on = true }), { on = false })
    Camera.stop()
end)

test("held_keys_tilt_and_lift_the_camera_as_far_as_the_config_says", function()
    start()
    Camera.start(false)
    call("cameraHold", { what = "roll", way = 1 })
    frames(30)
    near(world.roll, 30 * 0.016 * 40.0)
    frames(200)
    near(world.roll, 45.0)
    call("cameraHold", { what = "roll", way = 0 })
    frames(5)
    near(world.roll, 45.0)
    call("cameraHold", { what = "height", way = -1 })
    frames(300)
    near(world.at[3], 30.62 - 0.6)
    call("cameraHold", { what = "height", way = 99 })
    frames(300)
    near(world.at[3], 30.62 - 0.6)
    call("cameraHold", { what = "on", way = 1 })
    call("cameraHold", { what = {}, way = 1 })
    Camera.stop()
end)

test("the_picture_fills_the_screen_for_a_moment_and_goes_back_by_itself", function()
    start()
    Camera.start(false)
    local got
    ui.cameraTake({ fill = 2, flash = true }, function(value) got = value end)
    frames(3)
    eq(got, nil)
    near(world.angle, PhoneView.angle(50.0, 2.0))
    frames(8)
    eq({ got, world.flashes > 0 }, { { on = true }, true })
    call("cameraTake", {})
    frames(1)
    near(world.angle, 50.0)
    ui.cameraTake({ fill = 900 }, function() end)
    frames(1)
    near(world.angle, PhoneView.angle(50.0, 8.0))
    frames(120)
    near(world.angle, 50.0)
    ui.cameraTake({ fill = 0 / 0 }, function() end)
    frames(1)
    eq(world.angle == world.angle, true)
    Camera.stop()
    eq(call("cameraTake", { fill = 2 }), {})
end)

test("what_is_behind_gets_soft_around_what_the_camera_looks_at", function()
    start()
    Camera.start(false)
    frames(5)
    eq(world.soft, nil)
    eq(call("cameraBlur", { on = true }), { on = true })
    frames(400)
    eq({ world.shallow, world.soft, world.near > 20 }, { true, world.time, true })
    world.wall = vector3(8.0, 20.0, 30.62)
    frames(200)
    eq(world.near < 1.5 and world.farthest < 4, true)
    call("cameraBlur", { on = false })
    local before = world.time
    frames(5)
    eq(world.soft <= before, true)
    Config.Camera.blur.enable = false
    eq(call("cameraBlur", { on = true }), { on = false })
    Camera.stop()
end)

test("the_left_button_takes_a_picture_and_walking_can_be_off", function()
    start()
    Config.Walk = false
    Camera.start(false)
    world.press = 24
    frames(1)
    world.press = nil
    eq({ world.told, world.keys[30], world.keys[249] }, { { { "camera", { take = true } } }, nil, true })
    Camera.stop()
end)

test("a_key_that_does_not_work_is_said", function()
    start()
    eq(PhoneView.problems(Config.Camera), {})
    local keys, wrong = PhoneView.keys({ take = "enter", shape = "g", blur = "G", flash = "F13", look = false })
    eq({ keys, #wrong }, { { take = "ENTER", shape = "G" }, 2 })
    eq(#PhoneView.problems({ keys = {}, shapes = { "0:1", "full", "wide" }, shape = "4:3" }), 3)
end)

test("a_wall_comes_before_the_camera", function()
    start()
    world.wall = vector3(9.9, 20.0, 30.62)
    Camera.start(false)
    near(world.at[1], 9.92)
    Camera.stop()
end)

test("in_a_vehicle_the_camera_turns_with_it", function()
    start()
    world.car = 7
    Camera.start(false)
    near(world.way, 180.0)
    world.carHeading = 200.0
    frames(1)
    near(world.way, 200.0)
    world.car = nil
    frames(2)
    near(world.way, 90.0)
    Camera.stop()
end)

test("who_dies_or_sees_something_else_has_no_camera", function()
    start()
    world.busy = true
    local got
    CreateThread(function() got = Camera.start(false) end)
    frames(3)
    eq(got, nil)
    frames(20)
    eq(got, false)
    world.busy, world.dead = nil, true
    eq(Camera.start(false), false)
    world.dead = nil
    eq(Camera.start(false), true)
    world.dead = true
    frames(2)
    eq({ Camera.isOn(), world.cams, world.told }, { false, 0, { { "camera", { on = false } } } })
end)

test("a_camera_of_another_resource_gets_the_view_and_keeps_it", function()
    start()
    eq(Camera.start(false), true)
    frames(2)
    eq(Camera.isOn(), true)
    world.busy = true
    frames(2)
    eq({ Camera.isOn(), world.cams, world.renders, world.told }, { false, 0, true, { { "camera", { on = false } } } })
end)

test("the_camera_starts_again_right_after_it_stopped_and_not_when_the_phone_is_away", function()
    start()
    world.busy = true
    local got
    CreateThread(function() got = Camera.start(false) end)
    frames(2)
    world.busy = nil
    frames(1)
    eq({ got, world.cams }, { true, 1 })
    Camera.stop()
    got, world.busy = nil, true
    CreateThread(function() got = Camera.start(false) end)
    frames(2)
    Camera.stop()
    world.busy = nil
    frames(1)
    eq({ got, world.cams }, { false, 0 })
end)

test("the_hud_goes_away_with_the_camera_when_it_runs", function()
    start()
    local stateBefore, exportsBefore, running, told = GetResourceState, exports, "missing", {}
    GetResourceState = function(name) return name == "raven_hud" and running or "missing" end
    exports = { raven_hud = { hide = function(_, ...) told[#told + 1] = { ... } end } }
    load_module("raven_phone/config/functions/config.functions.client.lua")
    Config.Hooks.CameraOn()
    Config.Hooks.CameraOff()
    eq(told, {})
    running = "started"
    Config.Hooks.CameraOn()
    Config.Hooks.CameraOff()
    GetResourceState, exports = stateBefore, exportsBefore
    eq(told, { { true, "camera" }, { false, "camera" } })
end)

test("every_look_and_pose_of_the_config_has_a_text", function()
    start()
    load_module("raven_phone/config/config.locale.lua")
    for _, look in ipairs(Config.Camera.looks) do
        eq({ look.name, type(Config.Locale["look_" .. look.name]) }, { look.name, "string" })
    end
    for _, pose in ipairs(Config.Camera.poses) do
        eq({ pose.name, type(Config.Locale["pose_" .. pose.name]) }, { pose.name, "string" })
    end
end)
