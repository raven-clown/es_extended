Config.Hooks = Config.Hooks or {}

--@ Return false to stop the player opening a vault (for example while farming or in an event)
Config.Hooks.CanOpen = function(vaultKey)
    return true
end

--@ Replace these to use your own text UI. They default to ESX.TextUI / ESX.HideUI
Config.Hooks.ShowText = nil
Config.Hooks.HideText = nil
