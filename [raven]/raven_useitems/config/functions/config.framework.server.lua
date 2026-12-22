local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        source = xPlayer.source,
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
        --@ Ammo in a weapon the player holds, nil without the weapon
        ammo = function(name)
            local _, held = xPlayer.getWeapon(name)
            return held and (held.ammo or 0) or nil
        end,
        addAmmo = function(name, amount)
            return xPlayer.addWeaponAmmo(name, amount)
        end,
    }
end

--@ The player as raven_useitems reads them
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and read(xPlayer) or nil
end

--@ True when the player meets the require field of an item, for example { jobs = { police = 0 } }
function Config.FrameworkAllowed(playerId, require)
    return (exports.raven_core:meetsRequirement(playerId, require)) == true
end

--@ Calls run(playerId) when the player uses the item outside raven_inventory
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end
