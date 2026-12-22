local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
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

--@ The statuses that slow a player down (hunger, thirst), so the move perk works on top of them.
--@ { [name] = { effects = { { below, above, speed } } } }, or nil when there are none
function Config.FrameworkStatusRules()
    local status = ESX.GetConfig("Status")
    return type(status) == "table" and status.Enabled ~= false and status.List or nil
end

--@ { [name] = value } of this player right now
function Config.FrameworkStatuses()
    return exports.raven_core:getStatuses()
end
