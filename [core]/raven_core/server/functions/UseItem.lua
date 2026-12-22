---@param source number
---@param item string
---@param ... any
---@return nil
return function(source, item, ...)
    if not ESX.Items[item] then
        return Console.warning("items", "%s (id %s) used %s, which is not in the items table", GetPlayerName(source), source, tostring(item))
    end

    local itemCallback = Core.UsableItemsCallbacks[item]
    if not itemCallback then
        return
    end

    local success, result = pcall(itemCallback, source, item, ...)

    if not success then
        Console.error("items", "using %s failed for %s (id %s): %s", item, GetPlayerName(source), source, tostring(result))
    end
end
