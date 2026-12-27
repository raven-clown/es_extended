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

--@ What a player reads for a weapon somebody was seen with, nil when it is not known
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

local drawn = false

--@ A menu of ESX.UI.Menu, drawn by raven_menu or whatever else registers "default"
---@param name string
---@param data table { title, align, elements = { { label, right, value }, ... } }
---@param submit fun(value: any, menu: table, row: table) row is the element, with everything that was given for it
---@return boolean opened
function Config.FrameworkMenu(name, data, submit)
    --@ What is registered is a copy from the moment it was asked for, a menu that started later is not in an old one
    drawn = drawn or exports.raven_core:getSharedObject().UI.Menu.RegisteredTypes["default"] ~= nil
    if not drawn then
        return false
    end
    ESX.UI.Menu.Open("default", GetCurrentResourceName(), name, data, function(chosen, menu)
        submit(chosen.current.value, menu, chosen.current)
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

--@ One line to type in, drawn by whatever registers "dialog"
---@param name string what the dialog is called
---@param title string what stands above the line
---@param submit fun(text: string|nil) nil when nothing was typed. Does not run when the player goes back
---@return boolean opened
function Config.FrameworkInput(name, title, submit)
    if exports.raven_core:getSharedObject().UI.Menu.RegisteredTypes["dialog"] == nil then
        return false
    end
    ESX.UI.Menu.Open("dialog", GetCurrentResourceName(), name, { title = title }, function(typed, menu)
        menu.close()
        submit(typed.value ~= nil and tostring(typed.value) or nil)
    end, function(_, menu)
        menu.close()
    end)
    return true
end

---@param name string what the dialog is called
function Config.FrameworkInputClose(name)
    if ESX.UI.Menu.IsOpen("dialog", GetCurrentResourceName(), name) then
        ESX.UI.Menu.Close("dialog", GetCurrentResourceName(), name)
    end
end
