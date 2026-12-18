---@param discord string
---@param filter? string|string[]
return function(discord, filter)
    return Core.FilterPlayer(Core.playersByDiscord[discord], filter)
end
