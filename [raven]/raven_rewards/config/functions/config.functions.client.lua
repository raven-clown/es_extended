Config.Hooks = Config.Hooks or {}

--@ Every message raven_rewards shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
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

--@ Return false to keep the window closed, and a text or a key of config.locale.lua to say why. Put rules that must hold in
--@ config.functions.server.lua, a player can change this file
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function()
    return true
end

--@ The window is open or closed again
Config.Hooks.Opened = function()
end

Config.Hooks.Closed = function()
end

--@ The player took a reward in the window. Example: a sound
---@param kind string "today", "calendar" or "streak"
Config.Hooks.Took = function(kind)
end
