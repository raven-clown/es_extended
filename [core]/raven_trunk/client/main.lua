local ESX = exports.es_extended:getSharedObject()
local Inventory = exports.raven_inventory
local L = Config.Locale

local openPlate = nil
local openVehicle = 0

local function bootPosition(vehicle)
    local bone = GetEntityBoneIndexByName(vehicle, "boot")
    if bone ~= -1 then
        return GetWorldPositionOfEntityBone(vehicle, bone)
    end
    local min = GetModelDimensions(GetEntityModel(vehicle))
    return GetOffsetFromEntityInWorldCoords(vehicle, 0.0, min.y, 0.0)
end

local function trunkBehind(ped)
    local pos = GetEntityCoords(ped)
    local best, bestDist = nil, Config.Distance
    local vehicles = ESX.Game.GetVehiclesInArea(pos, 8.0)
    for i = 1, #vehicles do
        local vehicle = vehicles[i]
        local d = #(pos - bootPosition(vehicle))
        if d <= bestDist then
            best, bestDist = vehicle, d
        end
    end
    return best
end

local function setDoor(vehicle, open)
    if not Config.OpenDoor or vehicle == 0 or not DoesEntityExist(vehicle) then
        return
    end
    if open then
        SetVehicleDoorOpen(vehicle, 5, false, false)
    else
        SetVehicleDoorShut(vehicle, 5, false)
    end
end

local function finish()
    setDoor(openVehicle, false)
    Config.Hooks.Closed(openVehicle, openPlate)
    openPlate, openVehicle = nil, 0
end

ESX.RegisterInput(Config.Open.command, L.open, "keyboard", Config.Open.key, function()
    if openPlate or Inventory:isOpen() or IsPauseMenuActive() or Config.Hooks.CanOpen() == false then
        return
    end

    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then
        return
    end

    local vehicle = trunkBehind(ped)
    if not vehicle or not NetworkGetEntityIsNetworked(vehicle) then
        return ESX.ShowNotification(L.no_vehicle, "error")
    end

    TriggerServerEvent("raven_trunk:open", VehToNet(vehicle))
end)

RegisterNetEvent("raven_trunk:opened", function(plate, snapshot, block, title, netId)
    local vehicle = netId and NetworkDoesEntityExistWithNetworkId(netId) and NetToVeh(netId) or 0

    local ok = Inventory:openContainer({
        id = "trunk:" .. plate,
        items = Inventory:buildList(snapshot),
        block = block,
        title = title,
        label = L.open,
        icon = "mdi:car-back",
    })

    if not ok then
        return TriggerServerEvent("raven_trunk:close")
    end

    openPlate, openVehicle = plate, vehicle
    setDoor(vehicle, true)
    Config.Hooks.Opened(vehicle, plate)
end)

RegisterNetEvent("raven_trunk:update", function(plate, snapshot, title)
    if openPlate == plate then
        Inventory:refreshContainer("trunk:" .. plate, Inventory:buildList(snapshot), title)
    end
end)

RegisterNetEvent("raven_trunk:closed", function(reason)
    if openPlate then
        finish()
        Inventory:close()
    end
    if reason then
        ESX.ShowNotification(reason, "error")
    end
end)

AddEventHandler("raven_inventory:containerAction", function(cid, act, kind, name, amount)
    if openPlate and cid == "trunk:" .. openPlate then
        TriggerServerEvent("raven_trunk:action", act, kind, name, amount)
    end
end)

AddEventHandler("raven_inventory:containerClosed", function(cid)
    if openPlate and cid == "trunk:" .. openPlate then
        finish()
        TriggerServerEvent("raven_trunk:close")
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and openPlate then
        finish()
    end
end)
