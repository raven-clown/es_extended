Config.Hooks = Config.Hooks or {}

--@ Every message raven_breakdown shows. code is the key of the text in config.locale.lua, so one message can be handled on its own
--@ Example with another notification script: exports.my_notify:Show(text, kind)
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string the key in config.locale.lua
Config.Hooks.Notify = function(text, kind, code)
    local list = Config.Notify or {}
    local look = list[code]
    if look == nil then
        look = list.default or {}
    end
    if look == false then
        return
    end
    TriggerEvent(Config.EventRoute.notify, text, kind, look.duration, look.title)
end

--@ Before a crash goes into the engine. Return false to leave it with what the game took, for example in a safe zone
---@param vehicle integer the handle of the vehicle
---@param loss number health the engine would lose
---@return boolean|nil false leaves the engine alone
Config.Hooks.WillDamage = function(vehicle, loss)
    return true
end

--@ Before this player gets out of a dead car. Return false to let them sit
---@param vehicle integer the handle of the vehicle
---@return boolean|nil false lets them sit
Config.Hooks.WillLeave = function(vehicle)
    return true
end

--@ The engine died, or the car crawls from now on. Only on the client of the driver
---@param vehicle integer the handle of the vehicle
---@param limping boolean true when features.limp keeps it going
Config.Hooks.BrokeDown = function(vehicle, limping)
end

--@ The engine is above Config.Health.floor again. Only on the client of the driver, while they sit in it
---@param vehicle integer the handle of the vehicle
Config.Hooks.Repaired = function(vehicle)
end
