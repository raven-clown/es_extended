local ESX = exports.raven_core:getSharedObject()

--@ Registers a net event with the checks of raven_core: how often, how much, a loaded character
---@param name string the name of the event
---@param rate table { burst, refill }
---@param payload table { args, string }
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, rate, payload, run)
    local ok, why = exports.raven_core:secureEvent(name, { rate = rate, payload = payload, alive = not Config.WhileDead }, run)
    if not ok then
        Console.error("events", "%s could not be registered: %s", name, tostring(why))
    end
end

---@param playerId integer the server id of the player
---@return string|nil identifier nil without a character
function Config.FrameworkIdentifier(playerId)
    return exports.raven_core:getIdentifier(playerId)
end

---@param playerId integer the server id of the player
---@return string|nil the name of the character, nil without one
function Config.FrameworkName(playerId)
    return exports.raven_core:getName(playerId)
end

---@param playerId integer the server id of the player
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

---@param playerId integer the server id of the player
---@return string|nil name, integer grade, boolean duty
function Config.FrameworkJob(playerId)
    local job = exports.raven_core:getJob(playerId)
    return job and job.name, job and job.grade or 0, not job or job.onDuty ~= false
end

--@ { [job] = { label, grades = { [grade] = label } } } for the list of the council
---@return table { [job] = { label, grades = { [grade] = label } } }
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

---@param playerId integer the server id of the player
---@param name string the name of the job
---@param grade integer the grade of the job
---@return boolean false when there is no such job or player
function Config.FrameworkSetJob(playerId, name, grade)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer or not ESX.DoesJobExist(name, grade) then
        return false
    end
    xPlayer.setJob(name, grade)
    return true
end

---@param playerId integer the server id of the player
---@return boolean
function Config.FrameworkIsAdmin(playerId)
    return exports.raven_core:isAdmin(playerId) == true
end

--@ The require table of a type without sex: jobs, groups, ranks, items, meta
---@param playerId integer the server id of the player
---@param require table { jobs, groups, ranks, items, meta }
---@return boolean
function Config.FrameworkFits(playerId, require)
    return exports.raven_core:meetsRequirement(playerId, require) == true
end

---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
---@return number
function Config.FrameworkMoney(playerId, account)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local held = xPlayer and xPlayer.getAccount(account)
    return held and tonumber(held.money) or 0
end

---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
---@param amount integer how much
---@param reason string what the log says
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

---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
---@param amount integer how much
---@param reason string what the log says
function Config.FrameworkRefund(playerId, account, amount, reason)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer then
        xPlayer.addAccountMoney(account, amount, reason)
    end
end

--@ Not somebody who is leaving, the core has saved what they carry already
local function carrier(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and xPlayer or nil
end

---@param playerId integer the server id of the player
---@param item string the name of the item
---@param count integer how many
---@param reason string what the log says
---@return integer added
function Config.FrameworkGive(playerId, item, count, reason)
    local xPlayer = carrier(playerId)
    local before = xPlayer and exports.raven_core:getItemCount(playerId, item)
    if not before then
        return 0
    end
    xPlayer.addInventoryItem(item, count, reason)
    return math.max(0, (exports.raven_core:getItemCount(playerId, item) or before) - before)
end

---@param playerId integer the server id of the player
---@param item string the name of the item
---@param count integer how many
---@param reason string what the log says
---@return integer taken As many as there were, count at most
function Config.FrameworkTake(playerId, item, count, reason)
    local xPlayer = carrier(playerId)
    local held = xPlayer and exports.raven_core:getItemCount(playerId, item) or 0
    local taken = math.min(held, count)
    if taken > 0 then
        xPlayer.removeInventoryItem(item, taken, reason)
        return math.max(0, held - (exports.raven_core:getItemCount(playerId, item) or held))
    end
    return 0
end

---@param playerId integer the server id of the player
---@param items string[]
---@return table<string, integer> counts
function Config.FrameworkCounts(playerId, items)
    return exports.raven_core:getItemCounts(playerId, items) or {}
end

--@ True once the items of the server are loaded
---@return boolean true once the items are loaded
function Config.FrameworkReady()
    return exports.raven_core:isReady() == true
end

--@ Which of these items, accounts and weapons the server does not have. kind is 1 for an item, 2 for money and 3 for a weapon
---@param things table[] { kind, name }
---@return table<table, boolean>
function Config.FrameworkUnknown(things)
    local items, accounts, out = ESX.GetItems() or {}, {}, {}
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        accounts[account.name] = true
    end
    for _, thing in ipairs(things) do
        if thing.kind == 1 and not items[thing.name] or thing.kind == 2 and not accounts[thing.name] or thing.kind == 3 and not ESX.GetWeaponFromHash(thing.name) then
            out[thing] = true
        end
    end
    return out
end

---@param playerId integer the server id of the player
---@param thing table { kind, name, ammo }
---@param count integer how many
---@return string|nil why Not now
function Config.FrameworkHolds(playerId, thing, count)
    local xPlayer = carrier(playerId)
    if not xPlayer then
        return "offline"
    end
    if thing.kind == 1 then
        return not xPlayer.canCarryItem(thing.name, count) and "no_space" or nil
    elseif thing.kind == 3 then
        return xPlayer.hasWeapon(thing.name) and "have_weapon" or nil
    end
end

--@ All of it or nothing
---@param playerId integer the server id of the player
---@param thing table { kind, name, ammo }
---@param count integer how many
---@param reason string what the log says
---@return boolean done
function Config.FrameworkHand(playerId, thing, count, reason)
    local xPlayer = carrier(playerId)
    if not xPlayer then
        return false
    elseif thing.kind == 1 then
        local added = Config.FrameworkGive(playerId, thing.name, count, reason)
        if added < count then
            Config.FrameworkTake(playerId, thing.name, added, reason)
        end
        return added >= count
    elseif thing.kind == 2 then
        return xPlayer.addAccountMoney(thing.name, count, reason) == true
    end
    if xPlayer.hasWeapon(thing.name) then
        return false
    end
    xPlayer.addWeapon(thing.name, thing.ammo or 0)
    return xPlayer.hasWeapon(thing.name) == true
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_gangsystem:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param kind string A key of Config.Logs
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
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

--@ Tells the anti-cheat of the core. It is only a log there until Actions names "gangsystem"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
---@return boolean told false puts a line in the console instead, also with a raven_core before 3.11.0
function Config.FrameworkFlag(playerId, detail)
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "gangsystem", detail)
    end)
    return ok and taken == true
end

--@ Whether another resource runs, for rights that belong to one
---@param resource string the name of the resource
---@return boolean
function Config.FrameworkRuns(resource)
    return GetResourceState(resource) == "started"
end
