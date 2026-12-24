local Rights = KeyRights
local L = Config.Locale
local log = Config.FrameworkLog or function() end
local BAG <const> = "raven_lock"
local REACH <const> = (tonumber(Config.Distance) or 8.0) + 2.0
local COOLDOWN <const> = math.max(0, (tonumber(Config.Cooldown) or 1200) - 200)

local granted = {}
local pressed = {}
local seq = 0

local function notify(src, key, kind, ...)
    Config.FrameworkNotify(src, key, kind or "error", ...)
end

local function identifierOf(who)
    if type(who) == "string" then
        return who
    end
    local id = math.tointeger(tonumber(who))
    return id and Config.FrameworkIdentifier(id) or nil
end

---@return boolean ok, string|nil why the reason when not, else what let them: "owner", "renter", "holder", "given" or "hook"
local function allowed(src, identifier, entity, plate, now)
    if Rights.granted(granted, identifier, plate, now) then
        return true, "given"
    end
    local role, why = Rights.role(Garage.key(identifier, plate), now)
    if role then
        if Garage.fits(entity, plate, src) then
            return true, role
        end
        why = "not_issued"
    end
    if RavenHooks.ask("CanUse", false, src, entity, plate) == true then
        return true, "hook"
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
    --@ 4 also keeps the people inside from getting out
    SetVehicleDoorsLocked(entity, locked and (Config.KeepInside and 4 or 2) or 1)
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
                if ok and vehicle(entity) then
                    local locked = not isLocked(entity)
                    local may, refusal = RavenHooks.allow("WillToggle", src, entity, plate, locked)
                    if not may or not vehicle(entity) then
                        return refusal and notify(src, refusal)
                    end
                    setLocked(entity, locked)
                    RavenHooks.run("OnToggled", src, entity, plate, locked)
                    log(why == "owner" and "Own key used" or "Key used", ("%s %s (%s)"):format(locked and "locked" or "unlocked", plate, why), src, plate)
                    TriggerClientEvent("raven_keys:done", src, ids[i], locked)
                    return notify(src, locked and "locked" or "unlocked", locked and "info" or "success", plate)
                end
                if why ~= "not_owner" then
                    reason = reason or why
                end
            end
        end
    end
    notify(src, reason and L[reason] and reason or "none")
end)

AddEventHandler("playerDropped", function()
    pressed[source] = nil
end)

CreateThread(function()
    while true do
        Wait(300000)
        Rights.sweep(granted, os.time())
        Garage.sweep()
    end
end)

exports("giveKey", function(who, plate, seconds)
    local identifier = identifierOf(who)
    plate = Rights.plate(plate)
    if not identifier or not plate then
        return false
    end
    seconds = tonumber(seconds)
    local limit = seconds and seconds > 0 and math.floor(seconds) or nil
    Rights.grant(granted, identifier, plate, limit and os.time() + limit or nil)
    log("Key given", ("%s got a key for %s%s from %s"):format(identifier, plate, limit and (" for %ds"):format(limit) or "", GetInvokingResource() or "?"), nil, plate, identifier)
    return true
end)

exports("removeKey", function(who, plate)
    local identifier = identifierOf(who)
    local clean = plate ~= nil and Rights.plate(plate) or nil
    if not identifier or (plate ~= nil and not clean) then
        return false
    end
    Rights.revoke(granted, identifier, clean)
    log("Key taken", ("%s lost %s to %s"):format(identifier, clean and "the key for " .. clean or "every given key", GetInvokingResource() or "?"), nil, clean, identifier)
    return true
end)

exports("hasKey", function(who, plate)
    local identifier = identifierOf(who)
    plate = Rights.plate(plate)
    if not identifier or not plate then
        return false
    end
    local now = os.time()
    return Rights.granted(granted, identifier, plate, now) or Rights.role(Garage.key(identifier, plate), now) ~= nil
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
