Config.Hooks = Config.Hooks or {}

--@ Return false to stop the player opening a trunk (for example while farming)
Config.Hooks.CanOpen = function()
    return true
end

--@ Runs when a trunk opens and closes. vehicle is 0 when the trunk was opened from a garage
Config.Hooks.Opened = function(vehicle, plate)
end

Config.Hooks.Closed = function(vehicle, plate)
end
