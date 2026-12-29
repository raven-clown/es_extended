BreakdownSpeed = {}

--@ The limit of each car model, and how the power goes away above it

local Speed = BreakdownSpeed

--@ Below 0 the engine holds the car back
local LEAST <const> = -2.0
local EASE <const> = 12

local function isNumber(value, least, most)
    return type(value) == "number" and value == value and value >= least and value <= most
end

--@ A hash can arrive with a sign or without one
local function plain(hash)
    return hash & 0xFFFFFFFF
end

---@return table|false|nil limit { speed, ease }, false without a limit, nil when it does not fit
local function limit(value, ease)
    if type(value) == "number" or value == false then
        value = { speed = value }
    end
    if type(value) ~= "table" or value.speed ~= false and not isNumber(value.speed, 1, 2000) then
        return nil
    end
    if value.ease ~= nil and not isNumber(value.ease, 0.01, 1000) then
        return nil
    end
    return value.speed and { speed = value.speed, ease = value.ease or ease }
end

---@param raw any Config.TopSpeed
---@param hash fun(name: string): integer
---@param say fun(text: string, ...)
---@return table limits { default, models }
function Speed.read(raw, hash, say)
    local out = { default = false, models = {} }
    if type(raw) ~= "table" then
        if raw ~= nil and raw ~= false then
            say("Config.TopSpeed has to be a table, no car has a limit")
        end
        return out
    end
    if raw.default ~= nil then
        local default = limit(raw.default, EASE)
        if default == nil then
            say("Config.TopSpeed.default has to be { speed, ease } or false, it is left out")
        end
        out.default = default or false
    end
    if raw.models ~= nil and type(raw.models) ~= "table" then
        say("Config.TopSpeed.models has to be a table, it is left out")
        return out
    end
    for name, value in pairs(raw.models or {}) do
        local one = type(name) == "string" and limit(value, out.default and out.default.ease or EASE)
        if type(name) ~= "string" then
            say("Config.TopSpeed.models has an entry without a spawn name")
        elseif one == nil then
            say("Config.TopSpeed.models.%s has to be a speed or { speed, ease }, the default is used", name)
        else
            out.models[plain(hash(name))] = one
        end
    end
    return out
end

---@param limits table What Speed.read returned
---@param model integer
---@return table|false limit
function Speed.of(limits, model)
    local one = limits.models[plain(model)]
    if one == nil then
        return limits.default
    end
    return one
end

--@ Above the limit, by time and not by frames, so it feels the same on every computer
---@param pull number What is left of the power, 1 is all of it
---@param ease number
---@param seconds number Since the last frame
---@return number pull
function Speed.ease(pull, ease, seconds)
    return math.max(LEAST, pull - ease * seconds)
end

return Speed
