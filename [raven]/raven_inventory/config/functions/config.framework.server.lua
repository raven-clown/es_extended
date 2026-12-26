local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        source = xPlayer.source,
        job = xPlayer.job and { name = xPlayer.job.name, grade = xPlayer.job.grade, onDuty = xPlayer.job.onDuty } or nil,
        name = function()
            return xPlayer.getName()
        end,
        admin = function()
            return xPlayer.isAdmin()
        end,
        --@ Lists of { name, label, money }, { name, label, count } and { name, label, ammo }
        accounts = function()
            return xPlayer.getAccounts()
        end,
        items = function()
            return xPlayer.getInventory()
        end,
        weapons = function()
            return xPlayer.getLoadout()
        end,
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and held.count or 0
        end,
        canCarry = function(item, amount)
            return xPlayer.canCarryItem(item, amount)
        end,
        --@ False when it was refused. force ignores weight and limits, it gives back what was taken a moment ago
        addItem = function(item, amount, reason, force)
            return xPlayer.addInventoryItem(item, amount, reason, force)
        end,
        removeItem = function(item, amount, reason)
            return xPlayer.removeInventoryItem(item, amount, reason)
        end,
        --@ Money in an account, nil when the account does not exist
        money = function(account)
            local acc = xPlayer.getAccount(account)
            return acc and acc.money or nil
        end,
        addMoney = function(account, amount, reason)
            return xPlayer.addAccountMoney(account, amount, reason) ~= false
        end,
        removeMoney = function(account, amount, reason)
            return xPlayer.removeAccountMoney(account, amount, reason) ~= false
        end,
        --@ { ammo, tint, components } of a weapon the player holds, or nil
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
        removeWeapon = function(name)
            xPlayer.removeWeapon(name)
        end,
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
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

local notice = RavenNotice.new(Config.Locale.GAME)

--@ A text of config.locale.lua as the number that is sent instead of it
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_inventory:notify", playerId, notice.pack(key, kind, ...))
end

---@param actor number who did it
---@param target number who it was done to
function Config.FrameworkLog(title, message, actor, target)
    local how = Config.Logs and Config.Logs[title]
    if how ~= false then
        pcall(ESX.DiscordLog, Config.LogName or "Inventory", title, type(how) == "string" and how or "default", message, actor, { target = target })
    end
end

--@ False when the item or weapon is bound to its owner and cannot change hands. kind is "item" or "weapon"
function Config.FrameworkCanGive(kind, name)
    return exports.raven_core:itemAllowed(kind, name, "give")
end

--@ The command admins use to search a player. run(adminId, targetId)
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
function Config.FrameworkSaveTogether(playerId, otherId)
    pcall(function()
        exports.raven_core:SaveTogether(playerId, otherId)
    end)
end
