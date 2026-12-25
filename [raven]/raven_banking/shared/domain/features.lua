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

local function names(value)
    if value == false then
        return true
    elseif type(value) ~= "table" then
        return false
    end
    for _, name in pairs(value) do
        if type(name) ~= "string" then
            return false
        end
    end
    return true
end

local function who(value)
    return value == "all" or value == "known" or value == "none"
end

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    card = {
        items = { { "bank_card" }, function(value)
            local list = type(value) == "table" and value or { value }
            for _, name in pairs(list) do
                if type(name) ~= "string" or name == "" then
                    return false
                end
            end
            return next(list) ~= nil
        end, "has to be the name of an item or a list of them" },
    },
    pin = {
        digits = { 4, count(4, 8), "has to be a whole number from 4 to 8" },
        tries = { 3, count(1, 20), "has to be a whole number from 1 to 20" },
        minutes = { 15, count(1, 1440), "has to be a whole number from 1 to 1440" },
        must = { false, yes, "has to be true or false" },
    },
    approve = {
        from = { 50000, count(1, 1000000000000), "has to be a whole number from 1" },
        hours = { 24, count(1, 720), "has to be a whole number from 1 to 720" },
        split = { true, yes, "has to be true or false" },
        shared = { false, yes, "has to be true or false" },
        bosses = { false, yes, "has to be true or false" },
        open = { 5, count(1, 100), "has to be a whole number from 1 to 100" },
    },
    payAll = {
        most = { 50000, count(1, 1000000000000), "has to be a whole number from 1" },
        people = { 100, count(1, 1000), "has to be a whole number from 1 to 1000" },
        who = { "all", function(value)
            return value == "duty" or value == "online" or value == "all"
        end, "has to be \"duty\", \"online\" or \"all\"" },
        self = { true, yes, "has to be true or false" },
    },
    schedule = {
        perPlayer = { 5, count(1, 100), "has to be a whole number from 1 to 100" },
        daily = { true, yes, "has to be true or false" },
        weekly = { true, yes, "has to be true or false" },
        monthly = { true, yes, "has to be true or false" },
        least = { 1, count(1, 1000000000000), "has to be a whole number from 1" },
        misses = { 3, count(1, 100), "has to be a whole number from 1 to 100" },
    },
    salary = {
        short = { "core", function(value)
            return value == "core" or value == "part" or value == "none"
        end, "has to be \"core\", \"part\" or \"none\"" },
        jobs = { false, names, "has to be false or a list of jobs, for example { \"police\" }" },
    },
    confirm = {
        from = { 50000, count(1, 1000000000000), "has to be a whole number from 1" },
        with = { "hold", function(value)
            return value == "hold" or value == "pin"
        end, "has to be \"hold\" or \"pin\"" },
        seconds = { 1.2, function(value)
            value = tonumber(value)
            return value ~= nil and value >= 0.5 and value <= 5
        end, "has to be a number from 0.5 to 5" },
        own = { false, yes, "has to be true or false" },
    },
    favorites = {
        most = { 20, count(1, 100), "has to be a whole number from 1 to 100" },
    },
    goal = {
        kinds = { false, names, "has to be false or a list of kinds, for example { \"personal\" }" },
    },
    privacy = {
        ask = { "all", who, "has to be \"all\", \"known\" or \"none\"" },
        envelope = { "all", who, "has to be \"all\", \"known\" or \"none\"" },
        needs = { "raven_phone", function(value)
            return value == false or type(value) == "string" and value ~= ""
        end, "has to be the name of a resource or false" },
    },
    slipItem = {
        item = { "bank_slip", function(value)
            return type(value) == "string" and value ~= ""
        end, "has to be the name of an item" },
        most = { 10, count(1, 50), "has to be a whole number from 1 to 50" },
        days = { 14, count(1, 365), "has to be a whole number from 1 to 365" },
    },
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
    gang = {},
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
    admin = {
        freeze = { true, yes, "has to be true or false" },
        looks = { true, yes, "has to be true or false" },
        most = { 25, count(5, 50), "has to be a whole number from 5 to 50" },
    },
}
--@ These change how a bank is used or who sees it, so a config without them has them off
local OFF <const> = {
    admin = true, card = true, pin = true, approve = true, payAll = true, schedule = true, salary = true,
    confirm = true, favorites = true, goal = true, privacy = true, slipItem = true, gang = true,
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
        if value == false or base and not under or not base and value == nil and OFF[name] then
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
