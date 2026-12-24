PhoneNumber = {}

local Number = PhoneNumber

--@ The digits of what somebody typed or a script sent. 3 to 15 of them, or nil
---@return string|nil
function Number.clean(value)
    if type(value) == "number" and math.type(value) == "integer" then
        value = tostring(value)
    end
    if type(value) ~= "string" or #value > 32 or value:find("[^%d%s%-%+%(%)%.]") then
        return nil
    end
    local digits = value:gsub("%D", "")
    return #digits >= 3 and #digits <= 15 and digits or nil
end

--@ How many numbers a pattern can make
function Number.room(pattern)
    local _, free = pattern:gsub("#", "")
    return 10 ^ free, free
end

--@ A new number, digits only
---@param pattern string "08#-###-####"
---@param random fun(from: integer, to: integer): integer
function Number.draw(pattern, random)
    return (pattern:gsub("#", function()
        return tostring(random(0, 9))
    end):gsub("%D", ""))
end

--@ Digits the way the pattern writes them. A number of another length stays as it is
function Number.show(digits, pattern)
    local _, places = pattern:gsub("[#%d]", "")
    if #digits ~= places then
        return digits
    end
    local at = 0
    return (pattern:gsub("[#%d]", function()
        at = at + 1
        return digits:sub(at, at)
    end))
end

--@ What is wrong with Config.Number, or nil
function Number.problem(config)
    if type(config) ~= "table" or type(config.pattern) ~= "string" then
        return "Config.Number.pattern is missing"
    end
    local _, places = config.pattern:gsub("[#%d]", "")
    local _, free = Number.room(config.pattern)
    if places < 3 or places > 15 then
        return "Config.Number.pattern needs 3 to 15 digits"
    end
    if free < 5 then
        return "Config.Number.pattern needs at least five #, or the numbers run out"
    end
end

return Number
