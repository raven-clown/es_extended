Config.Hooks = Config.Hooks or {}

--@ Messages of raven_phone while the phone is put away. kind is "success", "error" or "info", code is the key of the text in
--@ config.locale.lua
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string|nil the key in config.locale.lua, nil for a text of your own
Config.Hooks.Notify = function(text, kind, code)
    TriggerEvent(Config.EventRoute.notify, text, kind)
end

--@ Before the phone opens. Return false to stop it, and a text or a key of config.locale.lua to say why. Rules that must hold go
--@ into config.functions.server.lua, a player can change this file
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function()
    return true
end

--@ The place to hide and show the rest of your screen
Config.Hooks.Opened = function()
end

Config.Hooks.Closed = function()
end

--@ The camera of the phone is on the screen, or not any more. The page of another resource is never in a picture, text that is
--@ drawn in the world is: stop drawing it here
Config.Hooks.CameraOn = function()
    if GetResourceState("raven_hud") == "started" then
        exports.raven_hud:hide(true, "camera")
    end
end

Config.Hooks.CameraOff = function()
    if GetResourceState("raven_hud") == "started" then
        exports.raven_hud:hide(false, "camera")
    end
end

--@ The weather and the lights. raven_weather when it runs, what the game shows otherwise
---@return string|nil name, boolean blackout, integer|nil degrees nil takes the ones of config.weather.lua
Config.Hooks.Weather = function()
    local state = GlobalState.raven_weather
    if type(state) == "table" and state.weather then
        return state.weather, state.blackout == true, tonumber(GlobalState.raven_degrees)
    end
    local hash = GetPrevWeatherTypeHashName()
    for name in pairs(Config.Weather.types) do
        if joaat(name) == hash then
            return name, false
        end
    end
    return nil, false
end

--@ What a place on the map is called, for a place somebody sent
---@param x number
---@param y number
---@return string
Config.Hooks.PlaceName = function(x, y)
    local street = GetStreetNameFromHashKey(GetStreetNameAtCoord(x, y, 30.0))
    local zone = GetLabelText(GetNameOfZone(x, y, 30.0))
    if zone == "NULL" then
        return street
    end
    return street ~= "" and ("%s, %s"):format(street, zone) or zone
end

--@ How long one minute in the city is, in ms. The clock on the phone runs with it between two looks at the game
---@return integer in milliseconds
Config.Hooks.MinuteLength = function()
    local ms = GetMillisecondsPerGameMinute()
    return ms and ms > 0 and ms or 2000
end
