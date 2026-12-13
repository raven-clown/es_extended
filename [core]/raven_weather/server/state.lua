local Clock = WeatherClock or load_module("[core]/raven_weather/shared/clock.lua")

local State = {}
WeatherState = State

function State.types(list)
    local valid, ordered = {}, {}
    for _, name in ipairs(list or {}) do
        if type(name) == "string" then
            name = name:upper()
            if not valid[name] then
                valid[name] = true
                ordered[#ordered + 1] = name
            end
        end
    end
    return valid, ordered
end

function State.name(valid, value)
    if type(value) ~= "string" then
        return nil
    end
    value = value:upper()
    return valid[value] and value or nil
end

function State.new(cfg, saved, now)
    local valid = State.types(cfg.Types)
    local c = cfg.Clock or {}
    saved = type(saved) == "table" and saved or nil
    local minutes = (tonumber(c.Hour) or 12) * 60 + (tonumber(c.Minute) or 0)
    if saved and tonumber(saved.minutes) then
        minutes = tonumber(saved.minutes) % 1440
    end
    local freeze = c.Freeze == true
    if saved and type(saved.freeze) == "boolean" then
        freeze = saved.freeze
    end
    local cycle = cfg.Cycle and cfg.Cycle.Enabled == true
    if saved and type(saved.cycle) == "boolean" then
        cycle = saved.cycle
    end
    local blackout = cfg.Blackout == true
    if saved and type(saved.blackout) == "boolean" then
        blackout = saved.blackout
    end
    return {
        valid = valid,
        rates = Clock.normalize(c),
        weather = State.name(valid, saved and saved.weather) or State.name(valid, cfg.Weather) or "EXTRASUNNY",
        blackout = blackout,
        clock = { minutes = minutes, at = now, freeze = freeze },
        cycle = cycle,
        seq = 0,
    }
end

local function bump(s)
    s.seq = s.seq + 1
    return true
end

function State.setWeather(s, value)
    local name = State.name(s.valid, value)
    if not name then
        return false
    end
    if name == s.weather then
        return true, false
    end
    s.weather = name
    return bump(s), true
end

function State.setTime(s, now, hour, minute)
    local clock = Clock.set(s.clock, now, hour, minute)
    if not clock then
        return false
    end
    s.clock = clock
    return bump(s)
end

function State.setFreeze(s, now, value)
    if type(value) ~= "boolean" then
        return false
    end
    if s.clock.freeze == value then
        return true
    end
    s.clock = Clock.rebase(s.clock, now, s.rates)
    s.clock.freeze = value
    return bump(s)
end

function State.setBlackout(s, value)
    if type(value) ~= "boolean" then
        return false
    end
    if s.blackout == value then
        return true
    end
    s.blackout = value
    return bump(s)
end

function State.payload(s, blend)
    local r = s.rates
    return {
        weather = s.weather,
        blackout = s.blackout,
        minutes = s.clock.minutes,
        at = s.clock.at,
        freeze = s.clock.freeze,
        day = r.day,
        night = r.night,
        dayStart = r.dayStart,
        nightStart = r.nightStart,
        blend = blend,
        seq = s.seq,
    }
end

function State.public(s, now, ordered)
    local h, m = Clock.at(s.clock, now, s.rates)
    return {
        weather = s.weather,
        hour = h,
        minute = m,
        freeze = s.clock.freeze,
        blackout = s.blackout,
        cycle = s.cycle,
        types = ordered,
    }
end

function State.saved(s, now)
    return {
        weather = s.weather,
        blackout = s.blackout,
        freeze = s.clock.freeze,
        cycle = s.cycle,
        minutes = Clock.minutes(s.clock, now, s.rates),
    }
end

function State.toggle(value, current)
    if value == nil or value == "" then
        return not current
    end
    if value == true or value == "on" or value == "1" or value == "true" then
        return true
    end
    if value == false or value == "off" or value == "0" or value == "false" then
        return false
    end
    return nil
end

return State
