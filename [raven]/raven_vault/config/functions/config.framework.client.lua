local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character, as raven_vault reads it. job is what a job event sent, when there is one
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

function Config.FrameworkNotify(text, kind)
    ESX.ShowNotification(text, kind)
end
