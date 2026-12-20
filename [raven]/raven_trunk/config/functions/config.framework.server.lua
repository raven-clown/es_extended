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

function Config.FrameworkNotify(playerId, text, kind)
    TriggerClientEvent(Config.EventRoute.notify, playerId, text, kind)
end
