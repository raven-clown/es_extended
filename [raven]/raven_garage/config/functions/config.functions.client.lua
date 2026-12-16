Config.Hooks = Config.Hooks or {}

--@ Return false to stop the player opening a garage or pound (for example while farming)
Config.Hooks.CanOpen = function(kind)
    return true
end

--@ Fuel of the vehicle being stored. Swap in your fuel script here
Config.Hooks.GetFuel = function(vehicle)
    return GetVehicleFuelLevel(vehicle)
end

--@ Runs on the driver after a vehicle spawns. Swap in your fuel script here
Config.Hooks.OnSpawned = function(vehicle, fuel)
    SetVehicleFuelLevel(vehicle, fuel + 0.0)
end

--@ Replace these to use your own text UI. They default to ESX.TextUI / ESX.HideUI
Config.Hooks.ShowText = nil
Config.Hooks.HideText = nil
