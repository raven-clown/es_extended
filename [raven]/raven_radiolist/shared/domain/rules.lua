RadioRules = {}

--@ { "ambulance", police = 2 } becomes { ambulance = 0, police = 2 }
local function lowest(list)
    if type(list) == "string" then
        return { [list] = 0 }
    end
    local out = {}
    for key, value in pairs(type(list) == "table" and list or {}) do
        if type(key) == "string" then
            out[key] = tonumber(value) or 0
        elseif type(value) == "string" then
            out[value] = 0
        end
    end
    return out
end

---@param rule table | boolean | nil { jobs, groups, duty }
---@param person table { job, grade, group, onDuty }
---@return boolean
function RadioRules.fits(rule, person)
    if type(rule) ~= "table" then
        return rule == true
    end
    if person.group and lowest(rule.groups)[person.group] then
        return true
    end
    local grade = person.job and lowest(rule.jobs)[person.job]
    return grade ~= nil and (tonumber(person.grade) or 0) >= grade and not (rule.duty and person.onDuty == false)
end

return RadioRules
