PolicePeople = {}

--@ What the server itself sees of players and vehicles

local People = PolicePeople

---@return integer|nil ped nil while the server has none for this player
function People.ped(playerId)
    local ped = playerId and GetPlayerPed(playerId) or 0
    return ped ~= 0 and ped or nil
end

---@return table|nil side { ped, at, dead, cuffed, vehicle = entity or nil, bucket }, nil for who is not here
function People.look(playerId)
    local ped = People.ped(playerId)
    if not ped or not Config.FrameworkPlayer(playerId) then
        return nil
    end
    local vehicle = GetVehiclePedIsIn(ped, false)
    return {
        ped = ped, at = GetEntityCoords(ped), dead = RavenHooks.blocks("IsDead", playerId), cuffed = PoliceCuffs.is(playerId), vehicle = vehicle ~= 0 and vehicle or nil,
        bucket = GetPlayerRoutingBucket(playerId),
    }
end

---@param netId any
---@param me table a side of People.look
---@return table|nil car { entity, plate, gap, bucket, locked, speed, driver, taken }
function People.car(netId, me)
    local entity = math.tointeger(netId) and netId > 0 and NetworkGetEntityFromNetworkId(netId) or 0
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return nil
    end
    return People.carOf(entity, me)
end

--@ Seats of a vehicle the server asks for, the driver is -1
local SEATS <const> = 15

function People.carOf(entity, me)
    local taken = false
    for seat = -1, SEATS do
        local ped = GetPedInVehicleSeat(entity, seat)
        taken = taken or ped ~= nil and ped ~= 0
    end
    local driver = GetPedInVehicleSeat(entity, -1)
    return {
        entity = entity, plate = (GetVehicleNumberPlateText(entity) or ""):gsub("^%s+", ""):gsub("%s+$", "") .. "", gap = #(GetEntityCoords(entity) - me.at), bucket = GetEntityRoutingBucket(entity),
        locked = RavenHooks.blocks("IsLocked", entity), speed = GetEntitySpeed(entity), driver = driver ~= nil and driver ~= 0, taken = taken,
    }
end

--@ Everybody close to a place, for what rarely happens: it looks at every player once
---@param me table a side of People.look
---@return integer[] playerIds
function People.around(me, meters)
    local out = {}
    for _, playerId in ipairs(GetPlayers()) do
        local id = tonumber(playerId)
        local ped = People.ped(id)
        if ped and #(GetEntityCoords(ped) - me.at) <= meters and GetPlayerRoutingBucket(id) == me.bucket then
            out[#out + 1] = id
        end
    end
    return out
end

--@ Reports somebody who asks for something from far away. The menu only offers what is close
---@param gap number
function People.far(playerId, gap, what)
    local most = PoliceOfficers.book.settings.report
    if most > 0 and gap > most then
        Config.FrameworkFlag(playerId, ("asked for %s from %d m away"):format(what, math.floor(gap)))
        return true
    end
    return false
end

return People
