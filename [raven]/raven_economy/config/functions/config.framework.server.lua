local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        name = function()
            return xPlayer.getName()
        end,
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and tonumber(held.count) or 0
        end,
        --@ Money in an account, nil when the account does not exist
        money = function(account)
            local acc = xPlayer.getAccount(account)
            return acc and tonumber(acc.money) or nil
        end,
        weight = function()
            return xPlayer.getWeight()
        end,
        maxWeight = function()
            return xPlayer.getMaxWeight()
        end,
        --@ Returns "limit" when the item limit refused it. force ignores weight and limits, it gives back what was taken a moment ago
        addItem = function(item, amount, reason, force)
            local _, why = xPlayer.addInventoryItem(item, amount, reason, force)
            return why
        end,
        removeItem = function(item, amount, reason)
            xPlayer.removeInventoryItem(item, amount, reason)
        end,
        addMoney = function(account, amount, reason)
            xPlayer.addAccountMoney(account, amount, reason)
        end,
        removeMoney = function(account, amount, reason)
            xPlayer.removeAccountMoney(account, amount, reason)
        end,
    }
end

--@ The player as raven_economy reads them
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and read(xPlayer) or nil
end

--@ Every item as { [name] = { label, weight, limit } }
function Config.FrameworkItems()
    return ESX.GetItems()
end

--@ Calls run() after items were added, changed or removed
function Config.FrameworkOnItems(run)
    AddStateBagChangeHandler("esx:items", "global", function()
        SetTimeout(1000, run)
    end)
end

--@ True when the player meets the require table of a shop or an offer. Otherwise false and a locale key
function Config.FrameworkAllowed(playerId, require)
    return exports.raven_core:meetsRequirement(playerId, require)
end

--@ Tells the item history of the core where the next moves come from. An empty table ends it
function Config.FrameworkLedger(context)
    pcall(exports.raven_core.ledgerContext, exports.raven_core, context)
end

--@ actor is a server id, or the identifier of somebody who is away
function Config.FrameworkLog(webhook, title, color, message, actor)
    pcall(ESX.DiscordLog, webhook, title, color, message, actor)
end

--@ Answers Config.FrameworkAsk of the client. run(playerId, answer, ...)
function Config.FrameworkAnswer(name, run)
    ESX.RegisterServerCallback(name, run)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". Text that is not in the locale is sent as it is
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_economy:notify", playerId, notice.pack(key, kind, ...))
end
