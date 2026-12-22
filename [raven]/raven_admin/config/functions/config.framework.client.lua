local ESX = exports.raven_core:getSharedObject()

--@ Asks the server and calls answer with what it sent back. The server side is Config.FrameworkAnswer
function Config.FrameworkAsk(name, answer, ...)
    ESX.TriggerServerCallback(name, answer, ...)
end

--@ A key the player can rebind in the game settings
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end
