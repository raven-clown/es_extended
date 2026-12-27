--@ Where the server finds a player's name, group and job. Change this file to use another framework

--@ { name, group, job, grade, onDuty }, nil while the player has no character
---@param playerId integer the server id of the player
---@return table|nil { name, group, job, grade, onDuty }, nil without a character
function Config.FrameworkPerson(playerId)
    if GetResourceState("raven_core") ~= "started" then
        return nil
    end
    local fields = exports.raven_core:getFields(playerId, { "name", "group", "job", "dropping" })
    if not fields or fields.dropping then
        return nil
    end
    local job = fields.job
    return {
        name = fields.name,
        group = fields.group,
        job = job and job.name,
        grade = job and tonumber(job.grade) or 0,
        onDuty = not job or job.onDuty ~= false,
    }
end
