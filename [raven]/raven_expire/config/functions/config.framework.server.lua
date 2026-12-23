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
            return held and held.count or 0
        end,
        canCarry = function(item, amount)
            return xPlayer.canCarryItem(item, amount)
        end,
        --@ True when all of them fit together: { [item] = count }
        canCarryAll = function(list)
            local more = 0
            for item, amount in pairs(list) do
                local held = xPlayer.getInventoryItem(item)
                more = more + (held and tonumber(held.weight) or 0) * amount
            end
            return more <= 0 or xPlayer.getWeight() + more <= xPlayer.getMaxWeight()
        end,
        --@ False when it was refused. force ignores weight and limits
        addItem = function(item, amount, reason, force)
            return xPlayer.addInventoryItem(item, amount, reason, force)
        end,
        removeItem = function(item, amount, reason)
            return xPlayer.removeInventoryItem(item, amount, reason)
        end,
        hasWeapon = function(name)
            return xPlayer.hasWeapon(name) == true
        end,
        addWeapon = function(name, ammo)
            xPlayer.addWeapon(name, ammo)
        end,
        removeWeapon = function(name)
            xPlayer.removeWeapon(name)
        end,
        --@ Sends the changed items to the player now instead of with the next batch
        flush = function()
            if xPlayer.flushInventory then
                xPlayer.flushInventory()
            end
        end,
    }
end

--@ The player as raven_expire reads them. fields limits what the core builds, nil builds everything
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

--@ Server ids of every player with a character
function Config.FrameworkPlayers()
    return ESX.GetExtendedPlayers(nil, nil, true)
end

--@ Every item as { [name] = anything }, or nil while the framework is still loading them
function Config.FrameworkItems()
    local ok, up = pcall(function()
        return exports.raven_core:isReady()
    end)
    if not ok or not up then
        return nil
    end
    return ESX.GetItems and ESX.GetItems() or ESX.Items or {}
end

function Config.FrameworkWeaponExists(name)
    return ESX.GetWeaponFromHash(name) ~= nil
end

--@ Calls run(playerId) when the player uses the item
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ Stops items and weapons from being given, dropped or stored
--@ items = { [name] = { vault = true when it may go into the personal vault } }, weapons = { [name] = true }
function Config.FrameworkItemRules(items, weapons)
    pcall(function()
        exports.raven_core:clearItemRules()
    end)
    for name, cfg in pairs(items) do
        exports.raven_core:setItemRules("item", name, { give = false, drop = false, store = cfg.vault and "personal" or "none" })
    end
    for name in pairs(weapons) do
        exports.raven_core:setItemRules("weapon", name, { give = false, drop = false, store = "none" })
    end
end

---@param actor number|nil who did it, or who got or lost something
---@param extra { target: number|nil, refs: string[]|nil }|nil who it was done to and what it is about, for raven_logs
function Config.FrameworkLog(title, message, actor, extra)
    local how = Config.Logs and Config.Logs[title]
    if how ~= false then
        pcall(ESX.DiscordLog, Config.LogName, title, type(how) == "string" and how or "default", message, actor, extra)
    end
end

--@ An admin command. run(admin or nil for the console, args), a player argument arrives as FrameworkPlayer reads it
function Config.FrameworkAdminCommand(command, help, arguments, run)
    ESX.RegisterCommand(command, Config.AdminGroup or "admin", function(xPlayer, args)
        local out = {}
        for key, value in pairs(args) do
            out[key] = value
        end
        out.playerId = args.playerId and read(args.playerId) or nil
        run(xPlayer and read(xPlayer) or nil, out)
    end, true, { help = help, validate = false, arguments = arguments })
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text, names of items are turned into labels by the client
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_expire:notify", playerId, notice.pack(key, kind, ...))
end
