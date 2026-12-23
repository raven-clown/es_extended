Look = {}

--@ Where a player is right now, read by the server itself. A player on several squads is read once

local FRESH_MS <const> = 150

local seen = {}

local function read(playerId, ped)
    local coords = GetEntityCoords(ped)
    --@ A ped that is not placed in the world yet, or has no place that is a number
    if coords.x == 0.0 and coords.y == 0.0 or coords.x ~= coords.x or coords.y ~= coords.y or coords.z ~= coords.z then
        return nil
    end
    local vehicle = GetVehiclePedIsIn(ped, false)
    local driving = vehicle ~= 0 and DoesEntityExist(vehicle)
    local heading = GetEntityHeading(driving and vehicle or ped) % 360
    return {
        x = coords.x, y = coords.y, z = coords.z,
        heading = heading == heading and heading or 0.0,
        kind = SquadWire.kind(driving and GetVehicleType(vehicle) or "default"),
        dead = RavenHooks.ask("Dead", false, playerId, ped) == true,
    }
end

---@return table? record, integer ped
function Look.at(playerId, now)
    local known = seen[playerId]
    if known and now - known.at < FRESH_MS then
        return known.record, known.ped
    end
    local ped = GetPlayerPed(playerId)
    local record = ped ~= 0 and DoesEntityExist(ped) and read(playerId, ped) or nil
    seen[playerId] = { at = now, record = record, ped = ped }
    return record, ped
end

--@ 0 for everyone when squads reach over dimensions
function Look.dimension(playerId)
    return Config.SameDimension and GetPlayerRoutingBucket(playerId) or 0
end

function Look.forget(playerId)
    seen[playerId] = nil
end
