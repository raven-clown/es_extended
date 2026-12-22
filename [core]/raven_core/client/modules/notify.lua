local settings <const> = Config.Compat and Config.Compat.Notify or {}
local ownName <const> = GetCurrentResourceName()
local target <const> = settings.resource ~= ownName and settings.resource or nil
local exportName <const> = settings.export or "Notify"

---@param notifyType? string
---@param length? number
---@param message string
---@param title? string
---@param position? string
function Core.Notify(notifyType, length, message, title, position)
    --@ raven_notify has times and looks of its own for what is left out
    if not (target and GetResourceState(target) == "started") and GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:Notify(notifyType, length, message, title, position)
    end

    notifyType, length = notifyType or "info", length or 5000

    if target and GetResourceState(target) == "started" then
        local resource = exports[target]
        return resource[exportName](resource, notifyType, length, message, title, position)
    end

    if GetResourceState("esx_notify") == "started" then
        return exports.esx_notify:Notify(notifyType, length, message, title, position)
    end

    local text = tostring(message)

    if title then
        text = ("%s~n~%s"):format(title, text)
    end

    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandThefeedPostTicker(false, true)
end

exports("Notify", Core.Notify)

--@ An item the player got (count above 0) or lost (below 0). False when raven_notify does not show it
---@param name? string
---@param label string
---@param count number
---@return boolean
function Core.NotifyItem(name, label, count)
    if settings.items == false or GetResourceState("raven_notify") ~= "started" then
        return false
    end
    return exports.raven_notify:item(name, label, count) ~= false
end

--@ Answers only while esx_notify is not running, also when it is installed and stopped
if settings.alias ~= false then
    AddEventHandler("__cfx_export_esx_notify_Notify", function(setCallback)
        if GetResourceState("esx_notify") ~= "started" then
            setCallback(Core.Notify)
        end
    end)
end
