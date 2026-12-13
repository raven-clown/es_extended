---@param source number
---@param filter? string|string[]
---@param event? string event the calling resource is handling, for the item ledger
---@param by? number player who triggered that event
return function(source, filter, event, by)
    if event then
        local res = GetInvokingResource()
        if res then
            Core.SetLedgerContext(res, { event = event, by = by })
        end
    end
    return Core.FilterPlayer(ESX.Players[tonumber(source)], filter)
end
