Config.Hooks = Config.Hooks or {}

--@ Runs before the inventory opens, kind is "self", "search" or "container". Return false to refuse
--@ (handcuffed, in a minigame, in a menu of your own)
Config.Hooks.CanOpen = function(kind)
    return true
end

--@ Runs after the inventory opened
Config.Hooks.Opened = function(kind)
end

--@ Runs after the inventory closed
Config.Hooks.Closed = function(kind)
end

--@ Runs before an item is used from the inventory or hotbar, return true when you handled it yourself
--@ and the core should not be asked to use it. Other resources can do the same per item with
--@ exports.raven_inventory:registerClientUse(name, function(name) ... end)
Config.Hooks.ClientUse = function(itemName)
    return false
end
