local ESX = exports.raven_core:getSharedObject()

--@ Where the server finds a player's name, group and job. Change this file to use another framework

--@ { name, group, job, jobLabel, grade, onDuty }, nil while the player has no character
---@param playerId integer the server id of the player
---@return table|nil { name, group, job, jobLabel, grade, onDuty }, nil without a character. jobLabel stands on a room of that job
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
        jobLabel = job and job.label,
        grade = job and tonumber(job.grade) or 0,
        onDuty = not job or job.onDuty ~= false,
    }
end

---@param playerId integer the server id of the player
---@param name string the name of the item
---@return boolean
function Config.FrameworkHasItem(playerId, name)
    return (tonumber(exports.raven_core:getItemCount(playerId, name)) or 0) > 0
end

--@ run(playerId) when a player uses the item
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor integer|string|nil who did it: a server id, an identifier or nil for a script
function Config.FrameworkLog(title, message, actor)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "radio:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
            })
        end)
        if ok then
            return
        end
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor)
end
