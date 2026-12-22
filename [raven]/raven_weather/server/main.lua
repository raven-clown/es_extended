local State, Cycle = WeatherState, WeatherCycle
local L = Config.Locale
local _, ordered = State.types(Config.Types)
local blend = math.max(0, tonumber(Config.Blend) or 15)
local s
local nextChange = 0

local function now()
    return os.time()
end

local function save()
    SetResourceKvp("state", json.encode(State.saved(s, now())))
end

local function publish()
    GlobalState.raven_weather = State.payload(s, blend)
    save()
end

local function entryOf(name)
    local c = Config.Cycle or {}
    return (c.Weathers or {})[name] or c.Default
end

local function schedule()
    nextChange = now() + Cycle.seconds(entryOf(s.weather), 30, math.random)
end

local Weather = {}

function Weather.setWeather(name)
    local ok, changed = State.setWeather(s, name)
    if ok and changed then
        publish()
        schedule()
    end
    return ok == true
end

function Weather.setTime(hour, minute)
    if not State.setTime(s, now(), hour, minute or 0) then
        return false
    end
    publish()
    return true
end

function Weather.setFreeze(value)
    if not State.setFreeze(s, now(), value) then
        return false
    end
    publish()
    return true
end

function Weather.setBlackout(value)
    if not State.setBlackout(s, value) then
        return false
    end
    publish()
    return true
end

function Weather.setCycle(value)
    if type(value) ~= "boolean" then
        return false
    end
    if s.cycle ~= value then
        s.cycle = value
        if value then
            schedule()
        end
        save()
    end
    return true
end

function Weather.getState()
    return State.public(s, now(), ordered)
end

local function load()
    local saved
    local raw = GetResourceKvpString("state")
    if raw then
        local ok, v = pcall(json.decode, raw)
        saved = ok and type(v) == "table" and v or nil
    end
    s = State.new(Config, saved, now())
    publish()
    schedule()
end

load()
Console.loaded(#ordered, "weather types")

CreateThread(function()
    local saveAt = now() + 60
    while true do
        Wait(10000)
        local t = now()
        if s.cycle and t >= nextChange then
            local nextName = Cycle.pick(s.weather, entryOf(s.weather), s.valid, math.random)
            local _, changed = State.setWeather(s, nextName)
            if changed then
                publish()
            end
            schedule()
        end
        if t >= saveAt then
            saveAt = t + 60
            save()
        end
    end
end)

local asked = {}

RegisterNetEvent("raven_weather:now", function()
    local src = source
    local t = GetGameTimer()
    if asked[src] and t - asked[src] < 5000 then
        return
    end
    asked[src] = t
    TriggerClientEvent("raven_weather:now", src, now())
end)

AddEventHandler("playerDropped", function()
    asked[source] = nil
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and s then
        save()
    end
end)

--@ key is a text of config.locale.lua, the client looks it up and fills in the rest
local function reply(src, key, ...)
    if src == 0 then
        Console.reply(L[key], ...)
    else
        TriggerClientEvent("raven_weather:notify", src, key, ...)
    end
end

local function command(key, fn)
    local name = Config.Commands and Config.Commands[key]
    if type(name) ~= "string" or name == "" then
        return
    end
    RegisterCommand(name, function(src, args)
        if src ~= 0 and not IsPlayerAceAllowed(src, Config.Ace) then
            return reply(src, "no_permission")
        end
        fn(src, args)
    end, false)
end

command("weather", function(src, args)
    local name = State.name(s.valid, args[1])
    if not name then
        return reply(src, "bad_weather", table.concat(ordered, " "))
    end
    Weather.setWeather(name)
    Config.Log(src, "weather", "weather " .. name)
    reply(src, "weather_set", name)
end)

command("time", function(src, args)
    local h, m = tonumber(args[1]), tonumber(args[2] or 0)
    if not Weather.setTime(h, m) then
        return reply(src, "bad_time")
    end
    Config.Log(src, "time", ("time %02d:%02d"):format(h, m))
    reply(src, "time_set", h, m)
end)

command("freeze", function(src, args)
    local value = State.toggle(args[1], s.clock.freeze)
    if value == nil then
        return
    end
    Weather.setFreeze(value)
    Config.Log(src, "freeze", value and "time frozen" or "time running")
    reply(src, value and "frozen" or "running")
end)

command("blackout", function(src, args)
    local value = State.toggle(args[1], s.blackout)
    if value == nil then
        return
    end
    Weather.setBlackout(value)
    Config.Log(src, "blackout", value and "blackout on" or "blackout off")
    reply(src, value and "blackout_on" or "blackout_off")
end)

command("cycle", function(src, args)
    local value = State.toggle(args[1], s.cycle)
    if value == nil then
        return
    end
    Weather.setCycle(value)
    Config.Log(src, "cycle", value and "weather cycle on" or "weather cycle off")
    reply(src, value and "cycle_on" or "cycle_off")
end)

exports("getState", Weather.getState)
exports("setWeather", Weather.setWeather)
exports("setTime", Weather.setTime)
exports("setFreeze", Weather.setFreeze)
exports("setBlackout", Weather.setBlackout)
exports("setCycle", Weather.setCycle)
exports("weatherUpdate", Weather.setWeather)
