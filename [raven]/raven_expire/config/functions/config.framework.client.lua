local ESX = exports.raven_core:getSharedObject()

--@ The label of an item or weapon, or the value itself when it is neither
function Config.FrameworkLabel(name)
    if type(name) ~= "string" then
        return name
    end
    if name:sub(1, 7) == "WEAPON_" then
        return ESX.GetWeaponLabel(name) or name
    end
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end
