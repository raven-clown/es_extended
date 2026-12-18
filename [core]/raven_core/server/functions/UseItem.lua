---@param source number
---@param item string
---@param ... any
---@return nil
return function(source, item, ...)
    if not ESX.Items[item] then
        return ESX.Trace('error', ('Item ^5"%s"^7 was used but does not exist!'):format(item), true)
    end

    local itemCallback = Core.UsableItemsCallbacks[item]
    if not itemCallback then
        return
    end

    local success, result = pcall(itemCallback, source, item, ...)

    if not success then
        ESX.Trace('error', result or ('An error occured when using item ^5"%s"^7! This was not caused by ESX.'):format(item), true)
    end
end
