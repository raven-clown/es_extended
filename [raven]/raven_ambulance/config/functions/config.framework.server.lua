--@ Where the server finds players, their jobs, money, bags and statuses. Change this file to use another framework.
--@ For cash one rule has to hold: take, give and mark change the player in memory, and FrameworkSave writes money and marks of the player
--@ together in one command. That is how a fee survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_ambulance"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = xPlayer.job and xPlayer.job.name, grade = xPlayer.job and xPlayer.job.grade or 0 }
    --@ Jobs without duty are always on duty
    self.duty = xPlayer.job ~= nil and xPlayer.job.onDuty ~= false

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@param item string the name of the item
    ---@return integer count of an item
    function self.count(item)
        local held = xPlayer.getInventoryItem(item)
        return held and tonumber(held.count) or 0
    end

    ---@param item string the name of the item
    ---@param count integer how many
    ---@param reason string what the log says
    ---@return boolean taken false when nothing was
    function self.use(item, count, reason)
        local before = self.count(item)
        if before < count then
            return false
        end
        xPlayer.removeInventoryItem(item, count, reason)
        return self.count(item) == before - count
    end

    ---@param account string An account of the framework
    ---@return integer
    function self.money(account)
        local entry = xPlayer.getAccount(account)
        return entry and math.floor(tonumber(entry.money) or 0) or 0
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

    --@ What the identity card shows
    ---@return table { name, job, grade, birth, sex, height }
    function self.card()
        local about, job = xPlayer.variables or {}, xPlayer.job or {}
        return { name = xPlayer.getName(), job = job.label or job.name, grade = job.grade_label, birth = about.dateofbirth, sex = about.sex, height = tonumber(about.height) }
    end

    return self
end

local LEAVING <const> = { "dropping" }

--@ The player as raven_ambulance reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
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
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId, LEAVING)
    return xPlayer ~= nil and xPlayer ~= false and xPlayer.dropping == true
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_ambulance reads the marks from the database afterwards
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

--@ Hunger, thirst and other statuses are at least this much, in percent
---@param playerId integer the server id of the player
---@param least table<string, number>
function Config.FrameworkLeast(playerId, least)
    for name, percent in pairs(least) do
        local ok, value, now = pcall(function()
            return exports.raven_core:getStatus(playerId, name)
        end)
        if ok and value and now and now < percent then
            --@ The framework counts from 0 to a number of its own
            local full = now > 0 and value / now * 100 or 100
            pcall(function()
                exports.raven_core:setStatus(playerId, name, full * percent / 100)
            end)
        end
    end
end

--@ Whether one of these statuses is below what it would be raised to
---@param playerId integer the server id of the player
---@param least table<string, number> { [status] = percent }
---@return boolean
function Config.FrameworkBelow(playerId, least)
    for name, percent in pairs(least) do
        local ok, _, now = pcall(function()
            return exports.raven_core:getStatus(playerId, name)
        end)
        if ok and now and now < percent then
            return true
        end
    end
    return false
end

--@ The anti-cheat leaves the player alone for a moment, before they are moved or get their health back
---@param playerId integer the server id of the player
---@param ms integer how long, in milliseconds
function Config.FrameworkExempt(playerId, ms)
    pcall(function()
        exports.raven_core:setAntiCheatExempt(playerId, ms, "movement")
    end)
end

--@ The same while their camera watches somebody else
---@param playerId integer the server id of the player
---@param ms integer the time in milliseconds
function Config.FrameworkExemptCamera(playerId, ms)
    pcall(function()
        exports.raven_core:setAntiCheatExempt(playerId, ms, "camera")
    end)
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param down boolean|nil true: also from players who are down
---@param longest integer|nil bytes of a text in it, 64 without. A Thai letter has 3
function Config.FrameworkEvent(name, run, down, longest)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 4, string = longest or 64, depth = 1, entries = 8 },
        alive = not down,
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

--@ Something the screen and the menu can never send. The anti-cheat of the core writes it down, and does more once Actions there names
--@ "ambulance"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "ambulance", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("medics", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_ambulance:notify", playerId, notice.pack(key, kind, ...))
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
                event = "ambulance:" .. title:lower():gsub("%s+", "_"),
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

--@ Which items of the config the server does not have, once they are loaded
---@param names string[]
---@param run fun(missing: string[])
function Config.FrameworkMissing(names, run)
    CreateThread(function()
        while not exports.raven_core:isReady() do
            Wait(500)
        end
        local items, missing = ESX.GetItems() or {}, {}
        for _, name in ipairs(names) do
            if not items[name] then
                missing[#missing + 1] = name
            end
        end
        run(missing)
    end)
end
