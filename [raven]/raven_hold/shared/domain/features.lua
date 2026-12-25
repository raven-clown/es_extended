HoldFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features, Check = HoldFeatures, HoldCheck

local function flag(default)
    return { default, function(value)
        return type(value) == "boolean"
    end, "true or false" }
end

local function number(default, least, most)
    return { default, function(value)
        return Check.number(value, least, most)
    end, ("a number from %s to %s"):format(least, most) }
end

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    menu = {},
    quick = {},
    bodies = {},
    living = { seconds = number(6, 2, 60), again = number(10, 0, 3600) },
    jobs = {},
    free = { forced = flag(true) },
    takeover = { pause = number(5, 0, 3600), jobs = flag(true) },
    vehicle = {},
    follow = {},
    zones = {},
    rot = { after = number(600, 0, 86400), every = number(2, 1, 60), loss = number(5, 1, 100), least = number(110, 0, 200), shake = flag(true) },
}

--@ A feature that is not in the config at all. rot stays off until somebody turns it on
local MISSING <const> = { rot = false }

---@param raw any Config.Features
---@param say fun(text: string, ...)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    local broken = raw ~= nil and type(raw) ~= "table"
    if broken then
        say("has to be a table, everything is turned off until it is")
    end
    raw = not broken and raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value = raw[name]
        if value == nil then
            value = not broken and MISSING[name] == nil
        elseif type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        if value == false then
            out[name] = false
        else
            local given, entry = type(value) == "table" and value or {}, {}
            for option in pairs(given) do
                if not options[option] then
                    say("%s does not know %s", name, tostring(option))
                end
            end
            for option, rule in pairs(options) do
                local one = given[option]
                if one ~= nil and not rule[2](one) then
                    say("%s.%s has to be %s, %s is used", name, option, rule[3], tostring(rule[1]))
                    one = nil
                end
                if one == nil then
                    one = rule[1]
                end
                entry[option] = one
            end
            out[name] = entry
        end
    end
    return out
end

return Features
