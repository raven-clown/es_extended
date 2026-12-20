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

function Config.FrameworkStarted()
    return core() ~= nil
end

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
---@return string|nil identifier
---@return string|nil characterName
function Config.FrameworkLoadedPlayer(player)
    return player.identifier, player.name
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
function Config.FrameworkFlag(playerId, reason, detail)
    if Config.Framework == "esx" or GetResourceState("raven_core") ~= "started" then
        return false
    end
    return (pcall(function()
        exports.raven_core:flag(playerId, reason, detail)
    end))
end
