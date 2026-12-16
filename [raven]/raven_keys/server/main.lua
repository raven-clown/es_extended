local ESX = exports.es_extended:getSharedObject()
local Rights = KeyRights
local L = Config.Locale
local BAG <const> = "raven_lock"
local REACH <const> = (tonumber(Config.Distance) or 8.0) + 2.0
local COOLDOWN <const> = math.max(0, (tonumber(Config.Cooldown) or 1200) - 200)

local granted = {}
local pressed = {}
local seq = 0

local function notify(src, text, kind)
    TriggerClientEvent("esx:showNotification", src, text, kind or "error")
end

local function identifierOf(who)
    if type(who) == "string" then
        return who
    end
    local id = math.tointeger(tonumber(who))
    local xPlayer = id and ESX.GetPlayerFromId(id, "identifier")
    return xPlayer and xPlayer.identifier or nil
end

local function garageKey(identifier, plate)
    if GetResourceState("raven_garage") ~= "started" then
        return nil
    end
    local ok, key = pcall(function()
        return exports.raven_garage:keyOf(identifier, plate)
    end)
    return ok and key or nil
end

local function issued(entity, plate)
    local ok, real = pcall(function()
        return exports.raven_garage:isIssued(entity, plate)
    end)
    return ok and real == true
end

local function allowed(src, identifier, entity, plate, now)
    if Rights.granted(granted, identifier, plate, now) then
        return true
    end
    local role, why = Rights.role(garageKey(identifier, plate), now)
    if role then
        if issued(entity, plate) then
            return true
        end
        why = "not_issued"
    end
    local ok, extra = pcall(Config.Hooks.CanUse, src, entity, plate)
    if ok and extra == true then
        return true
    end
    return false, why
end

local function isLocked(entity)
    local s = Entity(entity).state[BAG]
    if type(s) == "table" then
        return s.l == true
    end
    return GetVehicleDoorLockStatus(entity) >= 2
end

local function setLocked(entity, locked)
    seq = seq + 1
    Entity(entity).state:set(BAG, { l = locked, s = seq }, true)
    SetVehicleDoorsLocked(entity, locked and 2 or 1)
end

local function vehicle(entity)
    return type(entity) == "number" and entity ~= 0 and DoesEntityExist(entity) and GetEntityType(entity) == 2
end

RegisterNetEvent("raven_keys:toggle", function(list)
    local src = source
    if Rights.limited(pressed, src, GetGameTimer(), COOLDOWN) then
        return
    end
    local ids = Rights.candidates(list, Config.Candidates or 6)
    local ped = GetPlayerPed(src)
    if not ids or ped == 0 then
        return
    end
    local identifier = identifierOf(src)
    if not identifier then
        return
    end
    local from = GetEntityCoords(ped)
    local bucket = GetPlayerRoutingBucket(src)
    local now = os.time()
    local reason
    for i = 1, #ids do
        local entity = NetworkGetEntityFromNetworkId(ids[i])
        if vehicle(entity) and GetEntityRoutingBucket(entity) == bucket and #(GetEntityCoords(entity) - from) <= REACH then
            local plate = Rights.plate(GetVehicleNumberPlateText(entity))
            if plate then
                local ok, why = allowed(src, identifier, entity, plate, now)
                if ok then
                    local locked = not isLocked(entity)
                    setLocked(entity, locked)
                    TriggerClientEvent("raven_keys:done", src, ids[i], locked)
                    return notify(src, (locked and L.locked or L.unlocked):format(plate), locked and "info" or "success")
                end
                if why ~= "not_owner" then
                    reason = reason or why
                end
            end
        end
    end
    notify(src, reason and L[reason] or L.none)
end)

AddEventHandler("playerDropped", function()
    pressed[source] = nil
end)

CreateThread(function()
    while true do
        Wait(300000)
        Rights.sweep(granted, os.time())
    end
end)

exports("giveKey", function(who, plate, seconds)
    local identifier = identifierOf(who)
    plate = Rights.plate(plate)
    if not identifier or not plate then
        return false
    end
    seconds = tonumber(seconds)
    Rights.grant(granted, identifier, plate, seconds and seconds > 0 and os.time() + math.floor(seconds) or nil)
    return true
end)

exports("removeKey", function(who, plate)
    local identifier = identifierOf(who)
    local clean = plate ~= nil and Rights.plate(plate) or nil
    if not identifier or (plate ~= nil and not clean) then
        return false
    end
    Rights.revoke(granted, identifier, clean)
    return true
end)

exports("hasKey", function(who, plate)
    local identifier = identifierOf(who)
    plate = Rights.plate(plate)
    if not identifier or not plate then
        return false
    end
    local now = os.time()
    return Rights.granted(granted, identifier, plate, now) or Rights.role(garageKey(identifier, plate), now) ~= nil
end)

exports("setLocked", function(entity, locked)
    if not vehicle(entity) then
        return false
    end
    setLocked(entity, locked == true)
    return true
end)

exports("isLocked", function(entity)
    return vehicle(entity) and isLocked(entity)
end)
