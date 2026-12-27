local ESX = exports.raven_core:getSharedObject()
local MENU <const> = "poses"
local OWN <const> = GetCurrentResourceName()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ Opens the menu "default" of the framework, whichever resource provides it
---@param title string the heading of the menu
---@param elements table[] { label, value }
---@param pick fun(value: any)
---@return boolean opened false when no resource provides it
function Config.FrameworkMenu(title, elements, pick)
    --@ What ESX above knows about menus is from the start of this resource, a menu resource can come later
    local types = exports.raven_core:getSharedObject().UI.Menu.RegisteredTypes
    if not types or not types.default then
        return false
    end
    ESX.UI.Menu.Open("default", OWN, MENU, { title = title, align = Config.MenuAlign, elements = elements }, function(data, menu)
        menu.close()
        pick(data.current.value)
    end, function(_, menu)
        menu.close()
    end)
    return true
end

function Config.FrameworkCloseMenu()
    ESX.UI.Menu.Close("default", OWN, MENU)
end
