--@ Exports the compatibility resources use: a webhook for a category, and settings for the built in logs
local EVENTS <const> = { join = "login", leave = "logout", death = "death", chat = "chat" }
local SAVED <const> = "routes"
local SETTLE <const> = 10000
local resendDue = false
--@ Categories given a webhook by another resource, { category = resource }
local added, settling = {}, {}

local function save()
    SetResourceKvp(SAVED, json.encode(added))
end

--@ Until the webhook is given again after a restart, these wait instead of going to the default channel
local function remember()
    local ok, saved = pcall(json.decode, GetResourceKvpString(SAVED) or "{}")
    for name, owner in pairs(ok and type(saved) == "table" and saved or {}) do
        if GetResourceState(owner) ~= "missing" then
            local category = Config.Categories[name]
            if not category then
                category = { color = "default", extra = true }
                Config.Categories[name] = category
            end
            category.waits = true
            added[name] = owner
        end
    end
    Logs.forgetRoutes()
end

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

--@ A category its owner has not given again by now was taken out of its settings
local function settle(owner)
    if settling[owner] then
        return
    end
    settling[owner] = true
    SetTimeout(SETTLE, function()
        settling[owner] = nil
        local dropped = false
        for name, by in pairs(added) do
            local category = Config.Categories[name]
            if by == owner and category and category.waits then
                category.waits = nil
                if category.extra then
                    Config.Categories[name] = nil
                end
                added[name] = nil
                dropped = true
            end
        end
        if dropped then
            save()
            Logs.forgetRoutes()
            resendSoon()
        end
    end)
end

remember()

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
        category = { color = "default", extra = true }
        Config.Categories[key] = category
    end
    if category.extra and type(def.color) == "string" then
        category.color = def.color
    end
    category.url = url
    category.waits = nil
    local owner = GetInvokingResource()
    if owner then
        added[key] = owner
        save()
        settle(owner)
    end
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
