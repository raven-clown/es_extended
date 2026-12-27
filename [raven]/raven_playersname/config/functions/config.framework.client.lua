--@ Where the client finds a player's name, group and job. raven_core keeps them in the state of every player, so nothing is
--@ asked over the network. Change this file to use another framework

--@ { name, group, job, grade } of a player by their number on the server, nil while they have no character
---@param serverId integer the server id of the player
---@return table|nil { name, group, job, grade }, nil without a character
function Config.FrameworkPerson(serverId)
    local state = Player(serverId).state
    local job = state.job
    if not state.group and not job then
        return nil
    end
    return {
        name = state.name,
        group = state.group,
        job = type(job) == "table" and job.name or nil,
        grade = type(job) == "table" and tonumber(job.grade) or 0,
    }
end
