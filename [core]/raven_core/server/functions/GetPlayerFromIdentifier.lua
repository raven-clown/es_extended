---@param identifier string
---@param filter? string|string[]
return function(identifier, filter)
    return Core.FilterPlayer(Core.playersByIdentifier[identifier], filter)
end
