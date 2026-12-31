AdminControl = {}
local Control = AdminControl

local frozen = false

local function freezeLoop()
    CreateThread(function()
        while frozen do
            local ped = PlayerPedId()
            FreezeEntityPosition(ped, true)
            local veh = GetVehiclePedIsIn(ped, false)
            if veh ~= 0 then
                FreezeEntityPosition(veh, true)
            end
            DisableAllControlActions(0)
            for _, c in ipairs(Config.FrozenControls or { 1, 2, 245, 249 }) do
                EnableControlAction(0, c, true)
            end
            Wait(0)
        end
        local ped = PlayerPedId()
        FreezeEntityPosition(ped, false)
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 then
            FreezeEntityPosition(veh, false)
        end
    end)
end

local function setFrozen(value)
    value = value == true
    if value == frozen then
        return
    end
    frozen = value
    if frozen then
        freezeLoop()
    end
end

AddStateBagChangeHandler("raven_admin_frozen", nil, function(bag, _, value)
    if bag == ("player:%d"):format(GetPlayerServerId(PlayerId())) then
        setFrozen(value)
    end
end)

CreateThread(function()
    setFrozen(LocalPlayer.state.raven_admin_frozen)
end)

local function heal(ped)
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
end

RegisterNetEvent("raven_admin:heal", function()
    heal(PlayerPedId())
    RavenHooks.run("OnHeal")
end)

RegisterNetEvent("raven_admin:revive", function()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    if IsEntityDead(ped) or IsPedFatallyInjured(ped) then
        NetworkResurrectLocalPlayer(c.x, c.y, c.z, GetEntityHeading(ped), 0, false)
        ped = PlayerPedId()
        ClearPedTasksImmediately(ped)
        TriggerEvent(Config.EventRoute.playerSpawned)
        TriggerServerEvent(Config.EventRoute.playerSpawned)
    end
    heal(ped)
    RavenHooks.run("OnRevive")
end)

RegisterNetEvent("raven_admin:kill", function()
    SetEntityHealth(PlayerPedId(), 0)
end)

local watching
--@ Where the player stood before, until they are back there
local home

function Control.spectating()
    return home ~= nil
end

function Control.home()
    return home
end

---@param place vector4|nil where the server put the player meanwhile
local function restore(place)
    if not home then
        return
    end
    local ped = PlayerPedId()
    NetworkSetInSpectatorMode(false, ped)
    if place then
        home = place
        SetEntityCoords(ped, home.x, home.y, home.z, false, false, false, false)
    else
        SetEntityCoordsNoOffset(ped, home.x, home.y, home.z, false, false, false)
    end
    SetEntityHeading(ped, home.w)
    FreezeEntityPosition(ped, false)
    SetEntityCollision(ped, true, true)
    SetEntityVisible(ped, true, false)
    SetEntityInvincible(ped, AdminTools.active("god"))
    home = nil
    SendNUIMessage({ action = "spectate", id = nil })
    AdminClient.call("spectateEnd", {}, function() end)
end

function Control.stop()
    watching = nil
end

--@ At once. The selection of the characters moves and hides the same ped a moment later
function Control.leave()
    watching = nil
    restore()
end

RegisterNetEvent("raven_admin:landed", function(x, y, z, heading)
    if home then
        watching = nil
        restore(vector4(x, y, z, heading or home.w))
    end
end)

function Control.spectate(id, coords)
    if home then
        return
    end
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    home = vector4(c.x, c.y, c.z, GetEntityHeading(ped))
    watching = id
    SendNUIMessage({ action = "spectate", id = id })
    SetEntityVisible(ped, false, false)
    SetEntityCollision(ped, false, false)
    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, coords.z - 15.0, false, false, false)
    CreateThread(function()
        local lost = 0
        local ticks = 0
        local spectating = false
        while watching == id do
            ticks = ticks + 1
            if ticks % 32 == 0 then
                AdminClient.call("spectatePing", {}, function() end)
            end
            local player = GetPlayerFromServerId(id)
            local target = player ~= -1 and GetPlayerPed(player) or 0
            ped = PlayerPedId()
            if target ~= 0 and DoesEntityExist(target) then
                lost = 0
                local tc = GetEntityCoords(target)
                SetEntityCoordsNoOffset(ped, tc.x, tc.y, tc.z - 15.0, false, false, false)
                if not spectating then
                    NetworkSetInSpectatorMode(true, target)
                    spectating = true
                end
            else
                lost = lost + 1
                if lost > 40 then
                    watching = nil
                end
            end
            Wait(250)
        end
        restore()
    end)
    CreateThread(function()
        while watching == id do
            if IsControlJustPressed(0, Config.SpectateStopControl or 177) and not AdminClient.isOpen() then
                watching = nil
            end
            Wait(0)
        end
    end)
end
