local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        source = xPlayer.source,
        job = xPlayer.job and { name = xPlayer.job.name, grade = xPlayer.job.grade, onDuty = xPlayer.job.onDuty } or nil,
        ---@return string the name of the character
        name = function()
            return xPlayer.getName()
        end,
        ---@return boolean
        admin = function()
            return xPlayer.isAdmin()
        end,
        --@ Lists of { name, label, money }, { name, label, count } and { name, label, ammo }
        ---@return table[] { name, label, money }
        accounts = function()
            return xPlayer.getAccounts()
        end,
        ---@return table[] { name, label, count }
        items = function()
            return xPlayer.getInventory()
        end,
        ---@return table[] { name, label, ammo }
        weapons = function()
            return xPlayer.getLoadout()
        end,
        ---@param item string the name of the item
        ---@return integer how many the player holds
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and held.count or 0
        end,
        --@ Items with a number of uses have a name for every number left. The first value is the main name of such a piece,
        --@ the second is true when item is the main name itself: that is no single piece and can not be moved
        ---@param item string the name of the item
        ---@return string|nil, boolean
        piece = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and held.base or nil, held ~= nil and held.main == true
        end,
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@return boolean true when it fits
        canCarry = function(item, amount)
            return xPlayer.canCarryItem(item, amount)
        end,
        --@ False when it was refused. force ignores weight and limits, it gives back what was taken a moment ago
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
        --@ Money in an account, nil when the account does not exist
        ---@param account string the account: "money", "bank" or "black_money"
        ---@return number|nil nil when there is no such account
        money = function(account)
            local acc = xPlayer.getAccount(account)
            return acc and acc.money or nil
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it was refused
        addMoney = function(account, amount, reason)
            return xPlayer.addAccountMoney(account, amount, reason) ~= false
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it could not be taken
        removeMoney = function(account, amount, reason)
            return xPlayer.removeAccountMoney(account, amount, reason) ~= false
        end,
        --@ { ammo, tint, components } of a weapon the player holds, or nil
        ---@param name string the name of the weapon
        ---@return table|nil { ammo, tint, components }, nil without the weapon
        weapon = function(name)
            local _, held = xPlayer.getWeapon(name)
            if not held then
                return nil
            end
            local components = {}
            for i = 1, #(held.components or {}) do
                components[i] = held.components[i]
            end
            return { ammo = held.ammo, tint = held.tintIndex, components = components }
        end,
        ---@param name string the name of the weapon
        removeWeapon = function(name)
            xPlayer.removeWeapon(name)
        end,
        ---@param name string the name of the weapon
        ---@param weapon table { ammo, tint, components }, as weapon gave it
        giveWeapon = function(name, weapon)
            xPlayer.addWeapon(name, weapon.ammo)
            if weapon.tint and weapon.tint > 0 then
                xPlayer.setWeaponTint(name, weapon.tint)
            end
            for i = 1, #weapon.components do
                xPlayer.addWeaponComponent(name, weapon.components[i])
            end
        end,
        --@ Sends the changed items to the player now instead of with the next batch
        flush = function()
            if xPlayer.flushInventory then
                xPlayer.flushInventory()
            end
        end,
    }
end

--@ The player as raven_inventory reads them. fields limits what the core builds, nil builds everything
---@param playerId integer the server id of the player
---@param fields string[]|nil what to read, nil for everything
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

local notice = RavenNotice.new(Config.Locale.GAME)

--@ A text of config.locale.lua as the number that is sent instead of it
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
---@return any the number of the text with its values, for the client
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_inventory:notify", playerId, notice.pack(key, kind, ...))
end

---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor number who did it
---@param target number who it was done to
function Config.FrameworkLog(title, message, actor, target)
    local how = Config.Logs and Config.Logs[title]
    if how ~= false then
        pcall(ESX.DiscordLog, Config.LogName or "Inventory", title, type(how) == "string" and how or "default", message, actor, { target = target })
    end
end

--@ False when the item or weapon is bound to its owner and cannot change hands. kind is "item" or "weapon"
---@param kind string "item" or "weapon"
---@param name string its name
---@return boolean false when it is bound to its owner
function Config.FrameworkCanGive(kind, name)
    return exports.raven_core:itemAllowed(kind, name, "give")
end

--@ The command admins use to search a player. run(adminId, targetId)
---@param command string the name of the command
---@param run fun(adminId: integer, targetId: integer)
function Config.FrameworkAdminCommand(command, run)
    ESX.RegisterCommand(command, Config.Search.adminGroup or "admin", function(xPlayer, args)
        if xPlayer then
            run(xPlayer.source, args.playerId.source)
        end
    end, false, {
        help = "Search a player's inventory",
        validate = true,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
        },
    })
end

--@ Something went from one player to the other, so both are written to the database at the same time. Needs raven_core 3.17.0
---@param playerId integer the server id of the player
---@param otherId integer the server id of the other player
function Config.FrameworkSaveTogether(playerId, otherId)
    pcall(function()
        exports.raven_core:SaveTogether(playerId, otherId)
    end)
end
