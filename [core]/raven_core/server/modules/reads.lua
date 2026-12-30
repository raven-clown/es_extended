local tonumber <const>, type <const>, pairs <const> = tonumber, type, pairs
local lower <const> = string.lower

---@param playerId any
---@return table? xPlayer nil for unknown players
local function loaded(playerId)
    local players = ESX.Players
    local xPlayer = players[playerId]

    if not xPlayer and playerId ~= nil then
        xPlayer = players[tonumber(playerId)]
    end

    return xPlayer
end

local function copyJob(job)
    return {
        id = job.id,
        name = job.name,
        label = job.label,
        grade = job.grade,
        grade_name = job.grade_name,
        grade_label = job.grade_label,
        grade_salary = job.grade_salary,
        onDuty = job.onDuty,
    }
end

local function accountMap(xPlayer)
    local out = {}
    local accounts = xPlayer.accounts

    for i = 1, #accounts do
        local account = accounts[i]
        out[account.name] = account.money
    end

    return out
end

local function itemMap(xPlayer, names)
    local out = {}
    local inventory = xPlayer.inventory

    if type(names) == "table" then
        for i = 1, #names do
            local name = names[i]

            if type(name) == "string" then
                out[name] = Core.CountItem(xPlayer, name)
            end
        end

        return out
    end

    for name, owned in pairs(inventory) do
        if owned.count > 0 then
            out[name] = owned.count
        end
    end

    return out
end

local function money(xPlayer, account)
    if account == nil then
        account = "money"
    elseif type(account) ~= "string" then
        return nil
    end

    local index = ESX.AccountsIndex[account] or ESX.AccountsIndex[lower(account)]
    local entry = index and xPlayer.accounts[index]

    return entry and entry.money
end

local fieldReaders <const> = {
    identifier = function(xPlayer) return xPlayer.identifier end,
    name = function(xPlayer) return xPlayer.name end,
    group = function(xPlayer) return xPlayer.group end,
    job = function(xPlayer) return copyJob(xPlayer.job) end,
    accounts = accountMap,
    items = function(xPlayer) return itemMap(xPlayer) end,
    --@ Items with uses by their main name. Not in items, where every piece is already
    itemTotals = function(xPlayer) return Core.PieceTotals and Core.PieceTotals(xPlayer) end,
    weight = function(xPlayer) return xPlayer.weight end,
    maxWeight = function(xPlayer) return xPlayer.maxWeight end,
    isAdmin = function(xPlayer) return Core.IsPlayerAdmin(xPlayer.source) == true end,
    dropping = function(xPlayer) return xPlayer.dropping == true end,
}

exports("getIdentifier", function(playerId)
    local xPlayer = loaded(playerId)
    return xPlayer and xPlayer.identifier
end)

exports("getName", function(playerId)
    local xPlayer = loaded(playerId)
    return xPlayer and xPlayer.name
end)

exports("getGroup", function(playerId)
    local xPlayer = loaded(playerId)
    return xPlayer and xPlayer.group
end)

exports("getJob", function(playerId)
    local xPlayer = loaded(playerId)
    return xPlayer and copyJob(xPlayer.job)
end)

exports("getMoney", function(playerId, account)
    local xPlayer = loaded(playerId)
    return xPlayer and money(xPlayer, account)
end)

exports("getAccounts", function(playerId)
    local xPlayer = loaded(playerId)
    return xPlayer and accountMap(xPlayer)
end)

exports("getItemCount", function(playerId, name)
    local xPlayer = loaded(playerId)

    if not xPlayer then
        return nil
    end

    return Core.CountItem(xPlayer, name)
end)

exports("getItemCounts", function(playerId, names)
    local xPlayer = loaded(playerId)
    return xPlayer and itemMap(xPlayer, names)
end)

exports("isAdmin", function(playerId)
    local xPlayer = loaded(playerId)
    return xPlayer and fieldReaders.isAdmin(xPlayer)
end)

exports("getFields", function(playerId, list)
    local xPlayer = loaded(playerId)

    if not xPlayer then
        return nil
    end

    local out = {}

    if type(list) == "string" then
        list = { list }
    elseif type(list) ~= "table" then
        return out
    end

    for i = 1, #list do
        local key = list[i]
        local read = fieldReaders[key]

        if read then
            out[key] = read(xPlayer)
        end
    end

    return out
end)
