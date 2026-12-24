Config.Hooks = Config.Hooks or {}

--@ Every message raven_banking shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "received" then ... end
--@ Example with another notification script: exports.my_notify:Show(text, kind)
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

--@ The text at an ATM or a counter, shown when the player steps up to it, and taking it away.
--@ point = { key = the name of the place, index = the number of the point, coords = vector3 }
--@ Example with another script: exports.my_text3d:show(text, point.coords)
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

--@ Run when the player steps up to a place and away from it
Config.Hooks.EnteredPoint = function(point)
end

Config.Hooks.ExitedPoint = function(point)
end

--@ Runs after a prop or ped of a point is placed and before it is removed. kind is "object" or "ped"
Config.Hooks.PropSpawned = function(kind, entity, point)
end

Config.Hooks.PropRemoved = function(kind, entity, point)
end

--@ Return false to stop it before the server is asked, and a text or a key of config.locale.lua to say why. Put rules that must hold
--@ in config.functions.server.lua, a player can change this file
Config.Hooks.CanOpen = function(placeName)
    return true
end

--@ The window is open or closed again. placeName is nil when a script opened it. Example: an animation at the ATM
Config.Hooks.Opened = function(placeName, screen)
end

Config.Hooks.Closed = function(placeName, screen)
end

--@ Where something in the history happened, for a place without a label of its own. The default is the name of the street
Config.Hooks.PlaceName = function(x, y)
    local street = GetStreetNameAtCoord(x + 0.0, y + 0.0, 30.0)
    return street and street ~= 0 and GetStreetNameFromHashKey(street) or nil
end
