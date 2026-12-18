---@return number
return function()
    local count = 0

    for _ in pairs(ESX.Players) do
        count = count + 1
    end

    return count
end
