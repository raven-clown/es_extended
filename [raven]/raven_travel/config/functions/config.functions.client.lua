Config.Hooks = Config.Hooks or {}

--@ Every message raven_travel shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "arrived" then ... end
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

--@ The text at a point, shown when the player steps up to it, and taking it away.
--@ point = { key = the name of the point, index = the number of the place, coords = vector3 }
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

--@ Return false to keep the window closed, and a text or a key of config.locale.lua to say why. Put rules that must hold in
--@ config.functions.server.lua, a player can change this file
---@param point string|nil the name of the point in config.points.lua, nil away from them
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(point)
    return true
end

--@ The window is open or closed again
Config.Hooks.Opened = function()
end

Config.Hooks.Closed = function()
end

--@ The countdown begins, and the player has landed. Example: a sound
---@param name string the name of the destination
---@param seconds integer how long it counts
Config.Hooks.Leaving = function(name, seconds)
end

---@param name string the name of the destination
Config.Hooks.Arrived = function(name)
end
