Config.Hooks = Config.Hooks or {}

--@ Every message raven_hub shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own)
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

--@ Return false to keep the window closed, and a text or a key of config.locale.lua to say why
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function()
    return true
end

--@ The picture of the player on the front page. nil takes one of the character. Return the address of another one, for example of the
--@ phone, it is only shown to the player it belongs to
---@return string|nil
Config.Hooks.Picture = function()
    return nil
end

--@ Whether a button is shown to this player, next to resource and jobs in config.buttons.lua
---@param name string the name of the button, "set:phone" for the line phone of the settings
---@return boolean|nil false hides it
Config.Hooks.CanSee = function(name)
    return true
end

--@ The window is open or closed again
Config.Hooks.Opened = function()
end

Config.Hooks.Closed = function()
end

--@ Before a button does what it is there for. false stops it
---@param name string the name of the button, "travel" and "rewards" for the ones of the hub, "set:phone" for the line phone of the
--- settings, "match:gangs" for a planned match, "event:1", "banner:1" and "news:1" for the first one of the config
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUse = function(name)
    return true
end
