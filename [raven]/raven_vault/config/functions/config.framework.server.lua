local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        --@ Handed to the storage library as it is
        raw = xPlayer,
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        job = xPlayer.job and xPlayer.job.name,
        grade = xPlayer.job and xPlayer.job.grade,
        ---@return boolean
        admin = function()
            return xPlayer.isAdmin()
        end,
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
        --@ False when it could not be taken
        ---@param item string the name of the item
        ---@param count integer how many
        ---@return boolean false when it could not be taken
        removeItem = function(item, count)
            return xPlayer.removeInventoryItem(item, count) ~= false
        end,
        --@ How much of a price the player has. kind is "item", "account" or "weapon", a weapon is 1 or 0
        ---@param kind string "item", "account" or "weapon"
        ---@param name string its name
        ---@return integer how much, a weapon is 1 or 0
        held = function(kind, name)
            if kind == "weapon" then
                return xPlayer.hasWeapon(name) and 1 or 0
            end
            if kind == "account" then
                local account = xPlayer.getAccount(name)
                return account and math.floor(account.money) or 0
            end
            local item = xPlayer.getInventoryItem(name)
            return item and item.count or 0
        end,
        --@ Takes one entry of a price: { kind, name, count }
        ---@param thing table { kind, name, count }
        ---@param reason string what the log says
        ---@return boolean taken, table|nil weapon What give needs to hand the same weapon back
        take = function(thing, reason)
            if thing.kind == "account" then
                return xPlayer.removeAccountMoney(thing.name, thing.count, reason) ~= false
            end
            if thing.kind == "weapon" then
                local _, weapon = xPlayer.getWeapon(thing.name)
                if not weapon then
                    return false
                end
                xPlayer.removeWeapon(thing.name)
                return true, { ammo = weapon.ammo, tint = weapon.tintIndex, components = weapon.components }
            end
            return xPlayer.removeInventoryItem(thing.name, thing.count, reason) ~= false
        end,
        --@ Gives back what take took a moment ago
        ---@param thing table { kind, name, count }
        ---@param reason string what the log says
        ---@param weapon table|nil what take gave back for a weapon
        ---@return boolean
        give = function(thing, reason, weapon)
            if thing.kind == "account" then
                return xPlayer.addAccountMoney(thing.name, thing.count, reason)
            end
            if thing.kind == "weapon" then
                xPlayer.addWeapon(thing.name, weapon and weapon.ammo or 0)
                if weapon and weapon.tint and weapon.tint > 0 then
                    xPlayer.setWeaponTint(thing.name, weapon.tint)
                end
                for _, component in ipairs(weapon and weapon.components or {}) do
                    xPlayer.addWeaponComponent(thing.name, component)
                end
                return true
            end
            return xPlayer.addInventoryItem(thing.name, thing.count, reason, true)
        end,
    }
end

--@ True when the player meets a require of config.vaults.lua, for example { groups = { vip = true }, duty = true }
---@param playerId integer the server id of the player
---@param require table the rule, for example { jobs = { police = 0 } }
---@return boolean true when the player meets it
function Config.FrameworkAllowed(playerId, require)
    return (exports.raven_core:meetsRequirement(playerId, require)) == true
end

--@ The player as raven_vault reads them. fields limits what the core builds, nil builds everything
---@param playerId integer the server id of the player
---@param fields string[]|nil what to read, nil for everything
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

--@ True for a dead player, asked when Config.UseWhileDead is false. A server that keeps the ped of a downed player alive answers here
---@param playerId integer the server id of the player
---@return boolean true while the player is dead
function Config.FrameworkDead(playerId)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and DoesEntityExist(ped) and GetEntityHealth(ped) <= 0
end

local notice = RavenNotice.new(Config.Locale)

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
    TriggerClientEvent("raven_vault:notify", playerId, notice.pack(key, kind, ...))
end

--@ The command admins use to open a player's vault. run(admin, target, vaultKey, number)
---@param command string the name of the command
---@param run fun(admin: table|nil, target: table, vaultKey: string, number: integer|nil)
function Config.FrameworkAdminCommand(command, run)
    ESX.RegisterCommand(command, Config.AdminGroup or "admin", function(xPlayer, args)
        if xPlayer then
            run(read(xPlayer), args.playerId and read(args.playerId), args.vault, math.tointeger(tonumber(args.number)))
        end
    end, false, {
        help = "Open a player's vault",
        validate = false,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
            { name = "vault", help = "Vault name (default personal)", type = "string" },
            { name = "number", help = "Which one, when there are several (default 1)", type = "any" },
        },
    })
end
