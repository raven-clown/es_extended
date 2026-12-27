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

---@param playerId integer the server id of the player
---@return string|nil
function Config.FrameworkIdentifier(playerId)
    local xPlayer = core().GetPlayerFromId(playerId, "identifier")
    return xPlayer and xPlayer.identifier or nil
end

--@ Goes to raven_logs when it runs. Change it to use your own log resource.
--@ actor is a server id, an identifier or nil for a script, target is who got or lost a key
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor integer|string|nil who did it: a server id, an identifier or nil for a script
---@param plate string|nil the plate it is about
---@param target integer|string|nil who it was done to
function Config.FrameworkLog(title, message, actor, plate, target)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or Config.Logs and Config.Logs[title] == false or GetResourceState("raven_logs") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_logs:log({
            category = category,
            event = "keys:" .. title:lower():gsub("%s+", "_"),
            title = title,
            message = message,
            actor = actor,
            target = target,
            refs = plate and { "plate:" .. plate } or nil,
        })
    end)
end

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
---@return any the number of the text with its values, for the client
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_keys:notify", playerId, notice.pack(key, kind, ...))
end
