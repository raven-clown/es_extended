local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character, as raven_vault reads it. job is what a job event sent, when there is one
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ The label of an item, or the name when it is not an item
function Config.FrameworkItemLabel(name)
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end
