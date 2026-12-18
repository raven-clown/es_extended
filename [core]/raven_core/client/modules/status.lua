if not ESX.Status.Enabled then
    return
end

local settings = Config.Status
local list <const> = settings.List
local names <const> = ESX.Status.Names
local interval <const> = ESX.Status.Interval

local values = ESX.Status.Defaults()
local loaded = false
local entered = {}
local active = { damage = {} }
local applied = {}

local function legacyList()
    local result = {}

    for i = 1, #names do
        local name = names[i]

        if list[name].visible ~= false then
            local percent = ESX.Status.Percent(name, values[name])

            result[#result + 1] = { name = name, val = math.floor(percent * 10000), percent = percent }
        end
    end

    return result
end

local function evaluate()
    local damage = {}
    local speed, shake, strength, ragdoll
    local noSprint, noJump, screen, walk = false, false, nil, nil

    for i = 1, #names do
        local name = names[i]
        local effects = list[name].effects

        for j = 1, #(effects or {}) do
            local rule = effects[j]
            local key = name .. j

            if ESX.Status.Matches(rule, values[name]) then
                if not entered[key] then
                    entered[key] = true

                    if rule.notify and loaded then
                        ESX.ShowNotification(rule.notify)
                    end
                end

                if rule.damage then
                    damage[#damage + 1] = { key = key, amount = rule.damage, every = (rule.interval or 5) * 1000 }
                end

                if rule.speed and (not speed or rule.speed < speed) then
                    speed = rule.speed
                end

                if rule.shake and (not shake or rule.shake > shake) then
                    shake = rule.shake
                end

                if rule.screen and (not strength or (rule.strength or 1.0) >= strength) then
                    screen, strength = rule.screen, rule.strength or 1.0
                end

                if rule.ragdoll and (not ragdoll or rule.ragdoll < ragdoll) then
                    ragdoll = rule.ragdoll
                end

                noSprint = noSprint or rule.noSprint == true
                noJump = noJump or rule.noJump == true
                walk = rule.walk or walk
            else
                entered[key] = nil
            end
        end
    end

    active.damage = damage
    active.speed = speed
    active.noSprint = noSprint
    active.noJump = noJump
    active.ragdoll = ragdoll

    if screen ~= applied.screen or strength ~= applied.strength then
        applied.screen, applied.strength = screen, strength

        if screen then
            SetTimecycleModifier(screen)
            SetTimecycleModifierStrength(strength + 0.0)
        else
            ClearTimecycleModifier()
        end
    end

    if shake ~= applied.shake then
        applied.shake = shake

        if shake then
            ShakeGameplayCam("DRUNK_SHAKE", shake + 0.0)
        else
            StopGameplayCamShaking(true)
        end
    end

    if walk ~= applied.walk then
        applied.walk = walk

        local ped = PlayerPedId()

        if walk then
            local timeout = GetGameTimer() + 3000

            RequestAnimSet(walk)

            while not HasAnimSetLoaded(walk) and GetGameTimer() < timeout do
                Wait(0)
            end

            if HasAnimSetLoaded(walk) then
                SetPedMovementClipset(ped, walk, 1.0)
            end
        else
            ResetPedMovementClipset(ped, 1.0)
        end
    end

    TriggerEvent("esx:status:tick", values)
    TriggerEvent("esx_status:onTick", legacyList())
end

AddEventHandler("esx:playerLoaded", function(playerData)
    values = ESX.Status.Defaults(playerData and playerData.metadata and playerData.metadata.status)
    entered = {}
    evaluate()
    loaded = true
    TriggerEvent("esx_status:loaded", legacyList())
end)

ESX.SecureNetEvent("esx:status:set", function(changed)
    if type(changed) ~= "table" then
        return
    end

    for name, value in pairs(changed) do
        if list[name] and type(value) == "number" then
            values[name] = value
        end
    end

    evaluate()
end)

local animations <const> = {
    eat = { dict = "mp_player_inteat@burger", name = "mp_player_int_eat_burger_fp", bone = 18905, offset = vector3(0.12, 0.028, 0.001), rotation = vector3(10.0, 175.0, 0.0), time = 3000 },
    drink = { dict = "mp_player_intdrink", name = "loop_bottle", bone = 18905, offset = vector3(0.12, 0.008, 0.03), rotation = vector3(240.0, -60.0, 0.0), time = 3000 },
    pill = { dict = "mp_suicide", name = "pill", time = 2500 },
}

local busy = false

ESX.SecureNetEvent("esx:status:used", function(itemName)
    local item = settings.Items and settings.Items[itemName]

    if not item then
        return
    end

    local ped = PlayerPedId()

    if item.heal then
        SetEntityHealth(ped, math.min(GetEntityMaxHealth(ped), GetEntityHealth(ped) + item.heal))
    end

    if item.armor then
        SetPedArmour(ped, math.min(100, GetPedArmour(ped) + item.armor))
    end

    local animation = item.anim and animations[item.anim]

    if not animation or busy or IsPedInAnyVehicle(ped, false) then
        return
    end

    busy = true

    CreateThread(function()
        local timeout = GetGameTimer() + 3000
        local object

        RequestAnimDict(animation.dict)

        while not HasAnimDictLoaded(animation.dict) and GetGameTimer() < timeout do
            Wait(0)
        end

        if item.prop and animation.bone then
            local model <const> = joaat(item.prop)

            RequestModel(model)

            while not HasModelLoaded(model) and GetGameTimer() < timeout do
                Wait(0)
            end

            if HasModelLoaded(model) then
                local coords = GetEntityCoords(ped)

                object = CreateObject(model, coords.x, coords.y, coords.z + 0.2, false, false, false)
                AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, animation.bone), animation.offset.x, animation.offset.y, animation.offset.z,
                    animation.rotation.x, animation.rotation.y, animation.rotation.z, true, true, false, true, 1, true)
                SetModelAsNoLongerNeeded(model)
            end
        end

        if HasAnimDictLoaded(animation.dict) then
            TaskPlayAnim(ped, animation.dict, animation.name, 8.0, -8.0, animation.time, 49, 0.0, false, false, false)
            Wait(animation.time)
            StopAnimTask(ped, animation.dict, animation.name, 1.0)
            RemoveAnimDict(animation.dict)
        end

        if object then
            DeleteObject(object)
        end

        busy = false
    end)
end)

CreateThread(function()
    while true do
        Wait(interval * 1000)

        if loaded and not ESX.PlayerData.dead then
            ESX.Status.Step(values, interval)
            evaluate()
        end
    end
end)

CreateThread(function()
    local timers = {}
    local lastRagdoll = 0

    while true do
        Wait(1000)

        local now = GetGameTimer()
        local ped = PlayerPedId()

        if loaded and not ESX.PlayerData.dead then
            for i = 1, #active.damage do
                local rule = active.damage[i]

                if now - (timers[rule.key] or 0) >= rule.every then
                    timers[rule.key] = now

                    local health = GetEntityHealth(ped)

                    if health > 0 then
                        SetEntityHealth(ped, math.max(0, health - rule.amount))
                    end
                end
            end

            if active.ragdoll and now - lastRagdoll >= active.ragdoll * 1000 and not IsPedInAnyVehicle(ped, false) then
                lastRagdoll = now
                SetPedToRagdoll(ped, 2500, 2500, 0, false, false, false)
            end
        end
    end
end)

CreateThread(function()
    while true do
        if loaded and (active.speed or active.noSprint or active.noJump) then
            local ped = PlayerPedId()

            if active.speed then
                SetPedMoveRateOverride(ped, active.speed + 0.0)
            end

            if active.noSprint then
                DisableControlAction(0, 21, true)
            end

            if active.noJump then
                DisableControlAction(0, 22, true)
            end

            Wait(0)
        else
            Wait(500)
        end
    end
end)

local function legacyStatus(name)
    if not list[name] then
        return nil
    end

    local percent = ESX.Status.Percent(name, values[name])

    return {
        name = name,
        val = math.floor(percent * 10000),
        percent = percent,
        getPercent = function()
            return percent
        end,
    }
end

AddEventHandler("esx_status:getStatus", function(name, cb)
    cb(legacyStatus(name))
end)

AddEventHandler("esx_status:getAllStatus", function(cb)
    cb(legacyList())
end)

for _, operation in ipairs({ "set", "add", "remove" }) do
    RegisterNetEvent("esx_status:" .. operation, function(name, amount)
        if settings.LegacyClientEvents and list[name] and tonumber(amount) then
            TriggerServerEvent("esx:status:legacy", operation, name, tonumber(amount))
        end
    end)
end

exports("getStatus", function(name)
    if not list[name] then
        return nil
    end

    return values[name], ESX.Status.Percent(name, values[name])
end)

exports("getStatuses", function()
    local copy = {}

    for i = 1, #names do
        copy[names[i]] = values[names[i]]
    end

    return copy
end)
