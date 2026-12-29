Config.Hooks = Config.Hooks or {}

--@ Every message raven_garden shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "watered" then ... end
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

--@ The bar while the player works. Waits until it is over: true when it ran to its end, false when the player stopped it, nil when there
--@ is no bar. Then the plate of raven_garden shows one. The server measures the time by itself
---@param label string what the player does
---@param duration integer in milliseconds
---@return boolean|nil done
Config.Hooks.Progress = function(label, duration)
    if GetResourceState("raven_notify") ~= "started" then
        return nil
    end
    return exports.raven_notify:progress({ label = label, duration = duration, cancel = true })
end

--@ Takes that bar away before its end
Config.Hooks.StopProgress = function()
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:cancelProgress()
    end
end

--@ True while the plate has to stay away, for example under a window of yours
---@return boolean
Config.Hooks.PlateHidden = function()
    return IsPauseMenuActive() == true or IsPauseMenuActive() == 1
end

--@ Before the server is asked. action is "plant", "water", "feed", "harvest" or "refill". Return false to stop it, and a text or a key of
--@ config.locale.lua to say why. The server has hooks of its own for rules nobody can get around
---@param action string
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillWork = function(action)
    return true
end

--@ The work is over, finished or not
---@param action string
Config.Hooks.WorkEnded = function(action)
end
