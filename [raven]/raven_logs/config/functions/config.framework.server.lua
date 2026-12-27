local RESOURCE <const> = Config.Framework == "esx" and "es_extended" or "raven_core"
local shared

local function core()
    if not shared and GetResourceState(RESOURCE) == "started" then
        shared = exports[RESOURCE]:getSharedObject()
    end
    return shared
end

AddEventHandler("onResourceStart", function(name)
    if name == RESOURCE then
        shared = nil
    end
end)

---@return boolean true when the framework runs
function Config.FrameworkStarted()
    return core() ~= nil
end

---@param playerId integer the server id of the player
---@return string|nil identifier
---@return string|nil characterName
function Config.FrameworkPlayer(playerId)
    local framework = core()
    if not framework then
        return nil
    end
    local ok, xPlayer = pcall(framework.GetPlayerFromId, playerId, { "identifier", "name" })
    if ok and xPlayer then
        return xPlayer.identifier, xPlayer.name
    end
    return nil
end

--@ Reads the player object the playerLoaded event hands over
---@param player table the player of the event
---@return string|nil identifier
---@return string|nil characterName
function Config.FrameworkLoadedPlayer(player)
    return player.identifier, player.name
end

--@ What a character holds: { accounts = { money = 500 }, items = { bread = 2 }, weapons = { WEAPON_PISTOL = 30 } }, ammo for a weapon
---@param playerId integer the server id of the player
---@return table|nil { accounts = { money = 500 }, items = { bread = 2 }, weapons = { WEAPON_PISTOL = 30 } }, nil without a character
function Config.FrameworkHoldings(playerId)
    local framework = core()
    if not framework then
        return nil
    end
    local ok, held = pcall(function()
        local xPlayer = framework.GetPlayerFromId(playerId, { "getAccounts", "getInventory", "getLoadout" })
        if not xPlayer then
            return nil
        end
        local items, weapons = {}, {}
        for name, count in pairs(xPlayer.getInventory(true) or {}) do
            if type(count) == "number" and count > 0 then
                items[name] = count
            end
        end
        for name, weapon in pairs(xPlayer.getLoadout(true) or {}) do
            weapons[name] = type(weapon) == "table" and weapon.ammo or 0
        end
        return { accounts = xPlayer.getAccounts(true) or {}, items = items, weapons = weapons }
    end)
    return ok and held or nil
end

---@return table|nil weapons keyed by hash, each with a label or name
function Config.FrameworkWeapons()
    local framework = core()
    if not framework then
        return nil
    end
    local ok, list = pcall(framework.GetWeaponList, true)
    return ok and type(list) == "table" and list or nil
end

--@ Sends a guard finding to the anti-cheat. Return false to have it written as an anticheat log instead
---@param playerId integer the server id of the player
---@param reason string the short name of the finding
---@param detail string what was seen
---@return boolean false writes it as a log instead
function Config.FrameworkFlag(playerId, reason, detail)
    if Config.Framework == "esx" or GetResourceState("raven_core") ~= "started" then
        return false
    end
    return (pcall(function()
        exports.raven_core:flag(playerId, reason, detail)
    end))
end
