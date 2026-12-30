--@ What the game of a player asks the framework. Change this file to use another one
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ How many the player has of each item in their bag. Only for what the plate shows, the server counts for itself
---@return table<string, integer> counts by the name of the item
function Config.FrameworkBag()
    local out = {}
    for _, entry in pairs(ESX.GetPlayerData().inventory or {}) do
        out[entry.name] = math.floor(tonumber(entry.count) or 0)
    end
    return out
end
