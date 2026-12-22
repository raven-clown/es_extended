--@ Exports the compatibility resources use: a webhook for a category, and settings for the built in logs
local EVENTS <const> = { join = "login", leave = "logout", death = "death", chat = "chat" }
local SAVED <const> = "routes"
local SETTLE <const> = 10000
local GRACE <const> = 60000
local booted = os.time()
local resendDue = false
--@ Categories given a webhook by another resource, { category = { by = resource, color = color } }
local added, settling = {}, {}

local function save()
    SetResourceKvp(SAVED, json.encode(added))
end

local function resendSoon()
    if resendDue then
        return
    end
    resendDue = true
    SetTimeout(2000, function()
        resendDue = false
        if not Store.ready() then
            return
        end
        if Config.Discord and Config.Discord.ResendHours == false then
            --@ Nothing older is sent again, but logs that waited for a webhook since this start still are
            Discord.catchUp(LogId.floor(booted))
        else
            Discord.resend()
        end
    end)
end

local function release(name)
    local category = Config.Categories[name]
    if category then
        category.waits, category.url = nil, nil
        if category.extra then
            Config.Categories[name] = nil
        end
    end
    added[name] = nil
end

local function changed()
    save()
    Logs.forgetRoutes()
    resendSoon()
end

--@ A category of raven_logs itself does not wait for ever, a channel another resource made does and says so
local function giveUp()
    local quiet, dropped = {}, false
    for name in pairs(added) do
        local category = Config.Categories[name]
        if category and category.waits then
            if category.extra then
                quiet[#quiet + 1] = name
            else
                release(name)
                dropped = true
            end
        end
    end
    if dropped then
        changed()
    end
    if #quiet > 0 then
        table.sort(quiet)
        Console.warning("discord", "no webhook was given again for %s, their logs stay in the database until it is", table.concat(quiet, ", "))
    end
end

--@ Until the webhook is given again after a restart, these wait instead of going to the default channel
local function remember()
    local ok, saved = pcall(json.decode, GetResourceKvpString(SAVED) or "{}")
    for name, entry in pairs(ok and type(saved) == "table" and saved or {}) do
        if type(entry) == "table" and entry.by and GetResourceState(entry.by) ~= "missing" then
            local category = Config.Categories[name]
            if not category then
                category = { color = entry.color or "default", extra = true }
                Config.Categories[name] = category
            end
            category.waits = true
            added[name] = entry
        end
    end
    Logs.forgetRoutes()
    if next(added) then
        SetTimeout(GRACE, giveUp)
    end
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
        for name, entry in pairs(added) do
            local category = Config.Categories[name]
            if entry.by == owner and category and category.waits then
                release(name)
                dropped = true
            end
        end
        if dropped then
            changed()
        end
    end)
end

remember()

---@param name string category, made safe the same way as the category of a log
---@param def { url: string, color: string|nil, username: string|nil, avatar: string|nil } an empty url gives the category up
exports("route", function(name, def)
    local key = LogExternal.category(name)
    if key == "" or type(def) ~= "table" or type(def.url) ~= "string" then
        return false
    end
    local owner = GetInvokingResource()
    if def.url:match("^%s*$") then
        if added[key] and added[key].by == owner then
            release(key)
            changed()
        end
        if owner then
            settle(owner)
        end
        return true
    end
    local url = def.url:match("^[%s\"']*(https://[^%s\"']+)")
    if not url then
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
    Discord.identity(url, def.username, def.avatar)
    if owner then
        added[key] = { by = owner, color = category.extra and category.color or nil }
        save()
        settle(owner)
    end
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
