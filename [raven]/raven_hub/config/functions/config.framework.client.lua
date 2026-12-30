--@ What the client reads from the framework. All of it is only for showing
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ What a player reads for an item, a weapon or an account. The name when there is no label
---@param name string the name of the item, the weapon or the account
---@return string the label, or the name when there is no such thing
function Config.FrameworkLabel(name)
    if type(name) ~= "string" then
        return tostring(name)
    end
    if name:upper():sub(1, 7) == "WEAPON_" then
        local known, weapon = pcall(ESX.GetWeaponLabel, name:upper())
        return known and weapon and weapon ~= "" and weapon or name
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

--@ Who the player is
---@return table { name, job = the name of the job, grade, label = the job as players read it, rank = the grade the same way }
function Config.FrameworkMe()
    local data = ESX.GetPlayerData() or {}
    local job = data.job or {}
    local name = data.name
    if type(name) ~= "string" or name == "" then
        name = data.firstName and ("%s %s"):format(data.firstName, data.lastName or "") or GetPlayerName(PlayerId())
    end
    return { name = name, job = job.name, grade = tonumber(job.grade) or 0, label = job.label or job.name, rank = job.grade_label }
end
