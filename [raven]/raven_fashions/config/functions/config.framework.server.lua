local ESX = exports.raven_core:getSharedObject()

local function call(playerId, method, ...)
    local ok, result = pcall(exports.raven_core.RunStaticPlayerMethod, exports.raven_core, playerId, method, ...)
    if ok then
        return result
    end
end

--@ { job = { name, grade }, metadata = table } of a character, or nil. player is what the playerLoaded event sent, when there is one
---@param playerId integer the server id of the player
---@param player table|nil what the playerLoaded event sent
---@return table|nil { job = { name, grade }, metadata }, nil without a character
function Config.FrameworkCharacter(playerId, player)
    player = player or ESX.GetPlayerFromId(playerId, { "job", "metadata" })
    if type(player) ~= "table" or type(player.job) ~= "table" then
        return nil
    end
    return { job = { name = player.job.name, grade = player.job.grade }, metadata = player.metadata }
end

--@ How many of an item the player holds
---@param playerId integer the server id of the player
---@param item string the name of the item
---@return integer how many the player holds
function Config.FrameworkCount(playerId, item)
    local held = call(playerId, "getInventoryItem", item)
    return type(held) == "table" and tonumber(held.count) or 0
end

--@ Remembers a value with the character
---@param playerId integer the server id of the player
---@param key string the name it is kept under
---@param value any what to remember, nil takes it away
function Config.FrameworkSetMeta(playerId, key, value)
    call(playerId, "setMeta", key, value)
end

--@ Calls run(playerId) when the player uses the item
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ Every item as { [name] = anything }, or nil while the framework is still loading them
---@return table|nil { [name] = anything }, nil while they are still loading
function Config.FrameworkItems()
    local ready, up = pcall(function()
        return exports.raven_core:isReady()
    end)
    if not ready or not up then
        return nil
    end
    local ok, known = pcall(ESX.GetItems)
    return ok and type(known) == "table" and known or nil
end

--@ Tells the anticheat that a player tried to change what they wear from their own client
---@param playerId integer the server id of the player
---@param detail string the name of the state the client changed
function Config.FrameworkFlag(playerId, detail)
    pcall(exports.raven_core.flag, exports.raven_core, playerId, "statebag", detail)
end

--@ Goes to raven_logs when it runs. Change it to use your own log resource
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor integer|string|nil who did it: a server id, an identifier or nil for a script
function Config.FrameworkLog(title, message, actor)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or Config.Logs and Config.Logs[title] == false or GetResourceState("raven_logs") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_logs:log({
            category = category,
            event = "fashions:" .. title:lower():gsub("%s+", "_"),
            title = title,
            message = message,
            actor = actor,
        })
    end)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text, names of items are turned into labels by the client
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_fashions:notify", playerId, notice.pack(key, kind, ...))
end
