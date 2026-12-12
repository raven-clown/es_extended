---@param eventName string
---@param playerIds number|number[] one player or a list, the payload is packed once for the whole list
---@param ... any
return function(eventName, playerIds, ...)
    if type(playerIds) == "number" then
        return TriggerClientEvent(eventName, playerIds, ...)
    end

    local payload = msgpack.pack_args(...)
    local length = #payload

    for i = 1, #playerIds do
        TriggerClientEventInternal(eventName, playerIds[i], payload, length)
    end
end
