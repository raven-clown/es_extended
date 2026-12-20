local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character, as raven_vault reads it
function Config.FrameworkJob()
    return ESX.GetPlayerData().job
end

function Config.FrameworkNotify(text, kind)
    ESX.ShowNotification(text, kind)
end
