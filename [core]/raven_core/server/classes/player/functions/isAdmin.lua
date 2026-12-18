---@param self table
---@return boolean
return function(self)
    return Core.IsPlayerAdmin(self.source)
end
