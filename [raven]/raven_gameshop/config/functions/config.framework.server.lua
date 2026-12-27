local ESX = exports.raven_core:getSharedObject()

local function weapon(xPlayer, name)
    local _, held = xPlayer.getWeapon(name)
    return held and { ammo = held.ammo or 0, tint = held.tintIndex, components = held.components } or nil
end

--@ The functions of config.custom.server.lua for what another script keeps
local function custom(name, act)
    local entry = (Config.CustomActions or {})[name]
    return type(entry) == "table" and type(entry[act]) == "function" and entry[act] or nil
end

--@ thing = { kind = "item" | "weapon" | "account" | "custom", name, count, ammo }
local function read(xPlayer)
    local self = {
        source = xPlayer.source,
        identifier = xPlayer.identifier,
        job = xPlayer.job and xPlayer.job.name,
        grade = xPlayer.job and xPlayer.job.grade,
    }

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    --@ How much of it the player has. A weapon is 1 or 0
    ---@param kind string "item", "account" or "weapon"
    ---@param name string its name
    ---@return integer how much, a weapon is 1 or 0
    function self.count(kind, name)
        if kind == "weapon" then
            return xPlayer.hasWeapon(name) and 1 or 0
        end
        if kind == "account" then
            local account = xPlayer.getAccount(name)
            return account and math.floor(account.money) or 0
        end
        if kind == "custom" then
            return math.floor(tonumber(custom(name, "get")(xPlayer.source)) or 0)
        end
        local held = xPlayer.getInventoryItem(name)
        return held and held.count or 0
    end

    ---@return number weight, number most
    function self.weight()
        return xPlayer.getWeight(), xPlayer.getMaxWeight()
    end

    ---@param thing table { kind, name, count }
    ---@param reason string what the log says
    ---@return boolean taken, table|nil weapon What give needs to hand the same weapon back
    function self.take(thing, reason)
        if thing.kind == "account" then
            return xPlayer.removeAccountMoney(thing.name, thing.count, reason) == true
        end
        if thing.kind == "custom" then
            return custom(thing.name, "take")(xPlayer.source, thing.count, reason) ~= false
        end
        if thing.kind == "weapon" then
            local held = weapon(xPlayer, thing.name)
            if not held then
                return false
            end
            xPlayer.removeWeapon(thing.name)
            return not xPlayer.hasWeapon(thing.name), held
        end
        return xPlayer.removeInventoryItem(thing.name, thing.count, reason) == true
    end

    ---@param thing table { kind, name, count }
    ---@param reason string what the log says
    ---@param held table|nil The weapon as take returned it
    ---@param force boolean|nil Ignores weight and limits
    ---@return boolean
    function self.give(thing, reason, held, force)
        if thing.kind == "account" then
            return xPlayer.addAccountMoney(thing.name, thing.count, reason) == true
        end
        if thing.kind == "custom" then
            return custom(thing.name, "give")(xPlayer.source, thing.count, reason) ~= false
        end
        if thing.kind == "weapon" then
            if xPlayer.hasWeapon(thing.name) then
                return false
            end
            held = held or { ammo = thing.ammo }
            xPlayer.addWeapon(thing.name, held.ammo or 0)
            if held.tint and held.tint > 0 then
                xPlayer.setWeaponTint(thing.name, held.tint)
            end
            for i = 1, #(held.components or {}) do
                xPlayer.addWeaponComponent(thing.name, held.components[i])
            end
            return xPlayer.hasWeapon(thing.name)
        end
        return xPlayer.addInventoryItem(thing.name, thing.count, reason, force) == true
    end

    return self
end

local TRADE <const> = {
    "source", "identifier", "job", "getName", "getInventoryItem", "addInventoryItem", "removeInventoryItem", "getAccount",
    "addAccountMoney", "removeAccountMoney", "getWeapon", "hasWeapon", "addWeapon", "removeWeapon", "setWeaponTint",
    "addWeaponComponent", "getWeight", "getMaxWeight",
}
local LOOK <const> = { "source", "identifier", "job" }

--@ The player as raven_gameshop reads them, or nil without a character. look = true is enough to see who it is and in which
--@ job, the functions above do not work then
---@param playerId integer the server id of the player
---@param look boolean|nil true is enough to see who it is and in which job
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, look)
    local xPlayer = ESX.GetPlayerFromId(playerId, look and LOOK or TRADE)
    return xPlayer and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

--@ True when the player meets the require field of a set or machine, for example { groups = { vip = true }, duty = true }
---@param playerId integer the server id of the player
---@param require table the rule, for example { jobs = { police = 0 } }
---@return boolean true when the player meets it
function Config.FrameworkAllowed(playerId, require)
    return (exports.raven_core:meetsRequirement(playerId, require)) == true
end

--@ True once the items are loaded. Later the events in itemsChanged of config.events.lua tell
---@return boolean true once the items are loaded
function Config.FrameworkReady()
    return exports.raven_core:isReady() == true
end

--@ Every item as { [name] = { label, weight, limit } }
---@return table|nil { [name] = anything }, nil while they are still loading
function Config.FrameworkItems()
    return ESX.GetItems()
end

--@ True when the framework knows an account or a weapon, or the functions of a custom thing are there. Used to check the
--@ config on start
---@param kind string "account" or "weapon"
---@param name string its name
---@return boolean true when there is one
function Config.FrameworkKnows(kind, name)
    if kind == "custom" then
        return custom(name, "get") ~= nil and custom(name, "take") ~= nil and custom(name, "give") ~= nil
    end
    if kind == "account" then
        for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
            if account.name == name then
                return true
            end
        end
        return false
    end
    return ESX.GetWeaponFromHash(name) ~= nil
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

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_gameshop:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor number|string|nil A player id or an identifier
---@param fields table|nil { { name, value }, ... }
---@param data table|nil The same for searching in raven_logs
function Config.FrameworkLog(title, message, actor, fields, data)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "gameshop:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
                fields = fields,
                data = data,
            })
        end)
        if ok then
            return
        end
    end
    for _, field in ipairs(fields or {}) do
        message = ("%s\n%s: %s"):format(message, field.name, field.value)
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor)
end

--@ Calls run(playerId) when the player uses the item
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ A number plate no other vehicle has. Waits for the database
---@param letters integer|nil how many letters it starts with, nil for the usual
---@return string|nil
function Config.FrameworkPlate(letters)
    return exports.raven_core:generatePlate(letters)
end

--@ Tells the anti-cheat of the core that somebody used a machine from far away or sent the slip of another player. What happens then is set there in Actions as "gameshop".
--@ Return false when nobody was told, the console then has a line about it
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
---@return boolean false when nobody was told
function Config.FrameworkFlag(playerId, detail)
    if GetResourceState("raven_core") ~= "started" then
        return false
    end
    --@ raven_core before 3.11.0 has no report. flag would follow Action there and could ban
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "gameshop", detail)
    end)
    return ok and taken == true
end
