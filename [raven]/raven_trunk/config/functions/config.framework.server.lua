local ESX = exports.raven_core:getSharedObject()

--@ The player as raven_trunk reads them. fields limits what the core builds, nil builds everything
---@param playerId integer the server id of the player
---@param fields string[]|nil what to read, nil for everything
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    if not xPlayer then
        return nil
    end
    return {
        --@ Handed to the storage library and to your hooks as it is
        raw = xPlayer,
        identifier = xPlayer.identifier,
        job = xPlayer.job and xPlayer.job.name,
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
        ---@return number the weight that still fits
        freeWeight = function()
            return xPlayer.getMaxWeight() - xPlayer.getWeight()
        end,
        ---@param item string the name of the item
        ---@param count integer how many
        ---@return boolean false when it was refused
        give = function(item, count)
            return xPlayer.addInventoryItem(item, count)
        end,
    }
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
    TriggerClientEvent("raven_trunk:notify", playerId, notice.pack(key, kind, ...))
end
