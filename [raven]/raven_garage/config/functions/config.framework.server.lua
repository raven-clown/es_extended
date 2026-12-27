local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    return {
        --@ Handed to your hooks as it is
        raw = xPlayer,
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        job = xPlayer.job and { name = xPlayer.job.name, grade = xPlayer.job.grade, onDuty = xPlayer.job.onDuty } or nil,
        --@ True while the player is leaving, money is not paid to a player in that state
        ---@return boolean
        leaving = function()
            return xPlayer.dropping == true
        end,
        ---@return string the name of the character
        name = function()
            return xPlayer.getName()
        end,
        --@ Money in an account, nil when the account does not exist
        ---@param account string the account: "money", "bank" or "black_money"
        ---@return number|nil nil when there is no such account
        money = function(account)
            local acc = xPlayer.getAccount(account)
            return acc and acc.money or nil
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it was refused
        addMoney = function(account, amount, reason)
            return xPlayer.addAccountMoney(account, amount, reason)
        end,
        --@ False when the money could not be taken
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it could not be taken
        removeMoney = function(account, amount, reason)
            return xPlayer.removeAccountMoney(account, amount, reason) ~= false
        end,
        ---@param item string the name of the item
        ---@return integer how many the player holds
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and held.count or 0
        end,
    }
end

--@ The player as raven_garage reads them. fields limits what the core builds, nil builds everything
---@param playerId integer the server id of the player
---@param fields string[]|nil what to read, nil for everything
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, fields)
    local xPlayer = ESX.GetPlayerFromId(playerId, fields)
    return xPlayer and read(xPlayer) or nil
end

---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerByIdentifier(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and read(xPlayer) or nil
end

--@ Player ids of everyone who has a character loaded
---@return integer[] the server ids
function Config.FrameworkOnline()
    return ESX.GetExtendedPlayers(nil, nil, true)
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
    TriggerClientEvent("raven_garage:notify", playerId, notice.pack(key, kind, ...))
end

---@param title string the heading, also the key in Config.Logs
---@param message string what happened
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
---@param amount integer how much
---@return string
function Config.FrameworkMoneyText(amount)
    return ESX.Math.GroupDigits(amount)
end

--@ Spawns a vehicle on the server and returns its network id. vehicleType is one of Config.SpawnTypes, or nil
---@param model integer|string the model
---@param coords vector3 the place in the world
---@param heading number the direction it looks, in degrees
---@param props table the look of the vehicle: colours, parts and so on
---@param vehicleType string|nil one of Config.SpawnTypes
---@return integer|nil the network id, nil when it did not work
function Config.FrameworkSpawnVehicle(model, coords, heading, props, vehicleType)
    return ESX.OneSync.SpawnVehicle(model, coords, heading, props, nil, vehicleType)
end

--@ Registers an admin command that takes a player. run(adminIdentifier or nil for the console, target)
---@param command string the name of the command
---@param help string what it does, for the chat
---@param run fun(adminIdentifier: string|nil, target: table) adminIdentifier is nil for the console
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
