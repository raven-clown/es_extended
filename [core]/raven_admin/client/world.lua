if not Config.World.Enabled then
    return
end

local Clock = AdminClock
local paused = false
local weather
local blackout

local function owned()
    return GetResourceState("raven_weather") == "started"
end

exports("pauseWorld", function(value)
    paused = value == true
    if owned() then
        exports.raven_weather:pause(paused)
    end
end)

local function current()
    if owned() then
        weather, blackout = nil, nil
        return nil
    end
    local w = GlobalState.raven_world
    return type(w) == "table" and w or nil
end

CreateThread(function()
    while true do
        local w = current()
        if w and not paused then
            local h, m, s = Clock.at({ minutes = w.minutes, at = w.at, rate = w.rate, freeze = w.freeze }, GetCloudTimeAsInt())
            NetworkOverrideClockTime(h, m, s)
        end
        Wait(1000)
    end
end)

CreateThread(function()
    while true do
        local w = current()
        if w and not paused then
            if w.weather ~= weather then
                local first = weather == nil
                weather = w.weather
                if not first then
                    SetWeatherTypeOvertimePersist(weather, (w.blend or 15) + 0.0)
                    Wait((w.blend or 15) * 1000)
                end
            end
            ClearOverrideWeather()
            ClearWeatherTypePersist()
            SetWeatherTypePersist(weather)
            SetWeatherTypeNow(weather)
            SetWeatherTypeNowPersist(weather)
            local snow = weather == "XMAS"
            SetForceVehicleTrails(snow)
            SetForcePedFootstepsTracks(snow)
            if w.blackout ~= blackout then
                blackout = w.blackout
                SetArtificialLightsState(blackout == true)
                SetArtificialLightsStateAffectsVehicles(false)
            end
        end
        Wait(2000)
    end
end)
