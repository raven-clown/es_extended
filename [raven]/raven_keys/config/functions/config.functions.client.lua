Config.Hooks = Config.Hooks or {}

--@ Every message raven_keys shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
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

--@ Runs when the player presses the key. plate is set when a key from the inventory was used. Return false to stop it, and
--@ a text or a key of config.locale.lua to say why: return false, "none"
Config.Hooks.WillToggle = function(plate)
    return true
end

--@ Runs on the player who pressed the key after the server locked or unlocked the vehicle
Config.Hooks.OnToggled = function(vehicle, locked)
end

--@ Runs for everyone who sees the vehicle lock or unlock. mine is true for the player who pressed the key
Config.Hooks.OnEffects = function(vehicle, locked, mine)
end

--@ Your own animation of the player who pressed the key. Return true when you played one, the default is skipped
Config.Hooks.Animation = function(ped, vehicle, locked)
    return false
end
