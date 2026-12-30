--@ Scripts that are used when they run. false never asks one, and nothing breaks without them

Config.Extensions = {
    raven_minigames = true,
    raven_alljob = true,
    raven_gangsystem = true,
    raven_logs = true,
    raven_notify = true,
}

---@return boolean true when the script runs and is not turned off above
function Config.Uses(name)
    return Config.Extensions[name] ~= false and GetResourceState(name) == "started"
end
