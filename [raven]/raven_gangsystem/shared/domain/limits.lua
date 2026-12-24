GangLimits = {}

--@ Numbers of the config that are saved, sent or counted. A wrong one is told and gets a value that gives nobody more

local Limits = GangLimits

--@ { path, least, most, value for a wrong one }. most is what fits into the columns of the database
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
}

---@param config table Config, wrong numbers are replaced in it
---@return string[] problems
function Limits.fix(config)
    local problems = {}
    for _, entry in ipairs(NUMBERS) do
        local path, least, most, instead = table.unpack(entry, 1, 4)
        local group, key = path:match("^(%w+)%.(%w+)$")
        local at = config
        if group then
            if type(config[group]) ~= "table" then
                config[group] = {}
            end
            at = config[group]
        else
            key = path
        end
        local value = at[key]
        if type(value) ~= "number" or value ~= value or value < least or most and value > most then
            problems[#problems + 1] = most and ("Config.%s has to be a number from %d to %d, %d is used"):format(path, least, most, instead)
                or ("Config.%s has to be a number from %d, %d is used"):format(path, least, instead)
            at[key] = instead
        end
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
