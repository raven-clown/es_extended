local Clock = WeatherClock
local L = Config.Locale

local world
local rates
local offset
local applied
local blending = 0
local personal
local paused = false
local inZone = false
local lightsOff

local function serverNow()
    if not offset then
        return nil
    end
    return offset + GetGameTimer() / 1000
end

RegisterNetEvent("raven_weather:now", function(t)
    t = tonumber(t)
    if t then
        offset = t - GetGameTimer() / 1000
    end
end)

local function shown()
    return personal or (world and world.weather)
end

local function lock(name)
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    SetWeatherTypeNowPersist(name)
    SetOverrideWeather(name)
    local snow = name == "XMAS"
    SetForceVehicleTrails(snow)
    SetForcePedFootstepsTracks(snow)
end

local function applyWeather(instant)
    local name = shown()
    if not name or name == applied or paused then
        return
    end
    local seconds = world and world.blend or 0
    applied = name
    if instant or seconds <= 0 then
        lock(name)
        return
    end
    blending = blending + 1
    local token = blending
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    SetWeatherTypeOvertimePersist(name, seconds + 0.0)
    SetTimeout(seconds * 1000, function()
        if blending == token then
            blending = 0
            lock(name)
        end
    end)
end

local function applyBlackout()
    if not world or paused then
        return
    end
    if world.blackout ~= lightsOff then
        lightsOff = world.blackout == true
        SetArtificialLightsState(lightsOff)
        SetArtificialLightsStateAffectsVehicles(false)
    end
end

local function zoneAt(coords)
    for i = 1, #Config.FixedTime do
        local z = Config.FixedTime[i]
        if #(coords - z.coords) <= z.radius then
            return z
        end
    end
    return nil
end

local function gameMinutes()
    return GetClockHours() * 60 + GetClockMinutes() + GetClockSeconds() / 60
end

local function applyClock(force)
    if not world or paused then
        return
    end
    local zone = #Config.FixedTime > 0 and zoneAt(GetEntityCoords(PlayerPedId())) or nil
    if zone then
        inZone = true
        PauseClock(true)
        NetworkOverrideClockTime(zone.hour, zone.minute or 0, 0)
        return
    end
    local t = serverNow()
    if not t then
        return
    end
    local target = Clock.minutes(world, t, rates)
    local h, m, sec = Clock.split(target)
    if world.freeze then
        PauseClock(true)
        NetworkOverrideClockTime(h, m, sec)
        inZone = false
        return
    end
    PauseClock(false)
    NetworkOverrideClockMillisecondsPerGameMinute(math.floor(Clock.rate(target, rates)))
    if force or inZone or math.abs(Clock.drift(target, gameMinutes())) > 1.0 then
        NetworkOverrideClockTime(h, m, sec)
    end
    inZone = false
end

local function take(value)
    if type(value) ~= "table" or type(value.weather) ~= "string" then
        return
    end
    local first = world == nil
    world = value
    rates = { day = value.day, night = value.night, dayStart = value.dayStart, nightStart = value.nightStart }
    applyWeather(first)
    applyBlackout()
    applyClock(true)
end

AddStateBagChangeHandler("raven_weather", "global", function(_, _, value)
    take(value)
end)

CreateThread(function()
    TriggerServerEvent("raven_weather:now")
    take(GlobalState.raven_weather)
    local asked = GetGameTimer()
    while true do
        Wait(1000)
        if not offset and GetGameTimer() - asked > 6000 then
            asked = GetGameTimer()
            TriggerServerEvent("raven_weather:now")
        end
        applyClock(false)
    end
end)

CreateThread(function()
    while true do
        Wait(5000)
        local name = shown()
        if name and blending == 0 and not paused and applied == name and (GetPrevWeatherTypeHashName() & 0xFFFFFFFF) ~= (joaat(name) & 0xFFFFFFFF) then
            lock(name)
        end
    end
end)

exports("pause", function(value)
    paused = value == true
    if not paused then
        applied = nil
        lightsOff = nil
        applyWeather(true)
        applyBlackout()
        applyClock(true)
    end
end)

exports("getWeather", function()
    return world and world.weather or nil
end)

local allowed = {}
for _, name in ipairs(Config.Personal and Config.Personal.Allowed or {}) do
    allowed[name:upper()] = true
end

local ERRORS <const> = { no_permission = true, bad_weather = true, bad_time = true, personal_bad = true }

local function notify(key, ...)
    if L[key] then
        Config.Notify(L[key]:format(...), ERRORS[key] and "error" or "info", key)
    end
end

RegisterNetEvent("raven_weather:notify", notify)

if Config.Personal and type(Config.Personal.Command) == "string" and Config.Personal.Command ~= "" then
    local saved = GetResourceKvpString("personal")
    if saved and allowed[saved] then
        personal = saved
    end
    RegisterCommand(Config.Personal.Command, function(_, args)
        local value = type(args[1]) == "string" and args[1]:upper() or ""
        if value == "" or value == "OFF" then
            personal = nil
            DeleteResourceKvp("personal")
            applyWeather(false)
            return notify("personal_off")
        end
        if not allowed[value] then
            return notify("personal_bad", table.concat(Config.Personal.Allowed, " "))
        end
        personal = value
        SetResourceKvp("personal", value)
        applyWeather(false)
        notify("personal_set", value)
    end, false)
end
