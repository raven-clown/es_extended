---@param playerId number|string
---@return string? license
return function(playerId)
    return ESX.GetIdentifier(playerId, "license")
end
