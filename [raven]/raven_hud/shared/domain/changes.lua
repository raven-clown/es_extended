HudChanges = {}

--@ Remembers what the page has, so it only gets what is new

local function same(a, b)
    if a == b then
        return true
    elseif type(a) ~= "table" or type(b) ~= "table" or #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

---@return table
function HudChanges.new()
    local groups = {}
    local self = {}

    ---@param group string
    ---@param values table<string, any> A list among them counts as one value
    ---@return table|nil changed
    function self.of(group, values)
        local known = groups[group]
        if not known then
            known = {}
            groups[group] = known
        end
        local out
        for name, value in pairs(values) do
            if not same(known[name], value) then
                known[name] = value
                out = out or {}
                out[name] = value
            end
        end
        return out
    end

    ---@param group string|nil All of them without it
    function self.forget(group)
        if group then
            groups[group] = nil
        else
            groups = {}
        end
    end

    return self
end

return HudChanges
