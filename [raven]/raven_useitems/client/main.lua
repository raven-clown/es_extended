local L = Config.Locale
local REPLY_WAIT <const> = 5000
local ARROW <const> = Config.TargetColor or { 10, 175, 251, 160 }

local current
local seq = GetGameTimer() % 1000000000

--@ key is a key of config.locale.lua or a text of your own
local function notify(key)
    Config.Hooks.Notify(L[key] or key, "error", L[key] and key or nil)
end

local notice = RavenNotice.new(L)

local function loadDict(dict)
    if HasAnimDictLoaded(dict) then
        return true
    end
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + 2000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > deadline then
            return false
        end
        Wait(0)
    end
    return true
end

local function vehicleInFront(ped, distance)
    local from = GetEntityCoords(ped)
    local to = GetOffsetFromEntityInWorldCoords(ped, 0.0, distance + 1.0, -1.0)
    local ray = StartShapeTestCapsule(from.x, from.y, from.z, to.x, to.y, to.z, 1.0, 10, ped, 7)
    local _, hit, _, _, entity = GetShapeTestResult(ray)
    if hit == 1 and entity ~= 0 and GetEntityType(entity) == 2 and #(GetEntityCoords(entity) - from) <= distance + 1.0 then
        return entity
    end
    local best, bestD
    local pool = GetGamePool("CVehicle")
    for i = 1, #pool do
        local d = #(GetEntityCoords(pool[i]) - from)
        if d <= distance and (not bestD or d < bestD) then
            best, bestD = pool[i], d
        end
    end
    return best
end

local function downed(ped)
    return IsEntityDead(ped) or IsPedDeadOrDying(ped, true)
end

local function deadPlayerNear(distance)
    local me = PlayerId()
    local from = GetEntityCoords(PlayerPedId())
    local best, bestD
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= me then
            local ped = GetPlayerPed(player)
            local d = #(GetEntityCoords(ped) - from)
            if d <= distance and downed(ped) and (not bestD or d < bestD) then
                best, bestD = player, d
            end
        end
    end
    return best and GetPlayerServerId(best) or nil
end

local function deadNear(radius, max)
    local me = PlayerId()
    local from = GetEntityCoords(PlayerPedId())
    local found = {}
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= me then
            local ped = GetPlayerPed(player)
            local d = #(GetEntityCoords(ped) - from)
            if d <= radius and downed(ped) then
                found[#found + 1] = { ped = ped, id = GetPlayerServerId(player), d = d }
            end
        end
    end
    table.sort(found, function(a, b)
        return a.d < b.d
    end)
    local peds, ids = {}, {}
    for i = 1, math.min(#found, max) do
        peds[i] = found[i].ped
        ids[i] = found[i].id
    end
    return peds, ids
end

local function stop(use, done)
    if current ~= use then
        return
    end
    current = nil
    local ped = PlayerPedId()
    local anim = use.def.anim
    if anim and use.playing then
        StopAnimTask(ped, anim.dict, anim.clip, 1.0)
        RemoveAnimDict(anim.dict)
    end
    if use.def.hood and use.vehicle and DoesEntityExist(use.vehicle) then
        SetVehicleDoorShut(use.vehicle, 4, false)
    end
    if use.progress then
        pcall(Config.Progress.stop, use.name, use.def)
    end
    RavenHooks.run("OnEnd", use.name, use.def, done == true)
end

local function cancel(use, reason)
    if current ~= use then
        return
    end
    TriggerServerEvent("raven_useitems:cancel", use.token)
    stop(use)
    if reason then
        notify(L[reason] and reason or "failed")
    end
end

local MOVE <const> = { 21, 22, 30, 31, 36 }
local COMBAT <const> = { 24, 25, 37, 44, 140, 141, 142, 257, 263, 264 }
local VEHICLE <const> = { 23, 75 }

local function hold(list)
    for i = 1, #list do
        DisableControlAction(0, list[i], true)
    end
end

local function play(use)
    local anim = use.def.anim
    if anim and loadDict(anim.dict) and current == use then
        TaskPlayAnim(PlayerPedId(), anim.dict, anim.clip, 8.0, -8.0, -1, anim.flag or 49, 0, false, false, false)
        use.playing = true
    end
end

local function run(use)
    local def = use.def
    local block = def.block or {}
    local endsAt = use.at + def.duration
    local anim = def.anim
    local replay = anim and anim.every
    local nextPlay = replay and GetGameTimer() + replay or nil
    local markers = use.markers

    if def.hood and use.vehicle then
        SetVehicleDoorOpen(use.vehicle, 4, false, false)
    end
    use.progress = pcall(Config.Progress.start, use.name, def)
    CreateThread(function()
        play(use)
    end)

    while current == use and not use.sent do
        local now = GetGameTimer()
        local ped = PlayerPedId()
        if block.move then
            hold(MOVE)
        end
        if block.combat then
            hold(COMBAT)
        end
        if block.vehicle then
            hold(VEHICLE)
        end
        if markers then
            for i = 1, #markers do
                local c = GetEntityCoords(markers[i])
                DrawMarker(2, c.x, c.y, c.z + 0.5, 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, 0.3, 0.3, 0.3, ARROW[1], ARROW[2], ARROW[3], ARROW[4] or 160, false, true, 2, false, nil, nil, false)
            end
        end
        if downed(ped) then
            return cancel(use, nil)
        end
        if IsControlJustPressed(0, Config.CancelKey) or IsDisabledControlJustPressed(0, Config.CancelKey) then
            return cancel(use, "cancelled")
        end
        if nextPlay and now >= nextPlay then
            nextPlay = now + replay
            TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, -1, anim.flag or 1, 0, false, false, false)
        end
        if now >= endsAt then
            use.sent = now
            TriggerServerEvent("raven_useitems:finish", use.token)
            break
        end
        Wait(0)
    end

    while current == use and GetGameTimer() - (use.sent or 0) < REPLY_WAIT do
        Wait(50)
    end
    if current == use then
        cancel(use, nil)
    end
end

local function start(name)
    local def = Config.Items[name]
    if not def then
        return false
    end
    if current then
        notify("busy")
        return true
    end
    local ped = PlayerPedId()
    if downed(ped) then
        return true
    end
    if def.onFoot and IsPedInAnyVehicle(ped, true) then
        notify("in_vehicle")
        return true
    end
    local check = def.check and Config.ClientChecks[def.check]
    if check then
        local ok, why = check(def)
        if not ok then
            notify(why or "failed")
            return true
        end
    end
    local target, vehicle, markers
    if def.effect and def.effect.type == "revive_near" then
        markers, target = deadNear(tonumber(def.effect.radius) or 10.0, Config.ReviveMax or 8)
        if #target == 0 then
            notify("no_target")
            return true
        end
    elseif def.target == "vehicle" then
        vehicle = vehicleInFront(ped, def.distance or 4.0)
        if not vehicle or not NetworkGetEntityIsNetworked(vehicle) then
            notify("no_target")
            return true
        end
        if def.driverFree and not IsVehicleSeatFree(vehicle, -1) then
            notify("driver")
            return true
        end
        target = VehToNet(vehicle)
    elseif def.target == "dead_player" then
        target = deadPlayerNear(def.distance or 3.0)
        if not target then
            notify("no_target")
            return true
        end
    end

    local may, refusal = RavenHooks.allow("WillUse", name, def)
    if not may or current then
        if refusal then
            notify(refusal)
        end
        return true
    end

    seq = seq + 1
    local use = { token = seq, name = name, def = def, at = GetGameTimer(), target = target, vehicle = vehicle, markers = markers }
    current = use
    TriggerServerEvent("raven_useitems:begin", name, seq, target)
    RavenHooks.run("OnStart", name, def)
    if (def.duration or 0) > 0 then
        CreateThread(function()
            run(use)
        end)
    else
        use.sent = use.at
        SetTimeout(REPLY_WAIT, function()
            cancel(use, nil)
        end)
    end
    return true
end

RegisterNetEvent("raven_useitems:refused", function(token, reason)
    local use = current
    if not use or use.token ~= token then
        return
    end
    stop(use)
    Config.Hooks.Notify(notice.read(reason))
end)

RegisterNetEvent("raven_useitems:done", function(token)
    local use = current
    if use and use.token == token then
        stop(use, true)
    end
end)

RegisterNetEvent("raven_useitems:use", function(name)
    start(name)
end)

RegisterNetEvent("raven_useitems:effect", function(item, target)
    local def = Config.Items[item]
    local effect = def and def.effect or {}
    local fn = Config.ClientEffects[effect.name]
    if fn then
        local ok, err = pcall(fn, effect.args or {}, target)
        if not ok then
            print(("^1[raven_useitems] effect %s failed: %s^7"):format(tostring(effect.name), tostring(err)))
        end
    end
end)

RegisterNetEvent("raven_useitems:heal", function(amount)
    local ped = PlayerPedId()
    if downed(ped) then
        return
    end
    SetEntityHealth(ped, math.min(GetEntityMaxHealth(ped), GetEntityHealth(ped) + (tonumber(amount) or 0)))
end)

RegisterNetEvent("raven_useitems:repair", function(netId)
    local vehicle = NetworkDoesNetworkIdExist(netId) and NetToVeh(netId) or 0
    if vehicle == 0 or not DoesEntityExist(vehicle) then
        return
    end
    local fuel = GetVehicleFuelLevel(vehicle)
    SetVehicleFixed(vehicle)
    SetVehicleDeformationFixed(vehicle)
    SetVehicleUndriveable(vehicle, false)
    SetVehicleEngineHealth(vehicle, 1000.0)
    SetVehicleBodyHealth(vehicle, 1000.0)
    SetVehiclePetrolTankHealth(vehicle, 1000.0)
    SetVehicleFuelLevel(vehicle, fuel)
end)

local function register()
    if GetResourceState("raven_inventory") ~= "started" then
        return
    end
    for name in pairs(Config.Items) do
        exports.raven_inventory:registerClientUse(name, function(itemName)
            return start(itemName)
        end)
    end
end

CreateThread(register)

AddEventHandler("onClientResourceStart", function(resource)
    if resource == "raven_inventory" then
        register()
    end
end)

exports("UseItems", start)
exports("use", start)
exports("isBusy", function()
    return current ~= nil
end)
exports("IsUse", function()
    return current ~= nil
end)
exports("CheckUseItem", function()
    return current ~= nil
end)
exports("cancel", function()
    if current then
        cancel(current, nil)
    end
end)
