local L = Config.Locale
local BAG <const> = "raven_lock"
local FX_RANGE <const> = 60.0

local blocked = false
local nextPress = 0
local last = {}

local function notify(text, kind)
    TriggerEvent("esx:showNotification", text, kind or "error")
end

local function plateOf(v)
    local p = GetVehicleNumberPlateText(v)
    return type(p) == "string" and p:match("^%s*(.-)%s*$"):upper() or ""
end

local function candidates(only)
    local ped = PlayerPedId()
    local out, skip = {}, nil
    local max = Config.Candidates or 6
    if Config.Inside then
        local inside = GetVehiclePedIsIn(ped, false)
        if inside ~= 0 and NetworkGetEntityIsNetworked(inside) and (not only or plateOf(inside) == only) then
            out[1] = VehToNet(inside)
            skip = inside
        end
    end
    local from = GetEntityCoords(ped)
    local near = {}
    local pool = GetGamePool("CVehicle")
    for i = 1, #pool do
        local v = pool[i]
        if v ~= skip then
            local d = #(GetEntityCoords(v) - from)
            if d <= Config.Distance and NetworkGetEntityIsNetworked(v) and (not only or plateOf(v) == only) then
                near[#near + 1] = { v = v, d = d }
            end
        end
    end
    table.sort(near, function(a, b)
        return a.d < b.d
    end)
    for i = 1, #near do
        if #out >= max then
            break
        end
        out[#out + 1] = VehToNet(near[i].v)
    end
    return out
end

local function press(only)
    if blocked or IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then
        return
    end
    local t = GetGameTimer()
    if t < nextPress then
        return
    end
    nextPress = t + (Config.Cooldown or 1200)
    local list = candidates(only)
    if #list == 0 then
        return notify(only and L.far:format(only) or L.none)
    end
    TriggerServerEvent("raven_keys:toggle", list)
end

RegisterCommand("ravenkeys", function()
    press()
end, false)
RegisterKeyMapping("ravenkeys", L.key_hint, "keyboard", Config.Key or "U")

local function loadDict(dict)
    if HasAnimDictLoaded(dict) then
        return true
    end
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + 1000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > deadline then
            return false
        end
        Wait(0)
    end
    return true
end

RegisterNetEvent("raven_keys:done", function()
    local anim = Config.Effects and Config.Effects.Animation
    local ped = PlayerPedId()
    if not anim or IsPedInAnyVehicle(ped, false) or not loadDict(anim.dict) then
        return
    end
    TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, -1, 48, 0, false, false, false)
    RemoveAnimDict(anim.dict)
end)

local function effects(entity, locked)
    if #(GetEntityCoords(entity) - GetEntityCoords(PlayerPedId())) > FX_RANGE then
        return
    end
    local fx = Config.Effects or {}
    if fx.Sound then
        PlaySoundFromEntity(-1, locked and "Remote_Control_Close" or "Remote_Control_Open", entity, "PI_Menu_Sounds", false, 0)
    end
    if fx.Flash then
        CreateThread(function()
            for _ = 1, locked and 2 or 1 do
                if not DoesEntityExist(entity) then
                    return
                end
                SetVehicleLights(entity, 2)
                Wait(160)
                SetVehicleLights(entity, 0)
                Wait(160)
            end
        end)
    end
end

AddStateBagChangeHandler(BAG, nil, function(bagName, _, value)
    if type(value) ~= "table" then
        return
    end
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 then
        return
    end
    SetVehicleDoorsLocked(entity, value.l and 2 or 1)
    local before = Entity(entity).state[BAG]
    local seen = last[bagName]
    last[bagName] = value.s
    local changed = (type(before) == "table" and before.s ~= value.s) or (seen ~= nil and seen ~= value.s)
    if changed then
        effects(entity, value.l == true)
    end
end)

CreateThread(function()
    while true do
        Wait(60000)
        for bagName in pairs(last) do
            if GetEntityFromStateBagName(bagName) == 0 then
                last[bagName] = nil
            end
        end
    end
end)

exports("block", function(value)
    blocked = value == true
end)

exports("toggle", function()
    press()
end)

exports("togglePlate", function(plate)
    plate = type(plate) == "string" and plate:match("^%s*(.-)%s*$"):upper() or ""
    if plate == "" or #plate > 12 then
        return
    end
    press(plate)
end)
