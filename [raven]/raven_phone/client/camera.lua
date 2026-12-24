PhoneCamera = {}

--@ The camera of the phone: a camera of the game where the phone is held. The page draws what the game shows. Nothing in here runs
--@ while the camera app is not on the screen

local Camera, Hand, View = PhoneCamera, PhoneHand, PhoneView
local C <const> = Config.Camera
local WORLD <const> = 1 + 2 + 16 + 256

local on, cam = false, nil
local front, zoom, zoomTo = false, 1.0, 1.0
--@ On foot the direction is the one of the world, in a vehicle it is counted from the front of it
local turn, turnTo, tilt, tiltTo, vehicle = 0.0, 0.0, 0.0, 0.0, 0
local lit = 0

local function arm(pose)
    Hand.other(front and (pose and { dict = pose.dict, name = pose.anim } or C.selfie) or C.back)
end

local function straight()
    local ped = PlayerPedId()
    vehicle = GetVehiclePedIsIn(ped, false)
    turn = front and 0.0 or vehicle == 0 and GetEntityHeading(ped) or 0.0
    turnTo, tilt, tiltTo = turn, 0.0, 0.0
end

--@ A wall between the body and the camera comes before it
local function reach(from, x, y, z)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, from.x + x, from.y + y, from.z + z, WORLD, PlayerPedId(), 4)
    local _, hit, spot = GetShapeTestResult(ray)
    if hit ~= 1 then
        return from.x + x, from.y + y, from.z + z
    end
    return from.x + (spot.x - from.x) * 0.8, from.y + (spot.y - from.y) * 0.8, from.z + (spot.z - from.z) * 0.8
end

local function frame(ped)
    local seconds = GetFrameTime()
    turn, tilt, zoom = View.glide(turn, turnTo, seconds), View.glide(tilt, tiltTo, seconds), View.glide(zoom, zoomTo, seconds)
    if GetVehiclePedIsIn(ped, false) ~= vehicle then
        straight()
    end
    local at = GetEntityCoords(ped)
    local x, y, z
    if front then
        local heading = GetEntityHeading(ped)
        local face = vehicle ~= 0 and GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0) or vector3(at.x, at.y, at.z + C.place.back.up)
        x, y, z = reach(face, View.selfie(heading, turn, tilt, C.place.selfie))
        PointCamAtCoord(cam, face.x, face.y, face.z)
        SetCamCoord(cam, x, y, z)
    else
        local heading = vehicle ~= 0 and GetEntityHeading(vehicle) + turn or turn
        if vehicle ~= 0 then
            local head = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0)
            local ahead, side = View.back(heading, C.place.back)
            x, y, z = head.x + ahead * 0.4, head.y + side * 0.4, head.z
        else
            x, y, z = reach(vector3(at.x, at.y, at.z + C.place.back.up), View.back(heading, { ahead = C.place.back.ahead, up = 0.0 }))
            --@ Somebody who stands turns with the camera, somebody who walks goes where it looks
            local off = View.between(GetEntityHeading(ped), heading)
            if IsPedStill(ped) and math.abs(off) > 0.01 then
                SetEntityHeading(ped, heading % 360.0)
            end
            SetGameplayCamRelativeHeading(off)
        end
        SetCamCoord(cam, x, y, z)
        SetCamRot(cam, tilt, 0.0, heading, 2)
    end
    SetCamFov(cam, View.angle(C.angle, zoom))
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

---@return boolean started
function Camera.start(selfie)
    local ped = PlayerPedId()
    if on then
        return true
    end
    --@ Another resource shows something of its own
    if not able(ped) or GetRenderingCam() ~= -1 then
        return false
    end
    on, front = true, selfie == true and C.front
    zoom, zoomTo, lit = 1.0, 1.0, 0
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamNearClip(cam, 0.05)
    straight()
    arm()
    local mine = cam
    frame(ped)
    RenderScriptCams(true, false, 0, true, false)
    RavenHooks.run("CameraOn")
    CreateThread(function()
        while on and cam == mine do
            ped = PlayerPedId()
            if not able(ped) then
                Camera.stop()
                Camera.send("camera", { on = false })
                break
            end
            frame(ped)
            Wait(0)
        end
    end)
    return true
end

function Camera.stop()
    if not on then
        return
    end
    on = false
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
    cam = nil
    Hand.other()
    RavenHooks.run("CameraOff")
end

function Camera.isOn()
    return on
end

--@ A drag over the phone, x and y are parts of its width
RegisterNUICallback("cameraTurn", function(data, cb)
    cb({})
    local x, y = tonumber(data.x), tonumber(data.y)
    if not on or not x or not y then
        return
    end
    --@ The closer it looks, the less a drag moves it
    local far = C.drag * (front and 1.0 or math.min(1.0, 1.0 / zoomTo))
    if front then
        local place = C.place.selfie
        turnTo = math.max(-place.turn, math.min(place.turn, turnTo + x * far))
        tiltTo = math.max(-place.tilt, math.min(place.tilt, tiltTo + y * far))
    else
        turnTo, tiltTo = turnTo + x * far, View.tilt(tiltTo + y * far)
    end
end)

RegisterNUICallback("cameraZoom", function(data, cb)
    cb({})
    zoomTo = View.zoom(data.zoom, C.zoom)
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

--@ The page waits for the light before it takes the picture
RegisterNUICallback("cameraFlash", function(_, cb)
    if not on or not C.flash.enable then
        return cb({})
    end
    lit = GetGameTimer() + C.flash.ms
    CreateThread(function()
        Wait(90)
        cb({})
    end)
end)

return Camera
