HoldCheck = {}

--@ Small readers for the config. A value that does not fit is told once and the default takes its place

local Check = HoldCheck

---@return boolean
function Check.number(value, least, most)
    return type(value) == "number" and value == value and value >= least and value <= most
end

---@param raw any The table of the config
---@param rules table<string, table> { [name] = { default, least, most } }
---@param say fun(text: string, ...)
---@return table<string, number>
function Check.numbers(raw, rules, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table, the defaults are used")
        raw = nil
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not rules[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, rule in pairs(rules) do
        local value = raw[name]
        if value ~= nil and not Check.number(value, rule[2], rule[3]) then
            say("%s has to be a number from %s to %s, %s is used", name, rule[2], rule[3], rule[1])
            value = nil
        end
        if value == nil then
            value = rule[1]
        end
        out[name] = value
    end
    return out
end

local KEYS <const> = {
    menu = { "carry", "F9" },
    body = { "carrybody", "" },
    accept = { "carryaccept", "E" },
    refuse = { "carryrefuse", "Q" },
}

---@param raw any Config.Keys
---@return table<string, { command: string, key: string }>
function Check.keys(raw, say)
    local out = {}
    if type(raw) ~= "table" then
        say("has to be a table, the defaults are used")
        raw = {}
    end
    for name in pairs(raw) do
        if not KEYS[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, default in pairs(KEYS) do
        local entry = raw[name]
        if type(entry) == "table" and type(entry.command) == "string" and entry.command:find("^%S+$") then
            if entry.key ~= nil and type(entry.key) ~= "string" then
                say("%s has a key that is no text, the command stays without one", name)
            end
            out[name] = { command = entry.command, key = type(entry.key) == "string" and entry.key or "" }
        else
            say("%s needs a command, /%s is used", name, default[1])
            out[name] = { command = default[1], key = default[2] }
        end
    end
    return out
end

---@param raw any Config.Blocked
---@return table<string, integer[]> hands, carried and asked
function Check.controls(raw, say)
    local out = { hands = {}, carried = {}, asked = {} }
    if type(raw) ~= "table" then
        say("has to be a table, nothing is blocked")
        return out
    end
    for name, list in pairs(raw) do
        if not out[name] then
            say("does not know %s", tostring(name))
        elseif type(list) ~= "table" then
            say("%s has to be a list of numbers, it counts as empty", name)
        else
            for _, control in ipairs(list) do
                if math.type(control) == "integer" and control >= 0 then
                    out[name][#out[name] + 1] = control
                else
                    say("%s has an entry that is no control: %s", name, tostring(control))
                end
            end
        end
    end
    return out
end

---@return table|nil { x, y, z } of a vector3 or a table
function Check.xyz(value)
    if type(value) ~= "table" and type(value) ~= "vector3" then
        return nil
    end
    local x, y, z = tonumber(value.x), tonumber(value.y), tonumber(value.z)
    return x and y and z and { x = x + 0.0, y = y + 0.0, z = z + 0.0 } or nil
end

--@ { "ambulance", police = 2 } as { ambulance = 0, police = 2 }
---@return table<string, number>
function Check.jobs(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a list of jobs, it counts as empty")
        return out
    end
    for key, value in pairs(raw or {}) do
        if type(key) == "number" and type(value) == "string" then
            out[value] = 0
        elseif type(key) == "string" and Check.number(value, 0, 1000) then
            out[key] = value
        else
            say("has an entry that is no job: %s", tostring(type(key) == "string" and key or value))
        end
    end
    return out
end

return Check
