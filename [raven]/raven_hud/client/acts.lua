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
            return yes(IsEntityAVehicle(entity)) and entity or nil
        end
        Wait(100)
    until GetGameTimer() > till
end

--@ Hands over what a state became. While its vehicle is not there yet only the last value waits
---@param read fun(value: any): any never nil
---@param apply fun(bag: string, vehicle: integer|nil, value: any)
local function follow(key, read, apply)
    local wanted = {}
    AddStateBagChangeHandler(key, nil, function(bag, _, value)
        local alone = wanted[bag] == nil
        wanted[bag] = read(value)
        if alone then
            CreateThread(function()
                local vehicle = entityOf(bag)
                local last = wanted[bag]
                wanted[bag] = nil
                apply(bag, vehicle, last)
            end)
        end
    end)
end

local function maskOf(value)
    return math.type(value) == "integer" and value & 15 or 0
end

local feature <const> = Page.features.panel

if feature and feature.windows then
    --@ What this game did to a vehicle, by the name of its state
    local rolled = {}
    --@ The same value again is a vehicle that came back into sight, with its windows up
    follow("hudWindows", maskOf, function(bag, vehicle, mask)
        local before = rolled[bag] or 0
        rolled[bag] = vehicle and mask ~= 0 and mask or nil
        for index = 0, vehicle and 3 or -1 do
            if Values.has(mask, index) then
                RollDownWindow(vehicle, index)
            elseif Values.has(before, index) then
                RollUpWindow(vehicle, index)
            end
        end
    end)
    --@ Windows that are down since before a restart
    for _, vehicle in ipairs(GetGamePool("CVehicle")) do
        local mask = yes(NetworkGetEntityIsNetworked(vehicle)) and maskOf(Entity(vehicle).state.hudWindows) or 0
        if mask ~= 0 then
            rolled[("entity:%d"):format(NetworkGetNetworkIdFromEntity(vehicle))] = mask
        end
    end
end

if feature and feature.hazard then
    follow("hudHazard", function(value)
        return value == true
    end, function(_, vehicle, on)
        if vehicle then
            SetVehicleIndicatorLights(vehicle, 0, on)
            SetVehicleIndicatorLights(vehicle, 1, on)
        end
    end)
end
