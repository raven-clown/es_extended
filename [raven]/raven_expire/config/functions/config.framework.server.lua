local ESX = exports.raven_core:getSharedObject()
--@ What FrameworkItemBase was told, until the items change
local bases = {}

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
            return held and held.count or 0
        end,
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@return boolean true when it fits
        canCarry = function(item, amount)
            return xPlayer.canCarryItem(item, amount)
        end,
        --@ True when all of them fit together: { [item] = count }
        ---@param list table<string, integer> { [item] = count }
        ---@return boolean true when all of them fit together
        canCarryAll = function(list)
            local more = 0
            for item, amount in pairs(list) do
                local held = xPlayer.getInventoryItem(item)
                more = more + (held and tonumber(held.weight) or 0) * amount
            end
            return more <= 0 or xPlayer.getWeight() + more <= xPlayer.getMaxWeight()
        end,
        --@ False when it was refused. force ignores weight and limits
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@param force boolean|nil true ignores weight and limits
        ---@return boolean false when it was refused
        addItem = function(item, amount, reason, force)
            return xPlayer.addInventoryItem(item, amount, reason, force)
        end,
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it could not be taken
        removeItem = function(item, amount, reason)
            return xPlayer.removeInventoryItem(item, amount, reason)
        end,
        ---@param name string the name of the weapon
        ---@return boolean
        hasWeapon = function(name)
            return xPlayer.hasWeapon(name) == true
        end,
        ---@param name string the name of the weapon
        ---@param ammo integer the rounds in it
        addWeapon = function(name, ammo)
            xPlayer.addWeapon(name, ammo)
        end,
        ---@param name string the name of the weapon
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
---@param playerId integer the server id of the player
---@param fields string[]|nil what to read, nil for everything
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

--@ Server ids of every player with a character
---@return integer[] the server ids
function Config.FrameworkPlayers()
    return ESX.GetExtendedPlayers(nil, nil, true)
end

--@ Every item as { [name] = anything }, or nil while the framework is still loading them
---@return table|nil { [name] = anything }, nil while they are still loading
function Config.FrameworkItems()
    local ok, up = pcall(function()
        return exports.raven_core:isReady()
    end)
    if not ok or not up then
        return nil
    end
    return ESX.GetItems and ESX.GetItems() or ESX.Items or {}
end

--@ The main name of an item. Items with a number of uses lie in a vault under a name for each number that is left
---@param name string the name an item is stored under
---@return string the main name, or the name itself
function Config.FrameworkItemBase(name)
    local base = bases[name]
    if not base then
        local ok, piece = pcall(exports.raven_core.describeItem, exports.raven_core, name)
        base = ok and piece and piece.base or name
        bases[name] = ok and base or nil
    end
    return base
end

AddEventHandler("esx:itemsRefreshed", function()
    bases = {}
end)

---@param name string the name of the weapon
---@return boolean
function Config.FrameworkWeaponExists(name)
    return ESX.GetWeaponFromHash(name) ~= nil
end

--@ Calls run(playerId) when the player uses the item
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ Stops items and weapons from being given, dropped or stored
--@ items = { [name] = { vault = true when it may go into the personal vault } }, weapons = { [name] = true }
---@param items table<string, table> { [name] = { vault = boolean } }
---@param weapons table<string, boolean> { [name] = true }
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

---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor number|nil who did it, or who got or lost something
---@param extra { target: number|nil, refs: string[]|nil }|nil who it was done to and what it is about, for raven_logs
function Config.FrameworkLog(title, message, actor, extra)
    local how = Config.Logs and Config.Logs[title]
    if how ~= false then
        pcall(ESX.DiscordLog, Config.LogName, title, type(how) == "string" and how or "default", message, actor, extra)
    end
end

--@ An admin command. run(admin or nil for the console, args), a player argument arrives as FrameworkPlayer reads it
---@param command string the name of the command
---@param help string what it does, for the chat
---@param arguments table[] the arguments: { name, help, type }
---@param run fun(admin: table|nil, args: table) admin is nil for the console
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
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_expire:notify", playerId, notice.pack(key, kind, ...))
end
