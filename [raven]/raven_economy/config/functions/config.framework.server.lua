local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        ---@return string the name of the character
        name = function()
            return xPlayer.getName()
        end,
        ---@param item string the name of the item
        ---@return integer how many the player holds
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and tonumber(held.count) or 0
        end,
        --@ Money in an account, nil when the account does not exist
        ---@param account string the account: "money", "bank" or "black_money"
        ---@return number|nil nil when there is no such account
        money = function(account)
            local acc = xPlayer.getAccount(account)
            return acc and tonumber(acc.money) or nil
        end,
        ---@return number
        weight = function()
            return xPlayer.getWeight()
        end,
        ---@return number
        maxWeight = function()
            return xPlayer.getMaxWeight()
        end,
        --@ Returns "limit" when the item limit refused it. force ignores weight and limits, it gives back what was taken a moment ago
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@param force boolean|nil true ignores weight and limits
        ---@return boolean false when it was refused
        addItem = function(item, amount, reason, force)
            local _, why = xPlayer.addInventoryItem(item, amount, reason, force)
            return why
        end,
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        removeItem = function(item, amount, reason)
            xPlayer.removeInventoryItem(item, amount, reason)
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string what the log says
        addMoney = function(account, amount, reason)
            xPlayer.addAccountMoney(account, amount, reason)
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string what the log says
        removeMoney = function(account, amount, reason)
            xPlayer.removeAccountMoney(account, amount, reason)
        end,
    }
end

--@ The player as raven_economy reads them
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and read(xPlayer) or nil
end

--@ Every item as { [name] = { label, weight, limit } }
---@return table|nil { [name] = anything }, nil while they are still loading
function Config.FrameworkItems()
    return ESX.GetItems()
end

--@ Calls run() after items were added, changed or removed
---@param run fun() called every time the items are ready or changed
function Config.FrameworkOnItems(run)
    AddStateBagChangeHandler("esx:items", "global", function()
        SetTimeout(1000, run)
    end)
end

--@ True when the player meets the require table of a shop or an offer. Otherwise false and a locale key
---@param playerId integer the server id of the player
---@param require table the rule, for example { jobs = { police = 0 } }
---@return boolean true when the player meets it
function Config.FrameworkAllowed(playerId, require)
    return exports.raven_core:meetsRequirement(playerId, require)
end

--@ Tells the item history of the core where the next moves come from. An empty table ends it
---@param context table { reason and so on }, an empty table ends it
function Config.FrameworkLedger(context)
    pcall(exports.raven_core.ledgerContext, exports.raven_core, context)
end

--@ actor is a server id, or the identifier of somebody who is away
---@param webhook string the name of the webhook in the core, for example "default"
---@param title string the heading
---@param color string "green", "red", "yellow" and so on
---@param message string what happened
---@param actor integer|string|nil who did it: a server id, an identifier or nil for a script
function Config.FrameworkLog(webhook, title, color, message, actor)
    pcall(ESX.DiscordLog, webhook, title, color, message, actor)
end

--@ Answers Config.FrameworkAsk of the client. run(playerId, answer, ...)
---@param name string the name of the question
---@param run fun(playerId: integer, answer: fun(...: any), ...: any)
function Config.FrameworkAnswer(name, run)
    ESX.RegisterServerCallback(name, run)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". Text that is not in the locale is sent as it is
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_economy:notify", playerId, notice.pack(key, kind, ...))
end
