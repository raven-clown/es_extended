---@param group string
---@return number
return function(group)
    local count = 0

    for _, xPlayer in pairs(ESX.Players) do
        if xPlayer.group == group then
            count = count + 1
        end
    end

    return count
end
