--@ Animations, places and blocked controls of this player while they carry or are carried

HoldSetup = {}

local function quiet() end

HoldSetup.features = HoldFeatures.read(Config.Features, quiet)
HoldSetup.poses = HoldPoses.read(Config.Poses, HoldSetup.features, quiet)
HoldSetup.keys = HoldCheck.keys(Config.Keys, quiet)
HoldSetup.blocked = HoldCheck.controls(Config.Blocked, quiet)

HoldPose = {}

local Pose = HoldPose
local blocked <const> = HoldSetup.blocked

--@ How often animation and place are looked at. Only while somebody is carried
local LOOK <const> = 500
--@ The same for a pose with an animation for walking, and metres a second from which the carrier walks
local LOOK_WALK <const> = 150
local WALKS <const> = 0.3
local LOAD <const> = 2000
--@ Metres to the side of a vehicle for a body that comes out of it
local ASIDE <const> = 2.0
local BLEND <const> = 4.0
local UNARMED <const> = joaat("WEAPON_UNARMED")

--@ A new number ends the loop of the one before
local turn = 0
--@ What has to be undone: { ped, frozen, waits = the carrier is not there }
local held = nil

local function truthy(value)
    return value and value ~= 0
end

local function loadDict(dict)
    if HasAnimDictLoaded(dict) then
        return true
    end
    if not DoesAnimDictExist(dict) then
        return false
    end
    RequestAnimDict(dict)
    local till = GetGameTimer() + LOAD
    while not HasAnimDictLoaded(dict) and GetGameTimer() < till do
        Wait(20)
    end
    return truthy(HasAnimDictLoaded(dict))
end

local function play(ped, act, mine)
    if not act or truthy(IsEntityDead(ped)) or truthy(IsEntityPlayingAnim(ped, act.dict, act.clip, 3)) then
        return
    end
    if loadDict(act.dict) and turn == mine then
        TaskPlayAnim(ped, act.dict, act.clip, BLEND, -BLEND, -1, act.flag, 0.0, false, false, false)
        RemoveAnimDict(act.dict)
    end
end

--@ Runs look every now and then, and keeps the controls off in between
local function loop(mine, controls, every, look)
    CreateThread(function()
        local nextLook = 0
        while turn == mine do
            local now = GetGameTimer()
            if now >= nextLook then
                nextLook = now + every
                look(PlayerPedId())
            end
            for i = 1, #controls do
                DisableControlAction(0, controls[i], true)
            end
            Wait(#controls > 0 and 0 or every)
        end
    end)
end

local function join(a, b)
    local out = {}
    for _, list in ipairs({ a or {}, b or {} }) do
        for _, control in ipairs(list) do
            out[#out + 1] = control
        end
    end
    return out
end

---@param leave fun() The player gets into a vehicle in a pose that does not go along
function Pose.carry(pose, leave)
    Pose.stop()
    local mine = turn
    if pose.hands then
        SetCurrentPedWeapon(PlayerPedId(), UNARMED, true)
    end
    loop(mine, join(pose.hands and blocked.hands, pose.blocked), LOOK, function(ped)
        if not pose.vehicle and (truthy(GetVehiclePedIsTryingToEnter(ped)) or truthy(IsPedInAnyVehicle(ped, false))) then
            leave()
        elseif not truthy(IsPedInAnyVehicle(ped, false)) and not truthy(IsPedRagdoll(ped)) then
            play(ped, pose.carrier, mine)
        end
    end)
end

local function attach(ped, carrier, place)
    AttachEntityToEntity(ped, carrier, place.bone and GetPedBoneIndex(carrier, place.bone) or -1, place.pos.x, place.pos.y, place.pos.z,
        place.rot.x, place.rot.y, place.rot.z, false, false, false, false, 2, true)
end

--@ carrierId is a server id. Their ped can come later than the message, and be another one after a change of clothes
function Pose.carried(pose, carrierId)
    Pose.stop()
    local mine, at, body = turn, nil, false
    SetCurrentPedWeapon(PlayerPedId(), UNARMED, true)
    loop(mine, blocked.carried, pose.carried.walk and LOOK_WALK or LOOK, function(ped)
        local player = GetPlayerFromServerId(carrierId)
        local carrier = player ~= -1 and GetPlayerPed(player) or 0
        if carrier == 0 or not truthy(DoesEntityExist(carrier)) then
            --@ Both were teleported, and the map or the carrier is not there yet
            if held and held.ped == ped and not held.waits then
                held.waits, held.frozen = true, true
                FreezeEntityPosition(ped, true)
                SetEntityCollision(ped, false, false)
            end
            return
        end
        local place = pose.seat and truthy(IsPedInAnyVehicle(carrier, false)) and pose.seat or pose.carried
        local down = truthy(IsEntityDead(ped))
        --@ A body that got up can be in a hospital by now, and the server ends this in a moment
        local dead = RavenHooks.blocks("IsDead", GetPlayerServerId(PlayerId()), ped)
        local up = not dead and (body or not pose.alive)
        body = body or dead
        if held and held.waits then
            held.waits = nil
            if up then
                SetEntityCollision(ped, true, true)
            end
        end
        if not up and (place ~= at or not truthy(IsEntityAttachedToEntity(ped, carrier))) then
            at = place
            if not held or held.ped ~= ped then
                ClearPedTasksImmediately(ped)
                held = { ped = ped, frozen = false }
            end
            attach(ped, carrier, place)
        end
        if not held then
            return
        end
        held.carrier = carrier
        if down ~= held.frozen then
            held.frozen = down
            FreezeEntityPosition(ped, down)
        end
        local walk = pose.carried.walk
        play(ped, walk and GetEntitySpeed(carrier) > WALKS and walk or pose.carried.act, mine)
    end)
end

--@ Lets go of everything and leaves the player where they are, next to the vehicle when the carrier sits in one
function Pose.stop()
    turn = turn + 1
    local was = held
    held = nil
    if not was or not truthy(DoesEntityExist(was.ped)) then
        return
    end
    local carrier = was.carrier and truthy(DoesEntityExist(was.carrier)) and was.carrier or nil
    local vehicle = carrier and truthy(IsEntityAttachedToEntity(was.ped, carrier)) and GetVehiclePedIsIn(carrier, false) or 0
    DetachEntity(was.ped, true, false)
    SetEntityCollision(was.ped, true, true)
    if was.frozen then
        FreezeEntityPosition(was.ped, false)
    end
    if vehicle ~= 0 then
        local at = GetOffsetFromEntityInWorldCoords(vehicle, -ASIDE, 0.0, 0.0)
        SetEntityCoords(was.ped, at.x, at.y, at.z, false, false, false, false)
    end
    if not truthy(IsEntityDead(was.ped)) then
        ClearPedTasks(was.ped)
    end
end

--@ The carrier has their hands back
function Pose.drop()
    Pose.stop()
    local ped = PlayerPedId()
    if not truthy(IsEntityDead(ped)) and not truthy(IsPedInAnyVehicle(ped, false)) then
        ClearPedTasks(ped)
    end
end
