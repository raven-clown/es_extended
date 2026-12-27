local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        source = xPlayer.source,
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
        --@ Ammo in a weapon the player holds, nil without the weapon
        ---@param name string the name of the weapon
        ---@return integer|nil the rounds in it, nil without the weapon
        ammo = function(name)
            local _, held = xPlayer.getWeapon(name)
            return held and (held.ammo or 0) or nil
        end,
        ---@param name string the name of the weapon
        ---@param amount integer how much
        ---@return boolean|nil
        addAmmo = function(name, amount)
            return xPlayer.addWeaponAmmo(name, amount)
        end,
    }
end

--@ The player as raven_useitems reads them
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and read(xPlayer) or nil
end

--@ True when the player meets the require field of an item, for example { jobs = { police = 0 } }
---@param playerId integer the server id of the player
---@param require table the rule, for example { jobs = { police = 0 } }
---@return boolean true when the player meets it
function Config.FrameworkAllowed(playerId, require)
    return (exports.raven_core:meetsRequirement(playerId, require)) == true
end

--@ Calls run(playerId) when the player uses the item outside raven_inventory
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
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
