---@param queries { query: string, values?: table }[] all of them succeed or none is applied
---@return boolean success
return function(queries)
    if type(queries) ~= "table" or #queries == 0 then
        return false
    end

    local ok, result = pcall(MySQL.transaction.await, queries)

    return ok and result == true
end
