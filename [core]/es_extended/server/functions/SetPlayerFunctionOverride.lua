---@param index string? name given to ESX.RegisterPlayerFunctionOverrides, nil applies every registered set again
return function(index)
    if index ~= nil and not Core.PlayerFunctionOverrides[index] then
        return ESX.Trace('error', ("No player function overrides registered as ^5%s^7"):format(tostring(index)), true)
    end

    Core.PlayerFunctionOverride = index
end
