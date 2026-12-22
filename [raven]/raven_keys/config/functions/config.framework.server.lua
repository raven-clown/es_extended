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

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_keys:notify", playerId, notice.pack(key, kind, ...))
end
