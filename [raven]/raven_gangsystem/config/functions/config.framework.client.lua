local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ Everything the council can pick as a prize, without vehicles. kind is 1 for an item, 2 for money and 3 for a weapon
---@return table[] things { kind, name, label, melee }, melee for a weapon without rounds
function Config.FrameworkGoods()
    local out = {}
    local ok, items = pcall(exports.raven_core.GetItemCatalog, exports.raven_core)
    for name, info in pairs(ok and type(items) == "table" and items or {}) do
        --@ Not the used pieces of an item with uses, its main name gives a new one
        if not info[4] or info[4] == name then
            out[#out + 1] = { kind = 1, name = name, label = info[1] or name }
        end
    end
    for _, account in ipairs(ESX.GetPlayerData().accounts or {}) do
        out[#out + 1] = { kind = 2, name = account.name, label = account.label or account.name }
    end
    for _, weapon in ipairs(ESX.GetWeaponList() or {}) do
        out[#out + 1] = { kind = 3, name = weapon.name, label = weapon.label or weapon.name, melee = not weapon.ammo or nil }
    end
    return out
end

--@ What a player reads for an item, a weapon or an account in the history of a vault. The name when there is no label
---@param name string the name of the item
---@return string the label, or the name when there is no such item
function Config.FrameworkItemLabel(name)
    if type(name) ~= "string" then
        return name
    end
    local weapon = ESX.GetWeaponFromHash(name)
    if weapon then
        return weapon.label ~= "" and weapon.label or name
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
