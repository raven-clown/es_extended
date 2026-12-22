--@ A key the player can rebind in the game settings
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end
