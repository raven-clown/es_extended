local ESX = exports.raven_core:getSharedObject()

--@ Registers a net event with the checks of raven_core: how often, how much, a loaded character
---@param rate table { burst, refill }
---@param payload table { args, string }
function Config.FrameworkEvent(name, rate, payload, run)
    local ok, why = exports.raven_core:secureEvent(name, { rate = rate, payload = payload, alive = not Config.WhileDead }, run)
    if not ok then
        Console.error("events", "%s could not be registered: %s", name, tostring(why))
    end
end

---@return string|nil identifier nil without a character
function Config.FrameworkIdentifier(playerId)
    return exports.raven_core:getIdentifier(playerId)
end

function Config.FrameworkName(playerId)
    return exports.raven_core:getName(playerId)
end

---@return string|nil sex "m" or "f"
function Config.FrameworkSex(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local sex = xPlayer and xPlayer.get("sex")
    return (sex == "f" or sex == "m") and sex or nil
end

--@ Everybody who has a character now
---@return integer[] playerIds
function Config.FrameworkPlayers()
    return ESX.GetExtendedPlayers(nil, nil, true) or {}
end

---@return string|nil name, integer grade, boolean duty
function Config.FrameworkJob(playerId)
    local job = exports.raven_core:getJob(playerId)
    return job and job.name, job and job.grade or 0, not job or job.onDuty ~= false
end

--@ { [job] = { label, grades = { [grade] = label } } } for the list of the council
function Config.FrameworkJobs()
    local out = {}
    for name, job in pairs(ESX.GetJobs() or {}) do
        local grades = {}
        for grade, entry in pairs(job.grades or {}) do
            grades[tonumber(grade) or 0] = entry.label
        end
        out[name] = { label = job.label, grades = grades }
    end
    return out
end

function Config.FrameworkSetJob(playerId, name, grade)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer or not ESX.DoesJobExist(name, grade) then
        return false
    end
    xPlayer.setJob(name, grade)
    return true
end

function Config.FrameworkIsAdmin(playerId)
    return exports.raven_core:isAdmin(playerId) == true
end

--@ The require table of a type without sex: jobs, groups, ranks, items, meta
function Config.FrameworkFits(playerId, require)
    return exports.raven_core:meetsRequirement(playerId, require) == true
end

---@return boolean paid false when there is not enough
function Config.FrameworkPay(playerId, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local held = xPlayer and xPlayer.getAccount(account)
    if not held or (tonumber(held.money) or 0) < amount then
        return false
    end
    xPlayer.removeAccountMoney(account, amount, reason)
    return true
end

function Config.FrameworkRefund(playerId, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer then
        xPlayer.addAccountMoney(account, amount, reason)
    end
end

---@return integer added
function Config.FrameworkGive(playerId, item, count, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local before = xPlayer and exports.raven_core:getItemCount(playerId, item)
    if not before then
        return 0
    end
    xPlayer.addInventoryItem(item, count, reason)
    return math.max(0, (exports.raven_core:getItemCount(playerId, item) or before) - before)
end

---@return integer taken As many as there were, count at most
function Config.FrameworkTake(playerId, item, count, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local held = xPlayer and exports.raven_core:getItemCount(playerId, item) or 0
    local taken = math.min(held, count)
    if taken > 0 then
        xPlayer.removeInventoryItem(item, taken, reason)
        return math.max(0, held - (exports.raven_core:getItemCount(playerId, item) or held))
    end
    return 0
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_gangsystem:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param kind string A key of Config.Logs
---@param actor string|nil An identifier
---@param fields table|nil { { name, value }, ... }
---@param data table|nil The same for searching in raven_logs
function Config.FrameworkLog(kind, title, message, actor, fields, data)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or Config.Logs and Config.Logs[kind] == false then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "gang:" .. kind,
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

--@ Whether another resource runs, for rights that belong to one
function Config.FrameworkRuns(resource)
    return GetResourceState(resource) == "started"
end
