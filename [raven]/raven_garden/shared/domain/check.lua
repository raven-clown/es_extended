GardenCheck = {}

--@ Small readers for the config. A value that does not fit is told once and the default takes its place

local Check = GardenCheck

---@return boolean
function Check.number(value, least, most)
    return type(value) == "number" and value == value and value >= least and value <= most
end

---@param raw any The table of the config
---@param rules table<string, table> { [name] = { default, least, most } }
---@param say fun(text: string, ...)
---@param others table<string, boolean>|nil Names somebody else reads
---@return table<string, number>
function Check.numbers(raw, rules, say, others)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table, the defaults are used")
        raw = nil
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not rules[name] and not (others and others[name]) then
            say("does not know %s", tostring(name))
        end
    end
    for name, rule in pairs(rules) do
        local value = raw[name]
        if value ~= nil and not Check.number(value, rule[2], rule[3]) then
            say("%s has to be a number from %s to %s, %s is used", name, rule[2], rule[3], tostring(rule[1]))
            value = nil
        end
        if value == nil then
            value = rule[1]
        end
        out[name] = value
    end
    return out
end

---@return table|nil { x, y, z } of a vector3 or a table
function Check.xyz(value)
    if type(value) ~= "table" and type(value) ~= "vector3" and type(value) ~= "vector4" then
        return nil
    end
    local x, y, z = tonumber(value.x), tonumber(value.y), tonumber(value.z)
    return x and y and z and { x = x + 0.0, y = y + 0.0, z = z + 0.0 } or nil
end

--@ Plain byte order. The < operator follows the language of the machine, which can differ between server and player
function Check.before(a, b)
    for i = 1, math.min(#a, #b) do
        local x, y = a:byte(i), b:byte(i)
        if x ~= y then
            return x < y
        end
    end
    return #a < #b
end

---@return string[]
function Check.names(entries)
    local out = {}
    for name in pairs(entries) do
        if type(name) == "string" then
            out[#out + 1] = name
        end
    end
    table.sort(out, Check.before)
    return out
end

---@return table<string, boolean>
function Check.set(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a list, it counts as empty")
        return out
    end
    for _, value in ipairs(raw or {}) do
        out[value] = true
    end
    return out
end

--@ The game writes the number of a material with or without a sign, here it never has one
---@return integer
function Check.ground(value)
    return value & 0xFFFFFFFF
end

---@return boolean
function Check.item(value)
    return type(value) == "string" and value:find("^[%w_]+$") ~= nil and #value <= 40
end

return Check
