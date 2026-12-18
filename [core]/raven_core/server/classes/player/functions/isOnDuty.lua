---@param self table
---@return boolean
return function(self)
    return self.job.onDuty ~= false
end
