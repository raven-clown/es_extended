RavenPointsAdapter = {
    showText = function(text)
        if GetResourceState("esx_textui") == "started" then
            exports.esx_textui:TextUI(text)
        end
    end,
    hideText = function()
        if GetResourceState("esx_textui") == "started" then
            exports.esx_textui:HideUI()
        end
    end,
    registerInput = function(name, label, key, onPress)
        RegisterCommand(name, onPress, false)
        RegisterKeyMapping(name, label or "", "keyboard", key or "")
    end,
}
