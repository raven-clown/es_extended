local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        --@ Handed to the storage library as it is
        raw = xPlayer,
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        job = xPlayer.job and xPlayer.job.name,
        grade = xPlayer.job and xPlayer.job.grade,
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
    }
end

--@ The player as raven_vault reads them. fields limits what the core builds, nil builds everything
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

function Config.FrameworkNotify(playerId, text, kind)
    TriggerClientEvent(Config.EventRoute.notify, playerId, text, kind)
end

--@ The command admins use to open a player's personal vault. run(admin, target, vaultKey)
function Config.FrameworkAdminCommand(command, run)
    ESX.RegisterCommand(command, "admin", function(xPlayer, args)
        if xPlayer then
            run(read(xPlayer), args.playerId and read(args.playerId), args.vault)
        end
    end, false, {
        help = "Open a player's personal vault",
        validate = false,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
            { name = "vault", help = "Vault name (default personal)", type = "string" },
        },
    })
end
