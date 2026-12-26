--@ What the client reads from the framework. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ What a player reads for a weapon. Config.Locale.weapons wins, the name without its first word is what is left
---@param name string WEAPON_BAT
---@return string
function Config.FrameworkWeaponLabel(name)
    local own = (Config.Locale.weapons or {})[name]
    if own then
        return own
    end
    local ok, weapon = pcall(ESX.GetWeaponFromHash, joaat(name))
    if ok and type(weapon) == "table" then
        if type(weapon.label) == "string" and weapon.label ~= "" then
            return weapon.label
        end
        local known, label = pcall(ESX.GetWeaponLabel, weapon.name or name)
        if known and type(label) == "string" and label ~= "" then
            return label
        end
    end
    local plain = name:gsub("^WEAPON_", ""):gsub("_LV(%d+)$", " %1"):gsub("_", " "):lower()
    return (plain:gsub("^%l", string.upper))
end

--@ The framework learns that the player is alive again
function Config.FrameworkSpawned()
    TriggerEvent(Config.EventRoute.playerSpawned)
    TriggerServerEvent(Config.EventRoute.playerSpawned)
end
