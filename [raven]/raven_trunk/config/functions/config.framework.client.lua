local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkNotify(text, kind)
    ESX.ShowNotification(text, kind)
end

--@ A key the player can rebind in the game settings
function Config.FrameworkKey(command, label, key, onPress)
    ESX.RegisterInput(command, label, "keyboard", key, onPress)
end
