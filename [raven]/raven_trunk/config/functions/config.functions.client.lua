Config.Hooks = Config.Hooks or {}

--@ Every message raven_trunk shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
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

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

---@param vehicle integer the handle of the vehicle
---@param plate string the plate of the vehicle
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(vehicle, plate)
    return true
end

--@ vehicle is 0 when the trunk was opened from a garage
---@param vehicle integer the handle of the vehicle
---@param plate string the plate of the vehicle
Config.Hooks.Opened = function(vehicle, plate)
end

---@param vehicle integer the handle of the vehicle
---@param plate string the plate of the vehicle
Config.Hooks.Closed = function(vehicle, plate)
end

--@ act is "put" or "take", kind is "items", "accounts" or "weapon"
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is moved
---@param amount integer how much
---@param plate string the plate of the vehicle
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillMove = function(act, kind, name, amount, plate)
    return true
end
