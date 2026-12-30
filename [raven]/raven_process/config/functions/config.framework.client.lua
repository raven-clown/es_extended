--@ Where the client finds the player and their bag. Change this file to use another framework
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character. job is what a job event sent, when there is one
---@param job table|nil the job an event sent, nil to ask for it
---@return table|nil { name, grade }
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ Everything the player carries: { ["item:farm_rice"] = 5, ["account:money"] = 500 }. Only to show it, the server counts for itself.
--@ An item with a number of uses counts under its main name with all its pieces
---@return table<string, number>
function Config.FrameworkHeld()
    local data, out = ESX.GetPlayerData(), {}
    for _, item in pairs(data.inventory or {}) do
        for _, name in ipairs({ item.name, item.base ~= item.name and item.base or nil }) do
            out["item:" .. name] = (out["item:" .. name] or 0) + item.count
        end
    end
    for _, account in pairs(data.accounts or {}) do
        out["account:" .. account.name] = account.money
    end
    return out
end

--@ What a player reads for an item or an account. The name when there is no label
---@param name string the name of an item or an account
---@return string the label, or the name when there is none
function Config.FrameworkLabel(name)
    if type(name) ~= "string" then
        return name
    end
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    if ok and label then
        return label
    end
    for _, account in ipairs(ESX.GetPlayerData().accounts or {}) do
        if account.name == name then
            return account.label or name
        end
    end
    return name
end
