Config.Hooks = Config.Hooks or {}

--@ Every message raven_billing shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "new_bill" then ... end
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
--@ point = { key = the name of the place, index = the number of the point, coords = vector3 }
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

--@ Return false to stop a window before the server is asked, and a text or a key of config.locale.lua to say why. name is "bills" or
--@ "pad". Put rules that must hold in config.functions.server.lua, a player can change this file
---@param name string "bills" or "pad"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(name)
    return true
end

--@ The window is open or closed again. Example: an animation with a notepad
---@param name string "bills" or "pad"
Config.Hooks.Opened = function(name)
end

---@param name string "bills" or "pad"
Config.Hooks.Closed = function(name)
end

--@ Money was taken by itself. what = { money, bank, other, owed = what is still owed, left = cash and main account now }.
--@ Return false when a HUD of yours shows it, then the slip stays away
---@param what table { money, bank, other, owed, left }
---@return boolean|nil false keeps the slip away
Config.Hooks.ShowSlip = function(what)
    return true
end

--@ Where a bill was written. The default is the name of the street
---@param x number
---@param y number
---@return string|nil the name, nil shows none
Config.Hooks.PlaceName = function(x, y)
    local street = GetStreetNameAtCoord(x + 0.0, y + 0.0, 30.0)
    return street and street ~= 0 and GetStreetNameFromHashKey(street) or nil
end
