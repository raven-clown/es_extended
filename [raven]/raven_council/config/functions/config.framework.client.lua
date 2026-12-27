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
    return job or (ESX.GetPlayerData() or {}).job
end

local drawn = {}

--@ A menu of ESX.UI.Menu, drawn by raven_menu or whatever else registers these kinds
---@param kind string "default", "dialog" or "list"
---@param name string
---@param data table
---@param submit fun(data: table, menu: table)
---@return table|nil menu nil when nobody draws it
function Config.FrameworkMenu(kind, name, data, submit)
    --@ What is registered is a copy from the moment it was asked for, a menu that started later is not in an old one
    drawn[kind] = drawn[kind] or exports.raven_core:getSharedObject().UI.Menu.RegisteredTypes[kind] ~= nil
    if not drawn[kind] then
        return nil
    end
    return ESX.UI.Menu.Open(kind, GetCurrentResourceName(), name, data, submit, function(_, menu)
        menu.close()
    end)
end

---@param kind string the kind of menu, for example "default"
---@param name string its name
---@return boolean
function Config.FrameworkMenuOpen(kind, name)
    return ESX.UI.Menu.IsOpen(kind, GetCurrentResourceName(), name)
end

---@param kind string the kind of menu, for example "default"
---@param name string its name
function Config.FrameworkMenuClose(kind, name)
    ESX.UI.Menu.Close(kind, GetCurrentResourceName(), name)
end
