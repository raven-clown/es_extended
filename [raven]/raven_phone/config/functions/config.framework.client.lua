local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ What tells the characters of this player apart, for what is kept on their own computer
function Config.FrameworkIdentifier()
    return ESX.GetPlayerData().identifier
end

--@ { name, grade } of the character. job is what a job event sent, when there is one
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ How many of an item the character carries. Only for a quick answer, the server looks for itself
function Config.FrameworkCount(name)
    for _, item in pairs(ESX.GetPlayerData().inventory or {}) do
        if item.name == name then
            return item.count or 0
        end
    end
    return 0
end
