local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character. job is what an event sent, when there is one
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

function Config.FrameworkItemLabel(name)
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end

--@ Asks the server and calls answer with what it sent back. The server side is Config.FrameworkAnswer
function Config.FrameworkAsk(name, answer, ...)
    ESX.TriggerServerCallback(name, answer, ...)
end

--@ A key the player can rebind in the game settings
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end
