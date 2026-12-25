PhoneCamera = {}

--@ The camera of the phone: the phone is put away and the player looks through it with the whole screen. The mouse aims, the page has
--@ the frame and the keys. Nothing in here runs while nobody takes a picture

local Camera, Hand, View = PhoneCamera, PhoneHand, PhoneView
local C <const> = Config.Camera
local WORLD <const> = 1 + 2 + 16 + 256
local HEAD <const> = 31086

local on, cam = false, nil
--@ The game showed this camera. Before that nobody can have taken the view away
local seen = false
local front, zoom, zoomTo = false, 1.0, 1.0
--@ On foot the direction is the one of the world, in a vehicle it is counted from the front of it
local turn, turnTo, tilt, tiltTo, vehicle = 0.0, 0.0, 0.0, 0.0, 0
local roll, height = 0.0, 0.0
--@ The buttons that are held: -1, 0 or 1
local held = { roll = 0, height = 0 }
local blur, far, farTo, looked = false, 6.0, 6.0, 0
--@ While the picture is taken the frame of the page fills the whole height, so nothing of the picture is lost
local tight, tightEnds, lit = 1.0, 0, 0

--@ Walking and driving, and talking to others. Everything else on the keys is the camera
local MOVE <const> = { 21, 30, 31, 32, 33, 34, 35, 59, 60, 63, 64, 71, 72 }
local TALK <const> = { 249 }

local function arm(pose)
    Hand.other(front and (pose and { dict = pose.dict, name = pose.anim } or C.selfie) or C.back)
end

local function straight()
    local ped = PlayerPedId()
    vehicle = GetVehiclePedIsIn(ped, false)
    turn = front and 0.0 or vehicle == 0 and GetEntityHeading(ped) or 0.0
    turnTo, tilt, tiltTo, roll, height = turn, 0.0, 0.0, 0.0, 0.0
    held.roll, held.height = 0, 0
end

--@ What is between two points, seen by the game right now
---@return boolean hit, vector3 spot
local function ray(from, x, y, z)
    local _, hit, spot = GetShapeTestResult(StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, x, y, z, WORLD, PlayerPedId(), 4))
    return hit == 1, spot
end

--@ A wall between the body and the camera comes before it
local function reach(from, x, y, z)
    local hit, spot = ray(from, from.x + x, from.y + y, from.z + z)
    if not hit then
        return from.x + x, from.y + y, from.z + z
    end
    return from.x + (spot.x - from.x) * 0.8, from.y + (spot.y - from.y) * 0.8, from.z + (spot.z - from.z) * 0.8
end

--@ Sharp is what the middle of the frame shows
local function focus(x, y, z, heading, seconds)
    local goal = C.place.selfie.ahead
    if not front then
        local now = GetGameTimer()
        if now - looked > 150 then
            looked = now
            local up, way = math.rad(tilt), math.rad(heading)
            local flat = math.cos(up) * 60.0
            local at = vector3(x, y, z)
            local hit, spot = ray(at, x - math.sin(way) * flat, y + math.cos(way) * flat, z + math.sin(up) * 60.0)
            farTo = hit and math.max(0.6, #(spot - at)) or 60.0
        end
        goal = farTo
    end
    far = View.glide(far, goal, seconds)
    local least, most = View.sharp(far)
    SetCamNearDof(cam, least)
    SetCamFarDof(cam, most)
    SetUseHiDof()
end

local function aim()
    --@ The closer it looks, the less the mouse moves it
    local speed = C.mouse * (front and 1.0 or math.min(1.0, 1.0 / zoomTo))
    local x, y = GetDisabledControlNormal(0, 1) * speed, GetDisabledControlNormal(0, 2) * speed
    if x == 0.0 and y == 0.0 then
        return
    end
    if front then
        local place = C.place.selfie
        turnTo = math.max(-place.turn, math.min(place.turn, turnTo + x))
        tiltTo = math.max(-place.tilt, math.min(place.tilt, tiltTo + y))
    else
        turnTo, tiltTo = turnTo - x, View.tilt(tiltTo - y)
    end
end

local function controls()
    DisableAllControlActions(0)
    for i = 1, #TALK do
        EnableControlAction(0, TALK[i], true)
    end
    if Config.Walk then
        for i = 1, #MOVE do
            EnableControlAction(0, MOVE[i], true)
        end
    end
    aim()
    local wheel = IsDisabledControlJustPressed(0, 241) and 1 or IsDisabledControlJustPressed(0, 242) and -1 or 0
    if wheel ~= 0 then
        zoomTo = View.zoom(zoomTo * 1.15 ^ wheel, C.zoom)
        Camera.send("camera", { zoom = zoomTo })
    end
    if C.click and IsDisabledControlJustPressed(0, 24) then
        Camera.send("camera", { take = true })
    end
end

local function frame(ped)
    local seconds = GetFrameTime()
    turn, tilt, zoom = View.glide(turn, turnTo, seconds), View.glide(tilt, tiltTo, seconds), View.glide(zoom, zoomTo, seconds)
    roll = View.move(roll, held.roll, C.roll.speed, seconds, { -C.roll.most, C.roll.most })
    height = View.move(height, held.height, C.height.speed, seconds, C.height)
    if GetVehiclePedIsIn(ped, false) ~= vehicle then
        straight()
    end
    local at = GetEntityCoords(ped)
    local x, y, z, up, way
    if front then
        local face = vehicle ~= 0 and GetPedBoneCoords(ped, HEAD, 0.0, 0.0, 0.0) or vector3(at.x, at.y, at.z + C.place.back.up)
        local aside, ahead, above = View.selfie(GetEntityHeading(ped), turn, tilt, C.place.selfie)
        x, y, z = reach(face, aside, ahead, above + height * 0.5)
        up, way = View.towards(face.x - x, face.y - y, face.z - z)
    else
        way, up = vehicle ~= 0 and GetEntityHeading(vehicle) + turn or turn, tilt
        if vehicle ~= 0 then
            local head = GetPedBoneCoords(ped, HEAD, 0.0, 0.0, 0.0)
            local ahead, side = View.back(way, C.place.back)
            x, y, z = head.x + ahead * 0.4, head.y + side * 0.4, head.z + height * 0.3
        else
            x, y, z = reach(vector3(at.x, at.y, at.z + C.place.back.up + height), View.back(way, { ahead = C.place.back.ahead, up = 0.0 }))
            --@ Somebody who stands turns with the camera, somebody who walks goes where it looks
            local off = View.between(GetEntityHeading(ped), way)
            if IsPedStill(ped) and math.abs(off) > 0.01 then
                SetEntityHeading(ped, way % 360.0)
            end
            SetGameplayCamRelativeHeading(off)
        end
        --@ The own head and the own hand are not in the way, for others nothing changes
        SetEntityLocallyInvisible(ped)
        Hand.hide()
    end
    if tight ~= 1.0 and GetGameTimer() > tightEnds then
        tight = 1.0
    end
    SetCamCoord(cam, x, y, z)
    SetCamRot(cam, up, roll, way, 2)
    SetCamFov(cam, View.angle(C.angle, zoom * tight))
    if blur then
        focus(x, y, z, way, seconds)
    end
    if lit > GetGameTimer() then
        local flash, color = C.flash, C.flash.color
        DrawLightWithRange(x, y, z, color[1], color[2], color[3], flash.distance, flash.brightness)
    end
    HideHudAndRadarThisFrame()
    HideHelpTextThisFrame()
end

local function able(ped)
    return not IsEntityDead(ped) and not IsPedSwimming(ped) and not IsPedRagdoll(ped)
end

--@ The game needs a moment to be done with a camera that just went, also with the one of the phone
local asked = 0

--@ Waits, so it needs a thread
---@return boolean started
function Camera.start(selfie)
    asked = asked + 1
    local try = asked
    for _ = 1, 12 do
        if on or GetRenderingCam() == -1 then
            break
        end
        Wait(0)
    end
    if on then
        return true
    end
    local ped = PlayerPedId()
    --@ Another resource shows something of its own, or the phone was put away meanwhile
    if asked ~= try or not able(ped) or GetRenderingCam() ~= -1 then
        return false
    end
    on, front, seen = true, selfie == true and C.front, false
    zoom, zoomTo, lit, tight, blur = 1.0, 1.0, 0, 1.0, false
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamNearClip(cam, 0.05)
    straight()
    arm()
    local mine = cam
    frame(ped)
    RenderScriptCams(true, false, 0, true, false)
    Camera.focus()
    RavenHooks.run("CameraOn")
    CreateThread(function()
        while on and cam == mine do
            ped = PlayerPedId()
            local shows = GetRenderingCam()
            seen = seen or shows == mine
            --@ Another resource shows something of its own now
            if not able(ped) or seen and shows ~= mine then
                Camera.stop()
                Camera.send("camera", { on = false })
                break
            end
            controls()
            frame(ped)
            Wait(0)
        end
    end)
    return true
end

function Camera.stop()
    asked = asked + 1
    if not on then
        return
    end
    on = false
    local shows = GetRenderingCam()
    if not seen or shows == cam or shows == -1 then
        RenderScriptCams(false, false, 0, true, false)
    end
    DestroyCam(cam, false)
    cam = nil
    Hand.other()
    Camera.focus()
    RavenHooks.run("CameraOff")
end

function Camera.isOn()
    return on
end

--@ A button of the keyboard went down or up. what is "roll" or "height"
RegisterNUICallback("cameraHold", function(data, cb)
    cb({})
    if held[data.what] then
        held[data.what] = data.way == 1 and 1 or data.way == -1 and -1 or 0
        --@ Almost straight is straight
        if data.what == "roll" and held.roll == 0 and math.abs(roll) < 1.5 then
            roll = 0.0
        end
    end
end)

RegisterNUICallback("cameraFront", function(data, cb)
    if on and C.front then
        front = data.on == true
        zoom, zoomTo = 1.0, 1.0
        straight()
        arm()
    end
    cb({ on = front })
end)

RegisterNUICallback("cameraPose", function(data, cb)
    cb({})
    if on and front then
        arm(C.poses[tonumber(data.pose)])
    end
end)

RegisterNUICallback("cameraBlur", function(data, cb)
    if on and C.blur.enable then
        blur, looked = data.on == true, 0
        SetCamUseShallowDofMode(cam, blur)
        SetCamDofStrength(cam, blur and C.blur.strength or 0.0)
    end
    cb({ on = blur })
end)

--@ The page waits until the game shows what it asked for, takes the picture and says that it is done
--@ { fill = how much larger the frame has to be, flash }
RegisterNUICallback("cameraTake", function(data, cb)
    local fill = tonumber(data.fill)
    if not on or not fill then
        tight, lit = 1.0, 0
        return cb({})
    end
    tight, tightEnds = math.max(1.0, math.min(8.0, fill)), GetGameTimer() + 1500
    local flash = data.flash == true and C.flash.enable
    if flash then
        lit = GetGameTimer() + C.flash.ms
    end
    CreateThread(function()
        local ready = GetGameTimer() + (flash and 90 or 0)
        for _ = 1, 3 do
            Wait(0)
        end
        while GetGameTimer() < ready do
            Wait(0)
        end
        cb({ on = on })
    end)
end)

return Camera
