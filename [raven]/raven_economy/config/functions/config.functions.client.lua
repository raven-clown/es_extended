Config.Hooks = Config.Hooks or {}

--@ Can and Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "closed". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

--@ For example while handcuffed or farming
Config.Hooks.CanOpen = function(shopId)
    return true
end

--@ Every message raven_economy shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "no_money" then ... end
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

--@ The text shown while the player stands at a shop, and taking it away again
--@ point = { shop = the id of the shop, point = its place in the shop's points, coords = vector3 }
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

--@ Run when the player steps into and out of a point. ExitedPoint runs after the text is hidden, so it can show another one
Config.Hooks.EnteredPoint = function(point)
end

Config.Hooks.ExitedPoint = function(point)
end

--@ Run after a shop or the price guide opens and closes. shopId is nil for the guide
Config.Hooks.Opened = function(shopId)
end

Config.Hooks.Closed = function(shopId)
end

--@ offerId is the id of the offer, times how many times the player runs it
Config.Hooks.WillTrade = function(shopId, offerId, times)
    return true
end

Config.Hooks.OnTrade = function(shopId, offerId, times)
end

--@ Runs after a prop or ped of a shop is placed and before it is removed. kind is "object" or "ped", point.shop is the shop
Config.Hooks.PropSpawned = function(kind, entity, point)
end

Config.Hooks.PropRemoved = function(kind, entity, point)
end
