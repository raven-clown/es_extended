---@param playerId number|string
---@param identifierType? string defaults to Config.Identifier
---@return string? identifier without the type prefix
return function(playerId, identifierType)
    if GetConvarInt("sv_fxdkMode", 0) == 1 then
        return "ESX-DEBUG-LICENCE"
    end

    identifierType = identifierType or Config.Identifier
    local identifier = GetPlayerIdentifierByType(tostring(playerId), identifierType)

    if not identifier then
        return nil
    end

    return identifier:sub(#identifierType + 2)
end
