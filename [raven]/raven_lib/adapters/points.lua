local ESX = exports.raven_core:getSharedObject()

RavenPointsAdapter = {
    showText = function(text)
        ESX.TextUI(text)
    end,
    hideText = function()
        ESX.HideUI()
    end,
    registerInput = function(name, label, key, onPress)
        ESX.RegisterInput(name, label, "keyboard", key, onPress)
    end,
}
