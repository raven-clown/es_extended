local ESX = exports.raven_core:getSharedObject()

--@ The core as raven_admin uses it. Rewrite the bodies for another framework, nothing else in the server folder calls it

local function read(xPlayer)
    return {
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        --@ { name, grade }
        job = xPlayer.job,
        --@ True while the last save of a player who left is running. Nothing is given to or taken from them then
        leaving = xPlayer.dropping == true,
        ---@return string the name of the character
        name = function()
            return xPlayer.getName()
        end,
        ---@return string the group of the player, for example "admin"
        group = function()
            return xPlayer.getGroup()
        end,
        ---@param group string the name of the group
        setGroup = function(group)
            xPlayer.setGroup(group)
        end,
        ---@param coords vector3 the place in the world
        setCoords = function(coords)
            xPlayer.setCoords(coords)
        end,
        ---@param job string the name of the job
        ---@param grade integer the grade of the job
        setJob = function(job, grade)
            xPlayer.setJob(job, grade)
        end,

        --@ { { name, label, count } }
        ---@return table[]
        items = function()
            local out = {}
            for _, item in pairs(xPlayer.getInventory()) do
                if item.count and item.count > 0 then
                    out[#out + 1] = { name = item.name, label = item.label, count = item.count }
                end
            end
            return out
        end,
        ---@param item string the name of the item
        ---@return integer how many the player holds
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and tonumber(held.count) or 0
        end,
        --@ True when the items were added. Staff go past the item limit
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it was refused
        addItem = function(item, amount, reason)
            return xPlayer.addInventoryItem(item, amount, reason, true) and true or false
        end,
        ---@param item string the name of the item
        ---@param amount integer how much
        ---@param reason string|nil what the log says
        ---@return boolean false when it could not be taken
        removeItem = function(item, amount, reason)
            return xPlayer.removeInventoryItem(item, amount, reason) ~= false
        end,
        --@ Sends the new items to the player now instead of with the next update
        flush = function()
            if xPlayer.flushInventory then
                xPlayer.flushInventory()
            end
        end,

        --@ { { name, label, money } }
        ---@return table[]
        accounts = function()
            return xPlayer.getAccounts()
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string what the log says
        ---@return boolean
        setMoney = function(account, amount, reason)
            return xPlayer.setAccountMoney(account, amount, reason) ~= false
        end,
        ---@param account string the account: "money", "bank" or "black_money"
        ---@param amount integer how much
        ---@param reason string what the log says
        ---@return boolean
        addMoney = function(account, amount, reason)
            return xPlayer.addAccountMoney(account, amount, reason) ~= false
        end,

        --@ { { name, label, ammo } }
        ---@return table[]
        weapons = function()
            return xPlayer.getLoadout()
        end,
        ---@param weapon string the name of the weapon
        ---@return boolean
        hasWeapon = function(weapon)
            return xPlayer.hasWeapon(weapon) and true or false
        end,
        ---@param weapon string the name of the weapon
        ---@param ammo integer the rounds in it
        addWeapon = function(weapon, ammo)
            xPlayer.addWeapon(weapon, ammo)
        end,
        ---@param weapon string the name of the weapon
        removeWeapon = function(weapon)
            xPlayer.removeWeapon(weapon)
        end,
        ---@param weapon string the name of the weapon
        ---@param ammo integer how many rounds
        addAmmo = function(weapon, ammo)
            xPlayer.addWeaponAmmo(weapon, ammo)
        end,
        ---@param weapon string the name of the weapon
        ---@param ammo integer how many rounds
        removeAmmo = function(weapon, ammo)
            xPlayer.removeWeaponAmmo(weapon, ammo)
        end,
        --@ Weapons still saved on the player that are no longer in the weapon list: { [name] = data } or nil
        retiredWeapons = xPlayer.unknownLoadout,
    }
end

--@ The player as raven_admin reads them. Every hook that gets a player gets this table
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and read(xPlayer) or nil
end

---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerByIdentifier(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and read(xPlayer) or nil
end

--@ Everyone who has a character loaded
---@return table[] the players as Config.FrameworkPlayer reads them
function Config.FrameworkPlayers()
    local out = {}
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        out[#out + 1] = read(xPlayer)
    end
    return out
end

--@ Player ids of everyone who has a character loaded
---@return integer[] the server ids
function Config.FrameworkOnline()
    return ESX.GetExtendedPlayers(nil, nil, true)
end

--@ Lists ---------------------------------------------------------------------------------------------------------------

--@ { [name] = { label } }
---@return table { [name] = { label } }, empty while they are still loading
function Config.FrameworkItems()
    return ESX.GetItems() or {}
end

--@ { { name, label, ammo } }, ammo is nil for a weapon without it
---@return table[]
function Config.FrameworkWeapons()
    return ESX.GetWeaponList() or {}
end

---@param name string the name of the weapon
---@return string|nil
function Config.FrameworkWeaponLabel(name)
    return ESX.GetWeaponLabel(name)
end

--@ { { name, label } }
---@return table[]
function Config.FrameworkAccounts()
    return ESX.GetConfig("Accounts") or {}
end

--@ { [name] = { label, grades = { [grade] = { label } } } }
---@return table<string, table>
function Config.FrameworkJobs()
    return ESX.GetJobs() or {}
end

---@param job string the name of the job
---@param grade integer the grade of the job
---@return boolean
function Config.FrameworkJobExists(job, grade)
    return ESX.DoesJobExist(job, grade)
end

--@ Most ammo a weapon can hold
---@return integer|nil
function Config.FrameworkMaxAmmo()
    return tonumber(ESX.GetConfig("MaxAmmo"))
end

--@ Protection ---------------------------------------------------------------------------------------------------------

--@ Tells the anticheat to leave one check of a player alone for ms (-1 = until told otherwise, 0 = check again)
---@param playerId integer the server id of the player
---@param ms integer how long, in milliseconds
---@param check string the name of the check, for example "movement"
function Config.FrameworkExempt(playerId, ms, check)
    if GetResourceState("raven_core") == "started" then
        pcall(function()
            exports.raven_core:setAntiCheatExempt(playerId, ms, check)
        end)
    end
end

--@ The place the framework saves for a player who watches somebody, because they are under that player meanwhile. It is
--@ told again every few seconds, and once more with a short time at the end. Needs raven_core 3.23.0, an older one saves
--@ where the player really is
---@param playerId integer the server id of the player
---@param place vector4 where they stood before
---@param ms integer how long it counts from now, in milliseconds
---@param dimension integer|nil their own dimension while they watch, so commands of the framework use this place too
function Config.FrameworkKeepPlace(playerId, place, ms, dimension)
    if GetResourceState("raven_core") == "started" then
        pcall(function()
            exports.raven_core:keepPosition(playerId, place, ms, dimension)
        end)
    end
end

--@ Tells the core that a player is frozen, so events of other resources refuse them
---@param playerId integer the server id of the player
---@param on boolean true while they are frozen
function Config.FrameworkFrozen(playerId, on)
    if GetResourceState("raven_core") == "started" then
        pcall(function()
            exports.raven_core:setFrozen(playerId, on)
        end)
    end
end

--@ Dimensions ---------------------------------------------------------------------------------------------------------

--@ Moves a player to a routing bucket. False when the framework has no dimensions, then the panel does it itself
---@param playerId integer the server id of the player
---@param bucket integer the number of the dimension
---@param coords vector3 the place in the world
---@return boolean
function Config.FrameworkSetDimension(playerId, bucket, coords)
    local ok, moved = pcall(function()
        return exports.raven_core:setDimension(playerId, bucket, { force = true, vehicles = "leave", coords = coords })
    end)
    return ok and moved and true or false
end

--@ { { name, label, bucket, count, instanced } }, shown as choices in the panel
---@return table[]
function Config.FrameworkDimensions()
    local ok, list = pcall(function()
        return exports.raven_core:getDimensions()
    end)
    return ok and type(list) == "table" and list or {}
end

--@ Characters that are not in game --------------------------------------------------------------------------------------

--@ Keeps a character from loading for ms while it is edited. Returns a number to give back later, a word that says why
--@ not ("online", "loading", "busy", "bad"), or nil when the framework cannot do this
---@param identifier string the identifier of the character
---@param ms integer the time in milliseconds
---@return integer|string|nil
function Config.FrameworkHold(identifier, ms)
    local ok, token = pcall(function()
        return exports.raven_core:holdCharacter(identifier, ms)
    end)
    if not ok or token == true then
        return nil
    end
    return token
end

--@ True while the hold is still ours, and longer by ms
---@param identifier string the identifier of the character
---@param token integer the number Config.FrameworkHold gave
---@param ms integer the time in milliseconds
---@return boolean
function Config.FrameworkRenew(identifier, token, ms)
    local ok, still = pcall(function()
        return exports.raven_core:renewCharacter(identifier, token, ms)
    end)
    return ok and still == true
end

---@param identifier string the identifier of the character
---@param token integer the number Config.FrameworkHold gave
function Config.FrameworkRelease(identifier, token)
    pcall(function()
        exports.raven_core:releaseCharacter(identifier, token)
    end)
end

--@ Writes a change of a character that is not in game to the money and item history of the core
--@ entry = { holder, kind, name, delta, after, reason }
---@param entry table { holder, kind, name, delta, after, reason }
function Config.FrameworkLedger(entry)
    pcall(function()
        exports.raven_core:ledgerHolder(entry)
    end)
end

--@ Actions ------------------------------------------------------------------------------------------------------------

--@ Fills hunger, thirst and every other status, after a heal or revive
---@param playerId integer the server id of the player
function Config.FrameworkFillStatuses(playerId)
    pcall(function()
        for name in pairs(exports.raven_core:getStatuses(playerId) or {}) do
            exports.raven_core:setStatus(playerId, name, 1e12)
        end
    end)
end

--@ Saves everyone, then calls done(true or false)
---@param done fun(ok: boolean)
function Config.FrameworkSaveAll(done)
    exports.raven_core:SavePlayers(done, true)
end

--@ A plate no vehicle uses, starting with these letters
---@param letters string|nil what the plate starts with, nil for the usual
---@return string|nil
function Config.FrameworkPlate(letters)
    return exports.raven_core:generatePlate(letters)
end

--@ Spawns a vehicle and calls done(network id)
---@param model integer|string the model
---@param coords vector3 the place in the world
---@param heading number the direction it looks, in degrees
---@param plate string the plate of the vehicle
---@param done fun(netId: integer|nil)
function Config.FrameworkSpawnVehicle(model, coords, heading, plate, done)
    ESX.OneSync.SpawnVehicle(model, coords, heading, { plate = plate }, done)
end

--@ Messages and logs ----------------------------------------------------------------------------------------------------

--@ Answers Config.FrameworkAsk of the client. run(playerId, answer, ...)
---@param name string the name of the question
---@param run fun(playerId: integer, answer: fun(...: any), ...: any)
function Config.FrameworkAnswer(name, run)
    ESX.RegisterServerCallback(name, run)
end

local notice = RavenNotice.new(Locale)

--@ A text of config.locale.lua as the number that is sent instead of it. Text that is not in the locale is sent as it is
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
    TriggerClientEvent("raven_admin:notify", playerId, notice.pack(key, kind, ...))
end

--@ Every staff action. entry = { event, title, message, actor, target, fields, shot }, by is the name of the staff member.
--@ Goes to raven_logs when it runs, and to the server console (config/console.lua of raven_core, category staff)
---@param entry table { event, title, message, actor, target, fields, shot }
---@param by string the name of the staff member, "system" for the server
function Config.FrameworkLog(entry, by)
    if Config.Logs and Config.Logs[entry.title] == false then
        return
    end
    --@ Bans by the protection have a cheat line of their own
    if not tostring(entry.event):find("^admin:autoban") then
        Console.staff("actions", "%s, %s: %s", by or "the server", entry.title, entry.message or "")
    end
    if GetResourceState("raven_logs") == "started" then
        entry.category = Config.LogCategory
        pcall(function()
            exports.raven_logs:log(entry)
        end)
    end
end
