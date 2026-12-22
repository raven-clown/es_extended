local UNARMED <const> = `WEAPON_UNARMED`
local anim = Config.WeaponAnimation
local busy = false
local lockUntil = 0
local locking = false

local function lockCombat(ms)
    local untilT = GetGameTimer() + (ms or 0) + 120
    if untilT > lockUntil then
        lockUntil = untilT
    end

    if locking then
        return
    end
    locking = true

    CreateThread(function()
        while GetGameTimer() < lockUntil do
            DisablePlayerFiring(PlayerId(), true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
            Wait(0)
        end
        locking = false
    end)
end

local function profileFor(name)
    local base, extra = anim.default, anim.weapons[name] or {}

    return {
        draw_dict = extra.draw_dict or base.draw_dict,
        draw_clip = extra.draw_clip or base.draw_clip,
        holster_dict = extra.holster_dict or base.holster_dict,
        holster_clip = extra.holster_clip or base.holster_clip,
        draw_ms = extra.draw_ms or base.draw_ms,
        holster_ms = extra.holster_ms or base.holster_ms,
        holster_wait = extra.holster_wait or 0,
        flag = extra.flag or base.flag,
        vehicle = extra.vehicle == true,
    }
end

local function play(ped, dict, clip, ms, flag)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        local started = GetGameTimer()
        while not HasAnimDictLoaded(dict) and GetGameTimer() - started < 3000 do
            Wait(0)
        end
    end

    TaskPlayAnim(ped, dict, clip, 8.0, -8.0, ms, flag, 0.0, false, false, false)
    RemoveAnimDict(dict)
end

--@ Config.Animations.give or .drop
function Inv.Animate(name)
    local def = (Config.Animations or {})[name]
    local ped = PlayerPedId()
    if def and not busy and not IsPedInAnyVehicle(ped, false) then
        CreateThread(function()
            play(ped, def.dict, def.clip, def.duration or 1000, def.flag or 48)
        end)
    end
end

local function equip(ped, hash, on)
    if on then
        if not HasPedGotWeapon(ped, hash, false) then
            return false
        end
        SetCurrentPedWeapon(ped, hash, true)
    else
        SetCurrentPedWeapon(ped, UNARMED, true)
    end

    return true
end

function Inv.UseWeapon(name)
    if busy or type(name) ~= "string" then
        return
    end

    name = name:upper()

    local _, owned = Inv.Find(name, "weapon")
    if not owned then
        return
    end

    local ped = PlayerPedId()
    local hash = joaat(name)
    local holding = GetSelectedPedWeapon(ped) == hash
    local prof = profileFor(name)

    if not anim.enabled or (IsPedInAnyVehicle(ped, false) and not prof.vehicle) then
        lockCombat(350)
        equip(ped, hash, not holding)
        return
    end

    busy = true

    if holding then
        lockCombat(prof.holster_ms)
        SetPedCanSwitchWeapon(ped, false)
        play(ped, prof.holster_dict, prof.holster_clip, prof.holster_ms, prof.flag)
        Wait(1000 + prof.holster_wait)
        equip(ped, hash, false)
        SetPedCanSwitchWeapon(ped, true)
        Wait(math.max(0, prof.holster_ms - 1000))
    else
        lockCombat(prof.draw_ms)
        SetPedCanSwitchWeapon(ped, false)
        play(ped, prof.draw_dict, prof.draw_clip, prof.draw_ms, prof.flag)
        Wait(1000)
        equip(ped, hash, true)
        SetPedCanSwitchWeapon(ped, true)
        Wait(math.max(0, prof.draw_ms - 1000))
    end

    busy = false
end
