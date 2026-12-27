--@ What the client reads from the framework. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

---@return boolean a character is loaded
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded() == true
end

--@ The job of the character. raw is what a job event sent, when there is one
---@param raw table|nil the job a job event sent
---@return table { name, label, duty }
function Config.FrameworkJob(raw)
    local job = raw or (ESX.GetPlayerData() or {}).job or {}
    return { name = job.name, label = job.label or job.name, duty = job.onDuty ~= false }
end
