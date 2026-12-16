local ESX = exports.es_extended:getSharedObject()

local GAME <const> = Config.Locale.GAME
local Rob = Config.Rob or { enabled = false }
local HandsUp = Config.HandsUp or { enabled = false }
local SCENARIO <const> = "PROP_HUMAN_BUM_BIN"
local HANDS_DICT <const> = "random@arrests@busted"
local HANDS_ANIM <const> = "idle_a"

local weapons = RobRules.hashes(Rob.weapons, GetHashKey)
local robbing = nil
local ownBar = false
local token = 0

local function setRobbing(target)
    robbing = target
    Inv.robbing = target ~= nil
end

local function stopRobbing(tell, fromBar)
    if not robbing then
        return
    end
    setRobbing(nil)
    token = token + 1
    if ownBar then
        ownBar = false
        local ped = PlayerPedId()
        ClearPedTasks(ped)
        FreezeEntityPosition(ped, false)
    elseif not fromBar then
        ESX.CancelProgressbar()
    end
    if tell then
        TriggerServerEvent("raven_inventory:robCancel")
    end
end

local function targetGap(serverId)
    local player = GetPlayerFromServerId(serverId)
    if player == -1 then
        return math.huge
    end
    return #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(GetPlayerPed(player)))
end

if Rob.enabled then
    ESX.RegisterInput(Rob.command, GAME.rob_input, "keyboard", Rob.key, function()
        if robbing or Inv.open or Inv.blocked or Inv.handsUp or Inv.IsDead() or IsPedInAnyVehicle(PlayerPedId(), false) then
            return
        end

        if not weapons[GetSelectedPedWeapon(PlayerPedId())] then
            return ESX.ShowNotification(GAME.rob_weapon, "error")
        end

        local player, distance = ESX.Game.GetClosestPlayer()
        if player == -1 or distance > Rob.distance then
            return ESX.ShowNotification(GAME.no_player_near, "error")
        end

        TriggerServerEvent("raven_inventory:robStart", GetPlayerServerId(player))
    end)
end

RegisterNetEvent("raven_inventory:robProgress", function(target, duration)
    if robbing or type(target) ~= "number" then
        return TriggerServerEvent("raven_inventory:robCancel")
    end

    setRobbing(target)
    token = token + 1
    local mine = token
    local ped = PlayerPedId()

    if GetResourceState("esx_progressbar") == "started" then
        local shown = ESX.Progressbar(GAME.rob_progress, duration, {
            FreezePlayer = true,
            animation = { type = "Scenario", Scenario = SCENARIO },
            onCancel = function()
                if token == mine then
                    stopRobbing(true, true)
                end
            end,
        })
        if not shown then
            setRobbing(nil)
            token = token + 1
            return TriggerServerEvent("raven_inventory:robCancel")
        end
    else
        ownBar = true
        FreezeEntityPosition(ped, true)
        TaskStartScenarioInPlace(ped, SCENARIO, 0, true)
    end

    CreateThread(function()
        local endAt = GetGameTimer() + duration
        while token == mine and GetGameTimer() < endAt do
            Wait(200)
            if Inv.IsDead() or targetGap(target) > Rob.distance + 1.0 then
                ESX.ShowNotification(GAME.rob_stopped, "error")
                return stopRobbing(true)
            end
        end

        if token ~= mine then
            return
        end

        setRobbing(nil)
        if ownBar then
            ownBar = false
            ClearPedTasks(ped)
            FreezeEntityPosition(ped, false)
        end
        TriggerServerEvent("raven_inventory:robFinish")
    end)
end)

RegisterNetEvent("raven_inventory:robStopped", function(reason)
    stopRobbing(false)
    if reason and GAME[reason] then
        ESX.ShowNotification(GAME[reason], "error")
    end
end)

local function keepHandsUp()
    local ped = PlayerPedId()
    RequestAnimDict(HANDS_DICT)
    local waitUntil = GetGameTimer() + 2000
    while not HasAnimDictLoaded(HANDS_DICT) and GetGameTimer() < waitUntil do
        Wait(0)
    end

    while Inv.handsUp do
        ped = PlayerPedId()
        if not IsEntityPlayingAnim(ped, HANDS_DICT, HANDS_ANIM, 3) and not IsPedRagdoll(ped) and not Inv.IsDead() then
            TaskPlayAnim(ped, HANDS_DICT, HANDS_ANIM, 8.0, -8.0, -1, 1, 0.0, false, false, false)
        end
        for _ = 1, 25 do
            if not Inv.handsUp or Inv.IsDead() then
                break
            end
            DisableAllControlActions(0)
            EnableControlAction(0, 1, true)
            EnableControlAction(0, 2, true)
            EnableControlAction(0, 249, true)
            Wait(0)
        end
        if Inv.IsDead() then
            Wait(500)
        end
    end

    if not Inv.IsDead() then
        StopAnimTask(PlayerPedId(), HANDS_DICT, HANDS_ANIM, 1.0)
    end
    RemoveAnimDict(HANDS_DICT)
end

local function applyHandsUp(up)
    up = up == true
    if Inv.handsUp == up then
        return
    end
    Inv.handsUp = up
    if up then
        if Inv.open then
            Inv.Close()
        end
        stopRobbing(true)
        CreateThread(keepHandsUp)
    end
end

AddStateBagChangeHandler("handsUp", ("player:%d"):format(GetPlayerServerId(PlayerId())), function(_, _, value)
    applyHandsUp(value)
end)

if HandsUp.enabled then
    ESX.RegisterInput(HandsUp.command, GAME.handsup_input, "keyboard", HandsUp.key, function()
        if Inv.IsDead() or (not Inv.handsUp and (robbing or IsPedInAnyVehicle(PlayerPedId(), false))) then
            return
        end
        TriggerServerEvent("raven_inventory:handsUp", not Inv.handsUp)
    end)
end

CreateThread(function()
    applyHandsUp(LocalPlayer.state.handsUp)
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    local ped = PlayerPedId()
    if robbing then
        if ownBar then
            ClearPedTasks(ped)
            FreezeEntityPosition(ped, false)
        else
            ESX.CancelProgressbar()
        end
    end
    if Inv.handsUp then
        StopAnimTask(ped, HANDS_DICT, HANDS_ANIM, 1.0)
    end
end)
