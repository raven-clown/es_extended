--@ What the game of a player asks the framework. Change this file to use another one
local ESX = exports.raven_core:getSharedObject()

local known, version = {}, nil

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ How many the player has of each item in their bag. Only for what the plate shows, the server counts for itself
---@param item string|nil an item whose uses the core counts
---@return table<string, integer> counts by the name of the item
---@return table[] pieces of that item: { { name, left, max, count }, ... }, empty for a core that does not count
function Config.FrameworkBag(item)
    local out, list = {}, {}
    if item then
        local ok, new, now = pcall(function()
            return exports.raven_core:GetItemPieces(version)
        end)
        if ok and now ~= version then
            known, version = new or {}, now
        end
    end
    for _, entry in pairs(ESX.GetPlayerData().inventory or {}) do
        local count, piece = math.floor(tonumber(entry.count) or 0), known[entry.name]
        out[entry.name] = count
        if piece and piece.base == item then
            list[#list + 1] = { name = entry.name, left = piece.left, max = piece.max, count = count }
        end
    end
    return out, list
end
