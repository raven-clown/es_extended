Config.Hooks = Config.Hooks or {}

--@ Return false to stop the player opening a shop (for example while handcuffed or farming)
Config.Hooks.CanOpen = function(shopId)
    return not IsEntityDead(PlayerPedId())
end

--@ Notification for refusals and finished trades
Config.Hooks.Notify = function(text, kind)
    TriggerEvent("esx:showNotification", text, kind or "info")
end

--@ Replace these to use your own text UI. They default to ESX.TextUI / ESX.HideUI
Config.Hooks.ShowText = nil
Config.Hooks.HideText = nil
