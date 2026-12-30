TravelFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = TravelFeatures

local function flag(usual)
    return { usual, function(value)
        return type(value) == "boolean"
    end, "has to be true or false" }
end

local function number(usual, least, most)
    return { usual, function(value)
        return type(value) == "number" and value >= least and value <= most
    end, ("has to be a number from %d to %d"):format(least, most) }
end

--@ Who can not travel, in the order they are told about it
Features.BLOCKS = { "dead", "cuffed", "jailed", "carried", "activity", "fight", "wanted" }

--@ off is what a feature is when the config does not name it
local LIST <const> = {
    points = { options = {} },
    anywhere = { off = true, options = {} },
    countdown = { options = { seconds = number(5, 0, 120), hit = flag(true), meters = number(4, 0, 100) } },
    vehicles = { options = {} },
    prices = { options = {} },
    waits = { options = {} },
    hours = { options = {} },
}
for _, name in ipairs(Features.BLOCKS) do
    LIST[name] = { options = {} }
end
LIST.fight.options.seconds = number(30, 1, 3600)

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table, nobody can travel until it is")
        raw = { points = false, anywhere = false }
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not LIST[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, feature in pairs(LIST) do
        local value = raw[name]
        if value ~= nil and type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, %s is used", name, tostring(not feature.off))
            value = nil
        end
        if value == nil then
            value = not feature.off
        end
        local given = type(value) == "table" and value or {}
        for option in pairs(given) do
            if not feature.options[option] then
                say("%s does not know %s", name, tostring(option))
            end
        end
        out[name] = value ~= false and {}
        for option, rule in pairs(value ~= false and feature.options or {}) do
            local one = given[option]
            if one ~= nil and not rule[2](one) then
                say("%s.%s %s, %s is used", name, option, rule[3], tostring(rule[1]))
                one = nil
            end
            if one == nil then
                one = rule[1]
            end
            out[name][option] = one
        end
    end
    return out
end

return Features
