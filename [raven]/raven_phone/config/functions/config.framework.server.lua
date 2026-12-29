local ESX = exports.raven_core:getSharedObject()

--@ Registers a net event with the checks of raven_core: how often, how much, a loaded character
---@param name string the name of the event
---@param rate table { burst, refill }
---@param payload table { args, string }
---@param dead boolean|nil true lets dead players through
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, rate, payload, dead, run)
    local ok, why = exports.raven_core:secureEvent(name, { rate = rate, payload = payload, alive = not dead }, run)
    if not ok then
        Console.error("events", "%s could not be registered: %s", name, tostring(why))
    end
end

---@param playerId integer the server id of the player
---@return string|nil identifier nil without a character
function Config.FrameworkIdentifier(playerId)
    return exports.raven_core:getIdentifier(playerId)
end

---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    return ESX.GetPlayerIdFromIdentifier(identifier)
end

---@param playerId integer the server id of the player
---@return string|nil the name of the character, nil without one
function Config.FrameworkName(playerId)
    return exports.raven_core:getName(playerId)
end

--@ The group of the player, for example "admin"
---@param playerId integer the server id of the player
---@return string
function Config.FrameworkGroup(playerId)
    return exports.raven_core:getGroup(playerId)
end

--@ How many of each item the player has: { tool_phone = 1 }
---@param playerId integer the server id of the player
---@param names string[] the names of the items
---@return table<string, integer>
function Config.FrameworkCounts(playerId, names)
    return exports.raven_core:getItemCounts(playerId, names) or {}
end

---@param playerId integer the server id of the player
---@return string|nil name, integer grade
function Config.FrameworkJob(playerId)
    local job = exports.raven_core:getJob(playerId)
    return job and job.name, job and job.grade or 0
end

--@ The name of a job as players read it
---@param name string the name of the job
---@return string
function Config.FrameworkJobLabel(name)
    local job = (ESX.GetJobs() or {})[name]
    return job and job.label or name
end

--@ The players of some jobs: { police = 0 } is everybody of the police from grade 0 up
---@param jobs table<string, integer> { [job] = lowest grade }
---@param duty boolean|nil true: only who is on duty
---@return integer[] playerIds
function Config.FrameworkWorkers(jobs, duty)
    local out = {}
    for name, grade in pairs(jobs) do
        for _, playerId in ipairs(ESX.GetExtendedPlayers("job", name, true) or {}) do
            local job = exports.raven_core:getJob(playerId)
            if job and (job.grade or 0) >= grade and (not duty or job.onDuty ~= false) then
                out[#out + 1] = playerId
            end
        end
    end
    return out
end

--@ Whether a player has one of some jobs
---@param playerId integer the server id of the player
---@param jobs table<string, integer> { [job] = lowest grade }
---@param duty boolean|nil true: only while on duty
---@return boolean
function Config.FrameworkWorks(playerId, jobs, duty)
    local job = exports.raven_core:getJob(playerId)
    local grade = job and jobs[job.name]
    return grade ~= nil and grade ~= false and (job.grade or 0) >= grade and (not duty or job.onDuty ~= false)
end

--@ Whether the server has one of some jobs. While the framework knows no job at all it is still reading them
---@param jobs table<string, integer> { [job] = lowest grade }
---@return boolean
function Config.FrameworkHasJobs(jobs)
    local all = ESX.GetJobs and ESX.GetJobs() or {}
    if next(all) == nil then
        return true
    end
    for name in pairs(jobs) do
        if all[name] then
            return true
        end
    end
    return false
end

--@ Calls run(playerId) when the player uses the item
---@param name string the name of the item
---@param run fun(playerId: integer) called when a player uses it
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_phone:notify", playerId, notice.pack(key, kind, ...))
end

--@ What a player wrote, on one line and without formatting, so it can not look like a line of the log
local function plain(text)
    return (tostring(text):gsub("[\r\n]+", " "):gsub("([\\%*_~`|>#%[%]%(%)<:])", "\\%1"))
end

--@ Tells the anti-cheat of the core that somebody listened in on a call. It is only logged there.
--@ Return false when nobody was told, the console then has a line about it
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
---@return boolean false when nobody was told
function Config.FrameworkFlag(playerId, detail)
    if GetResourceState("raven_core") ~= "started" then
        return false
    end
    --@ Not flag: a call that just ended can look the same through lag, and flag could ban for it
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "phone", detail)
    end)
    return ok and taken == true
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor number|string|nil A player id or an identifier
---@param fields table|nil { { name, value }, ... }
---@param data table|nil The same for searching in raven_logs
function Config.FrameworkLog(title, message, actor, fields, data)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or Config.Logs and Config.Logs[title] == false then
        return
    end
    for _, field in ipairs(fields or {}) do
        field.value = plain(field.value)
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "phone:" .. title:lower():gsub("%s+", "_"),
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
    local lines = {}
    for line in tostring(message):gmatch("[^\r\n]+") do
        lines[#lines + 1] = "> " .. plain(line)
    end
    for _, field in ipairs(fields or {}) do
        lines[#lines + 1] = ("%s: %s"):format(field.name, field.value)
    end
    pcall(ESX.DiscordLog, category, title, "default", table.concat(lines, "\n"), actor)
end
