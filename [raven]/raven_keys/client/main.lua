local L = Config.Locale
local Rights = KeyRights
local BAG <const> = "raven_lock"
local Fx <const> = Config.Effects or {}
local FX_RANGE <const> = Fx.Range or 60.0

local blocked = false
local nextPress = 0
local last = {}
local mine = {}

--@ key is a key of config.locale.lua or a text of a hook
local function notify(key, ...)
    local text = L[key]
    Config.Hooks.Notify(text and text:format(...) or key, "error", text and key or nil)
end

local notice = RavenNotice.new(L)

RegisterNetEvent("raven_keys:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function plateOf(v)
    return Rights.plate(GetVehicleNumberPlateText(v))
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
    if blocked or IsPauseMenuActive() or (IsEntityDead(PlayerPedId()) and not Config.UseWhileDead) then
        return
    end
    local t = GetGameTimer()
    if t < nextPress then
        return
    end
    nextPress = t + (Config.Cooldown or 1200)
    local ok, why = RavenHooks.allow("WillToggle", only)
    if not ok then
        return why and notify(why)
    end
    local list = candidates(only)
    if #list == 0 then
        return only and notify("far", only) or not only and notify("none")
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

local function play(def, entity)
    if def and def.name then
        PlaySoundFromEntity(-1, def.name, entity, def.set or 0, false, 0)
    end
end

local function inRange(entity)
    return DoesEntityExist(entity) and #(GetEntityCoords(entity) - GetEntityCoords(PlayerPedId())) <= FX_RANGE
end

local function effects(entity, locked)
    local sound = Fx.Sound == true and {
        lock = { name = "Remote_Control_Close", set = "PI_Menu_Sounds" },
        unlock = { name = "Remote_Control_Open", set = "PI_Menu_Sounds" },
    } or Fx.Sound
    if sound then
        play(locked and sound.lock or not locked and sound.unlock, entity)
    end
    if locked and (Fx.Horn or 0) > 0 then
        StartVehicleHorn(entity, Fx.Horn, joaat("HELDDOWN"), false)
    end
    local flash = Fx.Flash == true and { lock = 2, unlock = 1 } or Fx.Flash
    local blinks = flash and (locked and flash.lock or not locked and flash.unlock) or 0
    if blinks > 0 then
        CreateThread(function()
            for _ = 1, blinks do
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

--@ The answer to a key press
RegisterNetEvent("raven_keys:done", function(netId, locked)
    local entity = NetworkDoesEntityExistWithNetworkId(netId) and NetToVeh(netId) or 0
    if entity ~= 0 then
        mine[entity] = GetGameTimer()
        RavenHooks.run("OnToggled", entity, locked)
    end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or RavenHooks.ask("Animation", false, ped, entity, locked) == true then
        return
    end
    local anim = Fx.Animation
    if not anim or not loadDict(anim.dict) then
        return
    end
    TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, -1, 48, 0, false, false, false)
    RemoveAnimDict(anim.dict)
end)

AddStateBagChangeHandler(BAG, nil, function(bagName, _, value)
    if type(value) ~= "table" then
        return
    end
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 then
        return
    end
    SetVehicleDoorsLocked(entity, value.l and (Config.KeepInside and 4 or 2) or 1)
    local before = Entity(entity).state[BAG]
    local seen = last[bagName]
    last[bagName] = value.s
    local changed = (type(before) == "table" and before.s ~= value.s) or (seen ~= nil and seen ~= value.s)
    if changed then
        --@ The state bag and the answer to the press arrive in either order
        CreateThread(function()
            local locked = value.l == true
            if not Fx.OwnerOnly and inRange(entity) then
                effects(entity, locked)
            end
            if not mine[entity] then
                Wait(250)
            end
            local own = mine[entity] and GetGameTimer() - mine[entity] < 3000 or false
            mine[entity] = nil
            if not inRange(entity) then
                return
            end
            if Fx.OwnerOnly and own then
                effects(entity, locked)
            end
            RavenHooks.run("OnEffects", entity, locked, own)
        end)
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
        for entity, at in pairs(mine) do
            if GetGameTimer() - at > 3000 then
                mine[entity] = nil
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
    plate = Rights.plate(plate)
    if not plate then
        return
    end
    press(plate)
end)
