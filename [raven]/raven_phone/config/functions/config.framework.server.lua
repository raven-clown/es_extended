local ESX = exports.raven_core:getSharedObject()

--@ Registers a net event with the checks of raven_core: how often, how much, a loaded character
---@param rate table { burst, refill }
---@param payload table { args, string }
---@param dead boolean|nil true lets dead players through
function Config.FrameworkEvent(name, rate, payload, dead, run)
    local ok, why = exports.raven_core:secureEvent(name, { rate = rate, payload = payload, alive = not dead }, run)
    if not ok then
        Console.error("events", "%s could not be registered: %s", name, tostring(why))
    end
end

---@return string|nil identifier nil without a character
function Config.FrameworkIdentifier(playerId)
    return exports.raven_core:getIdentifier(playerId)
end

function Config.FrameworkPlayerOf(identifier)
    return ESX.GetPlayerIdFromIdentifier(identifier)
end

function Config.FrameworkName(playerId)
    return exports.raven_core:getName(playerId)
end

--@ The group of the player, for example "admin"
function Config.FrameworkGroup(playerId)
    return exports.raven_core:getGroup(playerId)
end

--@ How many of each item the player has: { phone_pro_max = 1 }
function Config.FrameworkCounts(playerId, names)
    return exports.raven_core:getItemCounts(playerId, names) or {}
end

---@return string|nil name, integer grade
function Config.FrameworkJob(playerId)
    local job = exports.raven_core:getJob(playerId)
    return job and job.name, job and job.grade or 0
end

--@ The players of some jobs: { police = 0 } is everybody of the police from grade 0 up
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

--@ Calls run(playerId) when the player uses the item
function Config.FrameworkUsable(name, run)
    ESX.RegisterUsableItem(name, run)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_phone:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param actor number|string|nil A player id or an identifier
---@param fields table|nil { { name, value }, ... }
---@param data table|nil The same for searching in raven_logs
function Config.FrameworkLog(title, message, actor, fields, data)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or Config.Logs and Config.Logs[title] == false then
        return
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
    for _, field in ipairs(fields or {}) do
        message = ("%s\n%s: %s"):format(message, field.name, field.value)
    end
    pcall(ESX.DiscordLog, category, title, "default", message, actor)
end
