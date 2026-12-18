---@param self table
---@param onDuty boolean
---@return boolean changed false when the job has no duty system or the state is already set
return function(self, onDuty)
    onDuty = onDuty == true

    if not Core.HasDuty(self.job.name) or (self.job.onDuty ~= false) == onDuty then
        return false
    end

    self.setJob(self.job.name, self.job.grade, onDuty)

    return true
end
