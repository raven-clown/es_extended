local ESX = exports.raven_core:getSharedObject()

--@ Where the server finds a player's name, group and job. Change this file to use another framework

--@ { name, group, job, grade, onDuty }, nil while the player has no character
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

---@return boolean
function Config.FrameworkHasItem(playerId, name)
    return (tonumber(exports.raven_core:getItemCount(playerId, name)) or 0) > 0
end

--@ run(playerId) when a player uses the item
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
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
