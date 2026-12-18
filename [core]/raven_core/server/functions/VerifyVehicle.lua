local function normalizePlate(plate)
    return (tostring(plate or ""):upper():gsub("%s+", ""))
end

---@param netId number network id sent by the client
---@param plate? string plate the vehicle must carry
---@param model? number|string model the vehicle must be, as stored in the database
---@param playerId? number when given the vehicle must be within 30 m of this player
---@return boolean ok
---@return number|string entityOrReason entity handle on success, 'entity' | 'model' | 'plate' | 'distance' on failure
return function(netId, plate, model, playerId)
    local entity = type(netId) == "number" and NetworkGetEntityFromNetworkId(netId) or 0

    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return false, "entity"
    end

    if model ~= nil then
        model = type(model) == "string" and joaat(model) or math.tointeger(model)

        if not model or (GetEntityModel(entity) & 0xFFFFFFFF) ~= (model & 0xFFFFFFFF) then
            return false, "model"
        end
    end

    if plate ~= nil and normalizePlate(GetVehicleNumberPlateText(entity)) ~= normalizePlate(plate) then
        return false, "plate"
    end

    if playerId then
        local ped = GetPlayerPed(playerId)

        if ped == 0 or #(GetEntityCoords(ped) - GetEntityCoords(entity)) > 30.0 then
            return false, "distance"
        end
    end

    return true, entity
end
