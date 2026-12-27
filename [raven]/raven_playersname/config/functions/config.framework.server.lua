--@ Where the server finds a player's name, group and job. Change this file to use another framework

--@ { name, group, job, grade }, nil while the player has no character
---@param playerId integer the server id of the player
---@return table|nil { name, group, job, grade }, nil without a character
function Config.FrameworkPerson(playerId)
    if GetResourceState("raven_core") ~= "started" then
        return nil
    end
    local fields = exports.raven_core:getFields(playerId, { "name", "group", "job" })
    if not fields then
        return nil
    end
    return {
        name = fields.name,
        group = fields.group,
        job = fields.job and fields.job.name,
        grade = fields.job and tonumber(fields.job.grade) or 0,
    }
end
