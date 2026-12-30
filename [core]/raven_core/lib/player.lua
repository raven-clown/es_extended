if not IsDuplicityVersion() then
    return
end

local CORE <const> = "raven_core"
local FIELDS <const> = { "identifier", "group", "job", "accounts", "items", "itemTotals", "dropping" }
local tonumber <const>, type <const>, pairs <const>, pcall <const> = tonumber, type, pairs, pcall
local lower <const> = string.lower
local on <const> = ESX and ESX.RawAddEventHandler or AddEventHandler

local cache = {}

local function invoke(export, ...)
    local core = exports[CORE]
    return core[export](core, ...)
end

local function ask(export, ...)
    local ok, value = pcall(invoke, export, ...)

    if ok then
        return value
    end
end

---@param playerId any
---@return table? data
---@return number? id
local function entry(playerId)
    local id = type(playerId) == "number" and playerId or tonumber(playerId)

    if not id then
        return nil
    end

    local data = cache[id]

    if data then
        return data, id
    end

    local fields = ask("getFields", id, FIELDS)

    if type(fields) ~= "table" or fields.identifier == nil then
        return nil
    end

    fields.items = fields.items or {}
    fields.itemTotals = fields.itemTotals or {}

    if not fields.dropping then
        cache[id] = fields
    end

    return fields, id
end

local function value(playerId, key, export)
    local data, id = entry(playerId)

    if not data then
        return nil
    end

    local current = data[key]

    if current == nil then
        current = ask(export, id)
        data[key] = current
    end

    return current
end

local function itemCount(data, id, name)
    if type(name) ~= "string" then
        return 0
    end

    --@ The main name of an item with uses counts all its pieces
    local from = data.itemTotals[name] ~= nil and data.itemTotals or data.items
    local count = from[name]

    if count == false then
        count = ask("getItemCount", id, name)

        if count == nil then
            return nil
        end

        from[name] = count > 0 and count or nil
    end

    return count or 0
end

local function fromCore()
    return GetInvokingResource() == CORE
end

on("esx:playerDataChanged", function(playerId, key, name, isTotal)
    local data = cache[playerId]

    if not data or not fromCore() then
        return
    end

    if key == "accounts" or key == "job" or key == "group" then
        data[key] = nil
    elseif key == "items" and type(name) == "string" then
        (isTotal and data.itemTotals or data.items)[name] = false
    else
        cache[playerId] = nil
    end
end)

on("esx:playerDropped", function(playerId)
    if fromCore() then
        cache[playerId] = nil
    end
end)

local function onCoreState(resourceName)
    if resourceName == CORE then
        cache = {}
    end
end

on("onResourceStart", onCoreState)
on("onResourceStop", onCoreState)

RavenPlayer = {}

---@param playerId number
---@return boolean
function RavenPlayer.isLoaded(playerId)
    return entry(playerId) ~= nil
end

---@param playerId number
---@return string?
function RavenPlayer.getIdentifier(playerId)
    local data = entry(playerId)
    return data and data.identifier
end

---@param playerId number
---@return string?
function RavenPlayer.getGroup(playerId)
    return value(playerId, "group", "getGroup")
end

---@param playerId number
---@return string?
function RavenPlayer.getJobName(playerId)
    local job = value(playerId, "job", "getJob")
    return job and job.name
end

---@param playerId number
---@return number?
function RavenPlayer.getJobGrade(playerId)
    local job = value(playerId, "job", "getJob")
    return job and job.grade
end

---@param playerId number
---@return table? job a copy
function RavenPlayer.getJob(playerId)
    local job = value(playerId, "job", "getJob")

    if not job then
        return nil
    end

    local copy = {}

    for k, v in pairs(job) do
        copy[k] = v
    end

    return copy
end

---@param playerId number
---@param account? string defaults to "money"
---@return number?
function RavenPlayer.getMoney(playerId, account)
    if account == nil then
        account = "money"
    elseif type(account) ~= "string" then
        return nil
    end

    local accounts = value(playerId, "accounts", "getAccounts")

    if not accounts then
        return nil
    end

    local balance = accounts[account]

    if balance == nil then
        balance = accounts[lower(account)]
    end

    return balance
end

---@param playerId number
---@return table<string, number>? accounts a copy, account name to money
function RavenPlayer.getAccounts(playerId)
    local accounts = value(playerId, "accounts", "getAccounts")

    if not accounts then
        return nil
    end

    local copy = {}

    for name, balance in pairs(accounts) do
        copy[name] = balance
    end

    return copy
end

---@param playerId number
---@param name string
---@return number? count 0 when the player has none, nil for unknown players
function RavenPlayer.getItemCount(playerId, name)
    local data, id = entry(playerId)

    if not data then
        return nil
    end

    return itemCount(data, id, name)
end

---@param playerId number
---@param name string
---@param count? number defaults to 1
---@return boolean
function RavenPlayer.hasItem(playerId, name, count)
    local data, id = entry(playerId)

    if not data or type(name) ~= "string" then
        return false
    end

    return (itemCount(data, id, name) or 0) >= (count or 1)
end

---@param playerId number
---@param names? string[] only these items, 0 for the ones not held
---@return table<string, number>? counts a copy
function RavenPlayer.getItemCounts(playerId, names)
    local data, id = entry(playerId)

    if not data then
        return nil
    end

    local out = {}

    if type(names) == "table" then
        for i = 1, #names do
            local name = names[i]

            if type(name) == "string" then
                out[name] = itemCount(data, id, name)
            end
        end

        return out
    end

    for name, count in pairs(data.items) do
        if count == false then
            --@ The count of a main name is the one of all pieces, only the whole list has what lies there under that name
            if data.itemTotals[name] ~= nil then
                data.items = ask("getItemCounts", id) or data.items
                break
            end

            itemCount(data, id, name)
        end
    end

    for name, count in pairs(data.items) do
        if count then
            out[name] = count
        end
    end

    return out
end

---@param playerId number
---@param method string an xPlayer method, such as "addAccountMoney"
---@return any
function RavenPlayer.call(playerId, method, ...)
    return invoke("RunStaticPlayerMethod", tonumber(playerId), method, ...)
end

return RavenPlayer
