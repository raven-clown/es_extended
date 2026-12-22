RavenPointsAdapter = {
    showText = function(text)
        if GetResourceState("raven_notify") == "started" then
            exports.raven_notify:prompt(text)
        elseif GetResourceState("esx_textui") == "started" then
            exports.esx_textui:TextUI(text)
        end
    end,
    hideText = function()
        if GetResourceState("raven_notify") == "started" then
            exports.raven_notify:hidePrompt()
        elseif GetResourceState("esx_textui") == "started" then
            exports.esx_textui:HideUI()
        end
    end,
    registerInput = function(name, label, key, onPress)
        RegisterCommand(name, onPress, false)
        RegisterKeyMapping(name, label or "", "keyboard", key or "")
    end,
}
