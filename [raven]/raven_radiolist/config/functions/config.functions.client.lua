Config.Hooks = Config.Hooks or {}

--@ Return true to keep the list off the screen for now, for example while a phone or a camera is open. Asked twice a second
---@return boolean true keeps the list off the screen
Config.Hooks.Covered = function()
    return Config.HideInPause and IsPauseMenuActive()
end

--@ Return false when the radio can not be used now, and the key of a text in config.locale.lua or a text that says why.
--@ Asked again while it is open, it closes when the answer changes
---@return boolean false when the radio can not be used now
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function()
    return not LocalPlayer.state.isDead, "not_now"
end

--@ The name as it is shown. The colors of chat names are taken out
---@param playerId integer the server id of the player
---@param name string the name from the server
---@return string the name as it is shown
Config.Hooks.ShowName = function(playerId, name)
    return (name:gsub("~[^~]+~", ""):gsub("%^%d", ""))
end

--@ Every message raven_radiolist shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "restricted" then ... end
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
