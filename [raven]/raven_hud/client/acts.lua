--@ What the server agreed to. Doors are done by the game that has the vehicle, seats and the engine by the game of who asked, windows and
--@ hazard lights by everybody, because the game does not tell the others about them

local Page, Strap, Car = HudPage, HudStrap, HudCar
local yes <const>, Values <const>, ACTION <const> = Page.yes, HudValues, HudRights.ACTION

local HOOD <const>, TRUNK <const> = 4, 5
--@ Stays on the seat instead of sliding over to the driver
local STAY <const> = 184
--@ ms a vehicle can take to appear after what the server says about it
local PATIENCE <const> = 3000

local function toggleDoor(vehicle, door)
    if not yes(GetIsDoorValid(vehicle, door)) then
        return
    end
    if GetVehicleDoorAngleRatio(vehicle, door) > 0.1 then
        SetVehicleDoorShut(vehicle, door, false)
    else
        SetVehicleDoorOpen(vehicle, door, false, false)
    end
end

local function changeSeat(vehicle, seat)
    local ped = PlayerPedId()
    if GetVehiclePedIsIn(ped, false) ~= vehicle then
        return
    elseif seat > GetVehicleModelNumberOfSeats(GetEntityModel(vehicle)) - 2 then
        return Page.tell("no_seat")
    elseif not yes(IsVehicleSeatFree(vehicle, seat)) then
        return Page.tell("taken")
    end
    SetPedConfigFlag(ped, STAY, true)
    SetPedIntoVehicle(ped, vehicle, seat)
end

RegisterNetEvent("raven_hud:do", function(netId, action, index)
    if not yes(NetworkDoesNetworkIdExist(netId)) then
        return
    end
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if not yes(DoesEntityExist(vehicle)) then
        return
    end
    if action == ACTION.door then
        toggleDoor(vehicle, index)
    elseif action == ACTION.hood then
        toggleDoor(vehicle, HOOD)
    elseif action == ACTION.trunk then
        toggleDoor(vehicle, TRUNK)
    elseif action == ACTION.seat then
        changeSeat(vehicle, index)
    elseif action == ACTION.engine then
        RavenHooks.run("Engine", vehicle, not yes(GetIsVehicleEngineRunning(vehicle)))
    end
end)

--@ The vehicle behind a state, nil when it does not show up
local function entityOf(bag)
    local till = GetGameTimer() + PATIENCE
    repeat
        local entity = GetEntityFromStateBagName(bag)
        if entity ~= 0 and yes(DoesEntityExist(entity)) then
            return entity
        end
        Wait(100)
    until GetGameTimer() > till
end

local feature <const> = Page.features.panel

if feature and feature.windows then
    --@ What this game did to a vehicle, by the name of its state
    local rolled = {}
    AddStateBagChangeHandler("hudWindows", nil, function(bag, _, value)
        local mask = math.type(value) == "integer" and value & 15 or 0
        local before = rolled[bag] or 0
        --@ The same value again is a vehicle that came back into sight, with its windows up
        if mask == 0 and before == 0 then
            return
        end
        rolled[bag] = mask ~= 0 and mask or nil
        CreateThread(function()
            local vehicle = entityOf(bag)
            if not vehicle then
                rolled[bag] = nil
                return
            end
            for index = 0, 3 do
                local down = Values.has(mask, index)
                if down then
                    RollDownWindow(vehicle, index)
                elseif Values.has(before, index) then
                    RollUpWindow(vehicle, index)
                end
            end
        end)
    end)
end

if feature and feature.hazard then
    AddStateBagChangeHandler("hudHazard", nil, function(bag, _, value)
        CreateThread(function()
            local vehicle = entityOf(bag)
            if vehicle then
                SetVehicleIndicatorLights(vehicle, 0, value == true)
                SetVehicleIndicatorLights(vehicle, 1, value == true)
            end
        end)
    end)
end
