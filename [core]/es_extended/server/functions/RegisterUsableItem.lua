---@param item string
---@param cb function
---@return nil
return function(item, cb)
    Core.UsableItemsCallbacks[item] = cb
end