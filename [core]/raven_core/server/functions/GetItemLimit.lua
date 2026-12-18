---@param name string
---@return integer? limit nil when the item has no limit or does not exist
return function(name)
    local item = ESX.Items[name]
    local limit = item and item.limit

    if type(limit) ~= "number" or limit ~= limit or limit < 0 then
        return nil
    end

    return math.floor(limit)
end
