--@ Where the server finds players, their money and their bag. Change this file to use another framework.
--@ One rule has to hold: hand, unhand and mark change the player in memory, and FrameworkSave writes money, things and marks of the
--@ player together in one command. That is how a reward survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_rewards"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier }
    --@ Whose time and rewards these are
    self.owner = Config.Owner == "character" and xPlayer.identifier or xPlayer.owner or ESX.GetIdentifier(xPlayer.source) or xPlayer.identifier

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@return string
    function self.group()
        return xPlayer.getGroup()
    end

    --@ How many of a thing the player has. A weapon is there or not
    ---@param thing table { kind = "item", "account" or "weapon", name }
    ---@return integer
    function self.count(thing)
        if thing.kind == "account" then
            local entry = xPlayer.getAccount(thing.name)
            return entry and math.floor(tonumber(entry.money) or 0) or 0
        elseif thing.kind == "weapon" then
            return xPlayer.hasWeapon(thing.name) and 1 or 0
        end
        local held = xPlayer.getInventoryItem(thing.name)
        return held and tonumber(held.count) or 0
    end

    --@ Whether all of them fit together: weight, the limit of each item, and a weapon only once
    ---@param things table[] { { kind, name, count }, ... }
    ---@return string|nil why A key of config.locale.lua when they do not
    function self.fits(things)
        local weight, most, counts = xPlayer.getWeight(), xPlayer.getMaxWeight(), {}
        for _, thing in ipairs(things) do
            local key = thing.kind .. ":" .. thing.name
            counts[key] = (counts[key] or 0) + thing.count
            if thing.kind == "item" then
                local item = xPlayer.getInventoryItem(thing.name)
                if not item then
                    return "gone"
                end
                local limit = tonumber(item.limit) or -1
                weight = weight + (tonumber(item.weight) or 0) * thing.count
                if weight > most or limit >= 0 and (tonumber(item.count) or 0) + counts[key] > limit then
                    return "no_space"
                end
            elseif thing.kind == "weapon" then
                if counts[key] > 1 or xPlayer.hasWeapon(thing.name) then
                    return "have_weapon"
                end
            elseif not xPlayer.getAccount(thing.name) then
                return "gone"
            end
        end
    end

    ---@param thing table { kind, name, ammo }
    ---@param count integer how many
    ---@param reason string what the log says
    function self.hand(thing, count, reason)
        if thing.kind == "item" then
            xPlayer.addInventoryItem(thing.name, count, reason)
        elseif thing.kind == "account" then
            xPlayer.addAccountMoney(thing.name, count, reason)
        else
            xPlayer.addWeapon(thing.name, thing.ammo or 0)
        end
    end

    --@ Takes back what was handed out a moment ago
    ---@param thing table { kind, name, ammo }
    ---@param count integer how many
    ---@param reason string what the log says
    function self.unhand(thing, count, reason)
        if thing.kind == "item" then
            xPlayer.removeInventoryItem(thing.name, count, reason)
        elseif thing.kind == "account" then
            xPlayer.removeAccountMoney(thing.name, count, reason)
        else
            xPlayer.removeWeapon(thing.name)
        end
    end

    --@ Numbers that are saved in the same row as the bag, see shared/domain/marks.lua of raven_lib
    ---@return integer[]
    function self.marks()
        return RavenMarks.read(xPlayer.getMeta()[MARKS])
    end

    ---@param marks integer[] empty takes them away
    function self.mark(marks)
        if #marks > 0 then
            xPlayer.setMeta(MARKS, marks)
        elseif xPlayer.getMeta()[MARKS] ~= nil then
            xPlayer.clearMeta(MARKS)
        end
    end

    return self
end

--@ The player as raven_rewards reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

--@ Whether somebody gets the premium rewards because of what they carry or their group. What was given with givePremium counts as well
---@param player table of Config.FrameworkPlayer
---@return boolean
function Config.FrameworkPremium(player)
    local rule = type(Config.Premium) == "table" and Config.Premium or {}
    if type(rule.item) == "string" and rule.item ~= "" and player.count({ kind = "item", name = rule.item }) > 0 then
        return true
    end
    local group = player.group()
    for _, name in ipairs(type(rule.groups) == "table" and rule.groups or {}) do
        if name == group then
            return true
        end
    end
    return false
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_rewards reads the marks from the database afterwards
---@param playerId integer the server id of the player
function Config.FrameworkSave(playerId)
    local done, over = promise.new(), false
    local function finish()
        if not over then
            over = true
            done:resolve(true)
        end
    end
    exports.raven_core:SavePlayer(playerId, finish)
    SetTimeout(SAVE_MOST, finish)
    Citizen.Await(done)
end

--@ True while raven_inventory holds the player: hands up, searched or robbed. Stopped or failing never blocks
---@param playerId integer the server id of the player
---@return boolean true while the player can not move items
function Config.FrameworkLocked(playerId)
    if GetResourceState("raven_inventory") ~= "started" then
        return false
    end
    local ok, locked = pcall(function()
        return exports.raven_inventory:isLocked(playerId)
    end)
    return ok and locked == true
end

--@ Runs once the items of the server are loaded, and again after items were added, changed or removed
---@param run fun() called every time the items are ready or changed
function Config.FrameworkOnItems(run)
    CreateThread(function()
        while not exports.raven_core:isReady() do
            Wait(500)
        end
        run()
    end)
    AddStateBagChangeHandler("esx:items", "global", function()
        SetTimeout(1000, run)
    end)
end

--@ Which of these the server does not have
---@param things table[] { kind = "item", "account" or "weapon", name }
---@return table<table, boolean>
function Config.FrameworkUnknown(things)
    local items, accounts, out = ESX.GetItems() or {}, {}, {}
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        accounts[account.name] = true
    end
    for _, thing in ipairs(things) do
        if thing.kind == "item" and not items[thing.name] or thing.kind == "account" and not accounts[thing.name] or thing.kind == "weapon" and not ESX.GetWeaponFromHash(thing.name) then
            out[thing] = true
        end
    end
    return out
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, run)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 8, string = 16, depth = 1, entries = 1 },
    }, function(playerId, ...)
        local args = table.pack(...)
        CreateThread(function()
            run(playerId, table.unpack(args, 1, args.n))
        end)
    end)
    if not ok then
        Console.error("events", "the event %s could not be registered: %s", name, tostring(why))
    end
end

local printed = {}

--@ Something the window can never send. The anti-cheat of the core writes it down, and does more once Actions there names "rewards"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "rewards", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("rewards", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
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

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_rewards:notify", playerId, notice.pack(key, kind, ...))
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
                event = "rewards:" .. title:lower():gsub("%s+", "_"),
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
