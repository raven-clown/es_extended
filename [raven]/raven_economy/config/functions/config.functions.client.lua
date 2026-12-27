Config.Hooks = Config.Hooks or {}

--@ Can and Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "closed". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

--@ For example while handcuffed or farming
---@param shopId string the id of the shop
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(shopId)
    return true
end

--@ Every message raven_economy shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "no_money" then ... end
--@ Example with another notification script: exports.my_notify:Show(text, kind)
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string|nil the key in config.locale.lua, nil for a text of your own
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
---@param text string what the player reads
---@param point table { key, index, coords }
Config.Hooks.ShowText = function(text, point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({ text = text, coords = point.coords })
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:TextUI(text)
    end
end

---@param point table { key, index, coords }
Config.Hooks.HideText = function(point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt()
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:HideUI()
    end
end

--@ Run when the player steps into and out of a point. ExitedPoint runs after the text is hidden, so it can show another one
---@param point table { key, index, coords }
Config.Hooks.EnteredPoint = function(point)
end

---@param point table { key, index, coords }
Config.Hooks.ExitedPoint = function(point)
end

--@ Run after a shop or the price guide opens and closes. shopId is nil for the guide
---@param shopId string|nil the id of the shop, nil for the price guide
Config.Hooks.Opened = function(shopId)
end

---@param shopId string|nil the id of the shop, nil for the price guide
Config.Hooks.Closed = function(shopId)
end

--@ offerId is the id of the offer, times how many times the player runs it
---@param shopId string the id of the shop
---@param offerId string|integer the id of the offer
---@param times integer how many times it runs
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillTrade = function(shopId, offerId, times)
    return true
end

---@param shopId string the id of the shop
---@param offerId string|integer the id of the offer
---@param times integer how many times it runs
Config.Hooks.OnTrade = function(shopId, offerId, times)
end

--@ Runs after a prop or ped of a shop is placed and before it is removed. kind is "object" or "ped", point.shop is the shop
---@param kind string "object" or "ped"
---@param entity integer the handle of the entity
---@param point table { key, index, coords }
Config.Hooks.PropSpawned = function(kind, entity, point)
end

---@param kind string "object" or "ped"
---@param entity integer the handle of the entity
---@param point table { key, index, coords }
Config.Hooks.PropRemoved = function(kind, entity, point)
end
