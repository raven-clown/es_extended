local Inventory = Config.Inventory
local L = Config.Locale

local openPlate = nil
local openVehicle = 0

local notice = RavenNotice.new(L)
local block = RavenStorageRules.block(RavenStorageRules.rules(Config.Rules))
local specialBlocks = {}
for i, entry in ipairs(Config.SpecialRules or {}) do
    specialBlocks[i] = RavenStorageRules.block(RavenStorageRules.rules(entry.rules))
end

--@ Why a hook of config.functions.client.lua said no
local function refused(why)
    if why then
        Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
    end
end

RegisterNetEvent("raven_trunk:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function titled(plate, count)
    local text = L.title:format(plate)
    return count and (text .. "  " .. count) or text
end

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
    local vehicles = GetGamePool("CVehicle")
    for i = 1, #vehicles do
        local vehicle = vehicles[i]
        --@ The boot is only worked out for vehicles close by
        if #(pos - GetEntityCoords(vehicle)) <= 8.0 then
            local d = #(pos - bootPosition(vehicle))
            if d <= bestDist and not (Config.Vehicle and Config.Vehicle.needBoot and not GetIsDoorValid(vehicle, 5)) then
                best, bestDist = vehicle, d
            end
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
    RavenHooks.run("Closed", openVehicle, openPlate)
    openPlate, openVehicle = nil, 0
end

Config.FrameworkKey(Config.Open.command, L.open, Config.Open.key, function()
    if openPlate or Inventory.isOpen() or IsPauseMenuActive() then
        return
    end

    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) or (IsEntityDead(ped) and not Config.UseWhileDead) then
        return
    end

    local vehicle = trunkBehind(ped)
    if not vehicle or not NetworkGetEntityIsNetworked(vehicle) then
        return Config.Hooks.Notify(L.no_vehicle, "error", "no_vehicle")
    end

    local ok, why = RavenHooks.allow("CanOpen", vehicle, TrunkRules.plate(GetVehicleNumberPlateText(vehicle)))
    if not ok then
        return refused(why)
    end

    TriggerServerEvent("raven_trunk:open", VehToNet(vehicle))
end)

RegisterNetEvent("raven_trunk:opened", function(plate, snapshot, count, netId, special, slots)
    local vehicle = netId and NetworkDoesEntityExistWithNetworkId(netId) and NetToVeh(netId) or 0

    local ok = Inventory.open({
        id = "trunk:" .. plate,
        store = snapshot,
        block = special and specialBlocks[special] or block,
        title = titled(plate, count),
        label = L.label,
        icon = "mdi:car-back",
        slots = slots,
    })

    if not ok then
        return TriggerServerEvent("raven_trunk:close")
    end

    openPlate, openVehicle = plate, vehicle
    setDoor(vehicle, true)
    RavenHooks.run("Opened", vehicle, plate)
end)

RegisterNetEvent("raven_trunk:update", function(plate, snapshot, count)
    if openPlate == plate then
        Inventory.update("trunk:" .. plate, snapshot, titled(plate, count))
    end
end)

RegisterNetEvent("raven_trunk:closed", function(reason)
    if openPlate then
        finish()
        Inventory.close()
    end
    if reason then
        Config.Hooks.Notify(notice.read(reason))
    end
end)

AddEventHandler(Inventory.events.action, function(cid, act, kind, name, amount)
    if openPlate and cid == "trunk:" .. openPlate then
        local ok, why = RavenHooks.allow("WillMove", act, kind, name, amount, openPlate)
        if not ok then
            return refused(why)
        end
        TriggerServerEvent("raven_trunk:action", act, kind, name, amount)
    end
end)

AddEventHandler(Inventory.events.closed, function(cid)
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
