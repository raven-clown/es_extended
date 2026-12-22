NameRules = {}

--@ Who a rule of the config is for. A person is { group, job, grade }

--@ Rules are read many times a second, every list is turned around once
local known = setmetatable({}, { __mode = "k" })

--@ { "ambulance", police = 2 } becomes { ambulance = 0, police = 2 }
local function lowest(list)
    if type(list) == "string" then
        return { [list] = 0 }
    end
    if type(list) ~= "table" then
        return {}
    end
    if known[list] then
        return known[list]
    end
    local out = {}
    known[list] = out
    for key, value in pairs(list) do
        if type(key) == "string" then
            out[key] = tonumber(value) or 0
        elseif type(value) == "string" then
            out[value] = 0
        end
    end
    return out
end

local function has(rule, person, other)
    if rule.groups and person.group and lowest(rule.groups)[person.group] then
        return true
    end
    local grade = rule.jobs and person.job and lowest(rule.jobs)[person.job]
    if grade and (tonumber(person.grade) or 0) >= grade then
        return true
    end
    return rule.sameJob == true and other ~= nil and person.job ~= nil and person.job == other.job
end

--@ person is the one the rule is about, other the one on the other side, for sameJob.
--@ A player without a character has neither group nor job, so only true and except fit them
---@return boolean
function NameRules.fits(rule, person, other)
    if type(rule) ~= "table" then
        return rule == true
    end
    person = person or {}
    if type(rule.except) == "table" and has(rule.except, person, other) then
        return false
    end
    if not rule.groups and not rule.jobs and not rule.sameJob then
        return rule.except ~= nil
    end
    return has(rule, person, other)
end

--@ The first entry of a list whose rule of fits this person
function NameRules.first(list, person, other)
    for i = 1, #(list or {}) do
        if NameRules.fits(list[i].of, person, other) then
            return list[i]
        end
    end
    return nil
end

--@ May viewer see that target has a name. target is hidden when staff or a script hid them. Only staff sees those,
--@ and only the staff Config.Hidden lets see them
---@return boolean
function NameRules.visible(config, viewer, target, hidden)
    if hidden and not NameRules.fits(config.Staff, viewer) then
        return false
    end
    local entry = NameRules.first(config.Hidden, target, viewer)
    return entry == nil or NameRules.fits(entry.see or false, viewer, target)
end

---@param part table an entry of Config.Parts
---@param own boolean the viewer looks at themself
---@return boolean
function NameRules.part(part, viewer, target, own, distance)
    if type(part) ~= "table" or part.distance and distance > part.distance then
        return false
    end
    if own and part.own then
        return true
    end
    return NameRules.fits(part.see, viewer, target) and NameRules.fits(part.of, target, viewer)
end

return NameRules
