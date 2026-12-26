local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        --@ Handed to your hooks as it is
        raw = xPlayer,
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        job = xPlayer.job and { name = xPlayer.job.name, grade = xPlayer.job.grade, onDuty = xPlayer.job.onDuty } or nil,
        --@ True while the player is leaving, money is not paid to a player in that state
        leaving = function()
            return xPlayer.dropping == true
        end,
        name = function()
            return xPlayer.getName()
        end,
        --@ Money in an account, nil when the account does not exist
        money = function(account)
            local acc = xPlayer.getAccount(account)
            return acc and acc.money or nil
        end,
        addMoney = function(account, amount, reason)
            return xPlayer.addAccountMoney(account, amount, reason)
        end,
        --@ False when the money could not be taken
        removeMoney = function(account, amount, reason)
            return xPlayer.removeAccountMoney(account, amount, reason) ~= false
        end,
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and held.count or 0
        end,
    }
end

--@ The player as raven_garage reads them. fields limits what the core builds, nil builds everything
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

function Config.FrameworkPlayerByIdentifier(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and read(xPlayer) or nil
end

--@ Player ids of everyone who has a character loaded
function Config.FrameworkOnline()
    return ESX.GetExtendedPlayers(nil, nil, true)
end

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_garage:notify", playerId, notice.pack(key, kind, ...))
end

---@param actor number|string|nil who did it, a server id or an identifier
---@param plate string|nil the car it is about, raven_logs finds the line again by its plate
---@param target number|string|nil who it was done to
function Config.FrameworkLog(title, message, actor, plate, target)
    local how = Config.Logs and Config.Logs[title]
    if how ~= false then
        pcall(ESX.DiscordLog, Config.LogName, title, type(how) == "string" and how or "default", message, actor,
            { refs = plate and { "plate:" .. plate } or nil, target = target })
    end
end

--@ 1234567 as text, for example "1,234,567"
function Config.FrameworkMoneyText(amount)
    return ESX.Math.GroupDigits(amount)
end

--@ Spawns a vehicle on the server and returns its network id. vehicleType is one of Config.SpawnTypes, or nil
function Config.FrameworkSpawnVehicle(model, coords, heading, props, vehicleType)
    return ESX.OneSync.SpawnVehicle(model, coords, heading, props, nil, vehicleType)
end

--@ Registers an admin command that takes a player. run(adminIdentifier or nil for the console, target)
function Config.FrameworkAdminCommand(command, help, run)
    ESX.RegisterCommand(command, Config.AdminGroup or "admin", function(xPlayer, args)
        if args.playerId then
            run(xPlayer and xPlayer.identifier or nil, read(args.playerId))
        end
    end, true, {
        help = help,
        validate = false,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
        },
    })
end
