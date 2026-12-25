GangLimits = {}

--@ Numbers of the config that are saved, sent or counted. A wrong one is told and gets a value that gives nobody more

local Limits = GangLimits

--@ { path, least, most, value for a wrong one, whole }. most is what fits into the columns of the database
local NUMBERS <const> = {
    { "Name.least", 1, 60, 2 },
    { "Name.most", 1, 60, 24 },
    { "Tag.least", 1, 8, 2 },
    { "Tag.most", 1, 8, 4 },
    { "NoticeLength", 1, 500, 200 },
    { "ReasonLength", 1, 250, 80 },
    { "EditHours", 0, nil, 24 },
    { "KeepDisbanded", 0, 3650, 7 },
    { "Wait.kick", 0, 3650, 14 },
    { "Wait.leave", 0, 3650, 14 },
    { "Wait.disband", 0, 3650, 14 },
    { "Story.most", 1, 100, 1, true },
    { "Story.fights", 1, 99, 9, true },
    { "Story.need", 0, 999, 5, true },
    { "Story.days", 1, 365, 4, true },
    { "Story.text", 1, 250, 120, true },
    { "Story.stake", 0, 1000000000000, 1000000000, true },
    { "Story.banner.seconds", 1, 60, 5 },
    { "Story.rate.days", 0, 3650, 0, true },
    { "Story.rate.least", 1, 1000, 1, true },
    { "Story.rate.last", 0, 20, 7, true },
    { "Garage.most", 0, 1000, 0, true },
    { "Garage.page", 1, 100, 20, true },
    { "Vault.rows", 1, 29, 20, true },
    { "Radio.first", 1, 9999, 900, true },
    { "Radio.last", 1, 9999, 949, true },
    { "Tickets.start", 0, 1000000000, 0, true },
    { "Tickets.most", 1, 1000000000, 1000000, true },
    { "Ranking.most", 1, 1000000, 100000, true },
    { "Ranking.page", 1, 100, 20, true },
    { "Ranking.days", 0, 3650, 365, true },
    { "Prizes.days", 0, 3650, 30, true },
    { "Logo.side", 64, 1024, 512, true },
    { "Logo.least", 1, 1024, 512, true },
    { "Logo.size", 16, 4096, 512, true },
    { "Logo.hourly", 1, 1000, 10, true },
}

--@ Settings of before, see config.fields.lua. They are checked only where they are still there
local OLD <const> = {
    { "Logo.price", 0, 1000000000000, 25000, true },
    { "Logo.days", 0, 3650, 7 },
}

--@ { path, what it can be, value for a wrong one }
local CHOICES <const> = {
    { "Story.banner.who", { gangs = true, all = true }, "gangs" },
    { "Garage.gone", { leader = true, delete = true }, "leader" },
    { "Ranking.reset", { month = true, never = true }, "month" },
}

local OLD_CHOICES <const> = {
    { "Logo.from", { gang = true, money = true, bank = true, black_money = true }, "gang" },
}

--@ Only true or false, false for a wrong one
local SWITCHES <const> = { "Story.lock.join", "Story.lock.leave" }

--@ The table an entry is in, and its name there. A table that is not there is made, so an old config folder still starts
local function find(config, path)
    local at, key = config, path
    for part in path:gmatch("(%w+)%.") do
        if type(at[part]) ~= "table" then
            at[part] = {}
        end
        at = at[part]
        key = path:match("(%w+)$")
    end
    return at, key
end

---@param config table Config, wrong numbers are replaced in it
---@return string[] problems
function Limits.fix(config)
    local problems = {}
    local function with(list, old)
        local out = table.move(list, 1, #list, 1, {})
        for _, entry in ipairs(old) do
            local at, key = find(config, entry[1])
            out[#out + 1] = at[key] ~= nil and entry or nil
        end
        return out
    end
    for _, entry in ipairs(with(NUMBERS, OLD)) do
        local path, least, most, instead, whole = table.unpack(entry, 1, 5)
        local at, key = find(config, path)
        local value = at[key]
        if type(value) ~= "number" or value ~= value or value < least or most and value > most or whole and math.type(value) ~= "integer" then
            problems[#problems + 1] = most and ("Config.%s has to be a number from %d to %d, %d is used"):format(path, least, most, instead)
                or ("Config.%s has to be a number from %d, %d is used"):format(path, least, instead)
            at[key] = instead
        end
    end
    for _, entry in ipairs(with(CHOICES, OLD_CHOICES)) do
        local at, key = find(config, entry[1])
        if not entry[2][at[key]] then
            local names = {}
            for name in pairs(entry[2]) do
                names[#names + 1] = ('"%s"'):format(name)
            end
            table.sort(names)
            problems[#problems + 1] = ("Config.%s has to be %s, \"%s\" is used"):format(entry[1], table.concat(names, " or "), entry[3])
            at[key] = entry[3]
        end
    end
    for _, path in ipairs(SWITCHES) do
        local at, key = find(config, path)
        if type(at[key]) ~= "boolean" then
            problems[#problems + 1] = ("Config.%s has to be true or false, false is used"):format(path)
            at[key] = false
        end
    end
    if config.Logo.least > config.Logo.side then
        problems[#problems + 1] = ("Config.Logo.least can not be more than side, %d is used"):format(config.Logo.side)
        config.Logo.least = config.Logo.side
    end
    return problems
end

--@ The places of the council. Only nil and an empty list mean everywhere
---@return table|nil places nil is everywhere, an empty list is nowhere
---@return string|nil problem
function Limits.places(given)
    if given == nil or type(given) == "table" and next(given) == nil then
        return nil
    end
    local out, wrong = {}, type(given) ~= "table" or #given == 0
    for _, place in ipairs(type(given) == "table" and given or {}) do
        local coords = type(place) == "table" and place.coords
        local kind = type(coords)
        if kind == "vector3" or kind == "vector4" or kind == "table" and coords.x then
            out[#out + 1] = { coords = kind == "vector4" and coords.xyz or coords, radius = tonumber(place.radius) or 10.0 }
        else
            wrong = true
        end
    end
    return out, wrong and "Config.Council.at has to be a list like { { coords = vector3(0.0, 0.0, 0.0), radius = 30.0 } }, the council works only at the places that are right" or nil
end

return Limits
