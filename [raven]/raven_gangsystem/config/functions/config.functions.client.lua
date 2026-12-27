Config.Hooks = Config.Hooks or {}

--@ Messages of raven_gangsystem. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string|nil the key in config.locale.lua, nil for a text of your own
Config.Hooks.Notify = function(text, kind, code)
    TriggerEvent(Config.EventRoute.notify, text, kind)
end

--@ Before the window opens. Return false to stop it, and a text or a key of config.locale.lua to say why. Rules that must hold go
--@ into config.functions.server.lua, a player can change this file
---@param page string "mine", "board", "rank", "story" or "council"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(page)
    return true
end

--@ The place to hide and show the rest of your screen
Config.Hooks.Opened = function()
end

Config.Hooks.Closed = function()
end

--@ The text beside a place of Config.Places. nil uses the one of the game
Config.Hooks.ShowText = nil
Config.Hooks.HideText = nil
