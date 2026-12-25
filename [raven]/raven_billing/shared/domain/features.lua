BillFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = BillFeatures

local function yes(value)
    return type(value) == "boolean"
end

local function count(least, most)
    return function(value)
        return math.type(value) == "integer" and value >= least and value <= most
    end
end

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    fine = {},
    invoice = {},
    admin = {},
    script = {},
    collect = {
        join = { true, yes, "has to be true or false" },
        due = { true, yes, "has to be true or false" },
        income = { true, yes, "has to be true or false" },
        sweep = { true, yes, "has to be true or false" },
    },
    accounts = {
        self = { true, yes, "has to be true or false" },
        auto = { true, yes, "has to be true or false" },
    },
    pay = {
        part = { true, yes, "has to be true or false" },
        all = { true, yes, "has to be true or false" },
        choose = { true, yes, "has to be true or false" },
    },
    hold = {
        hours = { 48, count(1, 720), "has to be a whole number from 1 to 720" },
    },
    guard = {
        vault = { true, yes, "has to be true or false" },
        trunk = { true, yes, "has to be true or false" },
        bank = { true, yes, "has to be true or false" },
        given = { true, yes, "has to be true or false" },
    },
    summary = {},
    history = {},
    points = {},
    items = {},
}

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table")
        raw = nil
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value = raw[name]
        if value ~= nil and type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        local given = type(value) == "table" and value or {}
        for option in pairs(given) do
            if not options[option] then
                say("%s does not know %s", name, tostring(option))
            end
        end
        if value == false then
            out[name] = false
        else
            local entry = {}
            for option, rule in pairs(options) do
                local one = given[option]
                if one ~= nil and not rule[2](one) then
                    say("%s.%s %s", name, option, rule[3])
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
