---@param source number
---@param filter? string|string[]
return function(source, filter)
    return Core.FilterPlayer(ESX.Players[tonumber(source)], filter)
end
