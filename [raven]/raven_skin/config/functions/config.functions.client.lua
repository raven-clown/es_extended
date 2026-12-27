Config.Hooks = Config.Hooks or {}

--@ Every message raven_skin shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "offer_yes" then ... end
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

--@ The text at a point, shown when the player steps up to it, and taking it away.
--@ point = { key = the name of the shop, index = the number of the point, coords = vector3 }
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

--@ Return false to stop a shop before the server is asked, and a text or a key of config.locale.lua to say why. shop is its name in
--@ config.shops.lua. Put rules that must hold in config.functions.server.lua, a player can change this file
Config.Hooks.CanOpen = function(shop)
    return true
end

--@ A panel is open or closed again. Example: take the HUD away while a character is dressed
Config.Hooks.Opened = function(shop)
end

Config.Hooks.Closed = function(shop)
end

--@ The player bought something. parts = { "torso", ... }. Example: a sound
Config.Hooks.Bought = function(shop, parts)
end

--@ Before a new character is made, for example to bring it to a room of its own. What it does here is up to you, raven_skin only
--@ holds the character where it stands. again is true for a character that was finished before, for example with a reskin card
Config.Hooks.Creating = function(again)
end

--@ The character is finished
Config.Hooks.Created = function(again)
end
