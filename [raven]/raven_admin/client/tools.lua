AdminTools = {}
local Tools = AdminTools

local on = {}
local running = false
local cfg = Config.Tools or {}
local speeds = cfg.NoClipSpeeds or { 0.4, 1.2, 3.0, 8.0 }
local speed = math.min(cfg.NoClipStart or 2, #speeds)
local NAME_COLOR = cfg.NameColor or { 235, 236, 240, 235 }
local TALK_COLOR = cfg.TalkColor or { 10, 175, 251, 255 }

local function hud()
    local list = {}
    for name, v in pairs(on) do
        if v then
            list[#list + 1] = name
        end
    end
    table.sort(list)
    SendNUIMessage({ action = "hud", tools = list, speed = speed })
end

local function entity()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
        return veh, ped
    end
    return ped, ped
end

local noclipEntity

local function noclipStep()
    local ent = entity()
    if noclipEntity and noclipEntity ~= ent and DoesEntityExist(noclipEntity) then
        FreezeEntityPosition(noclipEntity, false)
        SetEntityCollision(noclipEntity, true, true)
    end
    noclipEntity = ent
    FreezeEntityPosition(ent, true)
    SetEntityCollision(ent, false, false)
    SetEntityVelocity(ent, 0.0, 0.0, 0.0)
    for _, c in ipairs({ 21, 22, 30, 31, 32, 33, 34, 35, 36, 44, 38, 19, 85, 241, 242, 24, 25, 140, 141, 142, 257, 263 }) do
        DisableControlAction(0, c, true)
    end
    if IsDisabledControlJustPressed(0, 241) and speed < #speeds then
        speed = speed + 1
        hud()
    elseif IsDisabledControlJustPressed(0, 242) and speed > 1 then
        speed = speed - 1
        hud()
    end
    local rot = GetGameplayCamRot(2)
    local h, p = math.rad(rot.z), math.rad(rot.x)
    local fx, fy, fz = -math.sin(h) * math.cos(p), math.cos(h) * math.cos(p), math.sin(p)
    local rx, ry = math.cos(h), math.sin(h)
    local dx, dy, dz = 0.0, 0.0, 0.0
    if IsDisabledControlPressed(0, 32) then
        dx, dy, dz = dx + fx, dy + fy, dz + fz
    end
    if IsDisabledControlPressed(0, 33) then
        dx, dy, dz = dx - fx, dy - fy, dz - fz
    end
    if IsDisabledControlPressed(0, 34) then
        dx, dy = dx - rx, dy - ry
    end
    if IsDisabledControlPressed(0, 35) then
        dx, dy = dx + rx, dy + ry
    end
    if IsDisabledControlPressed(0, 22) or IsDisabledControlPressed(0, 38) then
        dz = dz + 1.0
    end
    if IsDisabledControlPressed(0, 36) or IsDisabledControlPressed(0, 44) then
        dz = dz - 1.0
    end
    local mult = speeds[speed] * GetFrameTime() * 60.0
    if IsDisabledControlPressed(0, 21) then
        mult = mult * (cfg.NoClipFast or 3.0)
    elseif IsDisabledControlPressed(0, 19) then
        mult = mult * (cfg.NoClipSlow or 0.25)
    end
    local c = GetEntityCoords(ent)
    SetEntityCoordsNoOffset(ent, c.x + dx * mult, c.y + dy * mult, c.z + dz * mult, true, true, true)
    SetEntityHeading(ent, rot.z)
end

local function noclipOff()
    local ent = noclipEntity
    noclipEntity = nil
    if ent and DoesEntityExist(ent) then
        FreezeEntityPosition(ent, false)
        SetEntityCollision(ent, true, true)
    end
end

local function drawName(x, y, z, text, talking)
    local visible, sx, sy = GetScreenCoordFromWorldCoord(x, y, z)
    if not visible then
        return
    end
    SetTextScale(0.0, 0.32)
    SetTextFont(4)
    SetTextCentre(true)
    SetTextOutline()
    local color = talking and TALK_COLOR or NAME_COLOR
    SetTextColour(color[1], color[2], color[3], color[4] or 255)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end

local function names()
    local me = PlayerPedId()
    local c = GetEntityCoords(me)
    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if ped ~= me then
            local pc = GetEntityCoords(ped)
            if #(pc - c) < (cfg.NameDistance or 60.0) then
                drawName(pc.x, pc.y, pc.z + 1.05, ("[%d] %s"):format(GetPlayerServerId(player), GetPlayerName(player)), NetworkIsPlayerTalking(player))
            end
        end
    end
end

local function loop()
    if running then
        return
    end
    running = true
    CreateThread(function()
        local tick = 0
        while next(on) do
            local ped, pid = PlayerPedId(), PlayerId()
            if on.noclip then
                noclipStep()
            end
            if on.superjump then
                SetSuperJumpThisFrame(pid)
            end
            if on.stamina then
                RestorePlayerStamina(pid, 1.0)
            end
            if on.invisible then
                SetEntityLocallyVisible(ped)
            end
            if on.names then
                names()
            end
            if GetGameTimer() - tick > 500 then
                tick = GetGameTimer()
                if on.god then
                    SetEntityInvincible(ped, true)
                    SetPlayerInvincible(pid, true)
                end
                if on.invisible then
                    SetEntityVisible(ped, false, false)
                    SetEntityAlpha(ped, cfg.InvisibleAlpha or 140, false)
                end
                SetRunSprintMultiplierForPlayer(pid, on.fastrun and (cfg.RunSpeed or 1.49) or 1.0)
                SetSwimMultiplierForPlayer(pid, on.fastswim and (cfg.SwimSpeed or 1.49) or 1.0)
            end
            Wait(0)
        end
        running = false
    end)
end

local function off(name)
    local ped, pid = PlayerPedId(), PlayerId()
    if name == "noclip" then
        noclipOff()
    elseif name == "god" then
        SetEntityInvincible(ped, false)
        SetPlayerInvincible(pid, false)
    elseif name == "invisible" then
        SetEntityVisible(ped, true, false)
        ResetEntityAlpha(ped)
    elseif name == "fastrun" then
        SetRunSprintMultiplierForPlayer(pid, 1.0)
    elseif name == "fastswim" then
        SetSwimMultiplierForPlayer(pid, 1.0)
    end
end

function Tools.reset(list)
    local want = {}
    for _, name in ipairs(list) do
        want[name] = true
    end
    for name in pairs(on) do
        if not want[name] then
            on[name] = nil
            off(name)
            RavenHooks.run("OnTool", name, false)
        end
    end
    for name in pairs(want) do
        if not on[name] then
            on[name] = true
            RavenHooks.run("OnTool", name, true)
        end
    end
    if next(on) then
        loop()
    end
    hud()
end

function Tools.active(name)
    return on[name] == true
end

function Tools.waypoint()
    local blip = GetFirstBlipInfoId(8)
    if not DoesBlipExist(blip) then
        return
    end
    local target = GetBlipInfoIdCoord(blip)
    local ent = entity()
    FreezeEntityPosition(ent, true)
    local z = 1000.0
    local found, ground = false, 0.0
    while z > -100.0 do
        SetEntityCoordsNoOffset(ent, target.x, target.y, z, false, false, false)
        RequestCollisionAtCoord(target.x, target.y, z)
        Wait(0)
        found, ground = GetGroundZFor_3dCoord(target.x, target.y, z + 0.0, false)
        if found then
            break
        end
        z = z - 25.0
    end
    SetEntityCoordsNoOffset(ent, target.x, target.y, (found and ground or z) + 1.0, false, false, false)
    if not on.noclip then
        FreezeEntityPosition(ent, false)
    end
end

local function control(veh)
    local tries = 0
    while not NetworkHasControlOfEntity(veh) and tries < 20 do
        NetworkRequestControlOfEntity(veh)
        Wait(50)
        tries = tries + 1
    end
end

function Tools.vehicle(op)
    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
    if veh == 0 then
        return
    end
    control(veh)
    if op == "fix" then
        SetVehicleFixed(veh)
        SetVehicleDeformationFixed(veh)
        SetVehicleEngineHealth(veh, 1000.0)
        SetVehicleBodyHealth(veh, 1000.0)
        SetVehiclePetrolTankHealth(veh, 1000.0)
        SetVehicleUndriveable(veh, false)
        SetVehicleEngineOn(veh, true, true, false)
    elseif op == "clean" then
        SetVehicleDirtLevel(veh, 0.0)
        WashDecalsFromVehicle(veh, 1.0)
    elseif op == "tune" then
        SetVehicleModKit(veh, 0)
        for mod = 0, 49 do
            local count = GetNumVehicleMods(veh, mod)
            if count > 0 then
                SetVehicleMod(veh, mod, count - 1, false)
            end
        end
        ToggleVehicleMod(veh, 18, true)
        ToggleVehicleMod(veh, 22, true)
        SetVehicleWindowTint(veh, 1)
    elseif op == "delete" then
        SetEntityAsMissionEntity(veh, true, true)
        DeleteVehicle(veh)
        return
    end
    RavenHooks.run("OnVehicle", op, veh)
end

RegisterNetEvent("raven_admin:intoVehicle", function(netId)
    local tries = 0
    while not NetworkDoesNetworkIdExist(netId) and tries < 60 do
        Wait(50)
        tries = tries + 1
    end
    local veh = NetworkDoesNetworkIdExist(netId) and NetToVeh(netId) or 0
    if veh ~= 0 then
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
        RavenHooks.run("OnVehicle", "spawn", veh)
    end
end)

if Config.NoClipKey and Config.NoClipKey ~= "" then
    Config.FrameworkKey("adminnoclip", Locale.NoClipLabel, Config.NoClipKey, function()
        AdminClient.call("tool", { name = "noclip", on = not on.noclip }, function(res)
            if res.ok then
                Tools.reset(res.tools or {})
            end
        end)
    end)
end

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    for name in pairs(on) do
        off(name)
    end
end)
