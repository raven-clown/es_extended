Config.Hooks = Config.Hooks or {}

--@ Every message raven_hud shows. code is the key of the text in config.locale.lua, so one message can be handled on its own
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

--@ True while the player is down: everything goes away and neither the panel nor the belt work. Without the resource of
--@ Config.DeadState the game decides
---@return boolean true when the player is down
Config.Hooks.IsDown = function()
    if GetResourceState(Config.DeadState.resource) ~= "started" then
        local dead = IsEntityDead(PlayerPedId())
        return dead == true or dead == 1
    end
    return LocalPlayer.state[Config.DeadState.name] == true
end

--@ True when the player can not use their hands. The server asks its own hook again
---@return boolean true when the player can not use their hands
Config.Hooks.IsCuffed = function()
    return GetResourceState("raven_police") == "started" and exports.raven_police:isCuffed() == true
end

--@ Before the server is asked for something in the car panel. Return false to stop it, and a text or a key of config.locale.lua to say
--@ why. Rules that must hold belong in config.functions.server.lua, a player can change this file
---@param action string "door", "window", "hood", "trunk", "seat", "engine" or "hazard"
---@param index integer the door, window or seat, 0 for the rest
---@param vehicle integer the handle of the vehicle
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUse = function(action, index, vehicle)
    return true
end

--@ Turns the engine on or off after the server agreed. For a key or fuel script that has to know
---@param vehicle integer the handle of the vehicle
---@param on boolean
Config.Hooks.Engine = function(vehicle, on)
    --@ Turned off it stays off until somebody turns it on
    SetVehicleEngineOn(vehicle, on, false, not on)
end

--@ The belt was closed or opened
---@param on boolean
Config.Hooks.Belted = function(on)
end

--@ How full the tank is, for fuel scripts with a value of their own. nil reads the tank of the game with Config.FuelScale
--@ Example: return exports.my_fuel:getFuel(vehicle)
---@param vehicle integer the handle of the vehicle
---@return number|nil percent 0 to 100
Config.Hooks.Fuel = function(vehicle)
    return nil
end

--@ Everything went off the screen or came back
---@param hidden boolean
Config.Hooks.Hidden = function(hidden)
end

--@ A position of the notifications has to make room, or is free again
---@param position string for example "bottom-right"
---@param x number|nil room to the side in pixels of a 1080p screen, nil puts it back
---@param y number|nil room to the bottom
Config.Hooks.MoveNotify = function(position, x, y)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:move(position, x, y)
    end
end
