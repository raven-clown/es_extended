--@ Exports the compatibility resources use: a webhook for a category, and settings for the built in logs
local EVENTS <const> = { join = "login", leave = "logout", death = "death", chat = "chat" }
local resendDue = false

local function resendSoon()
    if resendDue then
        return
    end
    resendDue = true
    SetTimeout(2000, function()
        resendDue = false
        if Store.ready() then
            Discord.resend()
        end
    end)
end

---@param name string category, made safe the same way as the category of a log
---@param def { url: string, color: string|nil, username: string|nil, avatar: string|nil }
exports("route", function(name, def)
    local key = LogExternal.category(name)
    local url = type(def) == "table" and type(def.url) == "string" and def.url:match("^[%s\"']*(https://[^%s\"']+)") or nil
    if key == "" or not url then
        return false
    end
    local category = Config.Categories[key]
    if not category then
        category = { color = type(def.color) == "string" and def.color or "default" }
        Config.Categories[key] = category
    end
    category.url = url
    Discord.identity(url, def.username, def.avatar)
    Logs.forgetRoutes()
    resendSoon()
    return true
end)

---@param event "join"|"leave"|"death"|"chat"
exports("builtin", function(event, def)
    if not EVENTS[event] then
        return false
    end
    if type(def) == "table" then
        def.action = EVENTS[event]
    end
    LogExternal.set(event, type(def) == "table" and def or nil, GetInvokingResource())
    return true
end)

AddEventHandler("onResourceStop", function(resource)
    LogExternal.drop(resource)
end)

AddEventHandler(Config.EventRoute.chat, function(playerId, _, message)
    local src = tonumber(playerId)
    if not src or src <= 0 or type(message) ~= "string" or message:sub(1, 1) == "/" then
        return
    end
    if not Config.Chat and not LogExternal.wanted("chat") then
        return
    end
    local name = GetPlayerName(src)
    if not name then
        return
    end
    Logs.write(LogExternal.builtin("chat",
        { category = "chat", event = "message", title = Config.Labels.chat and Config.Labels.chat:format(name) or name, message = message, actor = src },
        { src = src, name = name, message = message }))
end)
