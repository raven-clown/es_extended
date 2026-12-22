local ESX = exports.raven_core:getSharedObject()

--@ What raven_alljob needs of a player. Asking for only these keeps the call light
local FIELDS <const> = { "source", "identifier", "getName", "getInventoryItem", "addInventoryItem", "removeInventoryItem", "getWeight", "getMaxWeight", "job" }

local function read(xPlayer)
    return {
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        --@ { name, grade }
        job = xPlayer.job,
        name = function()
            return xPlayer.getName()
        end,
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and tonumber(held.count) or 0
        end,
        weight = function()
            return xPlayer.getWeight()
        end,
        maxWeight = function()
            return xPlayer.getMaxWeight()
        end,
        --@ True when the items were added. force ignores the item limit, the limit perk needs it
        addItem = function(item, amount, force)
            return xPlayer.addInventoryItem(item, amount, nil, force) and true or false
        end,
        removeItem = function(item, amount)
            xPlayer.removeInventoryItem(item, amount)
        end,
    }
end

--@ The player as raven_alljob reads them. Every hook that gets a player gets this table
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId, FIELDS)
    return xPlayer and read(xPlayer) or nil
end

--@ Only the identifier, or nil without a character
function Config.FrameworkIdentifier(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId, "identifier")
    return xPlayer and xPlayer.identifier or nil
end

--@ Every item as { [name] = { label, weight, limit } }
function Config.FrameworkItems()
    return ESX.GetItems()
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
function Config.FrameworkLog(title, message, actor)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "alljob:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
            })
        end)
        if ok then
            return
        end
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor)
end

--@ Answers Config.FrameworkAsk of the client. run(playerId, answer, ...)
function Config.FrameworkAnswer(name, run)
    ESX.RegisterServerCallback(name, run)
end

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it. Text that is not in the locale is sent as it is
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end
