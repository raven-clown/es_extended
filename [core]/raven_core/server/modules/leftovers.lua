local entities <const> = Config.AntiCheat and Config.AntiCheat.Entities or {}

if entities.Enabled == false or entities.CleanUp ~= true then
    return
end

local LAST_SEAT <const> = 14
local VEHICLE <const> = 2

--@ [entity] = player id. waiting got through the rules and is not in the world yet, doomed goes as soon as it is there
local waiting, owned, doomed = {}, {}, {}

Core.Leftovers = {}

---Called for every entity that is about to be created, a handle can be used again
---@param entity number
function Core.Leftovers.forget(entity)
    waiting[entity] = nil
    owned[entity] = nil
    doomed[entity] = nil
end

---The client script of a player creates this without a permission of the server
---@param entity number
---@param playerId number
function Core.Leftovers.expect(entity, playerId)
    waiting[entity] = playerId
end

AddEventHandler("entityCreated", function(entity)
    if doomed[entity] then
        doomed[entity] = nil
        if DoesEntityExist(entity) then
            DeleteEntity(entity)
        end
        return
    end

    owned[entity] = waiting[entity]
    waiting[entity] = nil
end)

AddEventHandler("entityRemoved", Core.Leftovers.forget)

local function carriesOthers(vehicle, own)
    for seat = -1, LAST_SEAT do
        local ped = GetPedInVehicleSeat(vehicle, seat)

        if ped and ped ~= 0 and ped ~= own and IsPedAPlayer(ped) then
            return true
        end
    end

    return false
end

---Deletes what the player created, except vehicles somebody else sits in
---@param playerId number
---@param ped? number their ped, for when they are gone already
---@return integer deleted with those that are on their way into the world
function Core.Leftovers.clear(playerId, ped)
    playerId = tonumber(playerId)
    ped = ped or GetPlayerPed(playerId)

    local list = {}

    for entity, owner in pairs(owned) do
        if owner == playerId then
            list[#list + 1] = entity
        end
    end

    local deleted = 0

    for entity, owner in pairs(waiting) do
        if owner == playerId then
            waiting[entity] = nil
            doomed[entity] = true
            deleted = deleted + 1
        end
    end

    for i = 1, #list do
        local entity = list[i]

        if not DoesEntityExist(entity) then
            owned[entity] = nil
        elseif GetEntityType(entity) ~= VEHICLE or not carriesOthers(entity, ped) then
            owned[entity] = nil
            DeleteEntity(entity)
            deleted = deleted + 1
        end
    end

    return deleted
end
