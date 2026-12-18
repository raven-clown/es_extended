ESX.Status = {}

local settings = Config.Status or {}

ESX.Status.Enabled = settings.Enabled ~= false and next(settings.List or {}) ~= nil
ESX.Status.Interval = settings.TickInterval or 30

local names = {}

for name, definition in pairs(settings.List or {}) do
    definition.max = definition.max or 100
    definition.default = definition.default or 0
    definition.rate = definition.rate or 0
    names[#names + 1] = name
end

table.sort(names)

ESX.Status.Names = names

---@param rule { below?: number, above?: number }
---@param value number
---@return boolean
function ESX.Status.Matches(rule, value)
    if rule.below and value >= rule.below then
        return false
    end

    if rule.above and value <= rule.above then
        return false
    end

    return true
end

---@param saved? table values loaded from the character, unknown names and bad numbers are dropped
---@return table<string, number>
function ESX.Status.Defaults(saved)
    local values = {}

    for i = 1, #names do
        local name = names[i]
        local definition = settings.List[name]
        local value = type(saved) == "table" and tonumber(saved[name]) or nil

        if not value or value ~= value then
            value = definition.default
        end

        values[name] = math.max(0, math.min(definition.max, value))
    end

    return values
end

---@param values table<string, number> changed in place
---@param seconds number
function ESX.Status.Step(values, seconds)
    local minutes <const> = seconds / 60
    local before = {}

    for i = 1, #names do
        before[names[i]] = values[names[i]]
    end

    for i = 1, #names do
        local name = names[i]
        local definition = settings.List[name]
        local rate = definition.rate

        if definition.when then
            for j = 1, #definition.when do
                local rule = definition.when[j]
                local other = before[rule.status]

                if other and ESX.Status.Matches(rule, other) then
                    rate = rate + (rule.rate or 0)
                end
            end
        end

        if rate ~= 0 then
            values[name] = math.floor(math.max(0, math.min(definition.max, before[name] + rate * minutes)) * 1000 + 0.5) / 1000
        end
    end
end

---@param name string
---@param value number
---@return number percent 0..100
function ESX.Status.Percent(name, value)
    local definition = settings.List[name]

    return definition and (value / definition.max * 100) or 0
end
