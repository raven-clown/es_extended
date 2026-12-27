local ESX = exports.raven_core:getSharedObject()

--@ The only place that talks to the framework. kind is "default", "dialog" or "list"

---@param kind string the kind of menu, for example "default"
---@param open fun(namespace: string, name: string, data: table)
---@param close fun(namespace: string, name: string)
function Config.FrameworkRegister(kind, open, close)
    ESX.UI.Menu.RegisterType(kind, open, close)
end

--@ The menu with its functions submit, cancel, change and setElement, nil once it is closed
---@param kind string the kind of menu
---@param namespace string the script that opened it
---@param name string its name
---@return table|nil the menu with submit, cancel, change and setElement, nil once it is closed
function Config.FrameworkMenu(kind, namespace, name)
    return ESX.UI.Menu.GetOpened(kind, namespace, name)
end

--@ Every open menu: { type, namespace, name, resourceName }
---@return table[] { type, namespace, name, resourceName }
function Config.FrameworkMenus()
    return ESX.UI.Menu.GetOpenedMenus()
end

---@param kind string the kind of menu
---@param namespace string the script that opened it
---@param name string its name
function Config.FrameworkClose(kind, namespace, name)
    ESX.UI.Menu.Close(kind, namespace, name)
end
