--@ Who and what a log is about, read from the data another resource sends along with it. The rules are Config.About
local About = {}
LogAbout = About

--@ An owner that is not a character: job:police, gang:12
local OTHERS <const> = { job = true, gang = true, agency = true }

local function text(value)
    if math.type(value) == "integer" then
        return tostring(value)
    elseif math.type(value) == "float" then
        local whole = math.tointeger(value)
        return whole and tostring(whole) or nil
    end
    return type(value) == "string" and value:find("%S") and value or nil
end

---@param rule table|false|nil { target = { names in the data }, refs = { [name in the data] = kind of the link } }
---@param data table|nil
---@param actor any who did it, nobody is the target of their own log
---@return string|nil target, string[] refs
function About.read(rule, data, actor)
    local refs = {}
    if type(rule) ~= "table" or type(data) ~= "table" then
        return nil, refs
    end
    local target
    for _, name in ipairs(rule.target or {}) do
        local value = type(data[name]) == "string" and text(data[name]) or nil
        if value and value ~= actor and not OTHERS[value:match("^(%a+):") or ""] then
            target = value
            break
        end
    end
    local names = {}
    for name in pairs(rule.refs or {}) do
        names[#names + 1] = name
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local value = text(data[name])
        if value then
            refs[#refs + 1] = rule.refs[name] .. ":" .. value
        end
    end
    return target, refs
end

return About
