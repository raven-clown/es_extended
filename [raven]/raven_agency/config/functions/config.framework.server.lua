--@ Where the server finds players and their jobs. Change this file to use another framework
local ESX = exports.raven_core:getSharedObject()

--@ Where the items a member still owes are kept in the metadata of the character, saved together with their bag
local GEAR <const> = "raven_agency"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local job = xPlayer.job or {}
    --@ Jobs without duty are always on duty
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = job.name, grade = tonumber(job.grade) or 0, duty = job.onDuty ~= false }

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    --@ Gives them another job. The framework tells everybody with its own event before this comes back
    ---@param name string the name of the job
    ---@param grade integer the grade of the job
    function self.setJob(name, grade)
        xPlayer.setJob(name, grade)
    end

    ---@param on boolean true for on duty
    ---@return boolean changed
    function self.setDuty(on)
        return xPlayer.setDuty(on) == true
    end

    ---@param item string the name of the item
    ---@return integer count of an item
    function self.count(item)
        local held = xPlayer.getInventoryItem(item)
        return held and tonumber(held.count) or 0
    end

    ---@param item string the name of the item
    ---@param count integer how many
    ---@return integer given how many of it they really got
    function self.give(item, count)
        local before = self.count(item)
        xPlayer.addInventoryItem(item, count, "agency gear")
        return math.max(0, self.count(item) - before)
    end

    ---@param item string the name of the item
    ---@param count integer how many
    ---@return integer taken
    function self.take(item, count)
        local before = self.count(item)
        xPlayer.removeInventoryItem(item, count, "agency gear")
        return math.max(0, before - self.count(item))
    end

    --@ { [item] = { count, moment } }
    ---@return table the gear of the agency they still have
    function self.owed()
        local value = xPlayer.getMeta()[GEAR]
        return type(value) == "table" and value or {}
    end

    ---@param value table { [item] = { count, moment } }, an empty one takes it away
    function self.setOwed(value)
        if next(value) then
            xPlayer.setMeta(GEAR, value)
        elseif xPlayer.getMeta()[GEAR] ~= nil then
            xPlayer.clearMeta(GEAR)
        end
    end

    return self
end

local LEAVING <const> = { "dropping" }

--@ The player as raven_agency reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@param leaving boolean|nil true: also while they leave, as long as they are still in memory
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId, leaving)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
    return xPlayer and (leaving or not xPlayer.dropping) and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

--@ True while a player who left is still being saved
---@param identifier string the identifier of the character
---@return boolean true while their row is still being saved
function Config.FrameworkLeaving(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId, LEAVING)
    return xPlayer ~= nil and xPlayer ~= false and xPlayer.dropping == true
end

--@ Saves the player now and waits for it, but not forever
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

--@ A character who is not in the game is not loaded while they are held, so nobody comes in between reading and writing their row.
--@ Another framework needs the same three, or changing members who are away has to be turned off
---@param identifier string the identifier of the character
---@param ms integer the hold is over by itself after this time, 60000 at most
---@return integer|string token, or why not: "bad", "online", "loading" or "busy". online is also somebody who is still being saved
function Config.FrameworkHold(identifier, ms)
    return exports.raven_core:holdCharacter(identifier, ms)
end

---@param identifier string the identifier of the character
---@param token any what the hold of the character gave
---@param ms integer the time in milliseconds
---@return boolean ours false when the hold is over
function Config.FrameworkRenew(identifier, token, ms)
    return exports.raven_core:renewCharacter(identifier, token, ms) == true
end

---@param identifier string the identifier of the character
---@param token any what the hold of the character gave
function Config.FrameworkRelease(identifier, token)
    exports.raven_core:releaseCharacter(identifier, token)
end

--@ Waits until the framework knows its jobs
function Config.FrameworkReady()
    while not exports.raven_core:isReady() do
        Wait(200)
    end
end

--@ The jobs of the framework that are agencies
---@param names string[]
---@return table<string, table> { [name] = { label, duty = the job has duty at all, grades = { { grade, label }, ... } from the lowest } }
function Config.FrameworkJobs(names)
    local all, duty, out = ESX.GetJobs() or {}, ESX.GetConfig("Duty") or {}, {}
    local with = duty.Enabled ~= false and duty.Jobs or {}
    for _, name in ipairs(names) do
        local job = all[name]
        if job then
            local grades = {}
            for key, grade in pairs(job.grades or {}) do
                local number = math.tointeger(tonumber(grade.grade or key))
                if number then
                    grades[#grades + 1] = { grade = number, label = grade.label or grade.name or tostring(number) }
                end
            end
            table.sort(grades, function(a, b)
                return a.grade < b.grade
            end)
            out[name] = { label = job.label or name, duty = with[name] ~= nil and with[name] ~= false, grades = grades }
        end
    end
    return out
end

---@param name string the name of the job
---@param grade integer the grade of the job
---@return boolean
function Config.FrameworkHasJob(name, grade)
    return ESX.DoesJobExist(name, grade) == true
end

---@param name string the name of the item
---@return boolean
function Config.FrameworkHasItem(name)
    return (ESX.GetItems() or {})[name] ~= nil
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param down boolean|nil true: also from players who are down
---@param longest integer|nil bytes of a text in it, 64 without. A Thai letter has 3
function Config.FrameworkEvent(name, run, down, longest)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 3, string = longest or 64, depth = 1, entries = 6 },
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

--@ Something the window can never send. The anti-cheat of the core writes it down, and does more once Actions there names "agency"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "agency", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("members", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_agency:notify", playerId, notice.pack(key, kind, ...))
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
                event = "agency:" .. title:lower():gsub("%s+", "_"),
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
