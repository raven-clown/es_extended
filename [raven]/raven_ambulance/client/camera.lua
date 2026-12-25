MedicCamera = {}

--@ The view while a player is down: around the body, or around a teammate. It stays in front of walls

local Camera = MedicCamera

local look <const> = type(Config.Screen) == "table" and Config.Screen.camera or {}
local FAR <const> = tonumber(look.far) or 3.6
local LEAST <const>, MOST <const> = tonumber(look.least) or 1.8, tonumber(look.most) or 6.0
local PELVIS <const> = 11816
--@ World, vehicles and objects
local BLOCKS <const> = 1 + 2 + 16
local TURN <const>, GAP <const>, STEP <const> = 9.0, 0.2, 0.4

local cam, yaw, pitch, far, now = nil, 0.0, 0.0, FAR, FAR
local at = nil

function Camera.on()
    return cam ~= nil
end

function Camera.start(ped)
    if cam then
        return
    end
    yaw, pitch, far, now, at = (GetEntityHeading(ped) + 160.0) % 360.0, 24.0, FAR, LEAST, nil
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamFov(cam, 50.0)
    Camera.frame(ped)
    RenderScriptCams(true, true, 900, true, true)
end

function Camera.stop(ease)
    if not cam then
        return
    end
    RenderScriptCams(false, ease == true, 700, true, true)
    DestroyCam(cam, false)
    cam = nil
end

--@ Runs every frame. turns is false while the player does not steer it
function Camera.frame(ped, turns)
    if turns then
        yaw = (yaw - GetDisabledControlNormal(0, 1) * TURN) % 360.0
        pitch = math.max(-8.0, math.min(82.0, pitch + GetDisabledControlNormal(0, 2) * TURN))
        if IsDisabledControlJustPressed(0, 241) then
            far = math.max(LEAST, far - STEP)
        elseif IsDisabledControlJustPressed(0, 242) then
            far = math.min(MOST, far + STEP)
        end
    end
    local body = GetPedBoneCoords(ped, PELVIS, 0.0, 0.0, 0.0)
    --@ A jump to another body is no glide through the map
    if not at or #(body - at) > 15.0 then
        at = body
    else
        at = at + (body - at) * 0.2
    end
    local centre = vector3(at.x, at.y, at.z + 0.35)
    local h, v = math.rad(yaw), math.rad(pitch)
    local way = vector3(math.cos(h) * math.cos(v), math.sin(h) * math.cos(v), math.sin(v))
    local want = far
    local goal = centre + way * (far + GAP)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(centre.x, centre.y, centre.z, goal.x, goal.y, goal.z, BLOCKS, ped, 4)
    local _, hit, place = GetShapeTestResult(ray)
    if hit and hit ~= 0 then
        want = math.max(0.4, #(place - centre) - GAP)
    end
    --@ Closer at once, or it looks through the wall. Back out slowly
    now = want < now and want or now + (want - now) * 0.08
    local spot = centre + way * now
    SetCamCoord(cam, spot.x, spot.y, spot.z)
    PointCamAtCoord(cam, centre.x, centre.y, centre.z)
end

return Camera
