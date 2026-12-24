BankFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features, Envelope = BankFeatures, BankEnvelope

local function meters(value)
    value = tonumber(value)
    return value and value > 0 and value or nil
end

local function count(least, most)
    return function(value)
        return math.type(value) == "integer" and value >= least and value <= most
    end
end

local function yes(value)
    return type(value) == "boolean"
end

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    number = {},
    nearby = {},
    recent = {},
    playerId = {
        distance = { false, function(value)
            return value == false or meters(value) ~= nil
        end, "has to be false or a number of meters" },
        name = { "short", function(value)
            return value == false or value == "short" or value == "full"
        end, "has to be \"full\", \"short\" or false" },
    },
    share = {},
    agency = {},
    freeze = {},
    notice = {},
    slip = {},
    signs = {
        reach = { 10.0, function(value)
            return meters(value) ~= nil
        end, "has to be a number of meters" },
        tell = { 25.0, function(value)
            return value == false or meters(value) ~= nil
        end, "has to be false or a number of meters" },
    },
    envelope = {
        most = { 100000, count(1, 1000000000000), "has to be a whole number from 1" },
        shares = { 20, count(1, 200), "has to be a whole number from 1 to 200" },
        day = { 10, count(1, 1000), "has to be a whole number from 1 to 1000" },
        hours = { 24, count(1, 720), "has to be a whole number from 1 to 720" },
        random = { true, yes, "has to be true or false" },
        own = { false, yes, "has to be true or false" },
        dates = { false, function(value)
            return value == false or type(value) == "table" and Envelope.dayOf(value.from) ~= nil and Envelope.dayOf(value.to) ~= nil
        end, "has to be false or look like { from = \"12-24\", to = \"01-05\" }" },
    },
}
Features.NAMES = {}
for name in pairs(OPTIONS) do
    Features.NAMES[#Features.NAMES + 1] = name
end
table.sort(Features.NAMES)

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@param base table|nil What the channel or the whole server has. A feature that is off there stays off
---@return table<string, table|false>
function Features.read(raw, say, base)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("features has to be a table")
        raw = nil
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("features does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value, under = raw[name], base and base[name]
        if value ~= nil and type(value) ~= "boolean" and type(value) ~= "table" then
            say("features.%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        if value == false or base and not under then
            out[name] = false
        else
            local entry = {}
            for option, rule in pairs(options) do
                local given = nil
                if type(value) == "table" then
                    given = value[option]
                end
                if given ~= nil and not rule[2](given) then
                    say("features.%s.%s %s", name, option, rule[3])
                    given = nil
                end
                if given == nil and under then
                    given = under[option]
                end
                if given == nil then
                    given = rule[1]
                end
                entry[option] = given
            end
            for option in pairs(type(value) == "table" and value or {}) do
                if not options[option] then
                    say("features.%s does not know %s", name, tostring(option))
                end
            end
            out[name] = entry
        end
    end
    return out
end

return Features
