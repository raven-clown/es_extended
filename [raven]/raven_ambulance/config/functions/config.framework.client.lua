--@ What the client reads from the framework. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade, onDuty } of the character. job is what a job event sent, when there is one
---@param job table|nil the job a job event sent
---@return table|nil { name, grade, onDuty }
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

---@param item string the name of the item, the main name of an item with uses counts all its pieces
---@return integer
function Config.FrameworkCount(item)
    local count = 0
    for _, entry in pairs(ESX.GetPlayerData().inventory or {}) do
        if entry.name == item or entry.base == item then
            count = count + math.floor(tonumber(entry.count) or 0)
        end
    end
    return count
end

--@ What a player reads for an item. The name when there is no label
---@param name string the name of the item
---@return string the label, or the name when there is no such item
function Config.FrameworkItemLabel(name)
    if type(name) ~= "string" then
        return tostring(name)
    end
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end

--@ What a player reads for a cause of death, nil when it was no weapon
---@param hash integer
---@return string|nil
function Config.FrameworkWeaponLabel(hash)
    local ok, weapon = pcall(ESX.GetWeaponFromHash, hash)
    if not ok or type(weapon) ~= "table" then
        return nil
    end
    if weapon.label then
        return weapon.label
    end
    local known, label = pcall(ESX.GetWeaponLabel, weapon.name)
    return known and label or nil
end

--@ The framework learns that the player is alive again
function Config.FrameworkSpawned()
    TriggerEvent(Config.EventRoute.playerSpawned)
    TriggerServerEvent(Config.EventRoute.playerSpawned)
end

local drawn = false

--@ A menu of ESX.UI.Menu, drawn by raven_menu or whatever else registers "default"
---@param name string
---@param data table { title, align, elements = { { label, right, rightStyle, value }, ... } }
---@param submit fun(value: any, menu: table)
---@return boolean opened
function Config.FrameworkMenu(name, data, submit)
    --@ What is registered is a copy from the moment it was asked for, a menu that started later is not in an old one
    drawn = drawn or exports.raven_core:getSharedObject().UI.Menu.RegisteredTypes["default"] ~= nil
    if not drawn then
        return false
    end
    ESX.UI.Menu.Open("default", GetCurrentResourceName(), name, data, function(chosen, menu)
        submit(chosen.current.value, menu)
    end, function(_, menu)
        menu.close()
    end)
    return true
end

---@param name string its name
---@return boolean
function Config.FrameworkMenuOpen(name)
    return ESX.UI.Menu.IsOpen("default", GetCurrentResourceName(), name)
end

---@param name string its name
function Config.FrameworkMenuClose(name)
    ESX.UI.Menu.Close("default", GetCurrentResourceName(), name)
end
