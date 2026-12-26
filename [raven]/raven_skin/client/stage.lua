SkinStage = {}

--@ The character on show: a camera in front of it, turning, zoom, a light, and nobody else around. One loop runs while a panel is open

local Stage = SkinStage

local view <const> = type(Config.View) == "table" and Config.View or {}
local zooms <const> = type(view.zoom) == "table" and view.zoom or {}
local FOV <const> = 45.0
local HEIGHT <const> = { full = -0.05, head = 0.64, face = 0.68, body = 0.24, legs = -0.48, feet = -0.86 }
local NEAR <const>, FAR <const>, START <const> = 0.8, 2.4, 1.4
local WITHIN <const> = tonumber(view.hideWithin) or 12.0
local LIGHT_MOST <const> = tonumber(view.lightMost) or 12.0
--@ World, vehicles and objects
local SOLID <const> = 1 + 2 + 16
--@ How fast everything follows, and ms between two looks around
local FOLLOW <const>, LOOK <const>, WALL_GAP <const> = 9.0, 250, 0.15
local HANDS <const> = { "random@mugging3", "handsup_standing_base" }

--@ main.lua fills this in: the character died or its ped went away
Stage.lost = function() end

--@ Everything of the open panel, nil while there is none
local on = nil

local function reach(name)
    local set = type(zooms[name]) == "table" and zooms[name] or {}
    return tonumber(set[1]) or NEAR, tonumber(set[2]) or FAR, tonumber(set[3]) or START
end

local function ahead(heading)
    local angle = math.rad(heading)
    return -math.sin(angle), math.cos(angle)
end

--@ Meters until something is in the way, at most far
local function free(ped, centre, heading, far)
    local x, y = ahead(heading)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(centre.x, centre.y, centre.z, centre.x + x * far, centre.y + y * far, centre.z, SOLID, ped, 4)
    local _, hit, place = GetShapeTestResult(ray)
    return (hit == 1 or hit == true) and #(place - centre) or far
end

--@ The way the character looks now, or the one next to it with room for the camera
local function roomy(ped, centre, heading)
    local _, _, wanted = reach("full")
    wanted = wanted + WALL_GAP
    local best, most = heading, 0.0
    for _, turn in ipairs({ 0, 45, -45, 90, -90, 135, -135, 180 }) do
        local room = free(ped, centre, heading + turn, wanted)
        if room >= wanted - 0.01 then
            return heading + turn
        elseif room > most then
            best, most = heading + turn, room
        end
    end
    return best
end

--@ Who is near enough to stand in the picture. Asked for now and then, not in every frame
local function crowd(at)
    local out = {}
    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if player ~= PlayerId() and ped ~= 0 and #(GetEntityCoords(ped) - at) <= WITHIN then
            out[#out + 1] = ped
        end
    end
    return out
end

local function hold(ped)
    FreezeEntityPosition(ped, true)
    SetPedCurrentWeaponVisible(ped, false, false, true, true)
end

local function raise(ped, up)
    if not up then
        StopAnimTask(ped, HANDS[1], HANDS[2], 2.0)
        return
    end
    CreateThread(function()
        RequestAnimDict(HANDS[1])
        local stop = GetGameTimer() + 3000
        while not HasAnimDictLoaded(HANDS[1]) and GetGameTimer() < stop do
            Wait(20)
        end
        if on and on.hands and HasAnimDictLoaded(HANDS[1]) then
            TaskPlayAnim(PlayerPedId(), HANDS[1], HANDS[2], 4.0, -4.0, -1, 1, 0.0, false, false, false)
        end
        RemoveAnimDict(HANDS[1])
    end)
end

local function place(ped, snap)
    local s, now = on, GetGameTimer()
    local step = snap and 1.0 or 1.0 - math.exp(-(now - s.at) / 1000 * FOLLOW)
    s.at = now
    local near, far = reach(s.focus)
    local wanted = math.max(near, math.min(far, s.far[s.focus]))
    if snap or now >= s.look then
        s.look = now + LOOK
        s.around = s.people and crowd(s.spot) or {}
        s.room = free(ped, vector3(s.spot.x, s.spot.y, s.spot.z + HEIGHT[s.focus]), s.facing, far + WALL_GAP) - WALL_GAP
    end
    wanted = math.max(0.35, math.min(wanted, s.room))
    s.height = s.height + (HEIGHT[s.focus] - s.height) * step
    s.distance = s.distance + (wanted - s.distance) * step
    s.aside = s.aside + (s.share - s.aside) * step
    s.angle = s.angle + (s.turned - s.angle) * step
    SetEntityHeading(ped, (s.facing + s.angle) % 360.0)

    local x, y = ahead(s.facing)
    --@ The character stands in the middle of what the panel leaves free
    local shift = s.aside * s.distance * math.tan(math.rad(FOV / 2)) * GetAspectRatio(false)
    local atX, atY, atZ = s.spot.x - y * shift, s.spot.y + x * shift, s.spot.z + s.height
    local camX, camY, camZ = atX + x * s.distance, atY + y * s.distance, atZ + s.distance * 0.04
    SetCamCoord(s.cam, camX, camY, camZ)
    PointCamAtCoord(s.cam, atX, atY, atZ)
    if s.light > 0 then
        DrawLightWithRange(s.spot.x + x * (s.distance + 0.3), s.spot.y + y * (s.distance + 0.3), atZ + 0.6, 255, 250, 242, s.distance + 3.0, s.light / 10 * LIGHT_MOST)
    end
    for _, other in ipairs(s.around) do
        SetEntityLocallyInvisible(other)
    end
end

local function loop()
    --@ Another panel can be open when this one wakes up, it has a loop of its own
    local mine <const> = on
    while on and on == mine do
        local ped = PlayerPedId()
        if IsEntityDead(ped) or IsPedInAnyVehicle(ped, false) then
            return Stage.lost()
        end
        if ped ~= on.ped then
            --@ Another body is another ped
            on.ped = ped
            hold(ped)
            if on.hands then
                raise(ped, true)
            end
        end
        HideHudAndRadarThisFrame()
        place(ped, false)
        Wait(0)
    end
end

---@param given table { focus, share, light, people }
function Stage.start(given)
    if on then
        return
    end
    local ped = PlayerPedId()
    local spot, heading = GetEntityCoords(ped), GetEntityHeading(ped)
    local far = {}
    for name in pairs(HEIGHT) do
        local _, _, start = reach(name)
        far[name] = start
    end
    ClearPedTasks(ped)
    hold(ped)
    on = {
        ped = ped, spot = spot, heading = heading, facing = roomy(ped, spot, heading), focus = HEIGHT[given.focus] and given.focus or "full", far = far, share = given.share or 0.0, aside = given.share or 0.0,
        height = 0.0, distance = far.full, angle = 0.0, turned = 0.0, light = given.light or 0, people = given.people == true, hands = false, around = {}, room = FAR, at = GetGameTimer(), look = 0,
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true),
    }
    SetCamFov(on.cam, FOV)
    place(ped, true)
    RenderScriptCams(true, true, 500, true, true)
    CreateThread(loop)
end

---@param at_once boolean|nil without a glide, when the resource stops
function Stage.stop(at_once)
    if not on then
        return
    end
    local was, ped = on, PlayerPedId()
    on = nil
    RenderScriptCams(false, not at_once, 400, true, true)
    DestroyCam(was.cam, false)
    if was.hands then
        raise(ped, false)
    end
    FreezeEntityPosition(ped, false)
    SetEntityHeading(ped, was.heading)
    SetPedCurrentWeaponVisible(ped, true, false, true, true)
end

function Stage.on()
    return on ~= nil
end

---@param name string full, head, face, body, legs or feet
function Stage.focus(name)
    if on and HEIGHT[name] then
        on.focus, on.look = name, 0
    end
end

---@param degrees number
function Stage.turn(degrees)
    if on then
        on.turned = on.turned + math.max(-180.0, math.min(180.0, degrees))
    end
end

---@param steps number above 0 comes closer
function Stage.zoom(steps)
    if on then
        local near, far = reach(on.focus)
        local step = (far - near) / 8
        --@ From where the wall lets it be, so the first step can be seen
        local from = math.min(on.far[on.focus], math.max(near, on.room))
        on.far[on.focus] = math.max(near, math.min(far, from - math.max(-8, math.min(8, steps)) * step))
    end
end

---@param level number 0 to 10
function Stage.light(level)
    if on then
        on.light = math.max(0, math.min(10, level))
    end
end

function Stage.people(hidden)
    if on then
        on.people, on.look = hidden == true, 0
    end
end

function Stage.hands(up)
    if on and on.hands ~= (up == true) then
        on.hands = up == true
        raise(PlayerPedId(), on.hands)
    end
end

--@ How much of the screen the panel takes, below 0 when it is on the left
function Stage.share(value)
    if on then
        on.share = math.max(-0.6, math.min(0.6, value))
    end
end

return Stage
