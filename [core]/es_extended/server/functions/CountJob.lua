---@param jobName string
---@param onDutyOnly? boolean
---@return number
return function(jobName, onDutyOnly)
    if not onDutyOnly then
        return Core.JobsPlayerCount[jobName] or 0
    end

    local count = 0

    for _, xPlayer in pairs(Core.playersByJob[jobName] or {}) do
        if xPlayer.job.onDuty ~= false then
            count = count + 1
        end
    end

    return count
end
