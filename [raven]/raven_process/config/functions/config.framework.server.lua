--@ Where the server finds players, their money and their bag. Change this file to use another framework.
--@ One rule has to hold: take, give and mark change the player in memory, and FrameworkSave writes the bag, the money and the marks
--@ together in one command. That is how a furnace survives a crash
local ESX = exports.raven_core:getSharedObject()
local core <const> = exports.raven_core

local MARKS <const> = "raven_process"
local SAVE_MOST <const> = 15000
local FIELDS <const> = { "identifier", "job", "dropping" }
local WEIGHT <const> = { "weight", "maxWeight" }

local function run(playerId, method, ...)
    return core:RunStaticPlayerMethod(playerId, method, ...)
end

--@ The player as raven_process reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local fields = core:getFields(playerId, FIELDS)
    if not fields or fields.dropping or not fields.identifier then
        return nil
    end
    local self = { source = playerId, identifier = fields.identifier, job = fields.job and fields.job.name, grade = fields.job and fields.job.grade or 0 }

    ---@param kind string "item" or "account"
    ---@param name string its name
    ---@return integer how much the player has
    function self.count(kind, name)
        if kind == "account" then
            return math.floor(tonumber(core:getMoney(playerId, name)) or 0)
        end
        return core:getItemCount(playerId, name) or 0
    end

    ---@return number weight, number most
    function self.weight()
        local now = core:getFields(playerId, WEIGHT)
        return now and now.weight or 0, now and now.maxWeight or 0
    end

    ---@param thing table { kind, name, count }
    ---@param reason string what the log says
    ---@return boolean taken
    function self.take(thing, reason)
        return run(playerId, thing.kind == "account" and "removeAccountMoney" or "removeInventoryItem", thing.name, thing.count, reason) == true
    end

    ---@param thing table { kind, name, count }
    ---@param reason string what the log says
    ---@param force boolean|nil ignores the limit of an item, only for what was taken a moment ago
    ---@return boolean given
    function self.give(thing, reason, force)
        if thing.kind == "account" then
            return run(playerId, "addAccountMoney", thing.name, thing.count, reason) == true
        end
        return run(playerId, "addInventoryItem", thing.name, thing.count, reason, force) == true
    end

    --@ Numbers that are saved in the same row as the bag, see shared/domain/marks.lua of raven_lib
    ---@return integer[]
    function self.marks()
        return RavenMarks.read((run(playerId, "getMeta") or {})[MARKS])
    end

    ---@param marks integer[] empty takes them away
    function self.mark(marks)
        if #marks > 0 then
            run(playerId, "setMeta", MARKS, marks)
        elseif (run(playerId, "getMeta") or {})[MARKS] ~= nil then
            run(playerId, "clearMeta", MARKS)
        end
    end

    return self
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

---@param playerId integer the server id of the player
---@return string the name of the character
function Config.FrameworkName(playerId)
    return core:getName(playerId) or GetPlayerName(playerId) or tostring(playerId)
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_process reads the marks from the database afterwards
---@param playerId integer the server id of the player
function Config.FrameworkSave(playerId)
    local done, over = promise.new(), false
    local function finish()
        if not over then
            over = true
            done:resolve(true)
        end
    end
    core:SavePlayer(playerId, finish)
    SetTimeout(SAVE_MOST, finish)
    Citizen.Await(done)
end

--@ True when the player meets the require field of a place or recipe, for example { groups = { vip = true }, duty = true }
---@param playerId integer the server id of the player
---@param require table the rule
---@return boolean true when the player meets it
function Config.FrameworkAllowed(playerId, require)
    return (core:meetsRequirement(playerId, require)) == true
end

--@ How many players in one of these jobs are in the city
---@param jobs string[] the names of the jobs
---@param duty boolean true counts only who is on duty
---@return integer
function Config.FrameworkWorkers(jobs, duty)
    local count = 0
    for _, name in ipairs(jobs) do
        for _, id in ipairs(ESX.GetExtendedPlayers("job", name, true)) do
            local job = duty and core:getJob(id)
            if not duty or job and job.onDuty ~= false then
                count = count + 1
            end
        end
    end
    return count
end

--@ Whether the gang of the player fits. gang = { kind, names = { [name in small letters] = true } }
---@param playerId integer the server id of the player
---@param gang table the rule of the place
---@return boolean false also when raven_gangsystem is not there
function Config.FrameworkGang(playerId, gang)
    if not Config.Uses("raven_gangsystem") then
        return false
    end
    local ok, mine = pcall(function()
        return exports.raven_gangsystem:getGang(playerId, gang.kind)
    end)
    if not ok or type(mine) ~= "table" then
        return false
    end
    return not gang.names or gang.names[tostring(mine.name):lower()] == true or gang.names[tostring(mine.tag):lower()] == true
end

--@ The level of raven_alljob, nil when there is none to ask
---@param playerId integer the server id of the player
---@param name string the name of the job there
---@return integer|nil
function Config.FrameworkLevel(playerId, name)
    if not Config.Uses("raven_alljob") then
        return nil
    end
    local ok, level = pcall(function()
        return exports.raven_alljob:getLevel(playerId, name)
    end)
    return ok and math.tointeger(tonumber(level)) or nil
end

---@param playerId integer the server id of the player
---@param name string the name of the job in raven_alljob
---@param amount number
function Config.FrameworkXp(playerId, name, amount)
    if Config.Uses("raven_alljob") then
        pcall(function()
            exports.raven_alljob:addXp(playerId, name, amount)
        end)
    end
end

--@ True once the items are loaded. Later the events in itemsChanged of config.events.lua tell
---@return boolean true once the items are loaded
function Config.FrameworkReady()
    return core:isReady() == true
end

--@ Every item as { [name] = { label, weight, limit } }
---@return table|nil
function Config.FrameworkItems()
    return ESX.GetItems()
end

---@param name string the name of an account
---@return boolean true when the framework has it
function Config.FrameworkAccount(name)
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        if account.name == name then
            return true
        end
    end
    return false
end

--@ The clock of the core for work at a spot: it starts when a round starts and has to agree when the round is over
---@param playerId integer the server id of the player
---@param name string the name of the spot
---@param spec table { duration, coords, radius, maxAge, bucket }
---@return boolean started
function Config.FrameworkRoundStart(playerId, name, spec)
    return (core:startFarm(playerId, name, spec)) == true
end

--@ A round that is not known there any more is not claimed, a claim without a start would look like cheating
---@param playerId integer the server id of the player
---@param name string the name of the spot
---@return boolean done, string|nil why
function Config.FrameworkRoundEnd(playerId, name)
    if not core:getFarmRemaining(playerId, name) then
        return false, "none"
    end
    return core:claimFarm(playerId, name)
end

--@ The work ended before the round was over
---@param playerId integer the server id of the player
---@param name string the name of the spot
function Config.FrameworkRoundCancel(playerId, name)
    core:cancelFarm(playerId, name)
end

--@ An event of the client that is checked before act(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param act fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, act)
    local ok, why = core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 5, string = 0, depth = 0, entries = 0 },
    }, function(playerId, ...)
        local args = table.pack(...)
        CreateThread(function()
            act(playerId, table.unpack(args, 1, args.n))
        end)
    end)
    if not ok then
        Console.error("events", "the event %s could not be registered: %s", name, tostring(why))
    end
end

local printed = {}

--@ Something the game of a player can never send. The anti-cheat of the core writes it down, and does more once Actions there names
--@ "process"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok, taken = pcall(function()
        return core:report(playerId, "process", detail)
    end)
    local now, last = GetGameTimer(), printed[playerId]
    if last and now - last.at < 10000 then
        last.more = last.more + 1
        return
    end
    printed[playerId] = { at = now, more = 0 }
    if last and last.more > 0 then
        detail = ("%s (%d more since the last line)"):format(detail, last.more)
    end
    Config.FrameworkLog("Suspicious", detail, playerId)
    if not ok or taken ~= true then
        Console.cheat("process", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
    end
end

AddEventHandler("playerDropped", function()
    printed[source] = nil
end)

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_process:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor integer|string|nil a server id or an identifier
---@param data table|nil the same for searching in raven_logs
function Config.FrameworkLog(title, message, actor, data)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if Config.Uses("raven_logs") then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "process:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
                data = data,
            })
        end)
        if ok then
            return
        end
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor)
end
