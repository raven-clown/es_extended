Config.Hooks = Config.Hooks or {}

--@ Every message raven_trunk shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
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

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

Config.Hooks.CanOpen = function(vehicle, plate)
    return true
end

--@ vehicle is 0 when the trunk was opened from a garage
Config.Hooks.Opened = function(vehicle, plate)
end

Config.Hooks.Closed = function(vehicle, plate)
end

--@ act is "put" or "take", kind is "items", "accounts" or "weapon"
Config.Hooks.WillMove = function(act, kind, name, amount, plate)
    return true
end
