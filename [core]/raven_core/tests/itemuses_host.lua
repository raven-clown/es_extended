--@ The core as it runs, with the real item functions and a database made of tables. For tests of items with uses, here and in other resources
local METHODS <const> = {
    "addInventoryItem", "addInventoryItems", "removeInventoryItem", "removeInventoryItems", "setInventoryItem", "getInventoryItem", "getInventory",
    "hasItem", "canCarryItem", "canSwapItem", "getAccount", "getAccounts", "addAccountMoney", "removeAccountMoney", "showNotification",
}

local host = { invoking = nil, now = 1000 }

local function rowsOf(items)
    local out = {}

    for name, item in pairs(items) do
        out[#out + 1] = { name = name, label = item[1], weight = item[2] or 1, limit = item[3] or -1 }
    end

    return out
end

---@param options { items: table, uses: table?, history: table?, limits: table?, broken: boolean? }
function host.boot(options)
    host.events, host.sent, host.said, host.net, host.handlers, host.exports, host.timers, host.ledger = {}, {}, {}, {}, {}, {}, {}, {}
    host.items, host.history, host.now, host.invoking = options.items, options.history or {}, 1000, nil
    host.cancel, host.onEvent = false, nil

    Config = {
        Accounts = { money = { label = "Cash", round = true }, bank = { label = "Bank", round = true } }, RateLimits = {}, InventorySyncInterval = 0, MaxWeight = 1000,
        Functions = {}, ItemUses = options.uses, ItemLimits = options.limits, StartingAccountMoney = {},
    }
    ESX = { Items = {}, Players = {}, AccountsIndex = { money = 1, bank = 2 }, Trace = function() end, Math = { Round = function(n) return math.floor(n + 0.5) end } }
    Core = { UsableItemsCallbacks = {}, PlayerFunctionOverrides = {}, LoadFunctionFolder = function() end, AccountAllowsNegative = function() return false end, IsPlayerAdmin = function() return false end }
    GlobalState = {}

    for _, category in ipairs({ "warning", "error" }) do
        rawset(Console, category, function(_, text, ...)
            host.said[#host.said + 1] = text:format(...)
        end)
    end

    exports = setmetatable({}, { __call = function(_, name, fn) host.exports[name] = fn end })
    GetCurrentResourceName = function() return "raven_core" end
    GetInvokingResource = function() return host.invoking end
    GetGameTimer = function() return host.now end
    GetPlayerName = function(id) return "Player " .. id end
    SetTimeout = function(ms, fn) host.timers[#host.timers + 1] = { at = host.now + ms, fn = fn } end
    CreateThread = function(fn) fn() end
    RegisterNetEvent = function(name, fn) host.net[name] = fn end
    AddEventHandler = function(name, fn) host.handlers[name] = fn end
    ExecuteCommand = function() end
    Player = function() return { state = { set = function() end } } end
    TranslateCap = function(key) return key end
    WasEventCanceled = function() return host.cancel == true end
    TriggerClientEvent = function(name, target, ...) host.sent[#host.sent + 1] = { name, target, ... } end
    TriggerEvent = function(name, ...)
        host.events[#host.events + 1] = { name, ... }

        if host.onEvent then
            host.onEvent(name, ...)
        end
    end

    MySQL = {
        query = { await = function(query)
            if query:find("item_uses", 1, true) then
                if options.broken then
                    error("Table 'item_uses' doesn't exist")
                end

                return host.history
            end

            return rowsOf(host.items)
        end },
        prepare = { await = function(_, values)
            if options.broken then
                error("Table 'item_uses' doesn't exist")
            end

            for _, row in ipairs(host.history) do
                if row.name == values[1] and row.tier == values[2] then
                    row.uses, row.label, row.weight = math.max(row.uses, values[3]), values[4], values[5]
                    return
                end
            end

            host.history[#host.history + 1] = { name = values[1], tier = values[2], uses = values[3], label = values[4], weight = values[5] }
        end },
    }

    load_module("raven_core/shared/modules/itemuses.lua")
    load_module("raven_core/shared/modules/catalog.lua")
    load_module("raven_core/server/modules/guard.lua")
    load_module("raven_core/server/classes/player/players.lua")

    Core.MarkPlayerDirty = function() end
    Core.ItemGuarded = function() return host.locked == true end
    Core.Limit = function() return host.limited ~= true end
    Core.Ledger = function(_, kind, name, delta, total, reason) host.ledger[#host.ledger + 1] = { kind, name, delta, total, reason } end

    for _, name in ipairs(METHODS) do
        Core.RegisterPlayerMethod(name, load_module("raven_core/server/classes/player/functions/" .. name .. ".lua"))
    end

    ESX.UseItem = load_module("raven_core/server/functions/UseItem.lua")
    ESX.RegisterUsableItem = load_module("raven_core/server/functions/RegisterUsableItem.lua")
    ESX.RefreshItems = load_module("raven_core/server/functions/RefreshItems.lua")
    load_module("raven_core/server/modules/itemuses.lua")
    load_module("raven_core/server/modules/itemrules.lua")
    load_module("raven_core/server/modules/reads.lua")

    ESX.RefreshItems()
end

---@param id number
---@param bag table<string, number>
---@param money? number
---@return table xPlayer
function host.join(id, bag, money)
    local inventory, weight, unknown = Core.BuildInventory(bag or {})

    local xPlayer = CreateExtendedPlayer({
        playerId = id, identifier = "char1:" .. id, license = "license:" .. id, group = "user", name = "Player " .. id, job = { name = "unemployed", grade = 0 },
        accounts = { { name = "money", money = money or 0, label = "Cash", round = true, index = 1 }, { name = "bank", money = 0, label = "Bank", round = true, index = 2 } },
        inventory = inventory, loadout = {}, weight = weight, metadata = {},
    })

    xPlayer.unknownItems = unknown
    ESX.Players[id] = xPlayer
    host.events, host.sent, host.ledger = {}, {}, {}
    return xPlayer
end

function host.bag(xPlayer)
    return xPlayer.getInventory(true)
end

--@ The weight the core keeps against the weight of what is really there
function host.weighs(xPlayer)
    local sum = 0

    for _, owned in pairs(xPlayer.inventory) do
        sum = sum + owned.weight * owned.count
    end

    return sum
end

function host.named(name)
    local out = {}

    for _, event in ipairs(host.events) do
        if event[1] == name then
            out[#out + 1] = { table.unpack(event, 2) }
        end
    end

    return out
end

function host.advance(ms)
    host.now = host.now + ms
    local due = host.timers
    host.timers = {}

    for _, timer in ipairs(due) do
        if timer.at <= host.now then
            timer.fn()
        else
            host.timers[#host.timers + 1] = timer
        end
    end
end

return host
