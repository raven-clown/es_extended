local RESOURCE <const> = Config.Framework == "esx" and "es_extended" or "raven_core"
local shared

local function core()
    if not shared then
        shared = exports[RESOURCE]:getSharedObject()
    end
    return shared
end

AddEventHandler("onResourceStart", function(name)
    if name == RESOURCE then
        shared = nil
    end
end)

---@return string|nil
function Config.FrameworkIdentifier(playerId)
    local xPlayer = core().GetPlayerFromId(playerId, "identifier")
    return xPlayer and xPlayer.identifier or nil
end

function Config.FrameworkNotify(playerId, text, kind)
    TriggerClientEvent(Config.EventRoute.notify, playerId, text, kind)
end
