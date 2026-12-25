PolicePeopleClient = {}

--@ Who and what stands close, only to ask the server for it. It measures again

local People = PolicePeopleClient

---@param serverId integer
---@return boolean
function People.cuffed(serverId)
    return Player(serverId).state.cuffed == true
end

---@param meters number
---@param fits nil|fun(serverId: integer, ped: integer): boolean
---@return integer|nil serverId
function People.nearest(meters, fits)
    local own, me = GetEntityCoords(PlayerPedId()), PlayerId()
    local best, least = nil, meters
    for _, player in ipairs(GetActivePlayers()) do
        local ped = player ~= me and GetPlayerPed(player) or 0
        if ped ~= 0 then
            local gap, id = #(GetEntityCoords(ped) - own), GetPlayerServerId(player)
            if gap <= least and (not fits or fits(id, ped)) then
                best, least = id, gap
            end
        end
    end
    return best
end

---@return boolean
function People.walks(ped)
    return not IsPedInAnyVehicle(ped, false)
end

--@ The vehicle that is closest, never the one the player sits in
---@return integer|nil netId, integer|nil entity
function People.vehicle(meters)
    local ped = PlayerPedId()
    local own, inside = GetEntityCoords(ped), GetVehiclePedIsIn(ped, false)
    local best, least = nil, meters
    for _, vehicle in ipairs(GetGamePool("CVehicle")) do
        if vehicle ~= inside and NetworkGetEntityIsNetworked(vehicle) then
            local gap = #(GetEntityCoords(vehicle) - own)
            if gap <= least then
                best, least = vehicle, gap
            end
        end
    end
    if best then
        return NetworkGetNetworkIdFromEntity(best), best
    end
end

--@ The street of a place, only the client knows it
---@return string
function People.street(x, y, z)
    local hash = GetStreetNameAtCoord(x + 0.0, y + 0.0, (z or 30.0) + 0.0)
    local name = hash and hash ~= 0 and GetStreetNameFromHashKey(hash) or ""
    return name ~= "" and name or GetLabelText(GetNameOfZone(x + 0.0, y + 0.0, 30.0))
end

return People
