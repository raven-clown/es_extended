Config.Hooks = Config.Hooks or {}

--@ menu = { type, namespace, name }

--@ Runs before a menu shows, and again each time its script refreshes it. data is what the script handed over,
--@ change its fields to change the menu. Return false to refuse it, the menu is closed right away
---@param menu table { type, namespace, name }
---@param data table what the script handed over: title, elements and so on
---@return boolean|nil false closes it right away
Config.Hooks.WillOpen = function(menu, data)
    return true
end

---@param menu table { type, namespace, name }
Config.Hooks.Opened = function(menu)
end

---@param menu table { type, namespace, name }
Config.Hooks.Closed = function(menu)
end

--@ Runs before every sound, only while the feature sounds is on. name is move, turn, enter, back or refuse.
--@ Return true when you played one yourself
---@param name string "move", "turn", "enter", "back" or "refuse"
---@return boolean|nil true when you played one yourself
Config.Hooks.PlaySound = function(name)
    return false
end
