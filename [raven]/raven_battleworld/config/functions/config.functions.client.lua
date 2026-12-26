Config.Hooks = Config.Hooks or {}

--@ Every message raven_battleworld shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own). Example with another notification script: exports.my_notify:Show(text, kind)
Config.Hooks.Notify = function(text, kind, code)
    local list = Config.Notify or {}
    local look = code and list[code]
    if look == nil then
        look = list.default or {}
    end
    if look == false then
        return
    end
    TriggerEvent(Config.EventRoute.notify, text, kind, look.duration, look.title)
end

--@ The text at a place of Config.Open.points, and taking it away. point = { index, coords }
Config.Hooks.ShowText = function(text, point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({ text = text, coords = point.coords })
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:TextUI(text)
    end
end

Config.Hooks.HideText = function(point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt()
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:HideUI()
    end
end

--@ Return false to keep the window closed, and a text or a key of config.locale.lua to say why
Config.Hooks.CanOpen = function()
    return true
end

--@ The match took the player in, or let them go. The place to hide what would lie over the score bar.
--@ match = { code, side, arena, size, need }
Config.Hooks.Entered = function(match)
end

Config.Hooks.Left = function()
end

--@ One of the big screens covers everything, or is gone again
Config.Hooks.BigScreen = function(on)
end

--@ winner is 1, 2 or 0
Config.Hooks.RoundOver = function(round, winner, own)
end
