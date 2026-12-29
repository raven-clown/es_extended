BreakdownLedger = {}

--@ Remembers what the handling of a car was before this resource changed it. When another script changes the same value in between,
--@ that one counts as the value of the car from then on

local Ledger = BreakdownLedger

local function same(a, b)
    return math.abs(a - b) <= 1e-4 * math.max(1.0, math.abs(a), math.abs(b))
end

---@return table ledger
function Ledger.new()
    local own, written = {}, {}
    local self = {}

    ---@param field string
    ---@param current number What the car has now
    ---@param factor number Times what the car had by itself
    ---@return number|nil value What to write, nil when it is there already
    function self.set(field, current, factor)
        if written[field] == nil or not same(current, written[field]) then
            own[field], written[field] = current, current
        end
        local value = own[field] * factor
        if value == written[field] then
            return nil
        end
        written[field] = value
        return value
    end

    ---@param field string
    ---@param current number
    ---@return number|nil value What to write, nil when there is nothing to put back
    function self.restore(field, current)
        local before, wrote = own[field], written[field]
        own[field], written[field] = nil, nil
        if before == nil or before == wrote or not same(current, wrote) then
            return nil
        end
        return before
    end

    return self
end

return Ledger
