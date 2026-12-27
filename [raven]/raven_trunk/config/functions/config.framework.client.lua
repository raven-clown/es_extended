--@ A key the player can rebind in the game settings
---@param command string the name of the command behind the key
---@param label string what the settings of the game call it
---@param key string the key it starts with, for example "F6"
---@param onPress fun() called when it is pressed
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end
