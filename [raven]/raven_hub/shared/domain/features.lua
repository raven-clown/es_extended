HubFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = HubFeatures

local function flag()
    return { true, function(value)
        return type(value) == "boolean"
    end, "has to be true or false" }
end

local function number(usual, least, most)
    return { usual, function(value)
        return type(value) == "number" and value >= least and value <= most
    end, ("has to be a number from %d to %d"):format(least, most) }
end

local LIST <const> = {
    profile = { picture = flag(), job = flag(), phone = flag(), id = flag() },
    players = {},
    duty = { police = flag(), medics = flag(), hud = flag() },
    rewards = {},
    banners = { seconds = number(7, 0, 120) },
    events = { battles = flag() },
    categories = {},
    news = {},
    travel = {},
    report = {},
    settings = {},
}

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table, everything is on")
        raw = nil
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not LIST[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, options in pairs(LIST) do
        local value = raw[name]
        if value ~= nil and type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, true is used", name)
            value = nil
        end
        local given = type(value) == "table" and value or {}
        for option in pairs(given) do
            if not options[option] then
                say("%s does not know %s", name, tostring(option))
            end
        end
        out[name] = value ~= false and {}
        for option, rule in pairs(value ~= false and options or {}) do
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
