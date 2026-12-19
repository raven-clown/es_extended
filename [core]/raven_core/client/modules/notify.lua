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

if settings.alias ~= false and GetResourceState("esx_notify") == "missing" then
    AddEventHandler("__cfx_export_esx_notify_Notify", function(setCallback)
        if GetResourceState("esx_notify") ~= "started" then
            setCallback(Core.Notify)
        end
    end)
end
