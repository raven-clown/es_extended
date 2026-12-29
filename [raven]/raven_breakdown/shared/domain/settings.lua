BreakdownSettings = {}

--@ Reads the config. A value that does not fit is told once and the default takes its place

local Settings = BreakdownSettings

local LAST_CLASS <const> = 22

local function isNumber(value, least, most)
    return type(value) == "number" and value == value and value >= least and value <= most
end

local function number(default, least, most)
    return { default, function(value)
        return isNumber(value, least, most)
    end, ("a number from %s to %s"):format(least, most) }
end

local function flag(default)
    return { default, function(value)
        return type(value) == "boolean"
    end, "true or false" }
end

local function name(default)
    return { default, function(value)
        return type(value) == "string"
    end, "a name" }
end

local EVENTS <const> = {
    notify = name("esx:showNotification"),
    enteredVehicle = name("esx:enteredVehicle"),
    exitedVehicle = name("esx:exitedVehicle"),
    seatChanged = name("esx:vehicleSeatChanged"),
    propertiesState = name("VehicleProperties"),
}

local HEALTH <const> = {
    floor = number(100, 10, 400),
    tank = number(700, 0, 1000),
}

local CHECKS <const> = {
    calm = number(250, 50, 2000),
    fast = number(100, 0, 1000),
    passenger = number(1000, 250, 10000),
    settle = number(2000, 0, 30000),
}

--@ What a feature has when the config says only true
local FEATURES <const> = {
    crash = { engine = number(10, 0, 1000), body = number(10, 0, 1000), tank = number(16, 0, 1000), ignore = number(0.5, 0, 100) },
    dents = { factor = number(0.1, 0, 10) },
    shots = { factor = number(0.1, 0, 10) },
    impacts = { factor = number(0.5, 0, 10) },
    power = { from = number(900, 401, 1000), least = number(0.4, 0.05, 1), steps = number(8, 1, 100) },
    topspeed = {},
    stall = {},
    sputter = { left = number(40, 1, 500), seconds = number(4, 0.5, 60) },
    cascade = { below = number(360, 10, 1000), loss = number(3, 0.05, 100) },
    limp = { power = number(0.15, 0.05, 1), speed = number(15, 1, 200) },
    leave = { after = number(1, 0, 60), boats = flag(false) },
    notice = {},
    overturned = {},
    punctures = { minutes = number(120, 1, 100000) },
    pads = { throttle = number(1.6, 1, 4), brake = number(1.6, 1, 4) },
}

--@ Off when an older config does not know them
local MISSING <const> = { impacts = false, cascade = false, limp = false, overturned = false, punctures = false, pads = false }

local function asTable(raw, name, say)
    if raw ~= nil and type(raw) ~= "table" then
        say("Config.%s has to be a table, the defaults are used", name)
        return {}
    end
    return raw or {}
end

local function options(raw, rules, name, say)
    local out = {}
    for key in pairs(raw) do
        if not rules[key] then
            say("%s does not know %s", name, tostring(key))
        end
    end
    for key, rule in pairs(rules) do
        local value = raw[key]
        if value ~= nil and not rule[2](value) then
            say("%s.%s has to be %s, %s is used", name, key, rule[3], tostring(rule[1]))
            value = nil
        end
        if value == nil then
            value = rule[1]
        end
        out[key] = value
    end
    return out
end

local function features(raw, say)
    local out = {}
    local broken = raw ~= nil and type(raw) ~= "table"
    if broken then
        say("Config.Features has to be a table, everything is turned off until it is")
    end
    raw = not broken and raw or {}
    for name in pairs(raw) do
        if not FEATURES[name] then
            say("Config.Features does not know %s", tostring(name))
        end
    end
    for name, rules in pairs(FEATURES) do
        local value = raw[name]
        if value == nil then
            value = not broken and MISSING[name] == nil
        elseif type(value) ~= "boolean" and type(value) ~= "table" then
            say("Config.Features.%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        out[name] = value ~= false and options(type(value) == "table" and value or {}, rules, "Config.Features." .. name, say)
    end
    return out
end

local function classes(raw, default, say)
    local out = {}
    raw = asTable(raw, "Classes", say)
    for class, value in pairs(raw) do
        if math.type(class) ~= "integer" or class < 0 then
            say("Config.Classes does not know %s, a class is a number from 0 to %d", tostring(class), LAST_CLASS)
        elseif type(value) == "boolean" then
            out[class] = value and default
        elseif isNumber(value, 0, 100) then
            out[class] = value
        else
            say("Config.Classes[%d] has to be a number from 0 to 100, true or false, %s is used", class, default)
        end
    end
    return out
end

local function texts(raw, say)
    local out = {}
    for key, text in pairs(asTable(raw, "Locale", say)) do
        if type(text) == "string" then
            out[key] = text
        else
            say("Config.Locale.%s has to be a text", tostring(key))
        end
    end
    return out
end

---@param config table Config
---@param say fun(text: string, ...)
---@return table settings { health, checks, features, classes, default, events, texts }, a feature is false or a table with its options
function Settings.read(config, say)
    local default = config.ClassDefault
    if default == nil then
        default = 0.3
    elseif not isNumber(default, 0, 100) then
        say("Config.ClassDefault has to be a number from 0 to 100, 0.3 is used")
        default = 0.3
    end
    asTable(config.Notify, "Notify", say)
    return {
        events = options(asTable(config.EventRoute, "EventRoute", say), EVENTS, "Config.EventRoute", say),
        texts = texts(config.Locale, say),
        health = options(asTable(config.Health, "Health", say), HEALTH, "Config.Health", say),
        checks = options(asTable(config.Checks, "Checks", say), CHECKS, "Config.Checks", say),
        features = features(config.Features, say),
        classes = classes(config.Classes, default, say),
        default = default,
    }
end

---@param settings table What Settings.read returned
---@param class integer
---@return number|false factor false when the class is left to the game
function Settings.class(settings, class)
    local factor = settings.classes[class]
    if factor == nil then
        return settings.default
    end
    return factor
end

return Settings
