local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character. job is what a job event sent, when there is one
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ What a player reads for an item, a weapon or an account. The name when there is no label
function Config.FrameworkLabel(name)
    if type(name) ~= "string" then
        return name
    end
    if name:sub(1, 7) == "WEAPON_" then
        local known, weapon = pcall(ESX.GetWeaponLabel, name)
        return known and weapon ~= "" and weapon or name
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
