---@param index string
---@param overrides table
---@return nil
return function(index, overrides)
    Core.PlayerFunctionOverrides[index] = overrides
end