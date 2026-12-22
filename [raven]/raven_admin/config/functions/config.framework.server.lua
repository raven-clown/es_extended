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
        name = function()
            return xPlayer.getName()
        end,
        group = function()
            return xPlayer.getGroup()
        end,
        setGroup = function(group)
            xPlayer.setGroup(group)
        end,
        setCoords = function(coords)
            xPlayer.setCoords(coords)
        end,
        setJob = function(job, grade)
            xPlayer.setJob(job, grade)
        end,

        --@ { { name, label, count } }
        items = function()
            local out = {}
            for _, item in pairs(xPlayer.getInventory()) do
                if item.count and item.count > 0 then
                    out[#out + 1] = { name = item.name, label = item.label, count = item.count }
                end
            end
            return out
        end,
        count = function(item)
            local held = xPlayer.getInventoryItem(item)
            return held and tonumber(held.count) or 0
        end,
        --@ True when the items were added. Staff go past the item limit
        addItem = function(item, amount, reason)
            return xPlayer.addInventoryItem(item, amount, reason, true) and true or false
        end,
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
        accounts = function()
            return xPlayer.getAccounts()
        end,
        setMoney = function(account, amount, reason)
            return xPlayer.setAccountMoney(account, amount, reason) ~= false
        end,
        addMoney = function(account, amount, reason)
            return xPlayer.addAccountMoney(account, amount, reason) ~= false
        end,

        --@ { { name, label, ammo } }
        weapons = function()
            return xPlayer.getLoadout()
        end,
        hasWeapon = function(weapon)
            return xPlayer.hasWeapon(weapon) and true or false
        end,
        addWeapon = function(weapon, ammo)
            xPlayer.addWeapon(weapon, ammo)
        end,
        removeWeapon = function(weapon)
            xPlayer.removeWeapon(weapon)
        end,
        addAmmo = function(weapon, ammo)
            xPlayer.addWeaponAmmo(weapon, ammo)
        end,
        removeAmmo = function(weapon, ammo)
            xPlayer.removeWeaponAmmo(weapon, ammo)
        end,
        --@ Weapons still saved on the player that are no longer in the weapon list: { [name] = data } or nil
        retiredWeapons = xPlayer.unknownLoadout,
    }
end

--@ The player as raven_admin reads them. Every hook that gets a player gets this table
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and read(xPlayer) or nil
end

function Config.FrameworkPlayerByIdentifier(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and read(xPlayer) or nil
end

--@ Everyone who has a character loaded
function Config.FrameworkPlayers()
    local out = {}
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        out[#out + 1] = read(xPlayer)
    end
    return out
end

--@ Player ids of everyone who has a character loaded
function Config.FrameworkOnline()
    return ESX.GetExtendedPlayers(nil, nil, true)
end

--@ Lists ---------------------------------------------------------------------------------------------------------------

--@ { [name] = { label } }
function Config.FrameworkItems()
    return ESX.GetItems() or {}
end

--@ { { name, label, ammo } }, ammo is nil for a weapon without it
function Config.FrameworkWeapons()
    return ESX.GetWeaponList() or {}
end

function Config.FrameworkWeaponLabel(name)
    return ESX.GetWeaponLabel(name)
end

--@ { { name, label } }
function Config.FrameworkAccounts()
    return ESX.GetConfig("Accounts") or {}
end

--@ { [name] = { label, grades = { [grade] = { label } } } }
function Config.FrameworkJobs()
    return ESX.GetJobs() or {}
end

function Config.FrameworkJobExists(job, grade)
    return ESX.DoesJobExist(job, grade)
end

--@ Most ammo a weapon can hold
function Config.FrameworkMaxAmmo()
    return tonumber(ESX.GetConfig("MaxAmmo"))
end

--@ Protection ---------------------------------------------------------------------------------------------------------

--@ Tells the anticheat to leave one check of a player alone for ms (-1 = until told otherwise, 0 = check again)
function Config.FrameworkExempt(playerId, ms, check)
    if GetResourceState("raven_core") == "started" then
        pcall(function()
            exports.raven_core:setAntiCheatExempt(playerId, ms, check)
        end)
    end
end

--@ Tells the core that a player is frozen, so events of other resources refuse them
function Config.FrameworkFrozen(playerId, on)
    if GetResourceState("raven_core") == "started" then
        pcall(function()
            exports.raven_core:setFrozen(playerId, on)
        end)
    end
end

--@ Dimensions ---------------------------------------------------------------------------------------------------------

--@ Moves a player to a routing bucket. False when the framework has no dimensions, then the panel does it itself
function Config.FrameworkSetDimension(playerId, bucket, coords)
    local ok, moved = pcall(function()
        return exports.raven_core:setDimension(playerId, bucket, { force = true, vehicles = "leave", coords = coords })
    end)
    return ok and moved and true or false
end

--@ { { name, label, bucket, count, instanced } }, shown as choices in the panel
function Config.FrameworkDimensions()
    local ok, list = pcall(function()
        return exports.raven_core:getDimensions()
    end)
    return ok and type(list) == "table" and list or {}
end

--@ Characters that are not in game --------------------------------------------------------------------------------------

--@ Keeps a character from loading for ms while it is edited. Returns a number to give back later, a word that says why
--@ not ("online", "loading", "busy", "bad"), or nil when the framework cannot do this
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
function Config.FrameworkRenew(identifier, token, ms)
    local ok, still = pcall(function()
        return exports.raven_core:renewCharacter(identifier, token, ms)
    end)
    return ok and still == true
end

function Config.FrameworkRelease(identifier, token)
    pcall(function()
        exports.raven_core:releaseCharacter(identifier, token)
    end)
end

--@ Writes a change of a character that is not in game to the money and item history of the core
--@ entry = { holder, kind, name, delta, after, reason }
function Config.FrameworkLedger(entry)
    pcall(function()
        exports.raven_core:ledgerHolder(entry)
    end)
end

--@ Actions ------------------------------------------------------------------------------------------------------------

--@ Fills hunger, thirst and every other status, after a heal or revive
function Config.FrameworkFillStatuses(playerId)
    pcall(function()
        for name in pairs(exports.raven_core:getStatuses(playerId) or {}) do
            exports.raven_core:setStatus(playerId, name, 1e12)
        end
    end)
end

--@ Saves everyone, then calls done(true or false)
function Config.FrameworkSaveAll(done)
    exports.raven_core:SavePlayers(done, true)
end

--@ A plate no vehicle uses, starting with these letters
function Config.FrameworkPlate(letters)
    return exports.raven_core:generatePlate(letters)
end

--@ Spawns a vehicle and calls done(network id)
function Config.FrameworkSpawnVehicle(model, coords, heading, plate, done)
    ESX.OneSync.SpawnVehicle(model, coords, heading, { plate = plate }, done)
end

--@ Messages and logs ----------------------------------------------------------------------------------------------------

--@ Answers Config.FrameworkAsk of the client. run(playerId, answer, ...)
function Config.FrameworkAnswer(name, run)
    ESX.RegisterServerCallback(name, run)
end

local notice = RavenNotice.new(Locale)

--@ A text of config.locale.lua as the number that is sent instead of it. Text that is not in the locale is sent as it is
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text of config.locale.lua, the client shows it with Config.Hooks.Notify in config.functions.client.lua
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_admin:notify", playerId, notice.pack(key, kind, ...))
end

--@ Every staff action. entry = { event, title, message, actor, target, fields, shot }, by is the name of the staff member.
--@ Goes to raven_logs when it runs, and to the server console (config/console.lua of raven_core, category staff)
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
