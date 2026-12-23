local Real = {}
WeatherReal = Real

local HOUR <const> = 3600

local function list(value)
    return type(value) == "table" and value or {}
end

local function whole(value, min, max)
    value = tonumber(value)
    if not value or value ~= value then
        return nil
    end
    return math.floor(math.max(min, math.min(max, value)) + 0.5)
end

--@ What is asked for: the sky now and every hour of the next days
function Real.url(cfg)
    return ("%s?latitude=%.4f&longitude=%.4f&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code"
        .. "&hourly=temperature_2m,precipitation_probability,weather_code&timeformat=unixtime&timezone=UTC&forecast_hours=%d")
        :format(cfg.Url, cfg.Latitude, cfg.Longitude, math.floor(math.max(24, math.min(168, tonumber(cfg.Hours) or 168))))
end

--@ The answer of the weather service as weather of the game. nil when it is not usable
---@param body any The decoded answer
---@param codes table<integer, string> Config.Real.Codes
---@param valid table<string, boolean> Weather types the server accepts
---@param now integer os.time()
---@return table|nil forecast { at, now, first, names, sky, degrees, rain }
function Real.read(body, codes, valid, now)
    body = list(body)
    local function name(code)
        local found = codes[whole(code, 0, 99)]
        return valid[found] and found or nil
    end
    local current, hourly = list(body.current), list(body.hourly)
    local weather, degrees = name(current.weather_code), whole(current.temperature_2m, -90, 70)
    if not weather or not degrees then
        return nil
    end
    local out = {
        at = now,
        now = {
            weather = weather, degrees = degrees, feels = whole(current.apparent_temperature, -90, 90) or degrees,
            humidity = whole(current.relative_humidity_2m, 0, 100), wind = whole(current.wind_speed_10m, 0, 500),
        },
        names = {}, sky = {}, degrees = {}, rain = {},
    }
    local times, warmth, chance, sky = list(hourly.time), list(hourly.temperature_2m), list(hourly.precipitation_probability), list(hourly.weather_code)
    out.first = whole(times[1], 0, 1 << 40)
    local index = {}
    for i = 1, out.first and #times or 0 do
        local at, one = name(sky[i]), whole(warmth[i], -90, 70)
        --@ The hours have to follow each other, their place in the list is their time
        if not at or not one or tonumber(times[i]) ~= out.first + (i - 1) * HOUR then
            break
        end
        if not index[at] then
            out.names[#out.names + 1] = at
            index[at] = #out.names
        end
        out.sky[i], out.degrees[i], out.rain[i] = index[at], one, whole(chance[i], 0, 100) or 0
    end
    return out
end

--@ The weather and the degrees at a time. An answer that got old goes on with the hours that came with it
---@param fresh integer Seconds an answer counts as now
---@return string|nil weather, integer|nil degrees
function Real.at(forecast, now, fresh)
    if not forecast then
        return nil
    end
    if now - forecast.at <= fresh then
        return forecast.now.weather, forecast.now.degrees
    end
    local i = forecast.first and (now - forecast.first) // HOUR + 1
    local sky = i and forecast.sky[i]
    if sky then
        return forecast.names[sky], forecast.degrees[i]
    end
end

return Real
