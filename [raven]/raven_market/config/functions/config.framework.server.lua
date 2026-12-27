--@ Where the server finds players, their money and their bag. Change this file to use another framework.
--@ One rule has to hold: take, give, hand and mark change the player in memory, and FrameworkSave writes money, things and marks of the
--@ player together in one command. That is how a purchase survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_market"
local SAVE_MOST <const> = 15000
local ITEM <const>, MONEY <const>, WEAPON <const> = 1, 2, 3

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = xPlayer.job and xPlayer.job.name, grade = xPlayer.job and xPlayer.job.grade or 0 }
    --@ Jobs without duty are always on duty
    self.duty = xPlayer.job ~= nil and xPlayer.job.onDuty ~= false

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@param account string An account of the framework
    ---@return integer|nil money nil when there is no such account
    function self.money(account)
        local entry = xPlayer.getAccount(account)
        return entry and math.floor(tonumber(entry.money) or 0) or nil
    end

    ---@param account string the account: "money", "bank" or "black_money"
    ---@param amount integer how much
    ---@param reason string what the log says
    function self.take(account, amount, reason)
        xPlayer.removeAccountMoney(account, amount, reason)
    end

    ---@param account string the account: "money", "bank" or "black_money"
    ---@param amount integer how much
    ---@param reason string what the log says
    function self.give(account, amount, reason)
        xPlayer.addAccountMoney(account, amount, reason)
    end

    --@ How many of a thing the player has. A weapon is there or not
    ---@param thing table { kind, name }
    ---@return integer
    function self.count(thing)
        if thing.kind == MONEY then
            return self.money(thing.name) or 0
        elseif thing.kind == WEAPON then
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
            local key = thing.kind .. thing.name
            counts[key] = (counts[key] or 0) + thing.count
            if thing.kind == ITEM then
                local item = xPlayer.getInventoryItem(thing.name)
                if not item then
                    return "failed"
                end
                local limit = tonumber(item.limit) or -1
                weight = weight + (tonumber(item.weight) or 0) * thing.count
                if weight > most or limit >= 0 and (tonumber(item.count) or 0) + counts[key] > limit then
                    return "no_space"
                end
            elseif thing.kind == WEAPON then
                if counts[key] > 1 or xPlayer.hasWeapon(thing.name) then
                    return "have_weapon"
                end
            elseif not self.money(thing.name) then
                return "failed"
            end
        end
    end

    ---@param thing table { kind, name, ammo }
    ---@param count integer how many
    ---@param reason string what the log says
    function self.hand(thing, count, reason)
        if thing.kind == ITEM then
            xPlayer.addInventoryItem(thing.name, count, reason)
        elseif thing.kind == MONEY then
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
        if thing.kind == ITEM then
            xPlayer.removeInventoryItem(thing.name, count, reason)
        elseif thing.kind == MONEY then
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

local LEAVING <const> = { "dropping" }

--@ The player as raven_market reads them, nil without a character and while they leave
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

---@param playerId integer the server id of the player
---@return string|nil identifier Also of somebody who leaves this moment
function Config.FrameworkIdentifier(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and xPlayer.identifier or nil
end

--@ True while a player who left is still being saved: they are not here any more, and what their row says is not the last word yet
---@param identifier string the identifier of the character
---@return boolean true while their row is still being saved
function Config.FrameworkLeaving(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    if not playerId then
        return false
    end
    local xPlayer = ESX.GetPlayerFromId(playerId, LEAVING)
    return xPlayer ~= nil and xPlayer.dropping == true
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_market reads the marks from the database afterwards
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

--@ Which of these the server does not have. kind is 1 for an item, 2 for money and 3 for a weapon
---@param things table[] { kind, name }
---@return table<table, boolean>
function Config.FrameworkUnknown(things)
    local items, accounts, out = ESX.GetItems() or {}, {}, {}
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        accounts[account.name] = true
    end
    for _, thing in ipairs(things) do
        if thing.kind == ITEM and not items[thing.name] or thing.kind == MONEY and not accounts[thing.name] or thing.kind == WEAPON and not ESX.GetWeaponFromHash(thing.name) then
            out[thing] = true
        end
    end
    return out
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param down boolean|nil true: also from players who are down
function Config.FrameworkEvent(name, run, down)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        --@ A full cart is a list of two numbers for each of its goods
        payload = { args = 8, string = 64, depth = 2, entries = MarketCart.MOST * 2 },
        alive = not Config.UseWhileDead and not down,
        notFrozen = not down,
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

--@ Something the popups can never send. The anti-cheat of the core writes it down, and does more once Actions there names "market"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "market", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("market", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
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
    TriggerClientEvent("raven_market:notify", playerId, notice.pack(key, kind, ...))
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
                event = "market:" .. title:lower():gsub("%s+", "_"),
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
