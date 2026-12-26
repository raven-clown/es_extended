BattleBody = {}

--@ The own body: brought to a base, held in place, healed, got up, and brought home. The server says all of it

local Body, Here, Screen = BattleBody, BattleHere, BattleScreen
local PHASE <const> = Here.PHASE

--@ Held while a round starts or the match is paused
local held, moving = false, 0
--@ Controls that do harm: attack, aim, melee, vehicle weapons, weapon wheel
local HARM <const> = { 24, 25, 47, 58, 68, 69, 70, 91, 92, 114, 140, 141, 142, 143, 257, 263, 264, 331 }

local function percent(ped, health)
    return math.floor(100 + (GetEntityMaxHealth(ped) - 100) * math.max(1, health) / 100 + 0.5)
end

local function freeze()
    FreezeEntityPosition(PlayerPedId(), held or moving > 0)
end

local function hold(on)
    if on == held then
        return
    end
    held = on
    freeze()
    if on then
        CreateThread(function()
            while held do
                for _, control in ipairs(HARM) do
                    DisableControlAction(0, control, true)
                end
                Wait(0)
            end
        end)
    end
end

--@ To a place, dark until the ground is there
local function move(x, y, z, h, health, armour)
    moving = moving + 1
    local mine = moving
    Config.Bag.close()
    DoScreenFadeOut(200)
    Wait(220)
    local ped = PlayerPedId()
    RequestCollisionAtCoord(x, y, z)
    if IsEntityDead(ped) or IsPedFatallyInjured(ped) then
        NetworkResurrectLocalPlayer(x, y, z, h, 0, false)
        ped = PlayerPedId()
        Config.FrameworkSpawned()
    end
    ClearPedTasksImmediately(ped)
    FreezeEntityPosition(ped, true)
    SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
    SetEntityHeading(ped, h)
    SetGameplayCamRelativeHeading(0.0)
    if health then
        SetEntityHealth(ped, percent(ped, health))
        SetPedArmour(ped, math.floor(armour or 0))
    end
    local limit = GetGameTimer() + 5000
    while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do
        Wait(50)
    end
    --@ A second way in the meantime ends the first one
    if moving == mine then
        moving = 0
        freeze()
        DoScreenFadeIn(300)
    end
end

RegisterNetEvent("raven_battleworld:go", function(x, y, z, h)
    move(x, y, z, h)
end)

RegisterNetEvent("raven_battleworld:left", function(x, y, z, h, health, armour)
    Here.leave()
    move(x, y, z, h, health, armour)
end)

--@ Without raven_ambulance the own game gets the player up
RegisterNetEvent("raven_battleworld:up", function(health, at)
    local ped = PlayerPedId()
    local dead = IsEntityDead(ped) or IsPedFatallyInjured(ped)
    if dead then
        local here = GetEntityCoords(ped)
        NetworkResurrectLocalPlayer(at and at.x or here.x, at and at.y or here.y, at and at.z or here.z, at and at.h or GetEntityHeading(ped), 0, false)
        ped = PlayerPedId()
        ClearPedTasksImmediately(ped)
        Config.FrameworkSpawned()
    end
    if at then
        move(at.x, at.y, at.z, at.h)
        ped = PlayerPedId()
    end
    SetEntityHealth(ped, percent(ped, health))
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    freeze()
end)

RegisterNetEvent("raven_battleworld:fit", function(health, armour)
    local ped = PlayerPedId()
    if IsEntityDead(ped) then
        return
    end
    SetEntityHealth(ped, percent(ped, health))
    if armour then
        SetPedArmour(ped, math.floor(armour))
    end
    ClearPedBloodDamage(ped)
end)

--@ The ring takes health
RegisterNetEvent("raven_battleworld:hurt", function(amount)
    local ped = PlayerPedId()
    if Here.match() and not IsEntityDead(ped) then
        local left = GetEntityHealth(ped) - math.ceil((GetEntityMaxHealth(ped) - 100) * amount / 100)
        SetEntityHealth(ped, left > 100 and left or 0)
    end
end)

RegisterNetEvent("raven_battleworld:drop", function()
    local ped = PlayerPedId()
    if not IsEntityDead(ped) then
        SetEntityHealth(ped, 0)
    end
end)

Here.listen(function(what, match)
    if what == "phase" then
        hold(match.phase == PHASE.intro or match.paused)
    elseif what == "leave" then
        hold(false)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and (held or moving > 0) then
        FreezeEntityPosition(PlayerPedId(), false)
        DoScreenFadeIn(0)
    end
end)

return Body
