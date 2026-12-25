PoliceCuffsClient = {}

--@ What handcuffs do to the own player, and what both do while they go on. The server knows who wears them

local Cuffs, Me, Wire = PoliceCuffsClient, PoliceMe, PoliceWire

local rule <const> = Me.book.settings.cuffs
local UNARMED <const> = joaat("WEAPON_UNARMED")
--@ ms between two looks at whether they still stand the way they should
local POSE_MS <const> = 500

local on = false
local held = nil
--@ { [resource] = true } what was closed, so only that is opened again
local closed = {}

---@return boolean
function Cuffs.is()
    return on
end

local function block(resource, value)
    if value and GetResourceState(resource) ~= "started" or not value and not closed[resource] then
        return
    end
    closed[resource] = value or nil
    pcall(function()
        exports[resource]:block(value)
    end)
end

local function walked()
    if GetResourceState("raven_hold") ~= "started" then
        return false
    end
    local ok, carried = pcall(function()
        return exports.raven_hold:isCarried()
    end)
    return ok and carried == true
end

local function load(dict)
    RequestAnimDict(dict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > limit then
            return false
        end
        Wait(10)
    end
    return true
end

local function pose()
    local ped, anim = PlayerPedId(), rule.idle
    if GetSelectedPedWeapon(ped) ~= UNARMED then
        SetCurrentPedWeapon(ped, UNARMED, true)
    end
    SetEnableHandcuffs(ped, true)
    if anim and anim.dict and not held and not IsEntityDead(ped) and not IsPedRagdoll(ped) and not IsEntityPlayingAnim(ped, anim.dict, anim.clip, 3) and not walked() and load(anim.dict) and on then
        TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, -1, anim.flag, 0.0, false, false, false)
        RemoveAnimDict(anim.dict)
    end
end

--@ Both loops only run while there are handcuffs
local function wear()
    CreateThread(function()
        while on do
            pose()
            Wait(POSE_MS)
        end
    end)
    CreateThread(function()
        local player = PlayerId()
        while on do
            for _, control in ipairs(rule.controls) do
                DisableControlAction(0, control, true)
            end
            DisablePlayerFiring(player, true)
            Wait(0)
        end
    end)
end

local function free()
    local ped, anim = PlayerPedId(), rule.idle
    SetEnableHandcuffs(ped, false)
    if anim and anim.dict then
        StopAnimTask(ped, anim.dict, anim.clip, 3.0)
    end
end

--@ Whether they keep a resource closed right now
---@return boolean
function Cuffs.closes(resource)
    return closed[resource] == true
end

---@param value boolean what the server says, false when the character is gone
function Cuffs.set(value)
    if value == on then
        return
    end
    on = value
    for _, resource in ipairs(rule.block) do
        block(resource, on)
    end
    if on then
        wear()
    else
        free()
    end
    TriggerEvent("raven_police:state", on)
    RavenHooks.run("OnCuffed", on)
end

RegisterNetEvent("raven_police:cuffs", function(value)
    Cuffs.set(value == true)
end)

--@ Somebody puts them on or takes them off. false: it did not happen
RegisterNetEvent("raven_police:held", function(code, ms, officerId)
    if held then
        held.stop(true)
        held = nil
    end
    if not code or Wire.DO[code] ~= "cuff" then
        return
    end
    local officer, wait = GetPlayerFromServerId(officerId or 0), math.min(400, ms)
    local mine = { on = true, stop = function() end }
    held = mine
    Wait(wait)
    if held ~= mine then
        return
    end
    if officer ~= -1 then
        SetEntityHeading(PlayerPedId(), GetEntityHeading(GetPlayerPed(officer)))
    end
    if rule.suspect then
        held = RavenAct.start({ anim = rule.suspect }, ms - wait)
        mine = held
    end
    SetTimeout(ms - wait, function()
        if held == mine then
            held = nil
        end
    end)
end)

--@ The rear seats first, the one next to the driver last, and only with Config.Seats.front
local function seat(vehicle)
    local most = GetVehicleModelNumberOfSeats(GetEntityModel(vehicle)) - 2
    for index = 1, most do
        if IsVehicleSeatFree(vehicle, index) then
            return index
        end
    end
    return Me.book.settings.seats.front and most >= 0 and IsVehicleSeatFree(vehicle, 0) and 0 or nil
end

RegisterNetEvent("raven_police:seat", function(netId, inside)
    local vehicle = NetworkDoesNetworkIdExist(netId) and NetworkGetEntityFromNetworkId(netId) or 0
    if vehicle == 0 or not DoesEntityExist(vehicle) then
        return
    end
    local ped = PlayerPedId()
    if not inside then
        --@ 16 gets out at once and leaves the door closed
        TaskLeaveVehicle(ped, vehicle, 16)
        return
    end
    local index = seat(vehicle)
    if index then
        ClearPedTasksImmediately(ped)
        TaskWarpPedIntoVehicle(ped, vehicle, index)
    end
end)

--@ One that starts later has to stay closed too
AddEventHandler("onClientResourceStart", function(name)
    if on then
        for _, resource in ipairs(rule.block) do
            if resource == name then
                block(name, true)
            end
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    closed[name] = nil
    if name == GetCurrentResourceName() and on then
        on = false
        free()
        for resource in pairs(closed) do
            pcall(function()
                exports[resource]:block(false)
            end)
        end
    end
end)

return Cuffs
