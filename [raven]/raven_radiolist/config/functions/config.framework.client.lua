local ESX = exports.raven_core:getSharedObject()

--@ { group, job, jobLabel, grade, onDuty } of this player, nil while there is no character. Only decides which buttons the radio
--@ shows, the server asks its own data
---@return table|nil { group, job, jobLabel, grade, onDuty }, nil without a character
function Config.FrameworkMe()
    if not ESX.IsPlayerLoaded() then
        return nil
    end
    local data = ESX.GetPlayerData()
    local job = data.job
    return {
        group = data.group,
        job = job and job.name,
        jobLabel = job and job.label,
        grade = job and tonumber(job.grade) or 0,
        onDuty = not job or job.onDuty ~= false,
    }
end

---@param name string the name of the item
---@return boolean
function Config.FrameworkHasItem(name)
    return (tonumber(ESX.SearchInventory(name, true)) or 0) > 0
end
