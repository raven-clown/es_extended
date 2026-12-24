--@ The camera of the phone in the game of one player

local world
local ui = {}

function vector3(x, y, z) return { x = x, y = y, z = z } end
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
function GetRenderingCam() return world.busy and 5 or -1 end
function CreateCam() world.cams = world.cams + 1 return 9 end
function DestroyCam() world.cams = world.cams - 1 end
function RenderScriptCams(on) world.renders = on end
function SetCamNearClip() end
function PointCamAtCoord(_, x, y, z) world.looks = { x, y, z } end
function SetCamCoord(_, x, y, z) world.at = { x, y, z } end
function SetCamRot(_, tilt, _, heading) world.tilt, world.way = tilt, heading end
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
    Config = {}
    load_module("raven_phone/config/config.camera.lua")
    load_module("raven_phone/shared/domain/view.lua")
    PhoneHand = { other = function(arm) world.arms[#world.arms + 1] = arm and arm.name or "none" end }
    RavenHooks = { run = function(name) world.hooks[#world.hooks + 1] = name end }
    Camera = load_module("raven_phone/client/camera.lua")
    Camera.send = function(action, data) world.told[#world.told + 1] = { action, data } end
end

local function call(name, data)
    local got
    ui[name](data or {}, function(value) got = value end)
    return got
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
    eq({ world.cams, world.renders, Camera.isOn() }, { 1, true, true })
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
    eq({ world.cams, world.renders, #world.threads, world.arms, world.hooks }, { 0, false, 0, { "cellphone_photo_idle", "none" }, { "CameraOn", "CameraOff" } })
end)

test("a_drag_turns_the_player_who_stands_and_the_way_of_one_who_walks", function()
    start()
    Camera.start(false)
    call("cameraTurn", { x = 0.5, y = 9 })
    frames(60)
    near(world.way, 125.0)
    near(world.heading, 125.0)
    near(world.tilt, 75.0)
    world.walks = true
    call("cameraTurn", { x = -0.5, y = 0 })
    frames(60)
    near(world.heading, 125.0)
    near(world.walk, -35.0)
    call("cameraTurn", { x = "a", y = {} })
    call("cameraZoom", { zoom = 10 })
    frames(60)
    near(world.angle, PhoneView.angle(50.0, 10.0))
    Camera.stop()
end)

test("a_selfie_looks_at_the_face_and_stays_in_front_of_it", function()
    start()
    Camera.start(false)
    eq(call("cameraFront", { on = true }), { on = true })
    frames(1)
    eq(world.looks, { 10.0, 20.0, 30.62 })
    near(world.at[1], 10.0 - 0.72)
    call("cameraTurn", { x = 50, y = 0 })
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

test("the_flash_is_there_before_the_picture_and_goes_out_again", function()
    start()
    Camera.start(false)
    eq(call("cameraFlash"), nil)
    frames(3)
    eq(world.flashes > 0, true)
    frames(60)
    local before = world.flashes
    frames(10)
    eq(world.flashes, before)
    Camera.stop()
    eq(call("cameraFlash"), {})
end)

test("who_dies_or_sees_something_else_has_no_camera", function()
    start()
    world.busy = true
    eq(Camera.start(false), false)
    world.busy, world.dead = nil, true
    eq(Camera.start(false), false)
    world.dead = nil
    eq(Camera.start(false), true)
    world.dead = true
    frames(2)
    eq({ Camera.isOn(), world.cams, world.told }, { false, 0, { { "camera", { on = false } } } })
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
