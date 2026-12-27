--@ Where the server finds players and their money. Change this file to use another framework.
--@ One rule has to hold: take, give and mark change the player in memory, and FrameworkSave writes money and marks of the player
--@ together in one command. That is how money survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_banking"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = xPlayer.job and xPlayer.job.name, grade = xPlayer.job and xPlayer.job.grade }
    --@ Jobs without duty are always on duty
    self.duty = xPlayer.job ~= nil and xPlayer.job.onDuty ~= false

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@param cash boolean cash in the pocket, or the main account
    ---@return integer
    function self.money(cash)
        local account = xPlayer.getAccount(cash and Config.Money.cash or Config.Money.main)
        return account and math.floor(account.money) or 0
    end

    ---@param cash boolean true for the cash, false for the main account
    ---@param amount integer how much
    ---@param reason string what the log says
    ---@return boolean taken
    function self.take(cash, amount, reason)
        return xPlayer.removeAccountMoney(cash and Config.Money.cash or Config.Money.main, amount, reason) == true
    end

    ---@param cash boolean true for the cash, false for the main account
    ---@param amount integer how much
    ---@param reason string what the log says
    ---@return boolean given
    function self.give(cash, amount, reason)
        return xPlayer.addAccountMoney(cash and Config.Money.cash or Config.Money.main, amount, reason) == true
    end

    --@ Numbers that are saved in the same row as the money, see shared/domain/move.lua
    ---@return table list of numbers
    function self.marks()
        return BankMove.read(xPlayer.getMeta()[MARKS])
    end

    ---@param marks table list of numbers, empty takes them away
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

--@ The player as raven_banking reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId, FIELDS)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ What the main account has right now, nil without a character
---@param playerId integer the server id of the player
---@return integer|nil
function Config.FrameworkMain(playerId)
    return math.tointeger(math.floor(exports.raven_core:getMoney(playerId, Config.Money.main) or 0))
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

--@ Saves the player now and waits for it. What it answers is no proof: raven_banking reads the marks from the database afterwards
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

--@ The grades of a job, the lowest first: { { grade, label }, ... }. nil when there is no such job
---@param job string the name of the job
---@return table[]|nil { grade, label }, nil when there is no such job
function Config.FrameworkGrades(job)
    local entry = ESX.GetJobs()[job]
    if not entry then
        return nil
    end
    local out = {}
    for grade, row in pairs(entry.grades or {}) do
        out[#out + 1] = { grade = math.tointeger(tonumber(grade)) or 0, label = row.label or row.name or tostring(grade) }
    end
    table.sort(out, function(a, b)
        return a.grade < b.grade
    end)
    return out
end

--@ The ids of everybody here with the job
---@param job string the name of the job
---@return integer[] the server ids
function Config.FrameworkAtJob(job)
    return ESX.GetExtendedPlayers("job", job, true)
end

--@ Lets the bank pay the salaries, for Config.Features.salary. The framework still counts the time and says how much.
--@ run gets { ticket, playerId, identifier, job, amount, account, since, at, again }. since stays the same when the same paycheck is
--@ asked for again, at is when it was asked for first. It answers true when the bank pays, which tells Config.FrameworkPaid later, and
--@ nil when the framework has to. Until the bank is done with it, the framework keeps it in the row it saves the money of the player in,
--@ see Config.DatabaseNoted
---@param run fun(paycheck: table) called for every salary that is due
---@param options table { skip = nobody pays while the bank is stopped, finish = only ask again for what the bank is not done with }
---@return boolean ok, string|nil why
function Config.FrameworkPaychecks(run, options)
    local there, ok, why = pcall(function()
        return exports.raven_core:setPaycheckPayer(run, { gone = options.skip and "skip" or "pay", finish = options.finish == true })
    end)
    if not there then
        return false, "it needs raven_core 3.9.0 or newer"
    end
    local WHY <const> = { off = "Config.Paycheck of raven_core does not allow it", taken = "another resource pays them already" }
    return ok == true, WHY[why] or why
end

--@ The bank is done with a paycheck. amount is what the player got, 0 for nothing
---@param playerId integer the server id of the player
---@param ticket any the ticket of the paycheck
---@param amount integer how much
function Config.FrameworkPaid(playerId, ticket, amount)
    exports.raven_core:finishPaycheck(playerId, ticket, amount)
end

--@ True when the player meets the require field of a place or a kind of account, for example { groups = { vip = true }, duty = true }
---@param playerId integer the server id of the player
---@param require table the rule, for example { jobs = { police = 0 } }
---@return boolean true when the player meets it
function Config.FrameworkAllowed(playerId, require)
    return exports.raven_core:meetsRequirement(playerId, require) == true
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

--@ How many of an item the player carries
---@param playerId integer the server id of the player
---@param item string the name of the item
---@return integer
function Config.FrameworkCount(playerId, item)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local held = xPlayer and xPlayer.getInventoryItem(item)
    return held and math.tointeger(tonumber(held.count)) or 0
end

--@ Gives one of an item, when there is room for it
---@param playerId integer the server id of the player
---@param item string the name of the item
---@param reason string what the log says
---@return boolean given
function Config.FrameworkGiveItem(playerId, item, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer ~= nil and xPlayer.canCarryItem(item, 1) and xPlayer.addInventoryItem(item, 1, reason) == true
end

--@ Calls run(playerId) when the player uses the item
---@param item string the name of the item
---@param run fun(playerId: integer) called when a player uses it
---@return boolean ok false when there is no such item
function Config.FrameworkUsable(item, run)
    local known = ESX.GetItems()
    if type(known) ~= "table" or not known[item] then
        return false
    end
    ESX.RegisterUsableItem(item, run)
    return true
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param entries integer|nil How many entries a table that is sent may have
---@param always boolean|nil Also while they are dead
function Config.FrameworkEvent(name, run, entries, always)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 10, string = 512, depth = 2, entries = entries or 32 },
        alive = not always and not Config.UseWhileDead,
    }, function(playerId, ...)
        local args = table.pack(...)
        CreateThread(function()
            run(playerId, table.unpack(args, 1, args.n))
        end)
    end)
    if not ok then
        Console.error("start", "the event %s could not be registered: %s", name, tostring(why))
    end
end

--@ An event nobody ever sends, except somebody who tries out names
---@param name string the name of the event
function Config.FrameworkDecoy(name)
    RegisterNetEvent(name, function()
        Config.FrameworkFlag(source, "sent " .. name)
    end)
end

--@ Something the window can never send. What happens then is set in the anti-cheat of the core
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    exports.raven_core:flag(playerId, "banking", detail)
end

--@ Something that looks like cheating but can happen to anybody, like using the bank right after staff teleported them away. The
--@ anti-cheat of the core only logs it, unless its Actions say something else for the reason
---@param playerId integer the server id of the player
---@param reason string the short name of the finding
---@param detail string what was seen
---@return boolean told When false the bank writes it to the console
function Config.FrameworkReport(playerId, reason, detail)
    if GetResourceState("raven_core") ~= "started" then
        return false
    end
    --@ raven_core before 3.11.0 has no report. flag would follow Action there and could ban
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, reason, detail)
    end)
    return ok and taken == true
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
    TriggerClientEvent("raven_banking:notify", playerId, notice.pack(key, kind, ...))
end

--@ Money that went into an account or came out of one, for the history of raven_logs. The core puts it together with the change of the
--@ player it belongs to, which is the one right before. Must not wait
---@param number integer The number of the account
---@param cash boolean true for cash, false for the main account
---@param amount integer Below 0 when it left the account
---@param reason string what the log says
function Config.FrameworkTrace(number, cash, amount, reason)
    pcall(function()
        exports.raven_core:ledgerHolder({
            holder = ("account:%d"):format(number), kind = "account", name = cash and Config.Money.cash or Config.Money.main, delta = amount, reason = reason,
        })
    end)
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
                event = "banking:" .. title:lower():gsub("%s+", "_"),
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
