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

--@ Everything the player carries: { ["item:bread"] = 5, ["account:money"] = 500, ["weapon:WEAPON_BAT"] = 1 }
---@return table<string, number> { ["item:bread"] = 5, ["account:money"] = 500, ["weapon:WEAPON_BAT"] = 1 }
function Config.FrameworkHeld()
    local data, out = ESX.GetPlayerData(), {}
    for _, item in pairs(data.inventory or {}) do
        --@ Every piece of an item with uses counts for its main name too
        for name in pairs({ [item.name] = true, [item.base or item.name] = true }) do
            out["item:" .. name] = (out["item:" .. name] or 0) + item.count
        end
    end
    for _, account in pairs(data.accounts or {}) do
        out["account:" .. account.name] = account.money
    end
    for _, weapon in pairs(data.loadout or {}) do
        out["weapon:" .. weapon.name] = 1
    end
    return out
end

--@ What a player reads for an item, a weapon or an account. The name when there is no label
---@param name string the name of an item or a weapon
---@return string the label, or the name when there is none
function Config.FrameworkLabel(name)
    if type(name) ~= "string" then
        return name
    end
    if Config.Customs and Config.Customs[name] then
        return Config.Customs[name].label or name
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

--@ What a player reads for a vehicle. The game knows it for its own models, write label = "..." in the prize for others
---@param model string the name of the model
---@return string
function Config.FrameworkVehicleLabel(model)
    local shown = GetDisplayNameFromVehicleModel(joaat(model))
    local text = shown and shown ~= "CARNOTFOUND" and GetLabelText(shown) or "NULL"
    return text ~= "NULL" and text or model:sub(1, 1):upper() .. model:sub(2)
end
