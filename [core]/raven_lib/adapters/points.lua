RavenPointsAdapter = {
    --@ raven_notify floats the text over the place when Config.Prompt.place there says "world"
    showText = function(text, p)
        if GetResourceState("raven_notify") == "started" then
            exports.raven_notify:prompt({ text = text, coords = p.coords, hold = p.hold })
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
    --@ The key of the text is held down, or was let go too early
    holding = function(on)
        if GetResourceState("raven_notify") == "started" then
            exports.raven_notify:holdPrompt(on)
        end
    end,
    registerInput = function(name, label, key, onPress)
        RegisterCommand(name, onPress, false)
        RegisterKeyMapping(name, label or "", "keyboard", key or "")
    end,
    --@ A command with + in front runs when the key goes down, the one with - when it comes up
    registerHold = function(name, label, key, onDown, onUp)
        RegisterCommand("+" .. name, onDown, false)
        RegisterCommand("-" .. name, onUp, false)
        RegisterKeyMapping("+" .. name, label or "", "keyboard", key or "")
    end,
}
