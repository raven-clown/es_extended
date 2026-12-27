--@ Where the server finds players and their money. Change this file to use another framework.
--@ One rule has to hold: take, give and mark change the player in memory, and FrameworkSave writes money and marks of the player
--@ together in one command. That is how money survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_billing"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = xPlayer.job and xPlayer.job.name, grade = xPlayer.job and xPlayer.job.grade or 0 }
    --@ Jobs without duty are always on duty
    self.duty = xPlayer.job ~= nil and xPlayer.job.onDuty ~= false

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@param account string A name of Config.Money
    ---@return integer
    function self.money(account)
        local entry = xPlayer.getAccount(account)
        return entry and math.floor(entry.money) or 0
    end

    ---@param account string the account: "money", "bank" or "black_money"
    ---@param amount integer how much
    ---@param reason string what the log says
    ---@return boolean
    function self.take(account, amount, reason)
        return xPlayer.removeAccountMoney(account, amount, reason) == true
    end

    ---@param account string the account: "money", "bank" or "black_money"
    ---@param amount integer how much
    ---@param reason string what the log says
    ---@return boolean
    function self.give(account, amount, reason)
        return xPlayer.addAccountMoney(account, amount, reason) == true
    end

    --@ Numbers that are saved in the same row as the money, see shared/domain/marks.lua of raven_lib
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
local FIELDS <const> = { "source", "dropping", "identifier", "job", "getName", "getAccount", "addAccountMoney", "removeAccountMoney", "getMeta", "setMeta", "clearMeta" }

--@ The player as raven_billing reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId, FIELDS)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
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

--@ Saves the player now and waits for it. What it answers is no proof: raven_billing reads the marks from the database afterwards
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

--@ Everybody who is here and has the job, on duty or not
---@param job string the name of the job
---@return integer[] player ids
function Config.FrameworkAtJob(job)
    return ESX.GetExtendedPlayers("job", job, true)
end

--@ True when the player carries one of the items
---@param playerId integer the server id of the player
---@param items string[]
---@return boolean
function Config.FrameworkHas(playerId, items)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    for _, name in ipairs(items) do
        local item = xPlayer and xPlayer.getInventoryItem(name)
        if item and (tonumber(item.count) or 0) > 0 then
            return true
        end
    end
    return false
end

--@ run(playerId) when a player uses the item
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param entries integer|nil How many entries a table that is sent may have
---@param always boolean|nil also while they are dead
function Config.FrameworkEvent(name, run, entries, always)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 8, string = 1024, depth = 3, entries = entries or 32 },
        alive = not always and not Config.UseWhileDead,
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

--@ The core asks this export of ours before a player hands over or drops money: (playerId, account, amount, target) -> blocked, text.
--@ raven_core before 3.11.0 can not ask, then only "given" of Features.guard is left
---@param export string
function Config.FrameworkGuard(export)
    local function register()
        pcall(function()
            exports.raven_core:setMoneyGuard(export)
        end)
    end
    register()
    AddEventHandler("onResourceStart", function(name)
        if name == "raven_core" then
            register()
        end
    end)
end

--@ An event nobody ever sends, except somebody who tries out names
---@param name string the name of the event
function Config.FrameworkDecoy(name)
    RegisterNetEvent(name, function()
        Config.FrameworkFlag(source, "sent " .. name)
    end)
end

local printed = {}

--@ Something the window can never send. The anti-cheat of the core writes it down, and does more once Actions there names "billing"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    --@ raven_core before 3.11.0 has no report. flag would follow Action there and could ban
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "billing", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("bills", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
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
    TriggerClientEvent("raven_billing:notify", playerId, notice.pack(key, kind, ...))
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
                event = "billing:" .. title:lower():gsub("%s+", "_"),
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
