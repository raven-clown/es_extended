HudCheck = {}

--@ Reads a table of the config by a plan. What does not fit is told once and the default takes its place.
--@ A plan is { [name] = rule or another plan }, a rule is { default, fits = fun(value), says = what it has to be }

local Check = HudCheck

local function rule(default, says, fits)
    return { rule = true, default = default, says = says, fits = fits }
end

function Check.number(default, least, most)
    return rule(default, ("a number from %s to %s"):format(least, most), function(value)
        return type(value) == "number" and value == value and value >= least and value <= most
    end)
end

function Check.flag(default)
    return rule(default, "true or false", function(value)
        return type(value) == "boolean"
    end)
end

---@param pattern string|nil
function Check.text(default, pattern, says)
    return rule(default, says or "a text", function(value)
        return type(value) == "string" and (not pattern or value:find(pattern) ~= nil)
    end)
end

---@param list any[]
function Check.choice(default, list)
    local names = {}
    for i, one in ipairs(list) do
        names[i] = tostring(one)
    end
    return rule(default, table.concat(names, ", "), function(value)
        for _, one in ipairs(list) do
            if one == value then
                return true
            end
        end
        return false
    end)
end

--@ A list of texts
function Check.names(default)
    return rule(default, "a list of names", function(value)
        if type(value) ~= "table" then
            return false
        end
        for key, one in pairs(value) do
            if type(key) ~= "number" or type(one) ~= "string" then
                return false
            end
        end
        return true
    end)
end

--@ Anything goes that this function takes
function Check.own(default, says, fits)
    return rule(default, says, fits)
end

---@param raw any
---@param plan table
---@param say fun(text: string, ...)
---@param path string|nil
---@return table
function Check.read(raw, plan, say, path)
    path = path or ""
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("%s has to be a table, the defaults are used", path:gsub("%.$", ""))
        raw = nil
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not plan[name] then
            say("does not know %s%s", path, tostring(name))
        end
    end
    for name, entry in pairs(plan) do
        local value = raw[name]
        if not entry.rule then
            out[name] = Check.read(value, entry, say, path .. name .. ".")
        elseif value ~= nil and not entry.fits(value) then
            say("%s%s has to be %s, %s is used", path, name, entry.says, type(entry.default) == "table" and "the default" or tostring(entry.default))
            out[name] = entry.default
        elseif value == nil then
            out[name] = entry.default
        else
            out[name] = value
        end
    end
    return out
end

return Check
