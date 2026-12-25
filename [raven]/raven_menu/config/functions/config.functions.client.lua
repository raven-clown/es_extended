Config.Hooks = Config.Hooks or {}

--@ menu = { type, namespace, name }

--@ Runs before a menu shows, and again each time its script refreshes it. data is what the script handed over,
--@ change its fields to change the menu. Return false to refuse it, the menu is closed right away
Config.Hooks.WillOpen = function(menu, data)
    return true
end

Config.Hooks.Opened = function(menu)
end

Config.Hooks.Closed = function(menu)
end

--@ Runs before every sound, only while the feature sounds is on. name is move, turn, enter, back or refuse.
--@ Return true when you played one yourself
Config.Hooks.PlaySound = function(name)
    return false
end
