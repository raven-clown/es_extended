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

local FLAG <const> = "has to be true or false"
local DAYS <const>, SUM <const> = { count(0, 365), "has to be a whole number from 0 to 365" }, { count(0, 1000000000000), "has to be a whole number" }

local function names(value)
    if type(value) ~= "table" then
        return false
    end
    for _, name in ipairs(value) do
        if type(name) ~= "string" then
            return false
        end
    end
    return true
end

--@ What starts turned off when a config of an older version does not name it
local OFF <const> = { dispute = true, plan = true, office = true, debtors = true, garage = true, shops = true, arrive = true, late = true, channels = true, staff = true }

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    dispute = {
        hours = { 48, count(1, 720), "has to be a whole number from 1 to 720" },
        staff = { 72, count(1, 720), "has to be a whole number from 1 to 720" },
        kinds = { { "fine", "invoice" }, names, "has to be a list of kinds" },
    },
    plan = {
        least = { 50000, SUM[1], SUM[2] },
        most = { 5, count(2, 30), "has to be a whole number from 2 to 30" },
        hours = { 24, count(1, 720), "has to be a whole number from 1 to 720" },
    },
    office = {
        income = { true, yes, FLAG },
        writers = { true, yes, FLAG },
    },
    debtors = { days = { 1, DAYS[1], DAYS[2] }, amount = { 0, SUM[1], SUM[2] } },
    garage = { days = { 3, DAYS[1], DAYS[2] }, amount = { 0, SUM[1], SUM[2] }, duty = { true, yes, FLAG } },
    shops = { days = { 3, DAYS[1], DAYS[2] }, amount = { 0, SUM[1], SUM[2] }, only = { {}, names, "has to be a list of names" } },
    arrive = { days = { 7, DAYS[1], DAYS[2] }, amount = { 0, SUM[1], SUM[2] }, grade = { 0, count(0, 1000), "has to be a grade" } },
    late = { percent = { 5, count(1, 100), "has to be a whole number from 1 to 100" }, most = { 50, count(1, 1000), "has to be a whole number from 1 to 1000" } },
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
        others = { true, yes, "has to be true or false" },
    },
    hold = {
        hours = { 48, count(1, 720), "has to be a whole number from 1 to 720" },
    },
    guard = {
        vault = { true, yes, "has to be true or false" },
        trunk = { true, yes, "has to be true or false" },
        bank = { true, yes, "has to be true or false" },
        hand = { true, yes, "has to be true or false" },
        given = { true, yes, "has to be true or false" },
        others = { true, yes, "has to be true or false" },
    },
    summary = {},
    history = {},
    points = {},
    items = {},
    channels = {},
    staff = {
        write = { true, yes, FLAG },
        edit = { true, yes, FLAG },
        cancel = { true, yes, FLAG },
        clear = { true, yes, FLAG },
        writers = { true, yes, FLAG },
    },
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
        if value == nil and OFF[name] then
            value = false
        end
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
