BillPlan = {}

--@ Paying a large debt in instalments. The first one is paid at once, the others one after the other. Only what is still owed and how
--@ many are left is known, so whatever is paid or cancelled in between makes the next ones smaller

local Plan = BillPlan

--@ What the next instalment is
---@param owed integer
---@param left integer how many are left, this one too
---@return integer
function Plan.part(owed, left)
    return left > 1 and (owed + left - 1) // left or owed
end

---@param rules table { least, most }
---@return string|nil why
function Plan.barred(owed, count, rules)
    if math.type(count) ~= "integer" or count < 2 or count > rules.most then
        return "refused"
    elseif owed <= rules.least then
        return "plan_small"
    end
    return nil
end

return Plan
