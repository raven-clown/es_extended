local ESX = exports.raven_core:getSharedObject()

--@ The player as raven_trunk reads them. fields limits what the core builds, nil builds everything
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
        admin = function()
            return xPlayer.isAdmin()
        end,
        name = function()
            return xPlayer.getName()
        end,
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and held.count or 0
        end,
        freeWeight = function()
            return xPlayer.getMaxWeight() - xPlayer.getWeight()
        end,
        give = function(item, count)
            return xPlayer.addInventoryItem(item, count)
        end,
    }
end

--@ True for a dead player, asked when Config.UseWhileDead is false. A server that keeps the ped of a downed player alive answers here
function Config.FrameworkDead(playerId)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and DoesEntityExist(ped) and GetEntityHealth(ped) <= 0
end

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_trunk:notify", playerId, notice.pack(key, kind, ...))
end
