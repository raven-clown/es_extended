---@param playerId number|string
---@return string? discordId
return function(playerId)
    return ESX.GetIdentifier(playerId, "discord")
end
