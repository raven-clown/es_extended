local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

---@param name string the name of the item
---@return string the label, or the name when there is no such item
function Config.FrameworkItemLabel(name)
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end

--@ Asks the server and calls answer with what it sent back. The server side is Config.FrameworkAnswer
---@param name string the name of the question
---@param answer fun(...: any) called with what the server sent back
---@param ... any the values for the %s of the text
function Config.FrameworkAsk(name, answer, ...)
    ESX.TriggerServerCallback(name, answer, ...)
end

--@ A key the player can rebind in the game settings
---@param command string the name of the command behind the key
---@param label string what the settings of the game call it
---@param key string the key it starts with, for example "F6"
---@param onPress fun() called when it is pressed
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end

--@ The statuses that slow a player down (hunger, thirst), so the move perk works on top of them.
--@ { [name] = { effects = { { below, above, speed } } } }, or nil when there are none
---@return table|nil { [name] = { effects = { { below, above, speed } } } }, nil when there are none
function Config.FrameworkStatusRules()
    local status = ESX.GetConfig("Status")
    return type(status) == "table" and status.Enabled ~= false and status.List or nil
end

--@ { [name] = value } of this player right now
---@return table<string, number> { [name] = value }
function Config.FrameworkStatuses()
    return exports.raven_core:getStatuses()
end
